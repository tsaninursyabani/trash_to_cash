const leaderboardService = require('../services/leaderboardService');

exports.getLeaderboard = async (req, res) => {
  try {
    const data = await leaderboardService.getCurrentLeaderboard();
    res.json(data);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

exports.getSeasons = async (req, res) => {
  try {
    const data = await leaderboardService.getSeasons();
    res.json(data);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

exports.getHistoryBySeason = async (req, res) => {
  try {
    const seasonId = req.params.id;
    const data = await leaderboardService.getHistoryBySeason(seasonId);
    res.json(data);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
};

exports.getSeasonWinners = async (req, res) => {
  try {

    const winners = await leaderboardService.getSeasonWinners();

    res.json({
      success: true,
      data: winners
    });

  } catch (error) {

    console.error(error);

    res.status(500).json({
      success: false,
      message: "Gagal mengambil season winners"
    });

  }
};

exports.getMyRank = async (req, res) => {

  try {

    const userId = req.user.id;

    const data = await leaderboardService.getMyRank(userId);

    res.json({
      success: true,
      data
    });

  } catch (error) {

    console.error(error);

    res.status(500).json({
      success: false,
      message: "Gagal mengambil ranking user"
    });

  }

};