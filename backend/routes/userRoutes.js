const express = require('express');
const router = express.Router();
const { getUserProfile, 
        getUserProgress,
        updateUserProfile, 
        getLeaderboard, 
        getSeasonInfo, 
        getUserSeasonHistory, 
        getUserSeasonStats } = require('../controllers/userController');
const {getCurrentSeason} = require('../controllers/seasonController')
const authMiddleware = require('../middlewares/authMiddleware');



// Apply auth middleware to all routes
router.use(authMiddleware);

/**
 * @route GET /api/users/season-history
 * @description Get user profile
 * @access Private
 */
router.get('/season-history', getUserSeasonHistory);

/**
 * @route GET /api/users/season-stats
 * @description Get user profile
 * @access Private
 */
router.get('/season-stats', getUserSeasonStats);

/**
 * @route GET /api/users/profile
 * @description Get user profile
 * @access Private
 */
router.get('/profile', getUserProfile);

/**
 * @route PUT /api/users/profile
 * @description Update user profile
 * @access Private
 */
router.put('/profile', updateUserProfile);

/**
 * @route GETT /api/users/progress
 * @description Update user profile
 * @access Private
 */
router.get('/progress', getUserProgress);

/**
 * @route GETT /api/users/leaderboard
 * @description Update user profile
 * @access Private
 */
router.get('/leaderboard', getLeaderboard);


/**
 * @route GET /api/users/season-info
 * @description Statistik total berat, user, dan transaksi
 * @access Private
 */
router.get('/season-info', getSeasonInfo)


/**
 * @route GET /api/users/current
 * @description Statistik total berat, user, dan transaksi
 * @access Private
 */
router.get('/current', getCurrentSeason);

module.exports = router;