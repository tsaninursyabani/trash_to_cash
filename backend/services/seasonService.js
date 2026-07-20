const db = require('../config/database');

exports.resetSeason = async () => {

  const connection = await db.getConnection();

  try {

    await connection.beginTransaction();

    // 1️⃣ Ambil leaderboard sekarang
    const [users] = await connection.query(`
      SELECT id, xp, poin, level_id
      FROM users
      ORDER BY xp DESC
    `);

    // 2️⃣ Ambil season aktif
    const [seasonRows] = await connection.query(`
      SELECT * FROM leaderboard_season
      ORDER BY id DESC
      LIMIT 1
    `);

    const seasonId = seasonRows[0].id;

    // 3️⃣ Simpan ranking ke history
    for (let i = 0; i < users.length; i++) {

      const user = users[i];

      await connection.query(`
        INSERT INTO leaderboard_history
        (season_id, user_id, rank_position, xp, poin, level_id)
        VALUES (?, ?, ?, ?, ?, ?)
      `, [seasonId, user.id, i + 1, user.xp, user.poin, user.level_id]);

    }


    // 4️⃣ Simpan Top 3 ke season_winners
    for (let i = 0; i < Math.min(3, users.length); i++) {

      const user = users[i];

      await connection.query(`
        INSERT INTO season_winners
        (season_id, user_id, rank_position, xp, poin)
        VALUES (?, ?, ?, ?, ?)
      `, [seasonId, user.id, i + 1, user.xp, user.poin]);

    }


    // 4️⃣ Reset XP user
    await connection.query(`
      UPDATE users SET xp = 0
    `);

    // 5️⃣ Buat season baru
    await connection.query(`
      INSERT INTO leaderboard_season (nama_season, start_date, end_date)
      VALUES (
        CONCAT('Season ', DATE_FORMAT(NOW(), '%M %Y')),
        NOW(),
        DATE_ADD(NOW(), INTERVAL 30 DAY)
      )
    `);

    await connection.commit();

    return {
      total_users: users.length
    };

  } catch (error) {

    await connection.rollback();
    throw error;

  } finally {

    connection.release();

  }
};
exports.getCurrentSeason = async () => {

const [rows] = await db.execute(`
  SELECT 
    id,
    nama_season,
    DATE_FORMAT(start_date,'%Y-%m-%d %H:%i:%s') AS start_date,
    DATE_FORMAT(end_date,'%Y-%m-%d %H:%i:%s') AS end_date,
    DATE_FORMAT(created_at,'%Y-%m-%d %H:%i:%s') AS created_at
  FROM leaderboard_season
  ORDER BY id DESC
  LIMIT 1
`);

  return rows[0];
};


exports.getSeasonList = async () => {

  const [rows] = await db.query(`
    SELECT id, nama_season, start_date, end_date
    FROM leaderboard_season
    ORDER BY id DESC
  `);

  return rows;
};

exports.getLatestWinners = async () => {

  const [season] = await db.query(`
    SELECT id, nama_season
    FROM leaderboard_season
    ORDER BY id DESC
    LIMIT 1 OFFSET 1
  `);

  if (season.length === 0) {
    return [];
  }

  const seasonId = season[0].id;

  const [winners] = await db.query(`
    SELECT 
      sw.rank_position,
      u.nama,
      sw.xp,
      sw.poin
    FROM season_winners sw
    JOIN users u ON u.id = sw.user_id
    WHERE sw.season_id = ?
    ORDER BY sw.rank_position ASC
  `, [seasonId]);

  return {
    season: season[0],
    winners
  };
};

exports.getWinnersBySeason = async (seasonId) => {

  const [season] = await db.query(`
    SELECT id, nama_season
    FROM leaderboard_season
    WHERE id = ?
  `, [seasonId]);

  if (season.length === 0) return [];

  const [winners] = await db.query(`
    SELECT 
      sw.rank_position,
      u.nama,
      sw.xp,
      sw.poin
    FROM season_winners sw
    JOIN users u ON u.id = sw.user_id
    WHERE sw.season_id = ?
    ORDER BY sw.rank_position ASC
  `, [seasonId]);

  return {
    season: season[0],
    winners
  };
};


exports.getSeasonChampions = async () => {

  const [rows] = await db.query(`
    SELECT 
      ls.nama_season,
      u.nama AS pemenang
    FROM season_winners sw
    JOIN leaderboard_season ls 
      ON ls.id = sw.season_id
    JOIN users u 
      ON u.id = sw.user_id
    WHERE sw.rank_position = 1
    ORDER BY ls.id DESC
  `);

  return rows;

};