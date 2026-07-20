const pool = require('../config/database');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { generateRandomCode } = require('../utils/helpers');

// USER

const register = async (req, res) => {
  try {
    const { nama, email, password, alamat } = req.body;

    // Validasi nama: hanya huruf dan spasi
    const namaRegex = /^[a-zA-Z\s]+$/;
    if (!nama || !namaRegex.test(nama)) {
      return res.status(400).json({
        success: false,
        message: 'Nama hanya boleh mengandung huruf',
      });
    }

    // Cek jika email sudah terdaftar
    const [userExists] = await pool.query(
      'SELECT * FROM users WHERE email = ?',
      [email]
    );

    if (userExists.length > 0) {
      return res.status(400).json({
        success: false,
        message: 'Email sudah terdaftar',
      });
    }

    // Hash password
    const hashedPassword = await bcrypt.hash(password, 10);

    // Insert user baru
    const [result] = await pool.query(
      'INSERT INTO users (nama, email, password, alamat) VALUES (?, ?, ?, ?)',
      [nama, email, hashedPassword, alamat]
    );

    // Ambil ID user yang baru dibuat
    const userId = result.insertId;

    // Generate UID contoh: TTC0001
    const uid = `TTC${String(userId).padStart(4, '0')}`;

    // Update UID ke database
    await pool.query(
      'UPDATE users SET uid = ? WHERE id = ?',
      [uid, userId]
    );

    res.status(201).json({
      success: true,
      message: 'Registrasi berhasil',
      data: {
        uid,
      },
    });

  } catch (error) {
    console.error(error);

    res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};


const login = async (req, res) => {
  try {
    const { email, password } = req.body;

    // Cek user
    const [users] = await pool.query('SELECT * FROM users WHERE email = ?', [email]);
    if (users.length === 0) {
      return res.status(401).json({ message: 'Email atau password salah' });
    }

    const user = users[0];

    // Verifikasi password
    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) {
      return res.status(401).json({ message: 'Email atau password salah' });
    }

    // JWT token
    const token = jwt.sign(
      { id: user.id, email: user.email },
      process.env.JWT_SECRET,
      { expiresIn: process.env.JWT_EXPIRES_IN }
    );

    res.json({ 
      token,
      user: {
        uid: user.uid,
        nama: user.nama,
        email: user.email,
        alamat: user.alamat,
        poin: user.poin
      }
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

// ADMIN

const loginAdmin = async (req, res) => {
  try {
    const { email, password } = req.body;

    // Cek admin
    const [admins] = await pool.query('SELECT * FROM admin WHERE email = ?', [email]);
    if (admins.length === 0) {
      return res.status(401).json({ message: 'Email atau password salah' });
    }

    const admin = admins[0];

    // Verifikasi password
    const isMatch = await bcrypt.compare(password, admin.password);
    if (!isMatch) {
      return res.status(401).json({ message: 'Email atau password salah' });
    }

    // Buat JWT token
    const token = jwt.sign(
      { email: admin.email, role: 'admin' },
      process.env.JWT_SECRET,
      { expiresIn: process.env.JWT_EXPIRES_IN }
    );

    res.json({ 
      token,
      admin: {
        email: admin.email
      }
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};

const registerAdmin = async (req, res) => {
  try {
    const { email, password } = req.body;

    // Cek jika email sudah terdaftar
    const [adminExists] = await pool.query('SELECT * FROM admin WHERE email = ?', [email]);
    if (adminExists.length > 0) {
      return res.status(400).json({ message: 'Email admin sudah terdaftar' });
    }

    // Hash password
    const hashedPassword = await bcrypt.hash(password, 10);

    // Buat admin baru
    await pool.query(
      'INSERT INTO admin (email, password) VALUES (?, ?)',
      [email, hashedPassword]
    );

    res.status(201).json({ message: 'Registrasi admin berhasil' });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};



module.exports = { register, login, loginAdmin, registerAdmin};