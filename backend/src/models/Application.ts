export interface Application {
  id?: string;
  userId: string;
  partyId: string;
  status: 'pending' | 'confirmed' | 'cancelled';
  appliedAt?: Date;
}

export interface SearchCondition {
  id?: string;
  userId: string;
  name: string;
  departureTime?: Date;
  course: string;
  minParticipants?: number;
  maxParticipants?: number;
  isFavorite: boolean;
  createdAt?: Date;
}

export interface CreateSearchConditionRequest {
  name: string;
  departureTime?: string;
  course: string;
  minParticipants?: number;
  maxParticipants?: number;
  isFavorite: boolean;
}

export interface PartySearchRequest {
  departureTime?: string;
  course?: string;
  minParticipants?: number;
  maxParticipants?: number;
  status?: string;
  limit?: number;
  offset?: number;
}
