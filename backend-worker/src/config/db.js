const { connect } = require('@tidbcloud/serverless');
const logger = require('../utils/logger');

const requiredEnv = ['TIDB_HOST', 'DB_USER', 'DB_PASSWORD', 'DB_NAME'];

const missingEnv = requiredEnv.filter((key) => !process.env[key]);

if (missingEnv.length > 0) {
    throw new Error(`Konfigurasi TiDB belum lengkap: ${missingEnv.join(', ')}`);
}

const db = connect({
    host: process.env.TIDB_HOST,
    username: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME
});

function createConnection() {
    let transaction = null;

    return {
        async execute(sql, params = []) {
            const rows = transaction
                ? await transaction.execute(sql, params)
                : await db.execute(sql, params);

            return [rows];
        },

        async beginTransaction() {
            transaction = await db.begin({
                isolation: 'REPEATABLE READ'
            });
        },

        async commit() {
            if (!transaction) return;
            await transaction.commit();
            transaction = null;
        },

        async rollback() {
            if (!transaction) return;
            await transaction.rollback();
            transaction = null;
        },

        async ping() {
            await db.execute('SELECT 1');
        },

        release() {
            transaction = null;
        }
    };
}

const pool = {
    async getConnection() {
        return createConnection();
    },

    async execute(sql, params = []) {
        const rows = await db.execute(sql, params);
        return [rows];
    }
};

async function testConnection() {
    try {
        await db.execute('SELECT 1');
        logger.info('TiDB Serverless berhasil terhubung.');
        return true;
    } catch (err) {
        logger.error(`Gagal terhubung ke TiDB: ${err.message}`, err);
        return false;
    }
}

async function query(sql, params = []) {
    try {
        const [rows] = await pool.execute(sql, params);
        return rows;
    } catch (err) {
        logger.error(`SQL Error: ${err.message}`, err);
        throw err;
    }
}

module.exports = { pool, testConnection, query };
