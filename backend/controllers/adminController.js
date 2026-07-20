const pool = require('../config/database');
const { generateRandomCode, updateUserProgress  } = require('../utils/helpers');
const bcrypt = require('bcrypt');

const getSemuaPenukaranPoin = async (req, res) => {
  try {

    const limit =
      parseInt(req.query.limit) || 10;

    const offset =
      parseInt(req.query.offset) || 0;

    const [rows] = await pool.query(
      `
      SELECT
        tp.id,

        u.uid AS user_uid,
        u.nama,

        tp.email,
        tp.poin_ditukar,
        tp.uang_didapat,
        tp.kode_verifikasi,
        tp.tanggal,
        tp.status

      FROM transaksi_poin tp

      JOIN users u
        ON tp.email = u.email

      WHERE tp.is_deleted = FALSE

      ORDER BY tp.tanggal DESC

      LIMIT ? OFFSET ?
      `,
      [limit, offset]
    );
    res.status(200).json({
      success: true,
      data: rows,
    });

  } catch (error) {

    console.error(
      'Gagal mengambil data transaksi poin:',
      error
    );

    res.status(500).json({
      success: false,
      message:
        'Gagal mengambil data transaksi poin'
    });

  }
};



const konfirmasiPenukaran = async (req, res) => {
  try {
    const { kode_verifikasi } = req.body;

    if (!kode_verifikasi) {
      return res.status(400).json({ message: 'Kode verifikasi wajib diisi' });
    }

    const [transaksiResult] = await pool.query(`
      SELECT * FROM transaksi_poin 
      WHERE kode_verifikasi = ? AND status = 'pending'
    `, [kode_verifikasi]);

    if (transaksiResult.length === 0) {
      return res.status(404).json({ message: 'Transaksi tidak ditemukan atau sudah diverifikasi' });
    }

    const transaksi = transaksiResult[0];

    // Kurangi poin user
    await pool.query(`
      UPDATE users SET poin = poin - ? WHERE email = ?
    `, [transaksi.poin_ditukar, transaksi.email]);

    // Tandai transaksi sebagai verified
    await pool.query(`
      UPDATE transaksi_poin SET status = 'verified' WHERE id = ?
    `, [transaksi.id]);

    // Hapus kode_verifikasi setelah transaksi berhasil
    await pool.query(`
      UPDATE transaksi_poin SET kode_verifikasi = NULL WHERE id = ?
    `, [transaksi.id]);

    res.json({ message: 'Transaksi berhasil dikonfirmasi', status: 'verified' });

  } catch (error) {
    console.error('Error konfirmasi:', error);
    res.status(500).json({ message: 'Gagal mengonfirmasi transaksi' });
  }
};

