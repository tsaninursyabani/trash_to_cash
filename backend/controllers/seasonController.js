const seasonService = require('../services/seasonService');

exports.resetSeason = async (req, res) => {
  try {

    await seasonService.resetSeason();

    res.json({
      success: true,
      message: "Season berhasil direset dan leaderboard disimpan ke history"
    });

  } catch (error) {

    console.error("Season reset error:", error);

    res.status(500).json({
      success: false,
      message: "Terjadi kesalahan saat reset season"
    });

  }
};

exports.getCurrentSeason = async (req, res) => {
  try {

    const season = await seasonService.getCurrentSeason();

    res.json({
      success: true,
      data: season
    });

  } catch (error) {

    res.status(500).json({
      success: false,
      message: error.message
    });

  }
};

exports.getSeasonList = async (req, res) => {
  try {

    const seasons = await seasonService.getSeasonList();

    res.json({
      success: true,
      data: seasons
    });

  } catch (error) {

    console.error(error);

    res.status(500).json({
      success: false,
      message: "Gagal mengambil daftar season"
    });

  }
};


exports.getLatestWinners = async (req, res) => {
  try {

    const winners = await seasonService.getLatestWinners();

    res.json({
      success: true,
      data: winners
    });

  } catch (error) {

    console.error(error);

    res.status(500).json({
      success: false,
      message: "Gagal mengambil winners terbaru"
    });

  }
};


exports.getWinnersBySeason = async (req, res) => {
  try {

    const seasonId = req.query.season_id;

    if (!seasonId) {
      return res.status(400).json({
        success: false,
        message: "season_id diperlukan"
      });
    }

    const winners = await seasonService.getWinnersBySeason(seasonId);

    res.json({
      success: true,
      data: winners
    });

  } catch (error) {

    console.error(error);

    res.status(500).json({
      success: false,
      message: "Gagal mengambil winners season"
    });

  }
};


exports.getSeasonChampions = async (req, res) => {
  try {

    const data = await seasonService.getSeasonChampions();

    res.json({
      success: true,
      data
    });

  } catch (error) {

    console.error(error);

    res.status(500).json({
      success: false,
      message: "Gagal mengambil histori juara season"
    });

  }
};