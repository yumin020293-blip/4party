import { admin } from '../config/firebase';
import { Party, CreatePartyRequest, PartySearchRequest, Application } from '../models';

// 프로젝트 초기 단계용 임시 메모리 저장소
const tempParties: Party[] = [];
const tempApplications: Application[] = [];

export class PartyService {
  async createParty(creatorId: string, partyData: CreatePartyRequest): Promise<Party> {
    try {
      // 프로젝트 초기 단계: Firebase 없이 메모리 저장소 사용
      if (!admin.apps.length) {
        console.log('⚠️  Firebase가 비활성화되어 있습니다. 메모리 저장소를 사용합니다.');
        
        const party: Party = {
          id: 'temp_party_' + Date.now(),
          creatorId,
          departureTime: new Date(partyData.departureTime),
          minParticipants: partyData.minParticipants,
          maxParticipants: partyData.maxParticipants,
          currentParticipants: [creatorId],
          course: partyData.course,
          meetingLocation: partyData.meetingLocation,
          identificationInfo: partyData.identificationInfo,
          kakaoChatUrl: partyData.kakaoChatUrl,
          status: 'recruiting',
          createdAt: new Date(),
          updatedAt: new Date(),
        };

        tempParties.push(party);
        console.log('✅ 임시 파티 생성됨:', party.id);
        
        return party;
      }

      const party: Omit<Party, 'id'> = {
        creatorId,
        departureTime: new Date(partyData.departureTime),
        minParticipants: partyData.minParticipants,
        maxParticipants: partyData.maxParticipants,
        currentParticipants: [creatorId],
        course: partyData.course,
        meetingLocation: partyData.meetingLocation,
        identificationInfo: partyData.identificationInfo,
        kakaoChatUrl: partyData.kakaoChatUrl,
        status: 'recruiting',
        createdAt: new Date(),
        updatedAt: new Date(),
      };

      const docRef = await admin.firestore().collection('parties').add(party);
      
      return {
        id: docRef.id,
        ...party,
      };
    } catch (error) {
      console.error('Create party error:', error);
      throw new Error('Failed to create party');
    }
  }

  async getParties(searchParams?: PartySearchRequest): Promise<Party[]> {
    try {
      // 프로젝트 초기 단계: Firebase 없이 메모리 저장소 사용
      if (!admin.apps.length) {
        console.log('⚠️  Firebase가 비활성화되어 있습니다. 메모리 저장소에서 파티를 조회합니다.');
        
        let filteredParties = [...tempParties];
        
        // Apply filters
        if (searchParams?.status) {
          filteredParties = filteredParties.filter(party => party.status === searchParams.status);
        }

        if (searchParams?.course) {
          filteredParties = filteredParties.filter(party => party.course === searchParams.course);
        }

        if (searchParams?.departureTime) {
          const departureDate = new Date(searchParams.departureTime);
          const startOfDay = new Date(departureDate.setHours(0, 0, 0, 0));
          const endOfDay = new Date(departureDate.setHours(23, 59, 59, 999));
          filteredParties = filteredParties.filter(party => 
            party.departureTime >= startOfDay && party.departureTime <= endOfDay
          );
        }

        // Sort by departure time
        filteredParties.sort((a, b) => a.departureTime.getTime() - b.departureTime.getTime());
        
        // Apply limit
        const limit = searchParams?.limit || 20;
        return filteredParties.slice(0, limit);
      }

      let query = admin.firestore().collection('parties').orderBy('departureTime', 'asc');

      // Apply filters
      if (searchParams?.status) {
        query = query.where('status', '==', searchParams.status);
      }

      if (searchParams?.course) {
        query = query.where('course', '==', searchParams.course);
      }

      if (searchParams?.departureTime) {
        const departureDate = new Date(searchParams.departureTime);
        const startOfDay = new Date(departureDate.setHours(0, 0, 0, 0));
        const endOfDay = new Date(departureDate.setHours(23, 59, 59, 999));
        
        query = query.where('departureTime', '>=', startOfDay)
                    .where('departureTime', '<=', endOfDay);
      }

      // Apply pagination
      const limit = searchParams?.limit || 20;
      const offset = searchParams?.offset || 0;
      
      if (offset > 0) {
        const offsetSnapshot = await admin.firestore()
          .collection('parties')
          .orderBy('departureTime', 'asc')
          .limit(offset)
          .get();
        
        if (!offsetSnapshot.empty) {
          const lastDoc = offsetSnapshot.docs[offsetSnapshot.docs.length - 1];
          query = query.startAfter(lastDoc);
        }
      }

      query = query.limit(limit);

      const snapshot = await query.get();
      const parties: Party[] = [];

      snapshot.forEach(doc => {
        const data = doc.data() as Omit<Party, 'id'>;
        parties.push({
          id: doc.id,
          ...data,
        });
      });

      return parties;
    } catch (error) {
      console.error('Get parties error:', error);
      throw new Error('Failed to get parties');
    }
  }

  async getPartyById(partyId: string): Promise<Party | null> {
    try {
      const doc = await admin.firestore().collection('parties').doc(partyId).get();
      
      if (!doc.exists) {
        return null;
      }

      const data = doc.data() as Omit<Party, 'id'>;
      return {
        id: doc.id,
        ...data,
      };
    } catch (error) {
      console.error('Get party error:', error);
      throw new Error('Failed to get party');
    }
  }

