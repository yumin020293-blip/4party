# 4party 백엔드 직접 구현 가이드

## 📋 개요
Firebase 없이 Node.js/Express를 사용하여 4party 백엔드 서버를 직접 구현하는 단계별 가이드입니다.

---

## 🎯 **구현 목표**
- Firebase 의존성 제거
- 완전한 백엔드 제어권 확보
- 점진적 기능 확장
- 학습 효과 극대화

---

## 📅 **단계별 구현 계획**

### **🔥 1단계: 현재 메모리 저장소 개선 (우선순위: 높음)**
**예상 소요 시간**: 2-3시간  
**목표**: 메모리 저장소를 클래스 기반으로 체계화

#### **1.1 메모리 데이터베이스 클래스 생성**
```typescript
// src/database/MemoryDatabase.ts
export class MemoryDatabase {
  private parties: Map<string, Party> = new Map();
  private applications: Map<string, Application> = new Map();
  private users: Map<string, User> = new Map();

  // 파티 관련 메서드
  createParty(party: Omit<Party, 'id'>): Party { ... }
  getParty(id: string): Party | null { ... }
  updateParty(id: string, updates: Partial<Party>): Party | null { ... }
  deleteParty(id: string): boolean { ... }
  getParties(filters?: PartyFilters): Party[] { ... }

  // 참여 신청 관련 메서드
  createApplication(application: Omit<Application, 'id'>): Application { ... }
  getApplicationsByParty(partyId: string): Application[] { ... }
  getApplicationsByUser(userId: string): Application[] { ... }

  // 사용자 관련 메서드
  createUser(user: Omit<User, 'id'>): User { ... }
  getUser(id: string): User | null { ... }
  updateUser(id: string, updates: Partial<User>): User | null { ... }
}
```

#### **1.2 서비스 레이어 리팩토링**
```typescript
// src/services/PartyService.ts
export class PartyService {
  constructor(private database: MemoryDatabase) {}

  async createParty(creatorId: string, partyData: CreatePartyRequest): Promise<Party> {
    // 기존 로직을 데이터베이스 클래스 사용하도록 변경
    const party = this.database.createParty({
      ...partyData,
      creatorId,
      currentParticipants: [creatorId],
      status: 'recruiting',
      createdAt: new Date(),
      updatedAt: new Date(),
    });
    
    return party;
  }

  async joinParty(userId: string, partyId: string): Promise<{ success: boolean; message: string }> {
    const party = this.database.getParty(partyId);
    if (!party) throw new Error('Party not found');
    
    // 검증 로직
    if (party.status !== 'recruiting') throw new Error('Party is not accepting new members');
    if (party.currentParticipants.includes(userId)) throw new Error('User already joined');
    if (party.currentParticipants.length >= party.maxParticipants) throw new Error('Party is full');
    
    // 업데이트
    party.currentParticipants.push(userId);
    party.status = party.currentParticipants.length >= party.minParticipants ? 'confirmed' : 'recruiting';
    party.updatedAt = new Date();
    
    this.database.updateParty(partyId, party);
    
    // 참여 신청 기록
    this.database.createApplication({
      userId,
      partyId,
      status: 'confirmed',
      appliedAt: new Date(),
    });
    
    return { success: true, message: 'Successfully joined party' };
  }
}
```

#### **1.3 의존성 주입 설정**
```typescript
// src/app.ts
import { MemoryDatabase } from './database/MemoryDatabase';
import { PartyService } from './services/PartyService';

// 전역 데이터베이스 인스턴스
const database = new MemoryDatabase();
const partyService = new PartyService(database);

// 컨트롤러에 서비스 주입
app.use('/api/parties', partyRoutes(partyService));
```

### **💾 2단계: 파일 기반 저장소 구현 (우선순위: 중간)**
**예상 소요 시간**: 4-5시간  
**목표**: 데이터 영속성 확보

