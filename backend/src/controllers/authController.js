
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { randomUUID } = require('crypto');

const { pool, query } = require('../config/db');
const ApiError = require('../utils/ApiError');

// Membuat JWT
function generateToken(user) {
    if (!process.env.JWT_SECRET) {
        throw new ApiError(500, 'Konfigurasi JWT server belum tersedia.');
    }

    return jwt.sign(
        {
            sub: user.id,
            role: user.role
        },
        process.env.JWT_SECRET,
        {
            algorithm: 'HS256',
            expiresIn: process.env.JWT_EXPIRES_IN || '1d'
        }
    );
}

// POST /api/auth/register
async function register(req, res, next) {
    let connection = null;
    let transactionStarted = false;

    try {
        // Pastikan konfigurasi JWT tersedia sebelum transaksi.
        if (!process.env.JWT_SECRET) {
            throw new ApiError(
                500,
                'Konfigurasi JWT server belum tersedia.'
            );
        }

        const {
            nama,
            email,
            password,
            role,
            no_telepon,
            golongan_darah,
            rhesus,
            lokasi
        } = req.body || {};

        // Validasi data umum.
        if (!nama || !email || !password || !role) {
            throw new ApiError(
                400,
                'Nama, email, password, dan role wajib diisi.'
            );
        }

        if (!['pendonor', 'penerima'].includes(role)) {
            throw new ApiError(
                400,
                'Role hanya boleh pendonor atau penerima.'
            );
        }

        if (
            typeof nama !== 'string' ||
            !nama.trim() ||
            nama.trim().length > 100
        ) {
            throw new ApiError(
                400,
                'Nama wajib diisi dan maksimal 100 karakter.'
            );
        }

        if (
            typeof email !== 'string' ||
            email.trim().length > 150 ||
            !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim())
        ) {
            throw new ApiError(400, 'Format email tidak valid.');
        }

        if (
            typeof password !== 'string' ||
            password.length < 8 ||
            password.length > 72
        ) {
            throw new ApiError(
                400,
                'Password harus terdiri dari 8 sampai 72 karakter.'
            );
        }

        if (
            no_telepon !== undefined &&
            no_telepon !== null &&
            (
                typeof no_telepon !== 'string' ||
                no_telepon.length > 20
            )
        ) {
            throw new ApiError(
                400,
                'Nomor telepon maksimal 20 karakter.'
            );
        }

        // Data tambahan wajib untuk pendonor.
        if (role === 'pendonor') {
            if (!golongan_darah || !rhesus || !lokasi) {
                throw new ApiError(
                    400,
                    'Golongan darah, rhesus, dan lokasi wajib diisi oleh pendonor.'
                );
            }

            if (!['A', 'B', 'AB', 'O'].includes(golongan_darah)) {
                throw new ApiError(
                    400,
                    'Golongan darah tidak valid.'
                );
            }

            if (!['+', '-'].includes(rhesus)) {
                throw new ApiError(
                    400,
                    'Rhesus harus berupa + atau -.'
                );
            }

            if (
                typeof lokasi !== 'string' ||
                !lokasi.trim() ||
                lokasi.trim().length > 100
            ) {
                throw new ApiError(
                    400,
                    'Lokasi harus diisi dan maksimal 100 karakter.'
                );
            }
        }

        const normalizedEmail = email.trim().toLowerCase();

        // Koneksi database setelah validasi selesai.
        connection = await pool.getConnection();

        await connection.beginTransaction();
        transactionStarted = true;

        const [existingUsers] = await connection.execute(
            'SELECT id FROM users WHERE email = ? LIMIT 1',
            [normalizedEmail]
        );

        if (existingUsers.length > 0) {
            throw new ApiError(409, 'Email sudah terdaftar.');
        }

        const userId = randomUUID();
        const passwordHash = await bcrypt.hash(password, 10);

        await connection.execute(
            `INSERT INTO users
                (id, nama, email, password_hash, role, no_telepon)
             VALUES (?, ?, ?, ?, ?, ?)`,
            [
                userId,
                nama.trim(),
                normalizedEmail,
                passwordHash,
                role,
                no_telepon || null
            ]
        );

        // Membuat profil donor jika role pendonor.
        if (role === 'pendonor') {
            await connection.execute(
                `INSERT INTO donor_profiles
                    (id, user_id, golongan_darah, rhesus, lokasi)
                 VALUES (?, ?, ?, ?, ?)`,
                [
                    randomUUID(),
                    userId,
                    golongan_darah,
                    rhesus,
                    lokasi.trim()
                ]
            );
        }

        const user = {
            id: userId,
            nama: nama.trim(),
            email: normalizedEmail,
            role,
            no_telepon: no_telepon || null
        };

        const token = generateToken(user);

        await connection.commit();
        transactionStarted = false;

        return res.status(201).json({
            success: true,
            message: 'Registrasi berhasil.',
            data: {
                user,
                token
            }
        });
    } catch (err) {
        if (connection && transactionStarted) {
            try {
                await connection.rollback();
            } catch (rollbackError) {
                console.error(
                    'Gagal melakukan rollback:',
                    rollbackError.message
                );
            }
        }

        if (err.code === 'ER_DUP_ENTRY') {
            return next(
                new ApiError(409, 'Email sudah terdaftar.')
            );
        }

        return next(err);
    } finally {
        if (connection) {
            connection.release();
        }
    }
}

// POST /api/auth/login
async function login(req, res, next) {
    try {
        const { email, password } = req.body || {};

        if (
            typeof email !== 'string' ||
            typeof password !== 'string' ||
            !email.trim() ||
            !password
        ) {
            throw new ApiError(
                400,
                'Email dan password wajib diisi.'
            );
        }

        const users = await query(
            `SELECT id, nama, email, password_hash, role, no_telepon, is_active
             FROM users
             WHERE email = ?
             LIMIT 1`,
            [email.trim().toLowerCase()]
        );

        if (users.length === 0) {
            throw new ApiError(
                401,
                'Email atau password salah.'
            );
        }

        const user = users[0];

        const passwordValid = await bcrypt.compare(
            password,
            user.password_hash
        );

        if (!passwordValid) {
            throw new ApiError(
                401,
                'Email atau password salah.'
            );
        }

        if (Number(user.is_active) !== 1) {
            throw new ApiError(
                403,
                'Akun sedang tidak aktif.'
            );
        }

        const token = generateToken(user);

        delete user.password_hash;
        delete user.is_active;

        return res.status(200).json({
            success: true,
            message: 'Login berhasil.',
            data: {
                user,
                token
            }
        });
    } catch (err) {
        next(err);
    }
}

// GET /api/auth/me
async function getMe(req, res) {
    return res.status(200).json({
        success: true,
        message: 'Data pengguna berhasil diambil.',
        data: {
            user: req.user
        }
    });
}

module.exports = {
    register,
    login,
    getMe
};
