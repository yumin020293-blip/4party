import admin from 'firebase-admin';
import dotenv from 'dotenv';

dotenv.config();

// Firebase Admin SDK 초기화 (프로젝트 초기 단계용 - 비활성화)
const initializeFirebase = () => {
  try {
    // 프로젝트 초기 단계: Firebase 초기화를 건너뛰고 로그만 출력
    if (!process.env.FIREBASE_PROJECT_ID || !process.env.FIREBASE_PRIVATE_KEY) {
      console.log('⚠️  Firebase 설정이 없습니다. Firebase 기능을 비활성화합니다.');
      console.log('✅ 서버는 Firebase 없이 실행됩니다.');
      return;
    }

    if (!admin.apps.length) {
      const serviceAccount = {
        projectId: process.env.FIREBASE_PROJECT_ID,
        privateKey: process.env.FIREBASE_PRIVATE_KEY?.replace(/\\n/g, '\n'),
        clientEmail: process.env.FIREBASE_CLIENT_EMAIL,
      };

      admin.initializeApp({
        credential: admin.credential.cert(serviceAccount as admin.ServiceAccount),
        databaseURL: `https://${process.env.FIREBASE_PROJECT_ID}-default-rtdb.firebaseio.com`
      });

      console.log('✅ Firebase Admin SDK initialized successfully');
    }
  } catch (error) {
    console.error('❌ Firebase Admin SDK initialization failed:', error);
    console.log('⚠️  Firebase 없이 계속 진행합니다.');
    // Firebase 초기화 실패해도 서버는 계속 실행
  }
};

export { admin };
export default initializeFirebase;