#### **2.1 파일 데이터베이스 클래스 생성**
```typescript
// src/database/FileDatabase.ts
import fs from 'fs/promises';
import path from 'path';

export class FileDatabase {
  private dataDir = './data';
  private partiesFile = path.join(this.dataDir, 'parties.json');
  private applicationsFile = path.join(this.dataDir, 'applications.json');
  private usersFile = path.join(this.dataDir, 'users.json');

  constructor() {
    this.ensureDataDirectory();
  }

  private async ensureDataDirectory(): Promise<void> {
    try {
      await fs.mkdir(this.dataDir, { recursive: true });
    } catch (error) {
      console.error('Failed to create data directory:', error);
    }
  }

  async loadParties(): Promise<Party[]> {
    try {
      const data = await fs.readFile(this.partiesFile, 'utf8');
      return JSON.parse(data);
    } catch (error) {
      return [];
    }
  }

  async saveParties(parties: Party[]): Promise<void> {
    await fs.writeFile(this.partiesFile, JSON.stringify(parties, null, 2));
  }

  async loadApplications(): Promise<Application[]> {
    try {
      const data = await fs.readFile(this.applicationsFile, 'utf8');
      return JSON.parse(data);
    } catch (error) {
      return [];
    }
  }

  async saveApplications(applications: Application[]): Promise<void> {
    await fs.writeFile(this.applicationsFile, JSON.stringify(applications, null, 2));
  }
}
```

#### **2.2 하이브리드 데이터베이스 구현**
```typescript
// src/database/HybridDatabase.ts
export class HybridDatabase {
  private memoryDb: MemoryDatabase;
  private fileDb: FileDatabase;

  constructor() {
    this.memoryDb = new MemoryDatabase();
    this.fileDb = new FileDatabase();
    this.initializeFromFiles();
  }

  private async initializeFromFiles(): Promise<void> {
    try {
      const parties = await this.fileDb.loadParties();
      const applications = await this.fileDb.loadApplications();
      
      // 메모리 데이터베이스에 로드
      parties.forEach(party => this.memoryDb.createParty(party));
      applications.forEach(app => this.memoryDb.createApplication(app));
      
      console.log(`✅ Loaded ${parties.length} parties and ${applications.length} applications from files`);
    } catch (error) {
      console.log('⚠️  Starting with empty database');
    }
  }

  async saveToFiles(): Promise<void> {
    const parties = this.memoryDb.getParties();
    const applications = this.memoryDb.getAllApplications();
    
    await Promise.all([
      this.fileDb.saveParties(parties),
      this.fileDb.saveApplications(applications)
    ]);
  }

  // 메모리 데이터베이스 메서드들을 프록시
  createParty(party: Omit<Party, 'id'>): Party {
    const result = this.memoryDb.createParty(party);
    this.saveToFiles(); // 비동기 저장
    return result;
  }
}
```

### **🗄️ 3단계: SQLite 데이터베이스 도입 (우선순위: 중간)**
**예상 소요 시간**: 6-8시간  
**목표**: 관계형 데이터베이스로 업그레이드

#### **3.1 SQLite 설정**
```bash
npm install sqlite3 @types/sqlite3
```

#### **3.2 데이터베이스 스키마 설계**
```sql
-- migrations/001_initial_schema.sql
CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  phone_number TEXT UNIQUE NOT NULL,
  nickname TEXT,
  is_verified BOOLEAN DEFAULT FALSE,
  is_onboarding_completed BOOLEAN DEFAULT FALSE,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  last_login_at DATETIME
);

CREATE TABLE IF NOT EXISTS parties (
  id TEXT PRIMARY KEY,
  creator_id TEXT NOT NULL,
  departure_time DATETIME NOT NULL,
  min_participants INTEGER NOT NULL,
  max_participants INTEGER NOT NULL,
  course TEXT NOT NULL,
  meeting_location TEXT NOT NULL,
  identification_info TEXT NOT NULL,
  kakao_chat_url TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'recruiting',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (creator_id) REFERENCES users (id)
);

CREATE TABLE IF NOT EXISTS party_participants (
  id TEXT PRIMARY KEY,
  party_id TEXT NOT NULL,
  user_id TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'confirmed',
  applied_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (party_id) REFERENCES parties (id),
  FOREIGN KEY (user_id) REFERENCES users (id),
  UNIQUE(party_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_parties_departure_time ON parties(departure_time);
CREATE INDEX IF NOT EXISTS idx_parties_status ON parties(status);
CREATE INDEX IF NOT EXISTS idx_parties_course ON parties(course);
```

