# 사파뤼 배포 가이드

## 📱 배포 준비 사항

### 1. 환경 설정
- ✅ Flutter SDK 설치 및 설정
- ✅ Android Studio 설치
- ✅ Java JDK 8+ 설치
- ✅ Firebase 프로젝트 설정

### 2. 빌드 설정
- ✅ Android Gradle 설정 완료
- ✅ 권한 설정 (AndroidManifest.xml)
- ✅ 앱 아이콘 및 메타데이터 설정
- ✅ 네트워크 보안 설정

### 3. 테스트 완료
- ✅ 단위 테스트 통과
- ✅ 위젯 테스트 통과
- ✅ 앱 초기화 테스트 통과

## 🚀 배포 절차

### Android APK 빌드
```bash
# 디버그 빌드
flutter build apk --debug

# 릴리즈 빌드
flutter build apk --release

# AAB (Google Play Store용)
flutter build appbundle --release
```

### Firebase 배포
```bash
# Firebase CLI 로그인
firebase login

# 프로젝트 설정
firebase use --add

# Functions 배포
firebase deploy --only functions

# Firestore 규칙 배포
firebase deploy --only firestore:rules

# Hosting 배포
firebase deploy --only hosting
```

## 📋 배포 체크리스트

### 앱 설정
- [ ] 앱 이름: "사파뤼"
- [ ] 패키지명: com.fourparty.app
- [ ] 버전: 1.0.0
- [ ] 최소 SDK: 21 (Android 5.0)
- [ ] 타겟 SDK: 34 (Android 14)

### 권한
- [ ] INTERNET - 네트워크 통신
- [ ] ACCESS_NETWORK_STATE - 네트워크 상태 확인
- [ ] CAMERA - 카메라 접근 (선택사항)
- [ ] VIBRATE - 진동 알림
- [ ] WAKE_LOCK - 백그라운드 작업

### 보안
- [ ] HTTP 통신 허용 (개발용)
- [ ] 네트워크 보안 설정
- [ ] Firebase 보안 규칙

## 🔧 환경별 설정

### 개발 환경
```dart
// lib/core/constants/app_constants.dart
static const String baseUrl = 'http://localhost:3000/api';
```

### 프로덕션 환경
```dart
// lib/core/constants/app_constants.dart
static const String baseUrl = 'https://api.fourparty.app/api';
```

## 📊 모니터링

### Firebase Analytics
- 사용자 행동 추적
- 앱 성능 모니터링
- 크래시 리포트

### Firebase Performance
- 앱 시작 시간
- 네트워크 요청 성능
- 화면 렌더링 성능

## 🚨 알려진 제한사항

### 현재 상태
1. **프로젝트 경로**: 한글 경로로 인한 빌드 제한
   - 해결방법: `android.overridePathCheck=true` 설정
   
2. **Firebase 설정**: 수동 로그인 필요
   - `firebase login` 명령어로 브라우저 인증 필요

3. **API 서버**: 로컬 개발 서버
   - 프로덕션 배포 시 실제 서버 URL로 변경 필요

### 해결 방안
1. **경로 문제**: 프로젝트를 영문 경로로 이동 권장
2. **Firebase**: CI/CD 파이프라인에서 토큰 기반 인증 설정
3. **API 서버**: 클라우드 서버 배포 및 도메인 설정

## 📞 지원

### 개발팀 연락처
- 이메일: dev@fourparty.app
- GitHub: https://github.com/fourparty/app

### 문제 해결
1. 빌드 오류 시 `flutter clean && flutter pub get` 실행
2. Firebase 연결 문제 시 `firebase login` 재실행
3. API 연결 문제 시 서버 상태 확인

---

**배포 일정**: 2024년 1월 예정
**담당자**: 개발팀
**검토자**: 프로젝트 매니저
