const pool = require('../config/database');
const { generateRandomCode, updateUserProgress} = require('../utils/helpers');

const getHistoriSampah = async (req, res) => {
  const userId = req.user.id;

  try {
    console.log('User ID:', req.user.id);
    const [rows] = await pool.query(
      `SELECT 
        tsd.id,
        CONVERT_TZ(ts.tanggal, '+00:00', '+07:00') AS tanggal,
        ts.status,
        js.jenis AS nama_jenis,
        tsd.berat,
        tsd.poin
      FROM transaksi_sampah ts
      LEFT JOIN transaksi_sampah_detail tsd ON ts.id = tsd.transaksi_id
      LEFT JOIN jenis_sampah js ON tsd.jenis_sampah_id = js.id
      WHERE ts.user_id = ? AND tsd.is_deleted = FALSE
      ORDER BY ts.tanggal DESC`,
      [userId]
    );

    res.json({ data: rows });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Gagal mengambil histori sampah' });
  }
};


const hapusRiwayatSampah = async (req, res) => {
  const { id } = req.params;
  const userId = req.user.id;

  try {
    const [result] = await pool.execute(
      `UPDATE transaksi_sampah_detail tsd
       JOIN transaksi_sampah ts ON tsd.transaksi_id = ts.id
       SET tsd.is_deleted = 1
       WHERE tsd.id = ? AND ts.user_id = ?`,
      [id, userId]
    );

    res.json({ message: 'Riwayat sampah berhasil dihapus (soft delete)' });
  } catch (error) {
    console.error('Gagal hapus riwayat sampah:', error);
    res.status(500).json({ error: 'Gagal menghapus riwayat sampah' });
  }
};

const hapusRiwayatPenukaran = async (req, res) => {
  const { id } = req.params;
  const userEmail = req.user.email; // gunakan email, bukan userId

  try {
    const [result] = await pool.execute(
      'UPDATE transaksi_poin SET is_deleted = 1 WHERE id = ? AND email = ?',
      [id, userEmail]
    );

    res.json({ message: 'Riwayat penukaran poin berhasil dihapus (soft delete)' });
  } catch (error) {
    console.error('Gagal hapus riwayat penukaran:', error);
    res.status(500).json({ error: 'Gagal menghapus riwayat penukaran' });
  }
};

const getHistoriPoin = async (req, res) => {
  const userEmail = req.user.email;

  try {
    const [rows] = await pool.query(
      `SELECT 
        id,
        poin_ditukar,
        uang_didapat,
        status,
        kode_verifikasi,
        CONVERT_TZ(tanggal, '+00:00', '+07:00') AS tanggal
      FROM transaksi_poin
      WHERE email = ? AND is_deleted = 0
      ORDER BY tanggal DESC`,
      [userEmail]
    );

    res.json({ data: rows });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Gagal mengambil histori poin' });
  }
};


const tukarPoin = async (req, res) => {
  try {
    const { poin_ditukar } = req.body;
    const email = req.user.email;

    if (!poin_ditukar || isNaN(poin_ditukar) || poin_ditukar <= 0) {
      return res.status(400).json({ message: 'Jumlah poin tidak valid' });
    }

    const [users] = await pool.query('SELECT * FROM users WHERE email = ?', [email]);
    const user = users[0];
    if (!user) return res.status(404).json({ message: 'User tidak ditemukan' });

    if (user.poin < poin_ditukar) {
      return res.status(400).json({ message: 'Poin tidak cukup' });
    }

    const uang_didapat = poin_ditukar * 100; // Misal: 1 poin = Rp100
    const kode_verifikasi = generateRandomCode(6);


    await pool.query(`
      INSERT INTO transaksi_poin (email, poin_ditukar, uang_didapat, kode_verifikasi, status)
      VALUES (?, ?, ?, ?, 'pending')
    `, [email, poin_ditukar, uang_didapat, kode_verifikasi]);

    res.json({
      message: 'Permintaan penukaran dikirim',
      kode_verifikasi,
      uang_didapat,
      status: 'pending'
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Terjadi kesalahan server' });
  }
};


const verifikasiPenukaran = async (req, res) => {

  console.log(
    'updateUserProgress:',
    typeof updateUserProgress
  );

  const { kode } = req.body;

  const userId = req.user.id;

  try {

    // Cari transaksi
    const [rows] = await pool.query(
      `
      SELECT *
      FROM transaksi_sampah
      WHERE
        kode_verifikasi = ?
        AND user_id = ?
        AND status = 'menunggu verifikasi'
      `,
      [kode, userId]
    );

    // Jika tidak ditemukan
    if (rows.length === 0) {

      return res.status(404).json({
        success: false,
        message:
          'Kode tidak valid atau sudah digunakan',
      });

    }

    const transaksi = rows[0];

    // Mulai transaction DB
    await pool.query('START TRANSACTION');

    // Update status transaksi
    await pool.query(
      `
      UPDATE transaksi_sampah
      SET
        status = ?,
        kode_verifikasi = NULL
      WHERE id = ?
      `,
      [
        'terverifikasi',
        transaksi.id
      ]
    );

    // Tambahkan poin & XP user
    await pool.query(
      `
      UPDATE users
      SET
        poin = IFNULL(poin, 0) + ?,
        xp = IFNULL(xp, 0) + ?
      WHERE id = ?
      `,
      [
        transaksi.total_poin,
        transaksi.xp_didapat || 0,
        userId
      ]
    );

    // Update progress user
    await updateUserProgress(userId);

    // Commit transaction
    await pool.query('COMMIT');

    res.status(200).json({
      success: true,
      message:
        'Verifikasi berhasil! Poin dan XP telah ditambahkan.',
      data: {
        transaksi_uid:
          transaksi.transaksi_uid,
        total_poin:
          transaksi.total_poin,
        xp_didapat:
          transaksi.xp_didapat,
        status: 'terverifikasi'
      }
    });

  } catch (err) {

    // Rollback jika error
    await pool.query('ROLLBACK');

    console.error(
      '❌ Error verifikasi:',
      err
    );

    res.status(500).json({
      success: false,
      message:
        'Terjadi kesalahan saat verifikasi'
    });

  }
};


const createTransaksiRequest = async (req, res) => {
  try {

    const userId = req.user.id;
    const { items } = req.body;

    // Validasi
    if (!items || items.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Pilih minimal satu jenis sampah',
      });
    }

    // 1. Insert transaksi utama
    const [transaksiResult] = await pool.query(
      `
      INSERT INTO transaksi_sampah
      (
        user_id,
        total_poin,
        xp_didapat,
        status,
        tanggal
      )
      VALUES (?, ?, ?, ?, NOW())
      `,
      [
        userId,
        0,
        0,
        'pending'
      ]
    );

    // Ambil ID transaksi
    const transaksiId = transaksiResult.insertId;

    // 2. Generate transaksi_uid
    const transaksiUid =
      `TTC-${String(userId).padStart(4, '0')}-${String(transaksiId).padStart(4, '0')}`;

    // Contoh:
    // TTC-0007-0015

    // 3. Update transaksi_uid
    await pool.query(
      `
      UPDATE transaksi_sampah
      SET transaksi_uid = ?
      WHERE id = ?
      `,
      [transaksiUid, transaksiId]
    );

    // 4. Insert detail transaksi
    for (const item of items) {

      await pool.query(
        `
        INSERT INTO transaksi_sampah_detail
        (
          transaksi_id,
          jenis_sampah_id,
          berat,
          poin
        )
        VALUES (?, ?, ?, ?)
        `,
        [
          transaksiId,
          item.jenis_sampah_id,
          null,
          0
        ]
      );
    }

    res.status(201).json({
      success: true,
      message: 'Request transaksi berhasil dibuat',
      data: {
        transaksi_id: transaksiId,
        transaksi_uid: transaksiUid,
        status: 'pending',
      },
    });

  } catch (error) {

    console.error(error);

    res.status(500).json({
      success: false,
      message: 'Server error',
    });

  }
};


