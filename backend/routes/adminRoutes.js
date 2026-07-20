const express = require('express');
const router = express.Router();
const { getSemuaPenukaranPoin,
        konfirmasiPenukaran, 
        getTransaksiSampah,
        getTransaksiSampahById,
        getTransaksiSampahDetail,
        createTransaksiSampah, 
        getUserAktif,
        getSampahAktif,
        getSemuaUser,
        getUserDetail,
        updateUserDetail,
        createUser,
        updateUserStatus,
        getSemuaSampah,
        tambahSampah,
        getSampahDetail,
        updateSampah,
        updateStatusSampah,
        getStatistikAdmin,
        resetXpSeason,
        getSeasonInfo,
        getLeaderboardAdmin,
        searchTransaksi,
        getDraftTransaksi,
        processTransaksi,
        getDetailTransaksi

    } = require('../controllers/adminController');
const adminAuthMiddleware = require('../middlewares/adminAuthMiddleware');

// Apply auth middleware to all routes
router.use(adminAuthMiddleware);

// ADMIN FOR POIN 

/**
 * @route GET /api/admin/penukaran-poin
 * @description Get semua data transaksi penukaran poin
 * @access Private
 */
router.get('/penukaran-poin', getSemuaPenukaranPoin)


/**
 * @route POST /api/admin/konfirmasi-penukaran
 * @description Verification Code
 * @access Private
 */
router.post('/konfirmasi-penukaran', konfirmasiPenukaran)

// ADMIN FOR SAMPAH

/**
 * @route POST /api/admin/transaksi-sampah
 * @description  Get semua data tansaksi penukaran sampah
 * @access Private
 */
router.get('/transaksi-sampah', getTransaksiSampah);

/**
 * @route POST /api/admin/transaksi-sampah
 * @description  Get semua data tansaksi penukaran sampah
 * @access Private
 */
router.get('/transaksi-sampah/:id', getTransaksiSampahById);

/**
 * @route POST /api/admin/transaksi-sampah
 * @description  Get semua data tansaksi penukaran sampah
 * @access Private
 */
router.get('/transaksi-sampah-detail/:id', getTransaksiSampahDetail);

/**
 * @route POST /api/transaksi-admin/transaksi-sampah
 * @description Create new sampah transaction
 * @access Private
 */
router.post('/transaksi-input-sampah', createTransaksiSampah);

/**
 * @route POST /api/transaksi-admin/transaksi-sampah
 * @description Endpoint untuk ambil user yang status-nya aktif
 * @access Private
 */
router.get('/user-aktif', getUserAktif);

/**
 * @route POST /api/transaksi-admin/transaksi-sampah
 * @description Endpoint untuk ambil user yang status-nya aktif
 * @access Private
 */
router.get('/sampah-aktif', getSampahAktif);

// ADMIN FOR USER TABLE

/**
 * @route GET /api/admin/users
 * @description Get all users (admin only)
 * @access Private
 */
router.get('/users', getSemuaUser);

/**
 * @route GET /api/admin/user-detail
 * @description Ambil detail user tertentu untuk diedit
 * @access Private
 */
router.get('/user-detail', getUserDetail);

/**
 * @route PUT /api/admin/user-detail
 * @description Update data user oleh admin
 * @access Private
 */
router.put('/update-user', updateUserDetail);


/**
 * @route POST /api/admin/create-user
 * @description Create data user oleh admin
 * @access Private
 */
router.post('/create-user', createUser);

/**
 * @route PUT /api/admin/update-status
 * @description Update status user oleh admin
 * @access Private
 */
router.put('/update-status/:id', updateUserStatus);


// ADMIN FOR SAMPAH TABLE

/**
 * @route GET /api/admin/sampah
 * @description Tampilkan data sampah oleh admin
 * @access Private
 */
router.get('/sampah', getSemuaSampah);

/**
 * @route POST /api/admin/tambah-sampah
 * @description Tambah data sampah oleh admin
 * @access Private
 */
router.post('/tambah-sampah', tambahSampah);

/**
 * @route GET /api/admin/sampah-detail
 * @description Tampilkan data sampah yang terpilih oleh admin
 * @access Private
 */
router.get('/sampah-detail', getSampahDetail);

/**
 * @route PUT /api/admin/update-sampah/:id
 * @description Update data sampah oleh admin
 * @access Private
 */
router.put('/update-sampah/:id', updateSampah);

/**
 * @route PUT /api/admin/update-status-sampah/:id
 * @description Update data sampah oleh admin
 * @access Private
 */
router.put('/update-status-sampah/:id', updateStatusSampah);

/**
 * @route GET /api/transaksi-admin/statistik
 * @description Statistik total berat, user, dan transaksi
 * @access Private
 */
router.get('/statistik', getStatistikAdmin);


/**
 * @route POST /api/admin/reset-xp-season
 * @description Statistik total berat, user, dan transaksi
 * @access Private
 */
router.post('/reset-xp-season', resetXpSeason)


/**
 * @route GET /api/admin/season-info
 * @description Statistik total berat, user, dan transaksi
 * @access Private
 */
router.get('/season-info', getSeasonInfo)


/**
 * @route GET /api/admin/leaderboard
 * @description Statistik total berat, user, dan transaksi
 * @access Private
 */
router.get('/leaderboard', getLeaderboardAdmin )


/**
 * @route GET /api/admin/transaksi/search?q=
 * @description Mencari data transaksi dengan model search
 * @access Private
 */
router.get('/transaksi/search', searchTransaksi )


/**
 * @route GET /api/admin/transaksi/:transaksi_uid
 * @description Mencari data transaksi berdasarkan transaksi uid
 * @access Private
 */
router.get('/transaksi/:transaksi_uid', getDraftTransaksi )



/**
 * @route POST /api/admin/transaksi/process
 * @description Proses data transaksi penukaran sampah
 * @access Private
 */
router.post('/transaksi/process', processTransaksi )


/**
 * @route GET /api/admin/transaksi/detail/:transaksi_uid
 * @description Proses detail transaksi berdasarkan transaksi_uid terpilih
 * @access Private
 */
router.get('/transaksi/detail/:transaksi_uid', getDetailTransaksi )

// /**
//  * @route POST /api/transaksi-admin/transaksi-sampah/:id/generate-kode
//  * @description Generate kode verifikasi untuk transaksi
//  * @access Private
//  */
// router.post('/transaksi-sampah/:id/generate-kode', generateKodeVerifikasi);

module.exports = router;