const getTransaksiSampah = async (req, res) => {
  try {

    const [rows] = await pool.query(
      `
      SELECT
        ts.transaksi_uid,
        u.uid AS user_uid,
        u.nama,
        ts.total_poin,
        ts.xp_didapat,
        ts.status,
        ts.tanggal
      FROM transaksi_sampah ts
      JOIN users u
        ON ts.user_id = u.id
      ORDER BY ts.id DESC
      `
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

    const { transaksi_uid } = req.params;

    // Ambil transaksi utama + data user
    const [transaksiRows] = await pool.query(
      `
      SELECT
        ts.transaksi_uid,
        ts.total_poin,
        ts.xp_didapat,
        ts.kode_verifikasi,
        ts.status,
        ts.tanggal,

        u.uid AS user_uid,
        u.nama,
        u.email,
        u.alamat

      FROM transaksi_sampah ts

      JOIN users u
        ON ts.user_id = u.id

      WHERE ts.transaksi_uid = ?
      `,
      [transaksi_uid]
    );

    // Jika transaksi tidak ditemukan
    if (transaksiRows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Transaksi tidak ditemukan',
      });
    }

    const transaksi = transaksiRows[0];

    // Ambil detail jenis sampah
    const [detailRows] = await pool.query(
      `
      SELECT
        js.jenis,
        js.poin_per_kg,

        tsd.berat,
        tsd.poin

      FROM transaksi_sampah_detail tsd

      JOIN jenis_sampah js
        ON tsd.jenis_sampah_id = js.id

      JOIN transaksi_sampah ts
        ON tsd.transaksi_id = ts.id

      WHERE ts.transaksi_uid = ?
      `,
      [transaksi_uid]
    );

    res.status(200).json({
      success: true,
      data: {
        transaksi,
        detail_sampah: detailRows,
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

const getTransaksiSampahById = async (req, res) => {
  const { id } = req.params;

  try {
    const [transaksiRows] = await pool.query(`
      SELECT ts.id, u.email, ts.total_poin, ts.kode_verifikasi, ts.status, ts.tanggal
      FROM transaksi_sampah ts
      JOIN users u ON ts.user_id = u.id
      WHERE ts.id = ?
    `, [id]);

    if (transaksiRows.length === 0) {
      return res.status(404).json({ message: 'Transaksi tidak ditemukan' });
    }

    const transaksi = transaksiRows[0];

    const [detail] = await pool.query(`
      SELECT js.jenis, tsd.berat, tsd.poin
      FROM transaksi_sampah_detail tsd
      JOIN jenis_sampah js ON tsd.jenis_sampah_id = js.id
      WHERE tsd.transaksi_id = ?
    `, [id]);

    return res.json({ ...transaksi, detail });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Terjadi kesalahan server' });
  }
};

const getTransaksiSampahDetail = async (req, res) => {
  const { id } = req.params;
  try {
    const [detail] = await pool.query(`
      SELECT 
        d.jenis_sampah_id, 
        j.jenis, 
        d.berat, 
        d.poin
      FROM transaksi_sampah_detail d
      JOIN jenis_sampah j ON d.jenis_sampah_id = j.id
      WHERE d.transaksi_id = ?
    `, [id]);

    res.json(detail);
  } catch (err) {
    console.error('Error getTransaksiSampahDetail:', err);
    res.status(500).json({ message: 'Gagal mengambil detail transaksi' });
  }
};

const getUserAktif = async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT id, nama FROM users WHERE status = "aktif"');
    res.status(200).json(rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Gagal mengambil data user aktif' });
  }
};

const getSampahAktif = async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT id, jenis FROM jenis_sampah WHERE status = "aktif"');
    res.status(200).json(rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Gagal mengambil data user aktif' });
  }
};




const createTransaksiSampah = async (req, res) => {
  const { user_id, sampah } = req.body;

  try {
    let totalPoin = 0;
    const kodeVerifikasi = generateRandomCode(8);


    const XP_RATIO = 0.1; // 1 XP per 10 poin
    function calculateXP(poin) {
      let xp = poin * XP_RATIO;

      // Bonus XP
      if (poin >= 100 && poin < 500) {
        xp *= 1.2; // bonus 20%
      } else if (poin >= 500 && poin < 1000) {
        xp *= 1.5; // bonus 50%
      } else if (poin >= 1000) {
        xp *= 2; // bonus 100%
      }

      return Math.floor(xp);
    }

    await pool.query('START TRANSACTION');

    // Validasi user aktif
    const [userRows] = await pool.query(
      'SELECT id FROM users WHERE id = ? AND status = "aktif"',
      [user_id]
    );
    if (userRows.length === 0) {
      throw new Error('User tidak ditemukan atau tidak aktif');
    }

    //Hitung total poin dari semua sampah
    for (const item of sampah) {
      const [rows] = await pool.query(
        'SELECT poin_per_kg FROM jenis_sampah WHERE id = ? AND status = "aktif"',
        [item.jenis_sampah_id]
      );
      if (rows.length === 0)
        throw new Error(`Jenis sampah ID ${item.jenis_sampah_id} tidak ditemukan atau tidak aktif`);

      const poinPerKg = rows[0].poin_per_kg;
      const poin = Math.floor(item.berat * poinPerKg);
      totalPoin += poin;
    }

    // Hitung total XP berdasarkan skema realistis
    const totalXP = calculateXP(totalPoin);

    // Simpan transaksi utama (status masih pending)
    const [result] = await pool.query(
      `INSERT INTO transaksi_sampah (user_id, total_poin, kode_verifikasi, status, xp_didapat)
       VALUES (?, ?, ?, ?, ?)`,
      [user_id, totalPoin, kodeVerifikasi, 'pending', totalXP]
    );

    const transaksiId = result.insertId;

    // Simpan detail tiap jenis sampah
    for (const item of sampah) {
      const [rows] = await pool.query(
        'SELECT poin_per_kg FROM jenis_sampah WHERE id = ? AND status = "aktif"',
        [item.jenis_sampah_id]
      );
      const poin = Math.floor(item.berat * rows[0].poin_per_kg);

      await pool.query(
        `INSERT INTO transaksi_sampah_detail (transaksi_id, jenis_sampah_id, berat, poin)
         VALUES (?, ?, ?, ?)`,
        [transaksiId, item.jenis_sampah_id, item.berat, poin]
      );
    }

    await pool.query('COMMIT');

    // Kirim response ke admin
    res.status(201).json({
      message: 'Transaksi berhasil dibuat. Menunggu verifikasi pengguna.',
      kode_verifikasi: kodeVerifikasi,
      total_poin: totalPoin,
      xp_didapat: totalXP
    });

  } catch (err) {
    await pool.query('ROLLBACK');
    console.error('❌ Error transaksi:', err);
    res.status(500).json({ message: err.message || 'Terjadi kesalahan saat input sampah' });
  }
};



const getSemuaUser = async (req, res) => {
  try {

    const { q } = req.query;

    let users;

    if (q) {

      [users] = await pool.query(
        `
        SELECT
          id,
          uid,
          nama,
          email,
          alamat,
          poin,
          xp,

          CONVERT_TZ(
            created_at,
            '+00:00',
            '+07:00'
          ) AS created_at,

          status

        FROM users

        WHERE
          uid LIKE ?
          OR nama LIKE ?
          OR email LIKE ?
        `,
        [
          `%${q}%`,
          `%${q}%`,
          `%${q}%`
        ]
      );

    } else {

      [users] = await pool.query(
        `
        SELECT
          id,
          uid,
          nama,
          email,
          alamat,
          poin,
          xp,

          CONVERT_TZ(
            created_at,
            '+00:00',
            '+07:00'
          ) AS created_at,

          status

        FROM users
        `
      );

    }

    res.json({
      success: true,
      users
    });

  } catch (error) {

    console.error(
      'Gagal mengambil data user:',
      error
    );

    res.status(500).json({
      success: false,
      message: 'Gagal mengambil data user'
    });

  }
};



const getUserDetail = async (req, res) => {
  try {
    const { id } = req.query;

    if (!id) {
      return res.status(400).json({ message: 'ID user wajib dikirim' });
    }

    const [users] = await pool.query(`
      SELECT id, email, nama, alamat, poin, created_at, status 
      FROM users WHERE id = ?
    `, [id]);

    if (users.length === 0) {
      return res.status(404).json({ message: 'User tidak ditemukan' });
    }

    res.json(users[0]);
  } catch (error) {
    console.error('Gagal mengambil detail user:', error);
    res.status(500).json({ message: 'Gagal mengambil detail user' });
  }
};

const updateUserDetail = async (req, res) => {
  try {
    const { id, nama, alamat, poin } = req.body;

    // Validasi input wajib
    if (!id || !nama || !alamat) {
      return res.status(400).json({ message: 'ID, nama, dan alamat wajib diisi' });
    }

    // Validasi nama: hanya huruf dan spasi
    const namaRegex = /^[A-Za-z\s]+$/;
    if (!namaRegex.test(nama)) {
      return res.status(400).json({ message: 'Nama hanya boleh mengandung huruf dan spasi' });
    }

    // Validasi poin jika ada
    const parsedPoin = poin !== undefined ? parseInt(poin) : 0;
    if (isNaN(parsedPoin)) {
      return res.status(400).json({ message: 'Poin harus berupa angka' });
    }

    // Update query
    await pool.query(
      'UPDATE users SET nama = ?, alamat = ?, poin = ? WHERE id = ?',
      [nama, alamat, parsedPoin, id]
    );

    res.json({ message: 'Data user berhasil diperbarui' });
  } catch (error) {
    console.error('Gagal mengupdate user:', error);
    res.status(500).json({ message: 'Gagal memperbarui data user' });
  }
};


const createUser = async (req, res) => {
  try {
    const { email, nama, password, alamat } = req.body;

    // Validasi input wajib
    if (!email || !nama || !password || !alamat) {
      return res.status(400).json({ message: 'Email, nama, password, dan alamat wajib diisi' });
    }

    // Validasi nama: hanya huruf dan spasi
    const namaRegex = /^[A-Za-z\s]+$/;
    if (!namaRegex.test(nama)) {
      return res.status(400).json({ message: 'Nama hanya boleh mengandung huruf dan spasi' });
    }

    // Validasi panjang password
    if (password.length < 6) {
      return res.status(400).json({ message: 'Password minimal 6 karakter' });
    }

    // Cek apakah email sudah digunakan
    const [existingUser] = await pool.query('SELECT * FROM users WHERE email = ?', [email]);
    if (existingUser.length > 0) {
      return res.status(409).json({ message: 'User dengan email tersebut sudah terdaftar' });
    }

    // Hash password
    const hashedPassword = await bcrypt.hash(password, 10);

    // Simpan user baru
    await pool.query(
      'INSERT INTO users (email, nama, password, alamat) VALUES (?, ?, ?, ?)',
      [email, nama, hashedPassword, alamat]
    );

    res.status(201).json({ message: 'User berhasil dibuat' });
  } catch (error) {
    console.error('Error createUser:', error);
    res.status(500).json({ message: 'Gagal membuat user' });
  }
};


const updateUserStatus = async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    if (!['aktif', 'nonaktif'].includes(status)) {
      return res.status(400).json({ message: 'Status tidak valid' });
    }

    await pool.query(`UPDATE users SET status = ? WHERE id = ?`, [status, id]);
    res.json({ success: true, message: 'Status user berhasil diperbarui' });
  } catch (error) {
    console.error('Gagal mengubah status user:', error);
    res.status(500).json({ message: 'Gagal mengubah status user' });
  }
};

