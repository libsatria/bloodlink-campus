
const mysql = require('mysql2/promise');
const logger = require('../utils/logger');

const isProduction = process.env.NODE_ENV === 'production';

const dbHost = process.env.DB_HOST || 'localhost';
const connectionHost = process.env.DB_CONNECT_HOST || dbHost;

const requiredEnv = [
    'DB_HOST',
    'DB_PORT',
    'DB_USER',
    'DB_PASSWORD',
    'DB_NAME'
];

if (isProduction) {
    const missingEnv = requiredEnv.filter(
        (key) => !process.env[key]
    );

    if (missingEnv.length > 0) {
        throw new Error(
            `Konfigurasi database produksi belum lengkap: ${missingEnv.join(', ')}`
        );
    }
}

const pool = mysql.createPool({
    host: connectionHost,
    port: Number(process.env.DB_PORT) || 3306,
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'bloodlink_campus',
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0,
    charset: 'utf8mb4',
    ssl: connectionHost !== 'localhost' &&
         connectionHost !== '127.0.0.1'
        ? {
            minVersion: 'TLSv1.2',
            servername: dbHost
        }
        : undefined
});

async function testConnection() {
    let conn;

    try {
        conn = await pool.getConnection();
        await conn.ping();

        logger.info('Database berhasil terhubung.');
        return true;

    } catch (err) {
        logger.error(
            `Gagal terhubung ke database. Kode: ${err.code || 'UNKNOWN'}, Pesan: ${err.message}`,
            err
        );

        return false;

    } finally {
        if (conn) {
            conn.release();
        }
    }
}

async function query(sql, params = []) {
    try {
        const [rows] = await pool.execute(sql, params);
        return rows;

    } catch (err) {
        logger.error(
            `SQL Error. Kode: ${err.code || 'UNKNOWN'}, Pesan: ${err.message}`,
            err
        );

        throw err;
    }
}

module.exports = {
    pool,
    testConnection,
    query
};
