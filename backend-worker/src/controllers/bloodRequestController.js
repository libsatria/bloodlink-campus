
const crypto = require('crypto');
const { pool, query } = require('../config/db');
const ApiError = require('../utils/ApiError');

// Validasi data permintaan darah
function validateRequestData(data) {
    const {
        golongan_darah_dibutuhkan,
        rhesus_dibutuhkan,
        jumlah_unit,
        lokasi,
        catatan
    } = data;

    if (!['A', 'B', 'AB', 'O'].includes(golongan_darah_dibutuhkan)) {
        throw new ApiError(400, 'Golongan darah yang dibutuhkan tidak valid.');
    }

    if (!['+', '-'].includes(rhesus_dibutuhkan)) {
        throw new ApiError(400, 'Rhesus yang dibutuhkan tidak valid.');
    }

    if (!Number.isInteger(jumlah_unit) || jumlah_unit <= 0) {
        throw new ApiError(400, 'Jumlah unit harus berupa bilangan bulat positif.');
    }

    if (
        typeof lokasi !== 'string' ||
        !lokasi.trim() ||
        lokasi.trim().length > 100
    ) {
        throw new ApiError(400, 'Lokasi wajib diisi dan maksimal 100 karakter.');
    }

    if (
        catatan !== undefined &&
        catatan !== null &&
        typeof catatan !== 'string'
    ) {
        throw new ApiError(400, 'Catatan harus berupa teks.');
    }
}

// POST /api/blood-requests
async function createBloodRequest(req, res, next) {
    try {
        if (req.user.role !== 'penerima') {
            throw new ApiError(403, 'Hanya penerima yang dapat membuat permintaan darah.');
        }

        const data = req.body || {};
        validateRequestData(data);

        const id = crypto.randomUUID();

        await query(
            `INSERT INTO blood_requests (
                id,
                penerima_id,
                golongan_darah_dibutuhkan,
                rhesus_dibutuhkan,
                jumlah_unit,
                lokasi,
                catatan,
                status
            ) VALUES (?, ?, ?, ?, ?, ?, ?, 'open')`,
            [
                id,
                req.user.id,
                data.golongan_darah_dibutuhkan,
                data.rhesus_dibutuhkan,
                data.jumlah_unit,
                data.lokasi.trim(),
                data.catatan?.trim() || null
            ]
        );

        const requests = await query(
            `SELECT *
             FROM blood_requests
             WHERE id = ?
             LIMIT 1`,
            [id]
        );

        return res.status(201).json({
            success: true,
            message: 'Permintaan darah berhasil dibuat.',
            data: { request: requests[0] }
        });
    } catch (err) {
        return next(err);
    }
}

// GET /api/blood-requests
async function getBloodRequests(req, res, next) {
    try {
        let sql = `
            SELECT
                br.*,
                u.nama AS nama_penerima
            FROM blood_requests br
            INNER JOIN users u ON u.id = br.penerima_id
        `;

        let params = [];

        if (req.user.role === 'penerima') {
            sql += ' WHERE br.penerima_id = ?';
            params.push(req.user.id);
        } else if (req.user.role === 'pendonor') {
            sql += " WHERE br.status = 'open'";
        }

        sql += ' ORDER BY br.created_at DESC';

        const requests = await query(sql, params);

        return res.status(200).json({
            success: true,
            message: 'Daftar permintaan darah berhasil diambil.',
            data: {
                total: requests.length,
                requests
            }
        });
    } catch (err) {
        return next(err);
    }
}

// GET /api/blood-requests/:id
async function getBloodRequestById(req, res, next) {
    try {
        const requests = await query(
            `SELECT
                br.*,
                u.nama AS nama_penerima
             FROM blood_requests br
             INNER JOIN users u ON u.id = br.penerima_id
             WHERE br.id = ?
             LIMIT 1`,
            [req.params.id]
        );

        if (requests.length === 0) {
            throw new ApiError(404, 'Permintaan darah tidak ditemukan.');
        }

        const request = requests[0];

        if (
            req.user.role === 'penerima' &&
            request.penerima_id !== req.user.id
        ) {
            throw new ApiError(403, 'Anda tidak memiliki akses ke permintaan ini.');
        }

        if (
            req.user.role === 'pendonor' &&
            request.status !== 'open'
        ) {
            throw new ApiError(403, 'Permintaan ini tidak tersedia untuk pendonor.');
        }

        return res.status(200).json({
            success: true,
            message: 'Detail permintaan darah berhasil diambil.',
            data: { request }
        });
    } catch (err) {
        return next(err);
    }
}

