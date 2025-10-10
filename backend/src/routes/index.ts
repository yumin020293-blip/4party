import { Router } from 'express';
import authRoutes from './auth';
import partyRoutes from './parties';

const router = Router();

// Health check
router.get('/health', (req, res) => {
  res.json({
    status: 'OK',
    timestamp: new Date().toISOString(),
    uptime: process.uptime(),
    version: '1.0.0'
  });
});

// API routes
router.use('/auth', authRoutes);
router.use('/parties', partyRoutes);

export default router;
