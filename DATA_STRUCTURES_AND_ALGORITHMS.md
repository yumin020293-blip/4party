# 4party 프로젝트 - 자료구조 및 알고리즘 정리

## 📋 개요
4party 택시 동승 매칭 앱에서 사용된 자료구조와 알고리즘을 정리한 문서입니다.

---

## 🗂️ **사용된 자료구조**

### 1. **배열 (Array)**
```typescript
// 백엔드 - 임시 데이터 저장
const tempParties: Party[] = [];
const tempApplications: Application[] = [];

// Flutter - 코스 옵션
static const List<String> courseOptions = [
  '기흥역 → 명지대',
  '명지대 → 기흥역',
];
```
**사용 목적**: 
- 파티 목록 관리
- 참여 신청 목록 관리
- UI 옵션 데이터 저장

### 2. **객체/맵 (Object/Map)**
```typescript
// 백엔드 - 파티 데이터 구조
interface Party {
  id: string;
  creatorId: string;
  departureTime: Date;
  minParticipants: number;
  maxParticipants: number;
  currentParticipants: string[];
  course: string;
  meetingLocation: string;
  identificationInfo: string;
  kakaoChatUrl: string;
  status: 'recruiting' | 'confirmed' | 'departed' | 'cancelled' | 'expired';
  createdAt: Date;
  updatedAt: Date;
}

// Flutter - API 응답 구조
Map<String, dynamic> responseData = {
  'success': true,
  'message': 'Party created successfully',
  'data': partyData
};
```
**사용 목적**:
- 파티 정보 구조화
- API 요청/응답 데이터 관리
- 사용자 정보 저장

### 3. **문자열 (String)**
```typescript
// 고유 ID 생성
const partyId = 'temp_party_' + Date.now();
const userId = 'temp_user_' + Date.now();

// 상태 관리
const status: string = 'recruiting';
```
**사용 목적**:
- 고유 식별자 생성
- 상태 값 저장
- 텍스트 데이터 처리

### 4. **날짜/시간 (Date/DateTime)**
```dart
// Flutter - 출발시간 관리
DateTime departureTime = DateTime.now();

// 백엔드 - 타임스탬프
createdAt: new Date(),
updatedAt: new Date(),
```
**사용 목적**:
- 파티 출발시간 관리
- 데이터 생성/수정 시간 추적

---

## 🔄 **사용된 알고리즘**

### 1. **선형 검색 (Linear Search)**
```typescript
// 파티 ID로 파티 찾기
const party = tempParties.find(p => p.id === partyId);
```
**시간 복잡도**: O(n)  
**사용 목적**: 특정 파티 찾기

### 2. **배열 추가/삭제**
```typescript
// 파티에 참가자 추가
party.currentParticipants.push(userId);

// 참여 신청 추가
tempApplications.push(application);
```
**시간 복잡도**: O(1) (배열 끝에 추가)  
**사용 목적**: 동적 데이터 관리

### 3. **조건부 상태 변경**
```typescript
// 최소 참가자 수에 따른 상태 변경
party.status = party.currentParticipants.length >= party.minParticipants 
  ? 'confirmed' 
  : 'recruiting';
```
**시간 복잡도**: O(1)  
**사용 목적**: 비즈니스 로직 처리

### 4. **유효성 검증 (Validation)**
```typescript
// Joi 스키마 검증
const createPartySchema = Joi.object({
  departureTime: Joi.date().iso().required(),
  minParticipants: Joi.number().integer().min(2).max(4).required(),
  maxParticipants: Joi.number().integer().min(2).max(4).required(),
  course: Joi.string().valid('기흥역 → 명지대', '명지대 → 기흥역').required(),
  meetingLocation: Joi.string().required(),
  identificationInfo: Joi.string().required(),
  kakaoChatUrl: Joi.string().uri().required(),
});
```
**시간 복잡도**: O(n) (필드 개수에 비례)  
**사용 목적**: 입력 데이터 검증

---

## 🎯 **비즈니스 로직 알고리즘**