const getMyTransaksi = async (req, res) => {
  try {

    const userId = req.user.id;

    const [rows] = await pool.query(
      `
      SELECT
        transaksi_uid,
        total_poin,
        xp_didapat,
        kode_verifikasi,
        status,
        tanggal
      FROM transaksi_sampah
      WHERE user_id = ?
      ORDER BY tanggal DESC
      `,
      [userId]
    );

    res.status(200).json({
      success: true,
      data: rows,
    });

  } catch (error) {

    console.error(error);

    res.status(500).json({
      success: false,
      message: 'Server error',
    });

  }
};

const getMyTransaksiPoin = async (req, res) => {
  try {

    const userId = req.user.email;

    const [rows] = await pool.query(
      `
      SELECT
        poin_ditukar,
        uang_didapat,
        kode_verifikasi,
        status,
        tanggal
      FROM transaksi_poin
      WHERE email = ?
      ORDER BY tanggal DESC
      `,
      [userId]
    );

    res.status(200).json({
      success: true,
      data: rows,
    });

  } catch (error) {

    console.error(error);

    res.status(500).json({
      success: false,
      message: 'Server error',
    });

  }
};


const getDetailTransaksi = async (req, res) => {
  try {

    const userId = req.user.id;
    const transaksiUid = req.params.transaksi_uid;

    // Ambil transaksi utama
    const [transaksiRows] = await pool.query(
      `
      SELECT
        id,
        transaksi_uid,
        total_poin,
        xp_didapat,
        kode_verifikasi,
        status,
        tanggal
      FROM transaksi_sampah
      WHERE transaksi_uid = ?
      AND user_id = ?
      `,
      [transaksiUid, userId]
    );

    if (transaksiRows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Transaksi tidak ditemukan',
      });
    }

    const transaksi = transaksiRows[0];

    // Ambil detail
    const [detailRows] = await pool.query(
      `
      SELECT
        j.jenis,
        d.berat,
        d.poin,
        j.poin_per_kg
      FROM transaksi_sampah_detail d
      JOIN jenis_sampah j
        ON d.jenis_sampah_id = j.id
      WHERE d.transaksi_id = ?
      `,
      [transaksi.id]
    );

    // Hapus id internal sebelum response
    delete transaksi.id;

    res.status(200).json({
      success: true,
      data: {
        transaksi,
        detail: detailRows,
      },
    });

  } catch (error) {

    console.error(error);

    res.status(500).json({
      success: false,
      message: 'Server error',
    });

  }
};


module.exports = { getHistoriSampah, 
                   getHistoriPoin, 
                   tukarPoin, 
                   verifikasiPenukaran, 
                   hapusRiwayatSampah, 
                   hapusRiwayatPenukaran,
                   createTransaksiRequest,
                   getMyTransaksi,
                   getMyTransaksiPoin,
                   getDetailTransaksi
                   };
