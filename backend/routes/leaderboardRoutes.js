const express = require('express');
const router = express.Router();

const leaderboardController = require('../controllers/leaderboardController');
const authMiddleware = require('../middlewares/authMiddleware');
const adminAuthMiddleware = require('../middlewares/adminAuthMiddleware');

router.get('/', authMiddleware, leaderboardController.getLeaderboard);

router.get('/history', authMiddleware, leaderboardController.getSeasons);

router.get('/history/:id', authMiddleware, leaderboardController.getHistoryBySeason);

router.get('/winners-users', authMiddleware, leaderboardController.getSeasonWinners);

router.get('/winners-admin', adminAuthMiddleware, leaderboardController.getSeasonWinners);

router.get('/me', authMiddleware, leaderboardController.getMyRank);

module.exports = router;