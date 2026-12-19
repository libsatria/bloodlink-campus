
const { rateLimit } = require('express-rate-limit');

// Batas percobaan login
const loginLimiter = rateLimit({
    windowMs: 15 * 60 * 1000, // 15 menit
    limit: 5,
    standardHeaders: 'draft-8',
    legacyHeaders: false,
    message: {
        success: false,
        message: 'Terlalu banyak percobaan login. Silakan coba kembali setelah 15 menit.'
    }
});

// Batas percobaan registrasi
const registerLimiter = rateLimit({
    windowMs: 60 * 60 * 1000, // 1 jam
    limit: 5,
    standardHeaders: 'draft-8',
    legacyHeaders: false,
    message: {
        success: false,
        message: 'Terlalu banyak percobaan registrasi. Silakan coba kembali setelah 1 jam.'
    }
});

module.exports = {
    loginLimiter,
    registerLimiter
};
