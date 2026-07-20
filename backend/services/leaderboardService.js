const db = require('../config/database');

exports.getCurrentLeaderboard = async () => {
  const [rows] = await db.execute(`
    SELECT id, nama, xp, level_id
    FROM users
    ORDER BY xp DESC
  `);

  return rows.map((user, index) => ({
    rank: index + 1,
    ...user
  }));
};

exports.getSeasons = async () => {
  const [rows] = await db.execute(`
    SELECT * FROM leaderboard_season
    ORDER BY id DESC
  `);

  return rows;
};

exports.getHistoryBySeason = async (seasonId) => {
  const [rows] = await db.execute(`
    SELECT u.nama, h.rank_position, h.xp
    FROM leaderboard_history h
    JOIN users u ON u.id = h.user_id
    WHERE h.season_id = ?
    ORDER BY h.rank_position ASC
  `, [seasonId]);

  return rows;
};

exports.getSeasonWinners = async () => {

  const [rows] = await db.execute(`
    SELECT 
      sw.rank_position,
      u.nama,
      sw.xp,
      sw.poin,
      ls.nama_season
    FROM season_winners sw
    JOIN users u ON u.id = sw.user_id
    JOIN leaderboard_season ls ON ls.id = sw.season_id
    ORDER BY sw.season_id DESC, sw.rank_position ASC
  `);

  return rows;
};

exports.getMyRank = async (userId) => {

  const [leaderboard] = await db.query(`
    SELECT id, xp
    FROM users
    ORDER BY xp DESC
  `);

  let currentRank = null;

  leaderboard.forEach((user, index) => {
    if (user.id === userId) {
      currentRank = index + 1;
    }
  });

  const [user] = await db.query(`
    SELECT xp, level_id
    FROM users
    WHERE id = ?
  `, [userId]);

  const [lastSeason] = await db.query(`
    SELECT rank_position
    FROM leaderboard_history
    WHERE user_id = ?
    ORDER BY season_id DESC
    LIMIT 1
  `, [userId]);

  let movement = 0;

  if (lastSeason.length > 0) {
    movement = lastSeason[0].rank_position - currentRank;
  }

  return {
    rank: currentRank,
    xp: user[0].xp,
    level: user[0].level_id,
    movement
  };

};