import { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';
import { admin } from '../config/firebase';

export interface AuthenticatedRequest extends Request {
  user?: {
    uid: string;
    phoneNumber: string;
    email?: string;
  };
}

export const authenticateToken = async (
  req: AuthenticatedRequest,
  res: Response,
  next: NextFunction
): Promise<Response | void> => {
  try {
    const authHeader = req.headers['authorization'];
    const token = authHeader && authHeader.split(' ')[1]; // Bearer TOKEN

    if (!token) {
      return res.status(401).json({
        error: 'Access denied',
        message: 'No token provided'
      });
    }

    // Verify JWT token
    const decoded = jwt.verify(token, process.env.JWT_SECRET!) as any;
    
    // Get user from Firebase
    const userRecord = await admin.auth().getUser(decoded.uid);
    
    req.user = {
      uid: userRecord.uid,
      phoneNumber: userRecord.phoneNumber || '',
      email: userRecord.email
    };

    next();
  } catch (error) {
    console.error('Authentication error:', error);
    return res.status(403).json({
      error: 'Invalid token',
      message: 'Token verification failed'
    });
  }
};

export const optionalAuth = async (
  req: AuthenticatedRequest,
  res: Response,
  next: NextFunction
): Promise<Response | void> => {
  try {
    const authHeader = req.headers['authorization'];
    const token = authHeader && authHeader.split(' ')[1];

    if (token) {
      const decoded = jwt.verify(token, process.env.JWT_SECRET!) as any;
      const userRecord = await admin.auth().getUser(decoded.uid);
      
      req.user = {
        uid: userRecord.uid,
        phoneNumber: userRecord.phoneNumber || '',
        email: userRecord.email
      };
    }

    next();
  } catch (error) {
    // Continue without authentication for optional auth
    next();
  }
};
