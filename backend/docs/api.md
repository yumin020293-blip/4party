# FourParty API Documentation

## Base URL
```
http://localhost:3000/api
```

## Authentication
All protected endpoints require a JWT token in the Authorization header:
```
Authorization: Bearer <your-jwt-token>
```

## Endpoints

### Health Check
```
GET /api/health
```
Returns server status and uptime information.

### Authentication

#### Verify Phone Number
```
POST /api/auth/verify-phone
```
**Request Body:**
```json
{
  "phoneNumber": "+82-10-1234-5678"
}
```
**Response:**
```json
{
  "success": true,
  "message": "Verification code sent successfully"
}
```

#### Verify Code
```
POST /api/auth/verify-code
```
**Request Body:**
```json
{
  "phoneNumber": "+82-10-1234-5678",
  "verificationCode": "123456"
}
```
**Response:**
```json
{
  "success": true,
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "uid": "user-uid",
    "phoneNumber": "+82-10-1234-5678"
  },
  "message": "Verification successful"
}
```

#### Refresh Token
```
POST /api/auth/refresh
```
**Headers:** `Authorization: Bearer <token>`

**Response:**
```json
{
  "success": true,
  "data": {
    "token": "new-jwt-token"
  },
  "message": "Token refreshed successfully"
}
```

#### Get Profile
```
GET /api/auth/profile
```
**Headers:** `Authorization: Bearer <token>`

**Response:**
```json
{
  "success": true,
  "data": {
    "id": "user-uid",
    "phoneNumber": "+82-10-1234-5678",
    "nickname": "User123456",
    "isVerified": true,
    "isOnboardingCompleted": false,
    "createdAt": "2024-01-01T00:00:00.000Z",
    "lastLoginAt": "2024-01-01T00:00:00.000Z"
  },
  "message": "Profile retrieved successfully"
}
```

#### Update Profile
```
PUT /api/auth/profile
```
**Headers:** `Authorization: Bearer <token>`

**Request Body:**
```json
{
  "nickname": "NewNickname",
  "isOnboardingCompleted": true
}
```

### Parties

#### Get Parties
```
GET /api/parties
```
**Query Parameters:**
- `departureTime` (optional): ISO date string
- `course` (optional): "기흥역 → 명지대" | "명지대 → 기흥역"
- `status` (optional): "recruiting" | "confirmed" | "departed" | "cancelled" | "expired"
- `limit` (optional): number (default: 20, max: 50)
- `offset` (optional): number (default: 0)

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": "party-id",
      "creatorId": "user-uid",
      "departureTime": "2024-01-01T09:00:00.000Z",
      "minParticipants": 2,
      "maxParticipants": 4,
      "currentParticipants": ["user-uid"],
      "course": "기흥역 → 명지대",
      "meetingLocation": "기흥역 1번 출구",
      "identificationInfo": "빨간색 후드티",
      "kakaoChatUrl": "https://open.kakao.com/...",
      "status": "recruiting",
      "createdAt": "2024-01-01T00:00:00.000Z",
      "updatedAt": "2024-01-01T00:00:00.000Z"
    }
  ],
  "message": "Parties retrieved successfully"
}
```

#### Get Party by ID
```
GET /api/parties/:id
```

#### Create Party
```
POST /api/parties
```
**Headers:** `Authorization: Bearer <token>`

**Request Body:**
```json
{
  "departureTime": "2024-01-01T09:00:00.000Z",
  "minParticipants": 2,
  "maxParticipants": 4,
  "course": "기흥역 → 명지대",
  "meetingLocation": "기흥역 1번 출구",
  "identificationInfo": "빨간색 후드티",
  "kakaoChatUrl": "https://open.kakao.com/o/abc123"
}
```

#### Join Party
```
POST /api/parties/join
```
**Headers:** `Authorization: Bearer <token>`

**Request Body:**
```json
{
  "partyId": "party-id"
}
```

#### Leave Party
```
POST /api/parties/leave
```
**Headers:** `Authorization: Bearer <token>`

**Request Body:**
```json
{
  "partyId": "party-id"
}
```

#### Update Party Status
```
PUT /api/parties/:id/status
```
**Headers:** `Authorization: Bearer <token>`

**Request Body:**
```json
{
  "status": "confirmed"
}
```

#### Get User Applications
```
GET /api/parties/my/applications
```
**Headers:** `Authorization: Bearer <token>`

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": "application-id",
      "userId": "user-uid",
      "partyId": "party-id",
      "status": "confirmed",
      "appliedAt": "2024-01-01T00:00:00.000Z"
    }
  ],
  "message": "Applications retrieved successfully"
}
```

## Error Responses

All error responses follow this format:
```json
{
  "success": false,
  "error": "Error message"
}
```

### Common HTTP Status Codes
- `200` - Success
- `201` - Created
- `400` - Bad Request (validation error)
- `401` - Unauthorized (missing or invalid token)
- `403` - Forbidden (insufficient permissions)
- `404` - Not Found
- `500` - Internal Server Error

## Rate Limiting
- 100 requests per 15 minutes per IP address
- Exceeded requests return `429 Too Many Requests`

## Development Notes
- Phone number format: `+82-10-1234-5678`
- All timestamps are in ISO 8601 format
- JWT tokens expire after 7 days by default
- Development environment uses mock SMS verification (accepts any 6-digit code)
