# 4party 개발 전략 및 진행 상황

## 🎯 개발 전략: Firebase 없이 먼저 개발 후 적용

### 📋 **현재 개발 단계: 프로토타이핑 (Firebase 없이)**

#### ✅ **장점**
- **빠른 프로토타이핑**: 복잡한 설정 없이 바로 개발 가능
- **비용 절약**: Firebase 무료 한도 걱정 없음
- **간단한 테스트**: 로컬에서 빠르게 테스트 가능
- **API 구조 집중**: 백엔드 로직과 프론트엔드 UI/UX에 집중
- **네트워크 의존성 최소화**: 개발 단계에서 안정성 확보

#### ⚠️ **현재 제약사항**
- **데이터 영속성 없음**: 서버 재시작 시 모든 데이터 사라짐
- **실시간 기능 없음**: 다른 사용자 액션이 실시간으로 반영되지 않음
- **확장성 제한**: 여러 서버 인스턴스에서 데이터 공유 불가
- **인증 시스템 단순**: 임시 사용자 ID만 사용

---

## 🚀 **개발 단계별 계획**

### **1단계: 현재 (Firebase 없이) - 프로토타이핑**
- ✅ **완료된 기능**
  - 로그인 화면 간소화 (임의 전화번호/비밀번호로 로그인)
  - 방만들기 기능 (API 호출 성공)
  - 백엔드 서버 Firebase 없이 실행 중
  - 메모리 기반 데이터 저장소 구현

- 🔧 **진행 중**
  - 파티 참여 기능 (Firebase 오류 해결 필요)
  - PartyService.joinParty 메서드 수정 완료했지만 서버 재시작 필요

- 📝 **다음 작업**
  - 파티 목록 조회 기능
  - 파티 상세보기 기능
  - UI/UX 개선
  - 기본적인 앱 플로우 완성

### **2단계: Firebase 적용 준비**
- Firebase 프로젝트 설정
- 환경 변수 구성
- 데이터베이스 스키마 설계

### **3단계: Firebase 통합**
- 메모리 저장소를 Firebase Firestore로 교체
- 실제 인증 시스템 구현
- 실시간 업데이트 기능 추가

### **4단계: 최적화 및 배포**
- 성능 최적화
- 보안 강화
- 실제 배포 환경 구축

---

## 📁 **수정된 파일 목록**

### **백엔드 (Backend)**
- `backend/src/config/firebase.ts` - Firebase 초기화 조건부 처리
- `backend/src/middleware/auth.ts` - optionalAuth 미들웨어 Firebase 없이 작동
- `backend/src/services/partyService.ts` - createParty, getParties, joinParty 메서드 메모리 저장소 지원
- `backend/src/routes/parties.ts` - createParty 라우트 optionalAuth 사용
- `backend/src/app.ts` - 404 핸들러 수정

### **프론트엔드 (Mobile)**
- `mobile/lib/features/auth/screens/login_screen.dart` - 로그인 간소화
- `mobile/lib/core/providers/auth_provider.dart` - simpleLogin 메서드 추가
- `mobile/lib/core/constants/app_constants.dart` - baseUrl 및 courseOptions 수정
- `mobile/lib/core/services/party_service.dart` - identificationCode 필드 제거

---

## 🔧 **현재 상태 및 다음 작업**

### **현재 상태**
```
✅ 방만들기: 정상 작동 (temp_party_1760092205247 생성됨)
❌ 파티 참여: Firebase 오류로 실패
🔄 서버: 실행 중이지만 joinParty 수정사항 반영 필요
```

### **즉시 해야 할 작업**
1. **서버 재시작**: joinParty 메서드 수정사항 반영
2. **파티 참여 테스트**: Firebase 오류 해결 후 기능 테스트
3. **파티 목록 기능**: 생성된 파티들이 목록에 표시되는지 확인

### **내일 작업 계획**
1. 서버 재시작 후 파티 참여 기능 완전히 작동시키기
2. 파티 목록 화면에서 생성된 파티들이 보이는지 확인
3. 파티 상세보기 기능 구현
4. 기본적인 앱 플로우 완성

---

## 📝 **Firebase 적용 시 마이그레이션 계획**

### **데이터 구조**
```typescript
// 현재 메모리 저장소
tempParties: Party[]
tempApplications: Application[]

// Firebase 적용 시
// Firestore Collections:
// - parties (파티 정보)
// - applications (참여 신청)
// - users (사용자 정보)
```

### **인증 시스템**
```typescript
// 현재: 임시 사용자 ID
temp_user_${Date.now()}

// Firebase 적용 시: 실제 Firebase Auth
- 전화번호 인증
- JWT 토큰 기반 인증
- 사용자 프로필 관리
```

---

## 🎯 **성공 기준**

### **1단계 완료 기준**
- [ ] 방만들기 기능 완전 작동
- [ ] 파티 참여 기능 완전 작동
- [ ] 파티 목록 조회 기능
- [ ] 파티 상세보기 기능
- [ ] 기본적인 앱 플로우 완성

### **2단계 완료 기준**
- [ ] Firebase 프로젝트 설정 완료
- [ ] 데이터베이스 스키마 설계 완료
- [ ] 환경 변수 구성 완료

### **3단계 완료 기준**
- [ ] Firebase Firestore로 데이터 마이그레이션 완료
- [ ] 실제 인증 시스템 구현 완료
- [ ] 실시간 업데이트 기능 구현 완료

---

**마지막 업데이트**: 2025-10-10
**현재 단계**: 1단계 - Firebase 없이 프로토타이핑
**다음 목표**: 파티 참여 기능 완전 작동시키기