#### **3.3 SQLite 데이터베이스 클래스**
```typescript
// src/database/SQLiteDatabase.ts
import sqlite3 from 'sqlite3';
import { promisify } from 'util';

export class SQLiteDatabase {
  private db: sqlite3.Database;

  constructor(dbPath: string = './data/4party.db') {
    this.db = new sqlite3.Database(dbPath);
    this.initializeTables();
  }

  private async initializeTables(): Promise<void> {
    const run = promisify(this.db.run.bind(this.db));
    
    try {
      // 스키마 파일 읽기 및 실행
      const schema = await fs.readFile('./migrations/001_initial_schema.sql', 'utf8');
      await run(schema);
      console.log('✅ Database tables initialized');
    } catch (error) {
      console.error('❌ Failed to initialize database:', error);
    }
  }

  async createParty(party: Omit<Party, 'id'>): Promise<Party> {
    const run = promisify(this.db.run.bind(this.db));
    const get = promisify(this.db.get.bind(this.db));
    
    const id = 'party_' + Date.now();
    const now = new Date().toISOString();
    
    await run(`
      INSERT INTO parties (
        id, creator_id, departure_time, min_participants, max_participants,
        course, meeting_location, identification_info, kakao_chat_url,
        status, created_at, updated_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `, [
      id, party.creatorId, party.departureTime.toISOString(),
      party.minParticipants, party.maxParticipants, party.course,
      party.meetingLocation, party.identificationInfo, party.kakaoChatUrl,
      party.status, now, now
    ]);
    
    // 첫 번째 참가자 (생성자) 추가
    await run(`
      INSERT INTO party_participants (id, party_id, user_id, status, applied_at)
      VALUES (?, ?, ?, 'confirmed', ?)
    `, ['participant_' + Date.now(), id, party.creatorId, now]);
    
    return this.getParty(id);
  }

  async getParty(id: string): Promise<Party | null> {
    const get = promisify(this.db.get.bind(this.db));
    const all = promisify(this.db.all.bind(this.db));
    
    const party = await get('SELECT * FROM parties WHERE id = ?', [id]);
    if (!party) return null;
    
    const participants = await all(`
      SELECT user_id FROM party_participants 
      WHERE party_id = ? AND status = 'confirmed'
    `, [id]);
    
    return {
      ...party,
      departureTime: new Date(party.departure_time),
      createdAt: new Date(party.created_at),
      updatedAt: new Date(party.updated_at),
      currentParticipants: participants.map(p => p.user_id)
    };
  }
}
```

### **🔐 4단계: 인증 시스템 강화 (우선순위: 높음)**
**예상 소요 시간**: 4-6시간  
**목표**: 실제 전화번호 인증 및 JWT 기반 인증

#### **4.1 JWT 인증 서비스**
```typescript
// src/services/AuthService.ts
import jwt from 'jsonwebtoken';
import bcrypt from 'bcrypt';

export class AuthService {
  private jwtSecret = process.env.JWT_SECRET || 'your-secret-key';

  generateToken(user: User): string {
    return jwt.sign(
      { 
        userId: user.id, 
        phoneNumber: user.phoneNumber,
        isVerified: user.isVerified 
      },
      this.jwtSecret,
      { expiresIn: '7d' }
    );
  }

  verifyToken(token: string): any {
    return jwt.verify(token, this.jwtSecret);
  }

  async hashPassword(password: string): Promise<string> {
    return bcrypt.hash(password, 10);
  }

  async comparePassword(password: string, hash: string): Promise<boolean> {
    return bcrypt.compare(password, hash);
  }
}
```

#### **4.2 전화번호 인증 서비스**
```typescript
// src/services/PhoneAuthService.ts
export class PhoneAuthService {
  // 실제 SMS 서비스 연동 (예: Twilio, AWS SNS)
  async sendVerificationCode(phoneNumber: string): Promise<string> {
    const code = Math.floor(100000 + Math.random() * 900000).toString();
    
    // TODO: 실제 SMS 전송 로직
    console.log(`📱 Verification code for ${phoneNumber}: ${code}`);
    
    // 개발 단계에서는 코드를 로그에 출력
    return code;
  }

  async verifyCode(phoneNumber: string, code: string): Promise<boolean> {
    // TODO: 실제 코드 검증 로직
    return code.length === 6;
  }
}
```

### **⚡ 5단계: 실시간 기능 구현 (우선순위: 낮음)**
**예상 소요 시간**: 6-8시간  
**목표**: WebSocket을 통한 실시간 파티 업데이트

#### **5.1 WebSocket 서버 설정**
```typescript
// src/services/RealtimeService.ts
import { WebSocketServer, WebSocket } from 'ws';
import { Server } from 'http';

export class RealtimeService {
  private wss: WebSocketServer;
  private clients: Map<string, WebSocket> = new Map();

  constructor(server: Server) {
    this.wss = new WebSocketServer({ server });
    this.setupWebSocketHandlers();
  }

  private setupWebSocketHandlers(): void {
    this.wss.on('connection', (ws: WebSocket, request) => {
      console.log('🔌 New WebSocket connection');
      
      ws.on('message', (data) => {
        try {
          const message = JSON.parse(data.toString());
          this.handleMessage(ws, message);
        } catch (error) {
          console.error('Invalid WebSocket message:', error);
        }
      });

      ws.on('close', () => {
        this.removeClient(ws);
      });
    });
  }

  broadcastPartyUpdate(party: Party): void {
    const message = JSON.stringify({
      type: 'party_update',
      data: party
    });

    this.wss.clients.forEach(client => {
      if (client.readyState === WebSocket.OPEN) {
        client.send(message);
      }
    });
  }

  notifyUser(userId: string, message: any): void {
    const client = this.clients.get(userId);
    if (client && client.readyState === WebSocket.OPEN) {
      client.send(JSON.stringify(message));
    }
  }
}
```

### **📁 6단계: 파일 업로드 기능 (우선순위: 낮음)**
**예상 소요 시간**: 3-4시간  
**목표**: 프로필 이미지, 파티 증명서 업로드

#### **6.1 Multer 설정**
```typescript
// src/middleware/upload.ts
import multer from 'multer';
import path from 'path';

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, './uploads/');
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
    cb(null, file.fieldname + '-' + uniqueSuffix + path.extname(file.originalname));
  }
});

export const upload = multer({
  storage: storage,
  limits: {
    fileSize: 5 * 1024 * 1024, // 5MB
  },
  fileFilter: (req, file, cb) => {
    const allowedTypes = ['image/jpeg', 'image/png', 'image/gif'];
    if (allowedTypes.includes(file.mimetype)) {
      cb(null, true);
    } else {
      cb(new Error('Invalid file type'));
    }
  }
});
```

---

## 🚀 **구현 순서 및 우선순위**

### **🔥 즉시 시작 (오늘)**
1. **메모리 저장소 클래스화** - 2-3시간
   - `MemoryDatabase` 클래스 생성
   - `PartyService` 리팩토링
   - 의존성 주입 설정

### **📅 이번 주 목표**
2. **파일 기반 저장소** - 4-5시간
   - `FileDatabase` 클래스 생성
   - `HybridDatabase` 구현
   - 데이터 영속성 확보

3. **인증 시스템 강화** - 4-6시간
   - JWT 토큰 기반 인증
   - 전화번호 인증 서비스
   - 비밀번호 해싱

### **📅 다음 주 목표**
4. **SQLite 데이터베이스** - 6-8시간
   - 스키마 설계 및 마이그레이션
   - `SQLiteDatabase` 클래스 구현
   - 관계형 데이터 관리

### **📅 향후 계획**
5. **실시간 기능** - 6-8시간
   - WebSocket 서버 구현
   - 실시간 파티 업데이트
   - 푸시 알림 시스템

6. **파일 업로드** - 3-4시간
   - 이미지 업로드 기능
   - 파일 관리 시스템

---

## 📋 **각 단계별 체크리스트**

### **1단계: 메모리 저장소 개선**
- [ ] `MemoryDatabase` 클래스 생성
- [ ] `PartyService` 리팩토링
- [ ] 의존성 주입 설정
- [ ] 기존 API 테스트
- [ ] 에러 핸들링 개선

### **2단계: 파일 저장소**
- [ ] `FileDatabase` 클래스 생성
- [ ] `HybridDatabase` 구현
- [ ] 데이터 디렉터리 설정
- [ ] 파일 저장/로드 테스트
- [ ] 서버 재시작 시 데이터 복구 테스트

### **3단계: SQLite 데이터베이스**
- [ ] SQLite 패키지 설치
- [ ] 데이터베이스 스키마 설계
- [ ] 마이그레이션 파일 생성
- [ ] `SQLiteDatabase` 클래스 구현
- [ ] 기존 데이터 마이그레이션
- [ ] 성능 테스트

### **4단계: 인증 시스템**
- [ ] JWT 패키지 설치
- [ ] `AuthService` 클래스 구현
- [ ] 전화번호 인증 서비스
- [ ] 비밀번호 해싱
- [ ] 인증 미들웨어 업데이트
- [ ] 로그인/로그아웃 API 테스트

---

## 🛠️ **필요한 패키지 목록**

### **1단계용**
```bash
# 이미 설치됨
```

### **2단계용**
```bash
# Node.js 내장 모듈 사용
```

### **3단계용**
```bash
npm install sqlite3
npm install --save-dev @types/sqlite3
```

### **4단계용**
```bash
npm install jsonwebtoken bcrypt
npm install --save-dev @types/jsonwebtoken @types/bcrypt
```

### **5단계용**
```bash
npm install ws
npm install --save-dev @types/ws
```

### **6단계용**
```bash
npm install multer
npm install --save-dev @types/multer
```

---

## 🎯 **성공 기준**

### **1단계 완료 기준**
- [ ] 메모리 저장소가 클래스 기반으로 동작
- [ ] 기존 API가 정상 작동
- [ ] 코드 구조가 더 체계적

### **2단계 완료 기준**
- [ ] 서버 재시작 후에도 데이터 유지
- [ ] 파일 저장/로드가 정상 작동
- [ ] 메모리와 파일 저장소가 동기화

### **3단계 완료 기준**
- [ ] SQLite 데이터베이스가 정상 작동
- [ ] 관계형 데이터 쿼리가 가능
- [ ] 기존 기능이 모두 동작

### **4단계 완료 기준**
- [ ] JWT 토큰 인증이 작동
- [ ] 전화번호 인증이 작동
- [ ] 보안이 강화됨

---

## 📝 **다음 단계**

**지금 바로 시작할 것:**
1. `src/database/MemoryDatabase.ts` 파일 생성
2. 기존 `PartyService` 리팩토링
3. 테스트 및 검증

**준비가 되면 알려주세요!** 함께 단계별로 구현해보겠습니다! 🚀

---

**마지막 업데이트**: 2025-10-13  
**예상 총 소요 시간**: 25-35시간  
**현재 우선순위**: 1단계 - 메모리 저장소 개선

