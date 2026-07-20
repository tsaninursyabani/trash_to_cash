const pool = require('../config/database');
const { generateRandomCode } = require('../utils/helpers');

const getJenisSampah = async (req, res) => {
  try {
    const [jenisSampah] = await pool.query('SELECT * FROM jenis_sampah');
    res.json(jenisSampah);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: 'Server error' });
  }
};



module.exports = { getJenisSampah };