### 1. **파티 참여 로직**
```typescript
async joinParty(userId: string, partyId: string) {
  // 1. 파티 존재 확인
  const party = tempParties.find(p => p.id === partyId);
  if (!party) throw new Error('Party not found');
  
  // 2. 상태 확인
  if (party.status !== 'recruiting') {
    throw new Error('Party is not accepting new members');
  }
  
  // 3. 중복 참여 확인
  if (party.currentParticipants.includes(userId)) {
    throw new Error('User already joined this party');
  }
  
  // 4. 정원 확인
  if (party.currentParticipants.length >= party.maxParticipants) {
    throw new Error('Party is full');
  }
  
  // 5. 참가자 추가
  party.currentParticipants.push(userId);
  
  // 6. 상태 업데이트
  party.status = party.currentParticipants.length >= party.minParticipants 
    ? 'confirmed' 
    : 'recruiting';
}
```
**알고리즘 특징**:
- **단계별 검증**: 각 조건을 순차적으로 확인
- **에러 핸들링**: 조건 불만족 시 적절한 에러 메시지 반환
- **상태 관리**: 참가자 수에 따른 동적 상태 변경

### 2. **파티 목록 필터링**
```typescript
async getParties(searchParams: any) {
  let filteredParties = [...tempParties];
  
  // 출발시간 필터링
  if (searchParams.departureTime) {
    filteredParties = filteredParties.filter(party => 
      party.departureTime >= new Date(searchParams.departureTime)
    );
  }
  
  // 코스 필터링
  if (searchParams.course) {
    filteredParties = filteredParties.filter(party => 
      party.course === searchParams.course
    );
  }
  
  // 상태 필터링
  if (searchParams.status) {
    filteredParties = filteredParties.filter(party => 
      party.status === searchParams.status
    );
  }
  
  return filteredParties.sort((a, b) => 
    new Date(a.departureTime).getTime() - new Date(b.departureTime).getTime()
  );
}
```
**알고리즘 특징**:
- **체이닝 필터**: 여러 조건을 순차적으로 적용
- **정렬**: 출발시간 기준 오름차순 정렬
- **불변성**: 원본 데이터 보호

---

## 🔧 **성능 최적화 기법**

### 1. **메모리 기반 저장소**
```typescript
// 임시 메모리 저장소 사용
const tempParties: Party[] = [];
```
**장점**: 빠른 읽기/쓰기 성능  
**단점**: 서버 재시작 시 데이터 손실

### 2. **조건부 실행**
```typescript
// Firebase 없이 실행 시 메모리 저장소 사용
if (!admin.apps.length) {
  // 메모리 저장소 로직
} else {
  // Firebase 저장소 로직
}
```
**장점**: 개발 단계에서 빠른 테스트 가능

### 3. **에러 핸들링 최적화**
```typescript
try {
  // 비즈니스 로직 실행
} catch (error) {
  console.error('Error:', error);
  throw new Error(error instanceof Error ? error.message : 'Unknown error');
}
```
**장점**: 명확한 에러 메시지 제공

---

## 📊 **복잡도 분석**

| 기능 | 시간 복잡도 | 공간 복잡도 | 설명 |
|------|-------------|-------------|------|
| 파티 생성 | O(1) | O(1) | 배열 끝에 추가 |
| 파티 검색 | O(n) | O(1) | 선형 검색 |
| 파티 참여 | O(n) | O(1) | 중복 확인 + 추가 |
| 파티 목록 | O(n log n) | O(n) | 필터링 + 정렬 |
| 유효성 검증 | O(n) | O(1) | 필드별 검증 |

---

## 🚀 **향후 개선 방향**

### 1. **데이터베이스 최적화**
- **인덱싱**: 자주 검색되는 필드에 인덱스 추가
- **캐싱**: Redis 등을 활용한 성능 향상

### 2. **알고리즘 최적화**
- **이진 검색**: 정렬된 데이터에서 O(log n) 검색
- **해시 테이블**: O(1) 파티 검색을 위한 Map 사용

### 3. **실시간 기능**
- **WebSocket**: 실시간 파티 업데이트
- **이벤트 기반**: 상태 변경 시 자동 알림

---

## 📝 **요약**

4party 프로젝트는 다음과 같은 자료구조와 알고리즘을 사용합니다:

**자료구조**:
- 배열 (파티 목록, 참여 신청 관리)
- 객체/맵 (구조화된 데이터 저장)
- 문자열 (ID 생성, 상태 관리)

**알고리즘**:
- 선형 검색 (파티 찾기)
- 조건부 상태 변경 (비즈니스 로직)
- 필터링 및 정렬 (목록 관리)
- 유효성 검증 (입력 데이터 검증)

현재는 개발 단계에 맞는 단순한 구조를 사용하고 있으며, 향후 Firebase 연동과 함께 더 효율적인 자료구조와 알고리즘으로 개선할 예정입니다.

---

**마지막 업데이트**: 2025-10-13  
**프로젝트 버전**: 개발 단계 (Firebase 없이)  
**다음 개선 계획**: Firebase 연동 후 성능 최적화

