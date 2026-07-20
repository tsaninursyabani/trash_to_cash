// utils/helpers.js

const pool = require('../config/database');



const generateRandomCode = (length) => {
  const chars = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  let result = '';
  for (let i = 0; i < length; i++) {
    result += chars.charAt(Math.floor(Math.random() * chars.length));
  }
  return result;
};



// ============================================
// 🔹 Fungsi: Update Level berdasarkan XP
// ============================================
const updateUserLevel = async (userId) => {
  try {
    const [userRows] = await pool.query('SELECT xp FROM users WHERE id = ?', [userId]);
    if (userRows.length === 0) return;

    const totalXP = userRows[0].xp;

    // Cek level yang sesuai
    const [levelRows] = await pool.query(
      'SELECT id FROM level WHERE ? BETWEEN min_xp AND max_xp LIMIT 1',
      [totalXP]
    );

    if (levelRows.length === 0) return;

    const newLevelId = levelRows[0].id;

    // Update level user
    await pool.query('UPDATE users SET level_id = ? WHERE id = ?', [newLevelId, userId]);

    console.log(`✅ Level user ${userId} diperbarui ke Level ID ${newLevelId}`);
  } catch (err) {
    console.error('❌ Gagal memperbarui level user:', err.message);
  }
};

// ============================================
// 🔹 Fungsi: Memberikan Badge Otomatis berdasarkan XP
// ============================================
const giveBadges = async (userId) => {
  try {
    const [userRows] = await pool.query('SELECT xp FROM users WHERE id = ?', [userId]);
    if (userRows.length === 0) return;

    const totalXP = userRows[0].xp;

    // Ambil semua badge yang memenuhi syarat XP
    const [badges] = await pool.query('SELECT id FROM badge WHERE syarat_xp <= ?', [totalXP]);

    for (const badge of badges) {
      const [check] = await pool.query(
        'SELECT 1 FROM user_badge WHERE user_id = ? AND badge_id = ?',
        [userId, badge.id]
      );

      if (check.length === 0) {
        await pool.query(
          'INSERT INTO user_badge (user_id, badge_id) VALUES (?, ?)',
          [userId, badge.id]
        );
        console.log(`🏅 Badge ${badge.id} diberikan ke user ${userId}`);
      }
    }
  } catch (err) {
    console.error('❌ Gagal memberi badge:', err.message);
  }
};

// ============================================
// 🔹 Fungsi: Update Progress (gabungan Level + Badge)
// ============================================
const updateUserProgress = async (userId) => {
  await updateUserLevel(userId);
  await giveBadges(userId);
};

// ============================================
// 🔹 Ekspor semua fungsi
// ============================================
module.exports = {
  generateRandomCode,
  updateUserLevel,
  giveBadges,
  updateUserProgress
};
