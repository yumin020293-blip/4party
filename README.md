# 🚕 사파뤼 (4 party) - 명지대 택시 동승 매칭 앱

![App Logo](https://via.placeholder.com/200x200/4CAF50/FFFFFF?text=4party) <!-- 상단에 앱 로고 이미지를 넣어주세요 -->

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-blue.svg)](https://flutter.dev/)
[![Node.js](https://img.shields.io/badge/Node.js-18+-green.svg)](https://nodejs.org/)
[![Firebase](https://img.shields.io/badge/Firebase-Google-orange.svg)](https://firebase.google.com/)

> **명지대학교 학생들을 위한 스마트 택시 동승 매칭 서비스**

📚 프로젝트 개요
**사파뤼(4 party)**는 명지대학교 학생들을 위한 택시 동승 매칭 모바일 앱입니다. 기흥역과 명지대 캠퍼스 간 이동 시 발생하는 택시 요금 부담을 덜어주기 위해, 같은 목적지로 가는 학생들을 연결하여 택시비를 절약할 수 있도록 돕습니다.

핵심 가치: 택시비 부담 해소, 편리한 이동, 효율적인 시간 활용

✨ 주요 기능 (MVP - Minimum Viable Product)

## 📱 앱 화면 구성

### 1. 로그인 화면
- **휴대폰 번호 인증**: 간편 로그인 시스템
- **최초 1회 인증**: 이후 자동 로그인 지원
- **인증 코드 입력**: SMS 인증을 통한 보안 강화

### 2. 메인 화면 (모집공고)
- **파티 목록 표시**: 현재 모집 중인 택시 동승 파티를 시간 순으로 표시
- **파티 정보**: 출발 시간, 인원 현황, 목적지, 미팅 장소 등
- **빠른 참여**: 원클릭으로 파티 참여 가능
- **파티 생성**: 새로운 파티 만들기 버튼

### 3. 검색 화면
- **시간대별 검색**: 원하는 출발 시간으로 필터링
- **목적지별 검색**: 기흥역→명지대, 명지대→기흥역 등
- **상세 필터**: 인원수, 상태별 검색 옵션
- **즐겨찾기**: 자주 이용하는 검색 조건 저장

### 4. 내 현재 지원 보기 화면
- **참여한 파티 목록**: 현재 참여 중인 파티 현황
- **파티 상태 확인**: 모집 중, 확정, 출발 등 상태 표시
- **채팅방 바로가기**: 카카오톡 오픈채팅방 링크
- **파티 탈퇴**: 참여 취소 기능

### 5. 앱 사용가이드 화면 (팝업메시지)
- **첫 사용자 가이드**: 앱 주요 기능 소개
- **단계별 튜토리얼**: 화면별 사용법 안내
- **팁 제공**: 효율적인 이용 방법 제시
- **언제든 재확인**: 설정에서 다시 볼 수 있음

## 🔧 핵심 기능

### 파티 생성 및 관리
- **새로운 파티 생성**: 원하는 시간대에 맞는 파티가 없을 경우 직접 생성
- **파티 정보 입력**: 탑승 시간, 최소 탑승 인원, 코스, 식별 정보, 카카오톡 오픈채팅방 주소
- **파티장 권한**: 출발/모임 파기 기능 (파티장 전용)

### 실시간 소통
- **카카오톡 오픈채팅 연동**: 파티원 간 실시간 소통 및 정산
- **알림 시스템**: 파티 상태 변경 시 즉시 알림
- **상태 업데이트**: 파티장의 출발 확정/파기 버튼

📱 앱 사용 예시 시나리오
1. 파티장 (모집글 생성자)

앱 접속 후 휴대폰 인증 및 로그인.

메인 화면에서 원하는 시간대의 파티가 없어 [파티 생성] 버튼 클릭.

탑승 시간, 최소 인원, 코스, 식별 정보, 카카오톡 오픈채팅방 주소를 입력 후 [모집하기] 클릭.

탑승 5분 전, 파티원들이 모두 오픈채팅방에 모인 것을 확인하고 앱 내 [✅ 출발] 버튼 클릭.

2. 파티원 (참가자)

앱 접속 후 휴대폰 인증 및 로그인.

메인 화면에서 원하는 시간대의 파티를 찾아 [참여하기] 버튼 클릭.

파티 상세 화면에 있는 카카오톡 오픈채팅방 링크를 눌러 입장.

탑승 5분 전, 파티장의 [✅ 출발] 알림을 받고 미팅 장소로 이동.

🛠️ 개발 기술 스택

## 전체 아키텍처
```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Flutter App   │◄──►│   Node.js API   │◄──►│    Firebase     │
│   (Mobile)      │    │   (Backend)     │    │   (Database)    │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## 기술 스택 상세

### 프론트엔드 (모바일 앱)
- **Framework**: Flutter 3.x
- **언어**: Dart
- **상태 관리**: Provider/Riverpod
- **HTTP 클라이언트**: Dio
- **로컬 저장소**: SharedPreferences
- **UI 라이브러리**: Material Design 3

### 백엔드 (서버)
- **Runtime**: Node.js 18+
- **Framework**: Express.js
- **언어**: TypeScript
- **인증**: JWT + Firebase Auth
- **API 문서**: Swagger/OpenAPI
- **환경 관리**: dotenv

### 데이터베이스 & 클라우드
- **Database**: Firebase Firestore
- **Authentication**: Firebase Authentication
- **Storage**: Firebase Storage (프로필 이미지 등)
- **Hosting**: Firebase Hosting (웹 관리자 페이지)
- **Functions**: Firebase Cloud Functions (실시간 알림)

## 프로젝트 구조

```
4party/
├── mobile/                 # Flutter 앱
│   ├── lib/
│   │   ├── core/          # 공통 기능 (API, 상수, 유틸리티)
│   │   ├── features/      # 기능별 모듈
│   │   │   ├── auth/      # 인증 관련
│   │   │   ├── party/     # 파티 관리
│   │   │   └── profile/   # 사용자 프로필
│   │   ├── shared/        # 공유 위젯/컴포넌트
│   │   └── main.dart
│   ├── assets/            # 이미지, 폰트 등
│   └── pubspec.yaml
├── backend/               # Node.js 서버
│   ├── src/
│   │   ├── controllers/   # API 컨트롤러
│   │   ├── models/        # 데이터 모델
│   │   ├── routes/        # API 라우트
│   │   ├── middleware/    # 미들웨어
│   │   ├── services/      # 비즈니스 로직
│   │   └── utils/         # 유틸리티 함수
│   ├── config/            # 설정 파일
│   ├── docs/              # API 문서
│   └── package.json
├── firebase/              # Firebase 설정
│   ├── firestore.rules    # 보안 규칙
│   ├── functions/         # Cloud Functions
│   └── firebase.json
└── docs/                  # 프로젝트 문서
```

## API 엔드포인트 설계

### 인증 관련
- `POST /api/auth/verify-phone` - 휴대폰 번호 인증
- `POST /api/auth/verify-code` - 인증 코드 확인
- `POST /api/auth/refresh` - 토큰 갱신

### 파티 관리
- `GET /api/parties` - 파티 목록 조회 (메인 화면)
- `GET /api/parties/:id` - 파티 상세 조회
- `POST /api/parties` - 파티 생성
- `POST /api/parties/:id/join` - 파티 참여
- `DELETE /api/parties/:id/leave` - 파티 탈퇴
- `PUT /api/parties/:id/status` - 파티 상태 변경 (출발/파기)

### 검색 및 필터링
- `GET /api/parties/search` - 파티 검색 (시간, 목적지별)
- `GET /api/parties/filter` - 파티 필터링 (상세 조건)
- `GET /api/parties/favorites` - 즐겨찾기 검색 조건 조회
- `POST /api/parties/favorites` - 즐겨찾기 검색 조건 저장

### 사용자 지원 현황
- `GET /api/users/applications` - 내 현재 지원 목록 조회
- `GET /api/users/applications/:id` - 특정 지원 상세 조회
- `GET /api/users/history` - 이용 내역 조회

### 사용자 관리
- `GET /api/users/profile` - 사용자 프로필 조회
- `PUT /api/users/profile` - 사용자 프로필 수정
- `GET /api/users/onboarding-status` - 온보딩 완료 여부 확인
- `POST /api/users/onboarding-complete` - 온보딩 완료 처리

## 데이터 모델

### 파티 (Party)
```typescript
interface Party {
  id: string;
  creatorId: string;           // 파티장 ID
  departureTime: Date;         // 출발 시간
  minParticipants: number;     // 최소 참가 인원
  maxParticipants: number;     // 최대 참가 인원
  currentParticipants: string[]; // 현재 참가자 ID 목록
  course: string;              // 코스 (기흥역→명지대 등)
  meetingLocation: string;     // 미팅 장소
  identificationInfo: string;  // 식별 정보 (옷차림 등)
  kakaoChatUrl: string;        // 카카오톡 오픈채팅 URL
  status: 'recruiting' | 'confirmed' | 'departed' | 'cancelled';
  createdAt: Date;
  updatedAt: Date;
}
```

### 사용자 (User)
```typescript
interface User {
  id: string;
  phoneNumber: string;         // 휴대폰 번호
  nickname: string;            // 닉네임
  profileImage?: string;       // 프로필 이미지 URL
  isVerified: boolean;         // 인증 상태
  isOnboardingCompleted: boolean; // 온보딩 완료 여부
  favoriteSearchConditions: SearchCondition[]; // 즐겨찾기 검색 조건
  createdAt: Date;
  lastLoginAt: Date;
}
```

### 검색 조건 (SearchCondition)
```typescript
interface SearchCondition {
  id: string;
  name: string;                // 즐겨찾기 이름
  departureTime?: Date;        // 출발 시간
  course: string;              // 코스 (기흥역→명지대 등)
  minParticipants?: number;    // 최소 인원
  maxParticipants?: number;    // 최대 인원
  isFavorite: boolean;         // 즐겨찾기 여부
  createdAt: Date;
}
```

### 지원 현황 (Application)
```typescript
interface Application {
  id: string;
  userId: string;              // 지원자 ID
  partyId: string;             // 파티 ID
  status: 'pending' | 'confirmed' | 'cancelled'; // 지원 상태
  appliedAt: Date;             // 지원 시간
  party: Party;                // 파티 정보 (populate)
}
```

## 개발 환경 설정

### 사전 요구사항
- Flutter SDK 3.x
- Node.js 18+
- Firebase CLI
- Android Studio / Xcode (모바일 테스트용)

### 로컬 개발 환경 구성

#### 1. Firebase 프로젝트 설정
```bash
# Firebase CLI 설치
npm install -g firebase-tools

# Firebase 로그인 및 프로젝트 초기화
firebase login
firebase init
```

#### 2. 환경 변수 설정
```bash
# backend/.env 파일 생성
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_PRIVATE_KEY=your-private-key
FIREBASE_CLIENT_EMAIL=your-client-email
JWT_SECRET=your-jwt-secret
PORT=3000
```

#### 3. 의존성 설치 및 실행
```bash
# 백엔드 실행
cd backend
npm install
npm run dev

# 모바일 앱 실행
cd mobile
flutter pub get
flutter run
```

## Flutter 앱 아키텍처

### 상태 관리 패턴
- **Provider Pattern**: 전역 상태 관리 (사용자 정보, 파티 목록)
- **StatefulWidget**: 로컬 UI 상태 관리
- **StreamBuilder**: 실시간 데이터 업데이트

### 주요 컴포넌트
```
lib/
├── core/
│   ├── api/              # API 클라이언트 설정
│   ├── constants/        # 앱 상수 (색상, 크기 등)
│   ├── utils/           # 유틸리티 함수
│   └── themes/          # 앱 테마 설정
├── features/
│   ├── auth/
│   │   ├── screens/     # 로그인 화면
│   │   ├── widgets/     # 인증 관련 위젯
│   │   └── providers/   # 인증 상태 관리
│   ├── main/
│   │   ├── screens/     # 메인 화면 (모집공고)
│   │   ├── widgets/     # 파티 목록 위젯
│   │   └── providers/   # 파티 목록 상태 관리
│   ├── search/
│   │   ├── screens/     # 검색 화면
│   │   ├── widgets/     # 검색 필터 위젯
│   │   └── providers/   # 검색 상태 관리
│   ├── my_application/
│   │   ├── screens/     # 내 현재 지원 보기 화면
│   │   ├── widgets/     # 지원 현황 위젯
│   │   └── providers/   # 지원 현황 상태 관리
│   ├── party/
│   │   ├── screens/     # 파티 상세, 생성 화면
│   │   ├── widgets/     # 파티 관련 위젯
│   │   └── models/      # 파티 데이터 모델
│   └── onboarding/
│       ├── screens/     # 앱 사용가이드 화면
│       └── widgets/     # 튜토리얼 위젯
└── shared/
    ├── widgets/         # 재사용 가능한 위젯
    └── services/        # 공통 서비스 (알림, 저장소 등)
```

## Node.js 백엔드 아키텍처

### 폴더 구조 및 역할
```
backend/src/
├── controllers/         # HTTP 요청 처리
│   ├── authController.ts
│   ├── partyController.ts
│   └── userController.ts
├── models/             # 데이터 모델 정의
│   ├── Party.ts
│   ├── User.ts
│   └── index.ts
├── routes/             # API 라우트 정의
│   ├── auth.ts
│   ├── parties.ts
│   └── users.ts
├── middleware/         # 미들웨어 함수
│   ├── auth.ts         # JWT 인증 미들웨어
│   ├── validation.ts   # 입력 검증
│   └── errorHandler.ts # 에러 처리
├── services/           # 비즈니스 로직
│   ├── authService.ts
│   ├── partyService.ts
│   └── firebaseService.ts
├── utils/              # 유틸리티 함수
│   ├── logger.ts
│   ├── response.ts
│   └── validators.ts
└── app.ts              # Express 앱 설정
```

### 주요 미들웨어
- **CORS**: 크로스 오리진 요청 처리
- **Helmet**: 보안 헤더 설정
- **Morgan**: HTTP 요청 로깅
- **Rate Limiting**: API 요청 제한
- **JWT Authentication**: 토큰 기반 인증

## Firebase 보안 규칙

### Firestore 보안 규칙
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // 사용자 문서
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // 파티 문서
    match /parties/{partyId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null && request.auth.uid == resource.data.creatorId;
      allow update: if request.auth != null && 
        (request.auth.uid == resource.data.creatorId || 
         request.auth.uid in resource.data.currentParticipants);
    }
  }
}
```

## 성능 최적화 전략

### Flutter 앱
- **Lazy Loading**: 파티 목록 무한 스크롤
- **Image Caching**: 프로필 이미지 캐싱
- **State Persistence**: 앱 재시작 시 상태 유지
- **Network Optimization**: API 요청 최적화

### Node.js 백엔드
- **Connection Pooling**: 데이터베이스 연결 풀링
- **Caching**: Redis를 통한 API 응답 캐싱
- **Compression**: Gzip 압축
- **Database Indexing**: Firestore 인덱스 최적화

---

## 📋 목차 (Table of Contents)

- [프로젝트 개요](#-프로젝트-개요)
- [주요 기능](#-주요-기능-mvp---minimum-viable-product)
- [앱 사용 예시 시나리오](#-앱-사용-예시-시나리오)
- [개발 기술 스택](#️-개발-기술-스택)
- [개발 환경 설정](#-개발-환경-설정)
- [테스트](#-테스트)
- [배포](#-배포)
- [기여하기](#-기여하기)
- [문제 해결](#-문제-해결)
- [라이선스](#-라이선스)

---

## 🧪 테스트

### Flutter 앱 테스트
```bash
# 단위 테스트 실행
flutter test

# 통합 테스트 실행
flutter drive --target=test_driver/app.dart

# 테스트 커버리지 확인
flutter test --coverage
```

### Node.js 백엔드 테스트
```bash
# 단위 테스트 실행
npm test

# 테스트 커버리지 확인
npm run test:coverage

# 통합 테스트 실행
npm run test:integration
```

### 테스트 구조
```
tests/
├── unit/              # 단위 테스트
├── integration/       # 통합 테스트
├── e2e/              # End-to-End 테스트
└── fixtures/         # 테스트 데이터
```

---

## 🚀 배포

### 개발 환경 배포
```bash
# Firebase Functions 배포
firebase deploy --only functions

# Firebase Hosting 배포
firebase deploy --only hosting

# Firestore 규칙 배포
firebase deploy --only firestore:rules
```

### 프로덕션 배포
```bash
# 전체 프로젝트 배포
firebase deploy

# 환경별 배포
npm run deploy:production
npm run deploy:staging
```

### 앱스토어 배포
```bash
# Android APK 빌드
flutter build apk --release

# iOS 빌드
flutter build ios --release
```

---

## 🤝 기여하기

### 기여 방법
1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### 코딩 컨벤션
- **Dart/Flutter**: [Effective Dart](https://dart.dev/guides/language/effective-dart)
- **TypeScript**: [Google TypeScript Style Guide](https://google.github.io/styleguide/tsguide.html)
- **Commit Message**: [Conventional Commits](https://www.conventionalcommits.org/)

### 이슈 리포트
버그를 발견하거나 기능 요청이 있으시면 [Issues](https://github.com/your-repo/4party/issues)에서 신고해주세요.

---

## 🔧 문제 해결

### 자주 묻는 질문 (FAQ)

**Q: Firebase 연결 오류가 발생해요**
A: Firebase 프로젝트 설정과 환경 변수를 확인해주세요. `firebase.json` 파일이 올바른지 확인하세요.

**Q: Flutter 앱이 빌드되지 않아요**
A: Flutter SDK 버전을 확인하고 `flutter clean && flutter pub get`을 실행해보세요.

**Q: API 요청이 실패해요**
A: 백엔드 서버가 실행 중인지 확인하고, CORS 설정을 확인해주세요.

**Q: 푸시 알림이 작동하지 않아요**
A: Firebase Cloud Messaging 설정과 앱 권한을 확인해주세요.

### 로그 확인
```bash
# 백엔드 로그 확인
npm run logs

# Firebase Functions 로그
firebase functions:log

# Flutter 앱 디버그 로그
flutter logs
```

### 성능 모니터링
- **Firebase Performance**: 앱 성능 모니터링
- **Firebase Crashlytics**: 크래시 리포팅
- **Firebase Analytics**: 사용자 행동 분석

---

## 📱 앱 스크린샷

### 화면 구성 다이어그램
```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   로그인 화면    │───►│   메인 화면      │───►│   검색 화면      │
│  (휴대폰 인증)   │    │  (모집공고)      │    │ (필터링 검색)    │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         ▲                       │                       │
         │                       ▼                       ▼
         │              ┌─────────────────┐    ┌─────────────────┐
         │              │ 내 현재 지원    │    │ 앱 사용가이드    │
         └──────────────│   보기 화면      │    │  (팝업메시지)    │
                        │ (참여 현황)      │    │ (튜토리얼)       │
                        └─────────────────┘    └─────────────────┘
```

### 주요 화면별 기능
```
📱 로그인 화면          📱 메인 화면            📱 검색 화면
┌─────────────┐        ┌─────────────┐        ┌─────────────┐
│ 휴대폰 번호   │        │ 파티 목록    │        │ 시간 필터    │
│ 인증 입력    │        │ 실시간 업데이트│        │ 목적지 필터  │
│ 인증 코드    │        │ 빠른 참여    │        │ 상세 검색    │
│ 자동 로그인   │        │ 파티 생성    │        │ 즐겨찾기    │
└─────────────┘        └─────────────┘        └─────────────┘

📱 지원 현황 화면       📱 사용가이드 팝업
┌─────────────┐        ┌─────────────┐
│ 참여한 파티   │        │ 기능 소개    │
│ 상태 확인    │        │ 단계별 가이드│
│ 채팅방 링크   │        │ 사용 팁     │
│ 탈퇴 기능    │        │ 재확인 가능  │
└─────────────┘        └─────────────┘
```

<!-- 실제 앱 스크린샷을 여기에 추가해주세요 -->

---

## 🗺️ 로드맵

### v1.1 (예정)
- [ ] 실시간 채팅 기능
- [ ] 파티 평가 시스템
- [ ] 알림 설정 커스터마이징

### v1.2 (예정)
- [ ] 경로 최적화 기능
- [ ] 요금 계산기
- [ ] 다국어 지원

### v2.0 (장기 계획)
- [ ] AI 기반 매칭
- [ ] 다른 대학 확장
- [ ] 웹 버전 개발

---

## 👥 팀원

- **개발자**: [Your Name](https://github.com/yourusername)
- **디자이너**: [Designer Name](https://github.com/designer)
- **기획자**: [Planner Name](https://github.com/planner)

---

## 📄 라이선스

이 프로젝트는 MIT 라이선스 하에 배포됩니다. 자세한 내용은 [LICENSE](LICENSE) 파일을 참조하세요.

---

## 📞 연락처

- **이메일**: contact@4party.com
- **GitHub**: [https://github.com/your-repo/4party](https://github.com/your-repo/4party)
- **프로젝트 링크**: [https://github.com/your-repo/4party](https://github.com/your-repo/4party)

---

<div align="center">
  <p>Made with ❤️ for Myongji University Students</p>
  <p>© 2024 4party. All rights reserved.</p>
</div>