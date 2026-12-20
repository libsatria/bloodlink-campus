
const { query, pool } = require('../config/db');
const ApiError = require('../utils/ApiError');

// GET /api/users/me
async function getMyProfile(req, res, next) {
    try {
        const users = await query(
            `SELECT
                u.id,
                u.nama,
                u.email,
                u.role,
                u.no_telepon,
                u.is_active,
                u.created_at,
                u.updated_at,
                dp.golongan_darah,
                dp.rhesus,
                dp.berat_badan,
                dp.tanggal_terakhir_donor,
                dp.lokasi,
                dp.status_verifikasi
             FROM users u
             LEFT JOIN donor_profiles dp ON dp.user_id = u.id
             WHERE u.id = ?
             LIMIT 1`,
            [req.user.id]
        );

        if (users.length === 0) {
            throw new ApiError(404, 'Profil pengguna tidak ditemukan.');
        }

        const profile = users[0];

        const user = {
            id: profile.id,
            nama: profile.nama,
            email: profile.email,
            role: profile.role,
            no_telepon: profile.no_telepon,
            is_active: profile.is_active,
            created_at: profile.created_at,
            updated_at: profile.updated_at
        };

        if (profile.role === 'pendonor') {
            user.donor_profile = {
                golongan_darah: profile.golongan_darah,
                rhesus: profile.rhesus,
                berat_badan: profile.berat_badan,
                tanggal_terakhir_donor: profile.tanggal_terakhir_donor,
                lokasi: profile.lokasi,
                status_verifikasi: profile.status_verifikasi
            };
        }

        res.status(200).json({
            success: true,
            message: 'Profil pengguna berhasil diambil.',
            data: { user }
        });
    } catch (err) {
        next(err);
    }
}

// PUT /api/users/me
async function updateMyProfile(req, res, next) {
    let connection = null;
    let transactionStarted = false;

    try {
        const {
            nama,
            no_telepon,
            golongan_darah,
            rhesus,
            berat_badan,
            lokasi
        } = req.body || {};

        if (
            typeof nama !== 'string' ||
            !nama.trim() ||
            nama.trim().length > 100
        ) {
            throw new ApiError(400, 'Nama wajib diisi dan maksimal 100 karakter.');
        }

        if (
            no_telepon !== undefined &&
            no_telepon !== null &&
            (typeof no_telepon !== 'string' || no_telepon.length > 20)
        ) {
            throw new ApiError(400, 'Nomor telepon maksimal 20 karakter.');
        }

        if (req.user.role === 'pendonor') {
            if (!['A', 'B', 'AB', 'O'].includes(golongan_darah)) {
                throw new ApiError(400, 'Golongan darah tidak valid.');
            }

            if (!['+', '-'].includes(rhesus)) {
                throw new ApiError(400, 'Rhesus harus berupa + atau -.');
            }

            if (
                typeof lokasi !== 'string' ||
                !lokasi.trim() ||
                lokasi.trim().length > 100
            ) {
                throw new ApiError(400, 'Lokasi wajib diisi dan maksimal 100 karakter.');
            }

            if (
                berat_badan !== undefined &&
                berat_badan !== null &&
                (!Number.isInteger(Number(berat_badan)) ||
                    Number(berat_badan) <= 0)
            ) {
                throw new ApiError(400, 'Berat badan harus berupa bilangan bulat positif.');
            }
        }

        connection = await pool.getConnection();
        await connection.beginTransaction();
        transactionStarted = true;

        if (no_telepon === undefined) {
        await connection.execute(
            `UPDATE users
            SET nama = ?
            WHERE id = ?`,
            [nama.trim(), req.user.id]
        );
    } else {
        await connection.execute(
            `UPDATE users
            SET nama = ?, no_telepon = ?
            WHERE id = ?`,
            [nama.trim(), no_telepon, req.user.id]
        );
    }

        if (req.user.role === 'pendonor') {
        const [profiles] = await connection.execute(
            `SELECT id
            FROM donor_profiles
            WHERE user_id = ?
            LIMIT 1`,
            [req.user.id]
        );

        if (profiles.length === 0) {
            throw new ApiError(404, 'Profil pendonor tidak ditemukan.');
        }

        await connection.execute(
            `UPDATE donor_profiles
            SET golongan_darah = ?,
                rhesus = ?,
                berat_badan = ?,
                lokasi = ?
            WHERE user_id = ?`,
            [
                golongan_darah,
                rhesus,
                berat_badan === undefined || berat_badan === null
                    ? null
                    : Number(berat_badan),
                lokasi.trim(),
                req.user.id
            ]
        );
        }

        await connection.commit();
        transactionStarted = false;

        return getMyProfile(req, res, next);
    } catch (err) {
        if (connection && transactionStarted) {
            try {
                await connection.rollback();
            } catch (rollbackError) {
                console.error('Gagal melakukan rollback:', rollbackError.message);
            }
        }

        return next(err);
    } finally {
        if (connection) {
            connection.release();
        }
    }
}

module.exports = {
    getMyProfile,
    updateMyProfile
};