const getSemuaSampah = async (req, res) => {
  try {
    const [rows] = await pool.query("SELECT * FROM jenis_sampah");
    res.json({ success: true, data: rows });
  } catch (error) {
    console.error("Gagal ambil data sampah:", error);
    res.status(500).json({ success: false, message: "Gagal ambil data sampah" });
  }
};

const tambahSampah = async (req, res) => {
  try {
    const { jenis, poin_per_kg } = req.body;

    if (!jenis || !poin_per_kg) {
      return res.status(400).json({ message: "Jenis dan poin_per_kg wajib diisi" });
    }

    // Cek apakah jenis sampah sudah ada
    const [cek] = await pool.query(`
      SELECT * FROM jenis_sampah WHERE jenis = ?
    `, [jenis]);

    if (cek.length > 0) {
      return res.status(409).json({ success: false, message: "Jenis sampah sudah terdaftar" });
    }

    // Insert data baru
    await pool.query(`
      INSERT INTO jenis_sampah (jenis, poin_per_kg, status) 
      VALUES (?, ?, 'aktif')
    `, [jenis, poin_per_kg]);

    res.json({ success: true, message: "Jenis sampah berhasil ditambahkan" });
  } catch (error) {
    console.error("Gagal tambah sampah:", error);
    res.status(500).json({ success: false, message: "Gagal tambah jenis sampah" });
  }
};

