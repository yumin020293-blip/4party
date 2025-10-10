import { Router } from 'express';
import { 
  authController, 
  validateVerifyPhone, 
  validateVerifyCode 
} from '../controllers/authController';
import { authenticateToken } from '../middleware/auth';

const router = Router();

// Public routes
router.post('/verify-phone', validateVerifyPhone, authController.verifyPhone);
router.post('/verify-code', validateVerifyCode, authController.verifyCode);

// Protected routes
router.post('/refresh', authenticateToken, authController.refreshToken);
router.get('/profile', authenticateToken, authController.getProfile);
router.put('/profile', authenticateToken, authController.updateProfile);

export default router;
