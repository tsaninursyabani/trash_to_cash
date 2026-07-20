const express = require('express');
const router = express.Router();
const { getHistoriSampah, 
        getHistoriPoin, 
        tukarPoin, 
        verifikasiPenukaran, 
        hapusRiwayatSampah, 
        hapusRiwayatPenukaran,
        createTransaksiRequest,
        getMyTransaksi,
        getDetailTransaksi,
        getMyTransaksiPoin
     } = require('../controllers/transaksiController');
const authMiddleware = require('../middlewares/authMiddleware');

// Apply auth middleware to all routes
router.use(authMiddleware);

// USER

/**
 * @route GET /api/transaksi/histori-poin
 * @description Get transaction history
 * @access Private
 */
router.get('/histori-poin', getHistoriPoin);


/**
 * @route GET /api/transaksi/histori-sampah
 * @description Get transaction history
 * @access Private
 */
router.get('/histori-sampah', getHistoriSampah);

/**
 * @route POST /api/transaksi/tukar-poin
 * @description Exchange points to money
 * @access Private
 */
router.post('/tukar-poin', tukarPoin);

/**
 * @route POST /api/transaksi/verifikasi
 * @description Verification Code
 * @access Private
 */
router.post('/verifikasi', verifikasiPenukaran)

/**
 * @route DELETE /api/transaksi//histori-sampah/:id
 * @description Delete history
 * @access Private
 */
router.delete('/histori-sampah/:id', hapusRiwayatSampah)

/**
 * @route DELETE /api/transaksi//histori-poin/:id
 * @description Delete history
 * @access Private
 */
router.delete('/histori-poin/:id', hapusRiwayatPenukaran)

/**
 * @route POST /api/transaksi/request
 * @description Request transaksi sampah
 * @access Private
 */
router.post('/request', createTransaksiRequest)


/**
 * @route GET /api/transaksi/my
 * @description Melihat daftar transaksi pribadi
 * @access Private
 */
router.get('/my', getMyTransaksi)


/**
 * @route GET /api/transaksi/mypoin
 * @description Melihat daftar transaksi pribadi
 * @access Private
 */
router.get('/mypoin', getMyTransaksiPoin)


/**
 * @route GET /api/transaksi/:transaksi_uid
 * @description Melihat daftar transaksi berdasarkan transaksi id
 * @access Private
 */
router.get('/:transaksi_uid', getDetailTransaksi)





module.exports = router;