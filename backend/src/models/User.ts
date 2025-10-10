export interface User {
  id?: string;
  phoneNumber: string;
  nickname: string;
  profileImage?: string;
  isVerified: boolean;
  isOnboardingCompleted: boolean;
  fcmToken?: string;
  createdAt?: Date;
  lastLoginAt?: Date;
}

export interface CreateUserRequest {
  phoneNumber: string;
  nickname: string;
}

export interface UpdateUserRequest {
  nickname?: string;
  profileImage?: string;
  isOnboardingCompleted?: boolean;
  fcmToken?: string;
}

export interface VerifyPhoneRequest {
  phoneNumber: string;
}

export interface VerifyCodeRequest {
  phoneNumber: string;
  verificationCode: string;
}
