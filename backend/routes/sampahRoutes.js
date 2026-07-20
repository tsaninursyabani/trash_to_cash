const express = require('express');
const router = express.Router();
const { getJenisSampah,  } = require('../controllers/sampahController');
const authMiddleware = require('../middlewares/authMiddleware');

// Apply auth middleware to all routes
router.use(authMiddleware);

/**
 * @route GET /api/sampah/jenis
 * @description Get all jenis sampah
 * @access Private
 */
router.get('/jenis', getJenisSampah);



module.exports = router;