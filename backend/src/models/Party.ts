export interface Party {
  id?: string;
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
  createdAt?: Date;
  updatedAt?: Date;
}

export interface CreatePartyRequest {
  departureTime: string; // ISO string
  minParticipants: number;
  maxParticipants: number;
  course: string;
  meetingLocation: string;
  identificationInfo: string;
  kakaoChatUrl: string;
}

export interface UpdatePartyRequest {
  departureTime?: string;
  minParticipants?: number;
  maxParticipants?: number;
  course?: string;
  meetingLocation?: string;
  identificationInfo?: string;
  kakaoChatUrl?: string;
  status?: Party['status'];
}

export interface JoinPartyRequest {
  partyId: string;
}

export interface LeavePartyRequest {
  partyId: string;
}