  async joinParty(userId: string, partyId: string): Promise<{ success: boolean; message: string }> {
    try {
      // 프로젝트 초기 단계: Firebase 없이 메모리 저장소 사용
      if (!admin.apps.length) {
        console.log('⚠️  Firebase가 비활성화되어 있습니다. 메모리 저장소를 사용합니다.');
        
        const party = tempParties.find(p => p.id === partyId);
        
        if (!party) {
          throw new Error('Party not found');
        }
        
        if (party.status !== 'recruiting') {
          throw new Error('Party is not accepting new members');
        }

        if (party.currentParticipants.includes(userId)) {
          throw new Error('User already joined this party');
        }

        if (party.currentParticipants.length >= party.maxParticipants) {
          throw new Error('Party is full');
        }

        // Add user to party
        party.currentParticipants.push(userId);
        party.status = party.currentParticipants.length >= party.minParticipants ? 'confirmed' : 'recruiting';
        party.updatedAt = new Date();

        // Create application record
        const application: Application = {
          id: 'temp_app_' + Date.now(),
          userId,
          partyId,
          status: 'confirmed',
          appliedAt: new Date(),
        };
        tempApplications.push(application);

        console.log('✅ 사용자가 파티에 참여했습니다:', userId, partyId);
        
        return {
          success: true,
          message: 'Successfully joined party'
        };
      }

      const partyRef = admin.firestore().collection('parties').doc(partyId);
      
      return await admin.firestore().runTransaction(async (transaction) => {
        const partyDoc = await transaction.get(partyRef);
        
        if (!partyDoc.exists) {
          throw new Error('Party not found');
        }

        const party = partyDoc.data() as Party;
        
        if (party.status !== 'recruiting') {
          throw new Error('Party is not accepting new members');
        }

        if (party.currentParticipants.includes(userId)) {
          throw new Error('User already joined this party');
        }

        if (party.currentParticipants.length >= party.maxParticipants) {
          throw new Error('Party is full');
        }

        // Add user to party
        const updatedParticipants = [...party.currentParticipants, userId];
        transaction.update(partyRef, {
          currentParticipants: updatedParticipants,
          status: updatedParticipants.length >= party.minParticipants ? 'confirmed' : 'recruiting',
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });

        // Create application record
        const applicationRef = admin.firestore().collection('applications').doc();
        transaction.set(applicationRef, {
          userId,
          partyId,
          status: 'confirmed',
          appliedAt: admin.firestore.FieldValue.serverTimestamp(),
        });

        return {
          success: true,
          message: 'Successfully joined party'
        };
      });
    } catch (error) {
      console.error('Join party error:', error);
      throw new Error(error instanceof Error ? error.message : 'Failed to join party');
    }
  }

  async leaveParty(userId: string, partyId: string): Promise<{ success: boolean; message: string }> {
    try {
      const partyRef = admin.firestore().collection('parties').doc(partyId);
      
      return await admin.firestore().runTransaction(async (transaction) => {
        const partyDoc = await transaction.get(partyRef);
        
        if (!partyDoc.exists) {
          throw new Error('Party not found');
        }

        const party = partyDoc.data() as Party;
        
        if (!party.currentParticipants.includes(userId)) {
          throw new Error('User is not a member of this party');
        }

        // Remove user from party
        const updatedParticipants = party.currentParticipants.filter(id => id !== userId);
        transaction.update(partyRef, {
          currentParticipants: updatedParticipants,
          status: updatedParticipants.length >= party.minParticipants ? 'confirmed' : 'recruiting',
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });

        // Update application status
        const applicationQuery = admin.firestore()
          .collection('applications')
          .where('userId', '==', userId)
          .where('partyId', '==', partyId);
        
        const applicationSnapshot = await transaction.get(applicationQuery);
        applicationSnapshot.forEach(doc => {
          transaction.update(doc.ref, {
            status: 'cancelled',
          });
        });

        return {
          success: true,
          message: 'Successfully left party'
        };
      });
    } catch (error) {
      console.error('Leave party error:', error);
      throw new Error(error instanceof Error ? error.message : 'Failed to leave party');
    }
  }

  async updatePartyStatus(partyId: string, status: Party['status'], userId: string): Promise<{ success: boolean; message: string }> {
    try {
      const partyRef = admin.firestore().collection('parties').doc(partyId);
      
      return await admin.firestore().runTransaction(async (transaction) => {
        const partyDoc = await transaction.get(partyRef);
        
        if (!partyDoc.exists) {
          throw new Error('Party not found');
        }

        const party = partyDoc.data() as Party;
        
        if (party.creatorId !== userId) {
          throw new Error('Only party creator can update party status');
        }

        transaction.update(partyRef, {
          status,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });

        return {
          success: true,
          message: `Party status updated to ${status}`
        };
      });
    } catch (error) {
      console.error('Update party status error:', error);
      throw new Error(error instanceof Error ? error.message : 'Failed to update party status');
    }
  }

  async getUserApplications(userId: string): Promise<Application[]> {
    try {
      const snapshot = await admin.firestore()
        .collection('applications')
        .where('userId', '==', userId)
        .orderBy('appliedAt', 'desc')
        .get();

      const applications: Application[] = [];
      
      snapshot.forEach(doc => {
        const data = doc.data() as Omit<Application, 'id'>;
        applications.push({
          id: doc.id,
          ...data,
        });
      });

      return applications;
    } catch (error) {
      console.error('Get user applications error:', error);
      throw new Error('Failed to get user applications');
    }
  }
}
