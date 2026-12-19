
const express = require('express');

const router = express.Router();

// GET /api/health
router.get('/', (req, res) => {
    res.status(200).json({
        success: true,
        message: 'BloodLink Campus API is running',
        timestamp: new Date().toISOString()
    });
});

module.exports = router;
