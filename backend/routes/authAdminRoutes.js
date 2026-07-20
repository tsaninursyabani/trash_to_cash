const express = require('express');
const router = express.Router();

const {
  registerAdmin,
  loginAdmin
} = require('../controllers/authController');

const verifyCaptcha = require('../middlewares/verifyCaptcha');
const authLimiter = require('../middlewares/authLimiter');

router.post('/admin/register', authLimiter, verifyCaptcha, registerAdmin);
router.post('/admin/login', authLimiter, verifyCaptcha, loginAdmin);

module.exports = router;