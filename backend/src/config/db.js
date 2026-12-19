
const mysql = require('mysql2/promise');
const logger = require('../utils/logger');

const isProduction = process.env.NODE_ENV === 'production';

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
    host: process.env.DB_HOST || 'localhost',
    port: Number(process.env.DB_PORT) || 3306,
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'bloodlink_campus',
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0,
    charset: 'utf8mb4'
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
            `Gagal terhubung ke database. Kode: ${err.code || 'UNKNOWN'}`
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
            `SQL Error. Kode: ${err.code || 'UNKNOWN'}`
        );
        throw err;
    }
}

module.exports = {
    pool,
    testConnection,
    query
};
