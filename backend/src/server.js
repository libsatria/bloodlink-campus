
/* ============================================================
   server.js - Entry point aplikasi backend BloodLink Campus
   ============================================================ */

require('dotenv').config({
    override: process.env.NODE_ENV !== 'production'
});

const app = require('./app');
const logger = require('./utils/logger');
const { testConnection } = require('./config/db');

const PORT = process.env.PORT || 3000;
const NODE_ENV = process.env.NODE_ENV || 'development';

const isProduction = NODE_ENV === 'production';

let server;

// ============================================================
// START SERVER
// ============================================================

async function startServer() {
    const isDatabaseConnected = await testConnection();

    if (!isDatabaseConnected) {
        logger.error(
            'Server tidak dijalankan karena koneksi database gagal.'
        );
        process.exit(1);
    }

    server = app.listen(PORT, () => {
        logger.info('='.repeat(60));
        logger.info('  BLOODLINK CAMPUS - BACKEND API');
        logger.info('='.repeat(60));
        logger.info(`  Environment : ${NODE_ENV}`);
        logger.info(`  Port        : ${PORT}`);
        logger.info(`  URL         : Port ${PORT}`);
        logger.info(`  Health      : Endpoint /api/health`);
        logger.info('='.repeat(60));
        logger.info('  Tekan Ctrl+C untuk berhenti');
        logger.info('='.repeat(60));
    });
}

// ============================================================
// ERROR HANDLING
// ============================================================

process.on('unhandledRejection', (err) => {
    const message = isProduction
        ? 'Terjadi unhandled rejection pada server.'
        : `UNHANDLED REJECTION: ${err.message}`;

    logger.error(message, isProduction ? undefined : err);

    if (server) {
        server.close(() => process.exit(1));
    } else {
        process.exit(1);
    }
});

// ============================================================
// GRACEFUL SHUTDOWN
// ============================================================

function shutdown(signal) {
    logger.info(`${signal} received. Shutting down gracefully...`);

    if (server) {
        server.close(() => {
            logger.info('Process terminated.');
            process.exit(0);
        });
    } else {
        process.exit(0);
    }
}

process.on('SIGTERM', () => shutdown('SIGTERM'));
process.on('SIGINT', () => shutdown('SIGINT'));

// ============================================================
// EXECUTE
// ============================================================

startServer().catch((err) => {
    const message = isProduction
        ? 'Gagal menjalankan server.'
        : `Gagal menjalankan server: ${err.message}`;

    logger.error(message, isProduction ? undefined : err);
    process.exit(1);
});
