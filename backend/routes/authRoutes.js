const express = require('express');
const router = express.Router();

const {
  register,
  login
} = require('../controllers/authController');

const verifyCaptcha = require('../middlewares/verifyCaptcha');
const authLimiter = require('../middlewares/authLimiter');

router.post('/register', authLimiter, verifyCaptcha, register);
router.post('/login', authLimiter, verifyCaptcha, login);

module.exports = router;