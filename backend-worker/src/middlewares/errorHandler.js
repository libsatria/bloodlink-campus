
// ============================================================
// errorHandler.js - Global error handler middleware
// ============================================================

const logger = require('../utils/logger');
const ApiError = require('../utils/ApiError');

function errorHandler(err, req, res, next) {
    let error = err;

    // Jika bukan ApiError, bungkus menjadi ApiError
    if (!(err instanceof ApiError)) {
        const statusCode = err.statusCode || 500;
        const message = err.statusCode
            ? err.message
            : 'Terjadi kesalahan pada server.';

        error = new ApiError(statusCode, message, false, err.stack);
    }

    // Catat error pada log server
    if (error.statusCode >= 500) {
        logger.error(`${error.statusCode} - ${error.message}`);

    if (process.env.NODE_ENV !== 'production' && error.stack) {
        logger.error(error.stack);
    }
    } else {
        logger.warn(`${error.statusCode} - ${error.message}`);
    }

    // Kirim respons tanpa stack trace ke client
    return res.status(error.statusCode).json({
        success: false,
        message: error.message
    });
}

module.exports = errorHandler;
