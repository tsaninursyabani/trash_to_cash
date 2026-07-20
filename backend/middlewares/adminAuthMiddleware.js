const jwt = require('jsonwebtoken');
const pool = require('../config/database');

const adminAuthMiddleware = async (req, res, next) => {
  try {
    const token = req.header('Authorization')?.replace('Bearer ', '');
    if (!token) {
      return res.status(401).json({ message: 'Tidak ada token, akses ditolak' });
    }

    const decoded = jwt.verify(token, process.env.JWT_SECRET);

    // Validasi role
    if (decoded.role !== 'admin') {
      return res.status(403).json({ message: 'Akses hanya untuk admin' });
    }

    // Ambil admin berdasarkan email (karena token tidak punya ID)
    const [admins] = await pool.query('SELECT * FROM admin WHERE email = ?', [decoded.email]);

    if (admins.length === 0) {
      return res.status(401).json({ message: 'Token tidak valid atau admin tidak ditemukan' });
    }

    req.admin = admins[0];
    next();
  } catch (error) {
    console.error(error);
    if (error.name === 'JsonWebTokenError') {
      return res.status(401).json({ message: 'Token tidak valid' });
    }
    if (error.name === 'TokenExpiredError') {
      return res.status(401).json({ message: 'Token telah kadaluarsa' });
    }
    res.status(500).json({ message: 'Server error' });
  }
};

module.exports = adminAuthMiddleware;
