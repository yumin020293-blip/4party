import { admin } from '../config/firebase';
import jwt from 'jsonwebtoken';
import { User, CreateUserRequest } from '../models';

export class AuthService {
  async verifyPhoneNumber(phoneNumber: string): Promise<{ success: boolean; message: string }> {
    try {
      // In a real implementation, you would integrate with SMS service like Twilio
      // For development, we'll simulate the process
      console.log(`SMS verification code sent to ${phoneNumber}`);
      
      return {
        success: true,
        message: 'Verification code sent successfully'
      };
    } catch (error) {
      console.error('Phone verification error:', error);
      throw new Error('Failed to send verification code');
    }
  }

  async verifyCode(phoneNumber: string, verificationCode: string): Promise<{ 
    success: boolean; 
    token?: string; 
    user?: any;
    message: string;
  }> {
    try {
      // In a real implementation, you would verify the code with SMS service
      // For development, we'll accept any 6-digit code
      if (!/^\d{6}$/.test(verificationCode)) {
        throw new Error('Invalid verification code format');
      }

      // Check if user exists
      let userRecord;
      try {
        userRecord = await admin.auth().getUserByPhoneNumber(phoneNumber);
      } catch (error) {
        // User doesn't exist, create new user
        userRecord = await admin.auth().createUser({
          phoneNumber: phoneNumber,
        });
        
        // Create user document in Firestore
        await admin.firestore().collection('users').doc(userRecord.uid).set({
          phoneNumber: phoneNumber,
          nickname: `User${userRecord.uid.slice(-6)}`,
          isVerified: true,
          isOnboardingCompleted: false,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
          lastLoginAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      }

      // Generate JWT token
      const token = jwt.sign(
        { uid: userRecord.uid, phoneNumber },
        process.env.JWT_SECRET!,
        { expiresIn: process.env.JWT_EXPIRES_IN || '7d' } as jwt.SignOptions
      );

      // Update last login time
      await admin.firestore().collection('users').doc(userRecord.uid).update({
        lastLoginAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      return {
        success: true,
        token,
        user: {
          uid: userRecord.uid,
          phoneNumber: userRecord.phoneNumber,
        },
        message: 'Verification successful'
      };
    } catch (error) {
      console.error('Code verification error:', error);
      throw new Error('Invalid verification code');
    }
  }

  async refreshToken(uid: string): Promise<{ token: string }> {
    try {
      const userRecord = await admin.auth().getUser(uid);
      
      const token = jwt.sign(
        { uid: userRecord.uid, phoneNumber: userRecord.phoneNumber },
        process.env.JWT_SECRET!,
        { expiresIn: process.env.JWT_EXPIRES_IN || '7d' } as jwt.SignOptions
      );

      return { token };
    } catch (error) {
      console.error('Token refresh error:', error);
      throw new Error('Failed to refresh token');
    }
  }

  async getUserById(uid: string): Promise<User | null> {
    try {
      const userDoc = await admin.firestore().collection('users').doc(uid).get();
      
      if (!userDoc.exists) {
        return null;
      }

      const userData = userDoc.data() as User;
      return {
        id: userDoc.id,
        ...userData,
      };
    } catch (error) {
      console.error('Get user error:', error);
      throw new Error('Failed to get user');
    }
  }

  async updateUser(uid: string, updateData: Partial<User>): Promise<User> {
    try {
      await admin.firestore().collection('users').doc(uid).update({
        ...updateData,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      const updatedUser = await this.getUserById(uid);
      if (!updatedUser) {
        throw new Error('User not found');
      }

      return updatedUser;
    } catch (error) {
      console.error('Update user error:', error);
      throw new Error('Failed to update user');
    }
  }
}