const getSampahDetail = async (req, res) => {
  try {
    const { id } = req.query;

    if (!id) {
      return res.status(400).json({ message: 'ID sampah wajib dikirim' });
    }

    const [result] = await pool.query(
      `SELECT id, jenis, poin_per_kg, status FROM jenis_sampah WHERE id = ?`,
      [id]
    );

    if (result.length === 0) {
      return res.status(404).json({ message: 'Data sampah tidak ditemukan' });
    }

    res.json(result[0]);
  } catch (error) {
    console.error('Gagal mengambil detail sampah:', error);
    res.status(500).json({ message: 'Gagal mengambil detail sampah' });
  }
};

const updateSampah = async (req, res) => {
  try {
    const { id } = req.params;
    const { jenis, poin_per_kg } = req.body;

    if (!jenis || !poin_per_kg) {
      return res.status(400).json({ message: "Jenis, poin_per_kg, dan status wajib diisi" });
    }

    await pool.query(`
      UPDATE jenis_sampah
      SET jenis = ?, poin_per_kg = ?
      WHERE id = ?
    `, [jenis, poin_per_kg, id]);

    res.json({ success: true, message: "Data sampah berhasil diperbarui" });
  } catch (error) {
    console.error("Gagal update sampah:", error);
    res.status(500).json({ success: false, message: "Gagal update data sampah" });
  }
};

