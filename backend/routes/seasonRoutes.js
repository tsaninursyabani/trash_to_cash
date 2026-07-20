const express = require('express');
const router = express.Router();

const seasonController = require('../controllers/seasonController');
const authMiddleware = require('../middlewares/authMiddleware');
const adminAuthMiddleware = require('../middlewares/adminAuthMiddleware');

router.post('/reset', adminAuthMiddleware, seasonController.resetSeason);

router.get('/current', adminAuthMiddleware, seasonController.getCurrentSeason);

// daftar season
router.get('/list-admin', adminAuthMiddleware, seasonController.getSeasonList);

// winners season terbaru
router.get('/winners-admin/latest', adminAuthMiddleware, seasonController.getLatestWinners);

// winners berdasarkan season_id
router.get('/winners-admin', adminAuthMiddleware, seasonController.getWinnersBySeason);

router.get('/champions', authMiddleware, seasonController.getSeasonChampions);

module.exports = router;