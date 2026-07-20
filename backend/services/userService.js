const db = require('../config/database');

exports.getUserSeasonHistory = async (userId) => {

  const [rows] = await db.query(`
    SELECT 
      ls.id as season_id,
      ls.nama_season,
      ls.start_date,
      ls.end_date,
      lh.rank_position,
      lh.xp,
      lh.poin
    FROM leaderboard_history lh
    JOIN leaderboard_season ls 
      ON ls.id = lh.season_id
    WHERE lh.user_id = ?
    ORDER BY ls.id DESC
  `, [userId]);

  return rows;

};


exports.getUserSeasonStats = async (userId) => {

  const [rows] = await db.query(`
    SELECT 
      COUNT(*) as total_season,
      MIN(rank_position) as best_rank,
      SUM(CASE WHEN rank_position <= 3 THEN 1 ELSE 0 END) as total_top3
    FROM leaderboard_history
    WHERE user_id = ?
  `, [userId]);

  return rows[0];
};