const updateStatusSampah = async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    if (!['aktif', 'nonaktif'].includes(status)) {
      return res.status(400).json({ message: "Status tidak valid" });
    }

    await pool.query(`
      UPDATE jenis_sampah SET status = ? WHERE id = ?
    `, [status, id]);

    res.json({ success: true, message: "Status sampah berhasil diperbarui" });
  } catch (error) {
    console.error("Gagal update status:", error);
    res.status(500).json({ success: false, message: "Gagal ubah status sampah" });
  }
};


const getStatistikAdmin = async (req, res) => {
  try {
    const [[{ total_berat }]] = await pool.query(`
      SELECT SUM(tsd.berat) AS total_berat
      FROM transaksi_sampah_detail tsd
      JOIN transaksi_sampah ts ON ts.id = tsd.transaksi_id
      WHERE ts.status = 'verified' AND tsd.is_deleted = FALSE
    `);

    const [[{ total_user }]] = await pool.query(`
      SELECT COUNT(*) AS total_user FROM users WHERE status = 'aktif'
    `);

    const [[{ total_transaksi }]] = await pool.query(`
      SELECT COUNT(*) AS total_transaksi FROM transaksi_sampah WHERE status = 'verified'
    `);

    res.json({
      total_berat: total_berat ?? 0,
      total_user,
      total_transaksi
    });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Gagal mengambil data statistik' });
  }
};


// POST /admin/reset-xp-season
const resetXpSeason = async (req, res) => {
  try {
    // 1️⃣ Reset hanya kolom XP
    await pool.query('UPDATE users SET xp = 0');

    // 2️⃣ Update tanggal season berikutnya
    const [season] = await pool.query('SELECT * FROM season_settings LIMIT 1');
    const now = new Date();
    const durationDays = season[0]?.duration_days || 30;
    const nextReset = new Date(now.getTime() + durationDays * 24 * 60 * 60 * 1000);

    await pool.query('UPDATE season_settings SET last_reset = ?, next_reset = ?', [now, nextReset]);

    return res.json({ message: 'Reset XP season berhasil' });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ message: 'Gagal reset XP season' });
  }
};

// GET /admin/season-info
const getSeasonInfo = async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT * FROM season_settings LIMIT 1');
    if (rows.length === 0) {
      return res.json({ message: 'Belum ada season aktif' });
    }

    res.json(rows[0]);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Gagal mengambil info season' });
  }
};


const getLeaderboardAdmin = async (req, res) => {
  try {
    const [rows] = await pool.query(`
      SELECT 
        u.id, 
        u.nama, 
        u.email, 
        u.xp, 
        u.poin,
        (
          SELECT l.nama_level 
          FROM level l 
          WHERE (u.xp BETWEEN l.min_xp AND l.max_xp)
          OR (u.xp >= (SELECT MAX(max_xp) FROM level))
          ORDER BY l.min_xp DESC
          LIMIT 1
        ) AS level
      FROM users u
      ORDER BY u.xp DESC
    `);

    const leaderboard = rows.map((user, i) => ({
      rank: i + 1,
      ...user
    }));

    res.json({ leaderboard });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Gagal mengambil data leaderboard' });
  }
};



// const generateKodeVerifikasi = async (req, res) => {
//   try {
//     const { id } = req.params;
//     const kodeVerifikasi = generateRandomCode(8);

//     // Ambil transaksi untuk cek validitas
//     const [transaksi] = await pool.query('SELECT * FROM transaksi_sampah WHERE id = ?', [id]);
//     if (transaksi.length === 0) {
//       return res.status(404).json({ message: 'Transaksi tidak ditemukan' });
//     }

//     // Update transaksi dengan kode verifikasi
//     await pool.query('UPDATE transaksi_sampah SET kode_verifikasi = ? WHERE id = ?', [kodeVerifikasi, id]);

//     // Tambahkan poin ke user
//     const totalPoin = transaksi[0].total_poin;
//     const userId = transaksi[0].user_id;
//     await pool.query('UPDATE users SET poin = poin + ? WHERE id = ?', [totalPoin, userId]);

//     res.status(200).json({
//       message: 'Kode verifikasi berhasil dibuat',
//       kode_verifikasi: kodeVerifikasi
//     });
//   } catch (error) {
//     console.error(error);
//     res.status(500).json({ message: 'Server error' });
//   }
// };


