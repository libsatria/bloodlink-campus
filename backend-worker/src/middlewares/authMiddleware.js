
const jwt = require('jsonwebtoken');

const ApiError = require('../utils/ApiError');
const { query } = require('../config/db');

// Middleware autentikasi JWT
async function authenticateToken(req, res, next) {
    try {
        const authHeader = req.headers.authorization;

        if (!authHeader || !authHeader.startsWith('Bearer ')) {
            throw new ApiError(401, 'Token autentikasi tidak ditemukan.');
        }

        const token = authHeader.split(' ')[1];

        if (!token) {
            throw new ApiError(401, 'Token autentikasi tidak valid.');
        }

        if (!process.env.JWT_SECRET) {
            throw new ApiError(500, 'Konfigurasi autentikasi server belum tersedia.');
        }

        const decoded = jwt.verify(
            token,
            process.env.JWT_SECRET,
            {
                algorithms: ['HS256']
            }
        );

        if (
            !decoded ||
            typeof decoded.sub !== 'string' ||
            !decoded.sub.trim()
        ) {
            throw new ApiError(401, 'Token tidak valid atau kedaluwarsa.');
        }

        const users = await query(
            `SELECT id, nama, email, role, no_telepon, is_active
             FROM users
             WHERE id = ?
             LIMIT 1`,
            [decoded.sub]
        );

        if (users.length === 0 || Number(users[0].is_active) !== 1) {
            throw new ApiError(401, 'Akun tidak ditemukan atau tidak aktif.');
        }

        req.user = {
            id: users[0].id,
            nama: users[0].nama,
            email: users[0].email,
            role: users[0].role,
            no_telepon: users[0].no_telepon
        };

        return next();
    } catch (err) {
        if (err instanceof ApiError) {
            return next(err);
        }

        if (
            err.name === 'JsonWebTokenError' ||
            err.name === 'TokenExpiredError' ||
            err.name === 'NotBeforeError'
        ) {
            return next(new ApiError(401, 'Token tidak valid atau kedaluwarsa.'));
        }

        return next(err);
    }
}

module.exports = authenticateToken;
