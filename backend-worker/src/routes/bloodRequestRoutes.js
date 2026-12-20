
const express = require('express');

const router = express.Router();

const authenticateToken = require('../middlewares/authMiddleware');

const {
    createBloodRequest,
    getBloodRequests,
    getBloodRequestById,
    updateBloodRequest,
    cancelBloodRequest
} = require('../controllers/bloodRequestController');

// Semua endpoint memerlukan autentikasi JWT
router.use(authenticateToken);

router.post('/', createBloodRequest);
router.get('/', getBloodRequests);
router.get('/:id', getBloodRequestById);
router.put('/:id', updateBloodRequest);
router.patch('/:id/cancel', cancelBloodRequest);

module.exports = router;
