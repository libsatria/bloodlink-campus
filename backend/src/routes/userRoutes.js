
const express = require('express');

const router = express.Router();

const authenticateToken = require('../middlewares/authMiddleware');

const {
    getMyProfile,
    updateMyProfile
} = require('../controllers/userController');

// GET /api/users/me
router.get('/me', authenticateToken, getMyProfile);

// PUT /api/users/me
router.put('/me', authenticateToken, updateMyProfile);

module.exports = router;