// PUT /api/blood-requests/:id

async function updateBloodRequest(req, res, next) {
    let connection;
    let transactionStarted = false;

    try {
        if (req.user.role !== 'penerima') {
            throw new ApiError(
                403,
                'Hanya penerima yang dapat memperbarui permintaan.'
            );
        }

        const data = req.body || {};
        validateRequestData(data);

        connection = await pool.getConnection();

        await connection.beginTransaction();
        transactionStarted = true;

        // Kunci baris selama pemeriksaan dan pembaruan
        const [requests] = await connection.execute(
            `SELECT id, status
             FROM blood_requests
             WHERE id = ? AND penerima_id = ?
             LIMIT 1
             FOR UPDATE`,
            [req.params.id, req.user.id]
        );

        if (requests.length === 0) {
            throw new ApiError(
                404,
                'Permintaan darah tidak ditemukan.'
            );
        }

        if (requests[0].status !== 'open') {
            throw new ApiError(
                409,
                'Hanya permintaan berstatus open yang dapat diperbarui.'
            );
        }

        await connection.execute(
            `UPDATE blood_requests
             SET golongan_darah_dibutuhkan = ?,
                 rhesus_dibutuhkan = ?,
                 jumlah_unit = ?,
                 lokasi = ?,
                 catatan = ?
             WHERE id = ?
               AND penerima_id = ?
               AND status = 'open'`,
            [
                data.golongan_darah_dibutuhkan,
                data.rhesus_dibutuhkan,
                data.jumlah_unit,
                data.lokasi.trim(),
                data.catatan?.trim() || null,
                req.params.id,
                req.user.id
            ]
        );

        const [updated] = await connection.execute(
            `SELECT *
             FROM blood_requests
             WHERE id = ?
             LIMIT 1`,
            [req.params.id]
        );

        await connection.commit();
        transactionStarted = false;

        return res.status(200).json({
            success: true,
            message: 'Permintaan darah berhasil diperbarui.',
            data: { request: updated[0] }
        });

    } catch (err) {
        if (connection && transactionStarted) {
            await connection.rollback();
            transactionStarted = false;
        }

        return next(err);

    } finally {
        if (connection) {
            connection.release();
        }
    }
}



// PATCH /api/blood-requests/:id/cancel
async function cancelBloodRequest(req, res, next) {
    let connection;
    let transactionStarted = false;

    try {
        if (req.user.role !== 'penerima') {
            throw new ApiError(
                403,
                'Hanya penerima yang dapat membatalkan permintaan.'
            );
        }

        connection = await pool.getConnection();

        await connection.beginTransaction();
        transactionStarted = true;

        // Kunci baris selama pemeriksaan dan pembatalan
        const [requests] = await connection.execute(
            `SELECT id, status
             FROM blood_requests
             WHERE id = ? AND penerima_id = ?
             LIMIT 1
             FOR UPDATE`,
            [req.params.id, req.user.id]
        );

        if (requests.length === 0) {
            throw new ApiError(
                404,
                'Permintaan darah tidak ditemukan.'
            );
        }

        if (requests[0].status !== 'open') {
            throw new ApiError(
                409,
                'Hanya permintaan berstatus open yang dapat dibatalkan.'
            );
        }

        await connection.execute(
            `UPDATE blood_requests
             SET status = 'cancelled'
             WHERE id = ?
               AND penerima_id = ?
               AND status = 'open'`,
            [req.params.id, req.user.id]
        );

        await connection.commit();
        transactionStarted = false;

        return res.status(200).json({
            success: true,
            message: 'Permintaan darah berhasil dibatalkan.'
        });

    } catch (err) {
        if (connection && transactionStarted) {
            await connection.rollback();
            transactionStarted = false;
        }

        return next(err);

    } finally {
        if (connection) {
            connection.release();
        }
    }
}


module.exports = {
    createBloodRequest,
    getBloodRequests,
    getBloodRequestById,
    updateBloodRequest,
    cancelBloodRequest
};