const searchTransaksi = async (req, res) => {
  try {

    const keyword = req.query.q;

    const [rows] = await pool.query(
      `
      SELECT
        transaksi_uid,
        status,
        tanggal
      FROM transaksi_sampah
      WHERE transaksi_uid LIKE ?
      AND status = 'pending'
      ORDER BY id DESC
      LIMIT 10
      `,
      [`%${keyword}%`]
    );

    res.json({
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


const getDraftTransaksi = async (req, res) => {
  try {

    const { transaksi_uid } = req.params;

    // Ambil transaksi draft
    const [transaksiRows] = await pool.query(
      `
      SELECT
        id,
        transaksi_uid,
        status,
        tanggal
      FROM transaksi_sampah
      WHERE transaksi_uid = ?
      AND status = 'pending'
      `,
      [transaksi_uid]
    );

    if (transaksiRows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Transaksi pending tidak ditemukan',
      });
    }

    const transaksi = transaksiRows[0];

    // Ambil detail sampah
    const [detailRows] = await pool.query(
      `
      SELECT
        d.id,
        d.jenis_sampah_id,
        j.jenis,
        j.poin_per_kg
      FROM transaksi_sampah_detail d
      JOIN jenis_sampah j
        ON d.jenis_sampah_id = j.id
      WHERE d.transaksi_id = ?
      `,
      [transaksi.id]
    );

    res.status(200).json({
      success: true,
      data: {
        transaksi_uid: transaksi.transaksi_uid,
        status: transaksi.status,
        tanggal: transaksi.tanggal,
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



const processTransaksi = async (req, res) => {
  try {

    const { transaksi_uid, items } = req.body;

    // Cari transaksi
    const [transaksiRows] = await pool.query(
      `
      SELECT *
      FROM transaksi_sampah
      WHERE transaksi_uid = ?
      AND status = 'pending'
      `,
      [transaksi_uid]
    );

    if (transaksiRows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Transaksi tidak ditemukan',
      });
    }

    const transaksi = transaksiRows[0];

    let totalPoin = 0;

    // Proses tiap item
    for (const item of items) {

      // Ambil detail + jenis sampah
      const [detailRows] = await pool.query(
        `
        SELECT
          d.id,
          j.poin_per_kg
        FROM transaksi_sampah_detail d
        JOIN jenis_sampah j
          ON d.jenis_sampah_id = j.id
        WHERE d.id = ?
        `,
        [item.detail_id]
      );

      if (detailRows.length === 0) {
        continue;
      }

      const detail = detailRows[0];

      // Hitung poin
      const poin = item.berat * detail.poin_per_kg;

      totalPoin += poin;

      // Update detail transaksi
      await pool.query(
        `
        UPDATE transaksi_sampah_detail
        SET
          berat = ?,
          poin = ?
        WHERE id = ?
        `,
        [
          item.berat,
          poin,
          item.detail_id
        ]
      );
    }

    // Hitung XP
    const xpDidapat = Math.floor(totalPoin / 10);

    // Generate kode verifikasi
    const kodeVerifikasi = generateRandomCode(8);

    // Update transaksi utama
    await pool.query(
      `
      UPDATE transaksi_sampah
      SET
        total_poin = ?,
        xp_didapat = ?,
        kode_verifikasi = ?,
        status = 'menunggu verifikasi'
      WHERE id = ?
      `,
      [
        totalPoin,
        xpDidapat,
        kodeVerifikasi,
        transaksi.id
      ]
    );

    res.status(200).json({
      success: true,
      message: 'Transaksi berhasil diproses',
      data: {
        transaksi_uid,
        total_poin: totalPoin,
        xp_didapat: xpDidapat,
        kode_verifikasi: kodeVerifikasi,
        status: 'menunggu verifikasi',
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


module.exports = { getSemuaPenukaranPoin, 
                   konfirmasiPenukaran, 
                   getTransaksiSampah,
                   getTransaksiSampahById,
                   getTransaksiSampahDetail,
                   getUserAktif,
                   getSampahAktif,
                   createTransaksiSampah,  
                   getSemuaUser, 
                   getUserDetail, 
                   updateUserDetail,
                   createUser, 
                   updateUserStatus,
                   getSemuaSampah,
                   tambahSampah,
                   updateSampah,
                   updateStatusSampah,
                   getSampahDetail,
                   getStatistikAdmin,
                   resetXpSeason,
                   getSeasonInfo,
                   getLeaderboardAdmin,
                   searchTransaksi,
                   getDraftTransaksi,
                   processTransaksi,
                   getDetailTransaksi
                  };