import { Request, Response } from 'express';
import Joi from 'joi';
import { AuthService } from '../services/authService';
import { sendSuccess, sendError } from '../utils/response';
import { AuthenticatedRequest } from '../middleware/auth';

const authService = new AuthService();

// Validation schemas
const verifyPhoneSchema = Joi.object({
  phoneNumber: Joi.string().pattern(/^\+82-10-\d{4}-\d{4}$/).required(),
});

const verifyCodeSchema = Joi.object({
  phoneNumber: Joi.string().pattern(/^\+82-10-\d{4}-\d{4}$/).required(),
  verificationCode: Joi.string().length(6).pattern(/^\d+$/).required(),
});

export class AuthController {
  async verifyPhone(req: Request, res: Response): Promise<void> {
    try {
      const { phoneNumber } = req.body;

      const result = await authService.verifyPhoneNumber(phoneNumber);
      sendSuccess(res, result, result.message);
    } catch (error) {
      sendError(res, error instanceof Error ? error.message : 'Phone verification failed');
    }
  }

  async verifyCode(req: Request, res: Response): Promise<void> {
    try {
      const { phoneNumber, verificationCode } = req.body;

      const result = await authService.verifyCode(phoneNumber, verificationCode);
      sendSuccess(res, result, result.message);
    } catch (error) {
      sendError(res, error instanceof Error ? error.message : 'Code verification failed');
    }
  }

  async refreshToken(req: AuthenticatedRequest, res: Response): Promise<void> {
    try {
      const { uid } = req.user!;

      const result = await authService.refreshToken(uid);
      sendSuccess(res, result, 'Token refreshed successfully');
    } catch (error) {
      sendError(res, error instanceof Error ? error.message : 'Token refresh failed');
    }
  }

  async getProfile(req: AuthenticatedRequest, res: Response): Promise<void> {
    try {
      const { uid } = req.user!;

      const user = await authService.getUserById(uid);
      if (!user) {
        sendError(res, 'User not found', 404);
        return;
      }

      sendSuccess(res, user, 'Profile retrieved successfully');
    } catch (error) {
      sendError(res, error instanceof Error ? error.message : 'Failed to get profile');
    }
  }

  async updateProfile(req: AuthenticatedRequest, res: Response): Promise<void> {
    try {
      const { uid } = req.user!;
      const updateData = req.body;

      const updatedUser = await authService.updateUser(uid, updateData);
      sendSuccess(res, updatedUser, 'Profile updated successfully');
    } catch (error) {
      sendError(res, error instanceof Error ? error.message : 'Failed to update profile');
    }
  }
}

export const authController = new AuthController();

// Validation middleware
export const validateVerifyPhone = (req: Request, res: Response, next: any) => {
  const { error } = verifyPhoneSchema.validate(req.body);
  if (error) {
    return sendError(res, error.details[0].message, 400);
  }
  next();
};

export const validateVerifyCode = (req: Request, res: Response, next: any) => {
  const { error } = verifyCodeSchema.validate(req.body);
  if (error) {
    return sendError(res, error.details[0].message, 400);
  }
  next();
};
