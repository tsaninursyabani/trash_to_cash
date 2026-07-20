const pool = require('../config/database');
const bcrypt = require('bcrypt');
const userService = require('../services/userService');


const getUserProfile = async (req, res) => {
  try {
    const userId = req.user.id;

    const [users] = await pool.query('SELECT id, uid, nama, email, alamat, poin FROM users WHERE id = ?', [userId]);
    if (users.length === 0) {
      return res.status(404).json({ message: 'User tidak ditemukan' });
    }

    res.json(users[0]);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};


const getUserProgress = async (req, res) => {
  try {
    const userId = req.user.id; // ✅ Ambil dari token login

    // 1️⃣ Ambil data user + level berdasarkan XP
    const [userRows] = await pool.query(
      `SELECT u.id, u.nama, u.poin, u.xp,
              COALESCE(l.nama_level, 
                (SELECT nama_level FROM level ORDER BY max_xp DESC LIMIT 1)
              ) AS nama_level,
              COALESCE(l.min_xp, 
                (SELECT min_xp FROM level ORDER BY max_xp DESC LIMIT 1)
              ) AS min_xp,
              COALESCE(l.max_xp, 
                (SELECT max_xp FROM level ORDER BY max_xp DESC LIMIT 1)
              ) AS max_xp
      FROM users u
      LEFT JOIN level l
        ON (u.xp BETWEEN l.min_xp AND l.max_xp)
        OR (l.max_xp IS NULL AND u.xp >= l.min_xp)
      WHERE u.id = ?`,
      [userId]
    );


    if (userRows.length === 0) {
      return res.status(404).json({ message: 'User tidak ditemukan' });
    }

    const user = userRows[0];

    // 2️⃣ Hitung progress XP ke level berikutnya
    let progress = 0;
    if (user.max_xp && user.min_xp !== null) {
      const range = user.max_xp - user.min_xp;
      const current = user.xp - user.min_xp;
      progress = Math.min((current / range) * 100, 100);
    }

    // 3️⃣ Ambil badge terbaru yang sudah diraih oleh user
    // const [latestBadge] = await pool.query(
    //   `SELECT b.nama_badge, b.icon
    //    FROM user_badge ub
    //    JOIN badge b ON ub.badge_id = b.id
    //    WHERE ub.user_id = ?
    //    ORDER BY ub.id DESC
    //    LIMIT 1`,
    //   [userId]
    // );

    // 4️⃣ Cek badge yang bisa diraih berdasarkan XP sekarang (syarat_xp <= user.xp)
    const [eligibleBadges] = await pool.query(
      `SELECT id, nama_badge, icon
       FROM badge
       WHERE syarat_xp <= ?`,
      [user.xp]
    );

    // 5️⃣ Ambil level berikutnya
    const [nextLevelRows] = await pool.query(
      `SELECT nama_level, min_xp
       FROM level
       WHERE min_xp > ?
       ORDER BY min_xp ASC
       LIMIT 1`,
      [user.xp]
    );

    const nextLevel = nextLevelRows[0] || null;
    const xpNeeded = nextLevel ? nextLevel.min_xp - user.xp : 0;

    // ✅ 6️⃣ Kirim response lengkap
    res.status(200).json({
      id: user.id,
      nama: user.nama,
      poin: user.poin,
      xp: user.xp,
      level: user.nama_level,
      progress: Math.round(progress),
      next_level: nextLevel ? nextLevel.nama_level : null,
      xp_needed: xpNeeded,
      // latest_badge: latestBadge.length > 0 ? latestBadge[0] : null,
      earned_badges: eligibleBadges, // 🏅 semua badge yang sudah memenuhi syarat_xp
    });
  } catch (error) {
    console.error('❌ Error getUserProgress:', error);
    res.status(500).json({ message: 'Server error' });
  }
};


// === GET LEADERBOARD ===
const getLeaderboard = async (req, res) => {
  try {
    const userId = req.user.id;

    // --- 1️⃣ Ambil 10 besar leaderboard ---
    const [topUsers] = await pool.query(`
      SELECT 
        u.id, 
        u.nama, 
        u.xp,
        CONCAT(
          'Level ', (
            SELECT nama_level 
            FROM level 
            WHERE u.xp BETWEEN min_xp AND max_xp 
              OR u.xp >= (SELECT MAX(max_xp) FROM level) 
            ORDER BY min_xp DESC 
            LIMIT 1
          )
        ) AS level
      FROM users u
      ORDER BY u.xp DESC
      LIMIT 10
    `);

    // --- 2️⃣ Ambil data user login ---
    const [userRows] = await pool.query(`
      SELECT 
        u.id, 
        u.nama, 
        u.poin, 
        u.xp,
        COALESCE((
          SELECT l.nama_level 
          FROM level l 
          WHERE (u.xp BETWEEN l.min_xp AND l.max_xp)
             OR (l.max_xp IS NULL AND u.xp >= l.min_xp)
          ORDER BY l.min_xp DESC 
          LIMIT 1
        ), (
          SELECT nama_level FROM level ORDER BY max_xp DESC LIMIT 1
        )) AS nama_level,

        COALESCE((
          SELECT l.min_xp 
          FROM level l 
          WHERE (u.xp BETWEEN l.min_xp AND l.max_xp)
             OR (l.max_xp IS NULL AND u.xp >= l.min_xp)
          ORDER BY l.min_xp DESC 
          LIMIT 1
        ), (
          SELECT min_xp FROM level ORDER BY max_xp DESC LIMIT 1
        )) AS min_xp,

        COALESCE((
          SELECT l.max_xp 
          FROM level l 
          WHERE (u.xp BETWEEN l.min_xp AND l.max_xp)
             OR (l.max_xp IS NULL AND u.xp >= l.min_xp)
          ORDER BY l.min_xp DESC 
          LIMIT 1
        ), (
          SELECT max_xp FROM level ORDER BY max_xp DESC LIMIT 1
        )) AS max_xp
      FROM users u
      WHERE u.id = ?
    `, [userId]);

    // --- 3️⃣ Hitung ranking user ---
    const [rankResult] = await pool.query(`
      SELECT COUNT(*) + 1 AS rank 
      FROM users 
      WHERE xp > (SELECT xp FROM users WHERE id = ?)
    `, [userId]);

    const userRank = rankResult[0]?.rank || 1;
    const userData = userRows[0] || {};

    // --- 4️⃣ Buat objek current user ---
    const currentUser = {
      rank: userRank,
      nama: userData.nama || 'Tidak diketahui',
      xp: userData.xp || 0,
      level: userData.level || '-'
    };

    // --- 5️⃣ Gabungkan hasil ---
    res.status(200).json({
      leaderboard: topUsers.map((u, i) => ({
        rank: i + 1,
        id: u.id,
        nama: u.nama,
        xp: u.xp,
        level: u.level
      })),
      current_user: currentUser
    });

  } catch (error) {
    console.error('Error getLeaderboard:', error);
    res.status(500).json({ message: 'Gagal mengambil data leaderboard' });
  }
};


const getSeasonInfo = async (req, res) => {
  try {
    const [seasonRows] = await pool.query('SELECT * FROM season_settings LIMIT 1');

    if (seasonRows.length === 0) {
      return res.status(404).json({ message: 'Data season tidak ditemukan' });
    }

    const season = seasonRows[0];
    const now = new Date();
    const nextReset = new Date(season.next_reset);

    // Hitung selisih waktu
    const diffMs = nextReset - now;
    const days = Math.max(0, Math.floor(diffMs / (1000 * 60 * 60 * 24)));
    const hours = Math.max(0, Math.floor((diffMs / (1000 * 60 * 60)) % 24));
    const minutes = Math.max(0, Math.floor((diffMs / (1000 * 60)) % 60));

    res.json({
      id: season.id,
      last_reset: season.last_reset,
      next_reset: season.next_reset,
      duration_days: season.duration_days,
      remaining: {
        days,
        hours,
        minutes
      }
    });
  } catch (error) {
    console.error('❌ Gagal mengambil informasi season:', error);
    res.status(500).json({ message: 'Gagal mengambil informasi season' });
  }
};


const updateUserProfile = async (req, res) => {
  try {
    const userId = req.user.id;
    const { nama, alamat, password } = req.body;

    // Validasi nama: hanya huruf dan spasi
    const namaRegex = /^[A-Za-z\s]+$/;
    if (nama && !namaRegex.test(nama)) {
      return res.status(400).json({ message: 'Nama hanya boleh mengandung huruf dan spasi' });
    }


    let updateQuery = 'UPDATE users SET nama = ?, alamat = ?';
    let queryParams = [nama, alamat];

    if (password) {
      // Ambil password lama dari DB
      const [userData] = await pool.query('SELECT password FROM users WHERE id = ?', [userId]);
      if (userData.length === 0) {
        return res.status(404).json({ message: 'User tidak ditemukan' });
      }

      const isSamePassword = await bcrypt.compare(password, userData[0].password);
      if (isSamePassword) {
        return res.status(400).json({ message: 'Password baru tidak boleh sama dengan password lama' });
      }

      const hashedPassword = await bcrypt.hash(password, 10);
      updateQuery += ', password = ?';
      queryParams.push(hashedPassword);
    }

    updateQuery += ' WHERE id = ?';
    queryParams.push(userId);

    await pool.query(updateQuery, queryParams);

    res.json({ message: 'Profil berhasil diperbarui' });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }

  console.log('📥 Received body:', req.body);
};


const getUserSeasonHistory = async (req, res) => {
  try {

    const userId = req.user.id;

    const history = await userService.getUserSeasonHistory(userId);

    res.json({
      success: true,
      data: history
    });

  } catch (error) {

    console.error(error);

    res.status(500).json({
      success: false,
      message: "Gagal mengambil histori season user"
    });

  }
};


const getUserSeasonStats = async (req, res) => {
  try {

    const userId = req.user.id;

    const stats = await userService.getUserSeasonStats(userId);

    res.json({
      success: true,
      data: stats
    });

  } catch (error) {

    console.error(error);

    res.status(500).json({
      success: false,
      message: "Gagal mengambil statistik user"
    });

  }
};



module.exports = { getUserProfile,
                   getUserProgress, 
                   updateUserProfile, 
                   getLeaderboard, 
                   getSeasonInfo, 
                   getUserSeasonHistory,
                   getUserSeasonStats};