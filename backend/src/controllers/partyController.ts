import { Request, Response } from 'express';
import Joi from 'joi';
import { PartyService } from '../services/partyService';
import { sendSuccess, sendError, sendPaginatedResponse } from '../utils/response';
import { AuthenticatedRequest } from '../middleware/auth';

const partyService = new PartyService();

// Validation schemas
const createPartySchema = Joi.object({
  departureTime: Joi.date().iso().required(),
  minParticipants: Joi.number().integer().min(2).max(4).required(),
  maxParticipants: Joi.number().integer().min(2).max(4).required(),
  course: Joi.string().valid('기흥역 → 명지대', '명지대 → 기흥역').required(),
  meetingLocation: Joi.string().required(),
  identificationInfo: Joi.string().required(),
  kakaoChatUrl: Joi.string().uri().required(),
});

const searchPartiesSchema = Joi.object({
  departureTime: Joi.date().iso().optional(),
  course: Joi.string().valid('기흥역 → 명지대', '명지대 → 기흥역').optional(),
  status: Joi.string().valid('recruiting', 'confirmed', 'departed', 'cancelled', 'expired').optional(),
  limit: Joi.number().integer().min(1).max(50).default(20),
  offset: Joi.number().integer().min(0).default(0),
});

const joinPartySchema = Joi.object({
  partyId: Joi.string().required(),
});

const updatePartyStatusSchema = Joi.object({
  status: Joi.string().valid('confirmed', 'departed', 'cancelled').required(),
});

export class PartyController {
  async createParty(req: AuthenticatedRequest, res: Response): Promise<void> {
    try {
      const { uid } = req.user!;
      const partyData = req.body;

      const party = await partyService.createParty(uid, partyData);
      sendSuccess(res, party, 'Party created successfully', 201);
    } catch (error) {
      sendError(res, error instanceof Error ? error.message : 'Failed to create party');
    }
  }

  async getParties(req: Request, res: Response): Promise<void> {
    try {
      const searchParams = req.query;
      const parties = await partyService.getParties(searchParams as any);
      
      // For now, we'll return all parties without pagination
      // In a real implementation, you'd implement proper pagination
      sendSuccess(res, parties, 'Parties retrieved successfully');
    } catch (error) {
      sendError(res, error instanceof Error ? error.message : 'Failed to get parties');
    }
  }

  async getPartyById(req: Request, res: Response): Promise<void> {
    try {
      const { id } = req.params;
      const party = await partyService.getPartyById(id);
      
      if (!party) {
        sendError(res, 'Party not found', 404);
        return;
      }

      sendSuccess(res, party, 'Party retrieved successfully');
    } catch (error) {
      sendError(res, error instanceof Error ? error.message : 'Failed to get party');
    }
  }

  async joinParty(req: AuthenticatedRequest, res: Response): Promise<void> {
    try {
      const { uid } = req.user!;
      const { partyId } = req.body;

      const result = await partyService.joinParty(uid, partyId);
      sendSuccess(res, result, result.message);
    } catch (error) {
      sendError(res, error instanceof Error ? error.message : 'Failed to join party');
    }
  }

  async leaveParty(req: AuthenticatedRequest, res: Response): Promise<void> {
    try {
      const { uid } = req.user!;
      const { partyId } = req.body;

      const result = await partyService.leaveParty(uid, partyId);
      sendSuccess(res, result, result.message);
    } catch (error) {
      sendError(res, error instanceof Error ? error.message : 'Failed to leave party');
    }
  }

  async updatePartyStatus(req: AuthenticatedRequest, res: Response): Promise<void> {
    try {
      const { uid } = req.user!;
      const { id } = req.params;
      const { status } = req.body;

      const result = await partyService.updatePartyStatus(id, status, uid);
      sendSuccess(res, result, result.message);
    } catch (error) {
      sendError(res, error instanceof Error ? error.message : 'Failed to update party status');
    }
  }

  async getUserApplications(req: AuthenticatedRequest, res: Response): Promise<void> {
    try {
      const { uid } = req.user!;
      const applications = await partyService.getUserApplications(uid);
      
      sendSuccess(res, applications, 'Applications retrieved successfully');
    } catch (error) {
      sendError(res, error instanceof Error ? error.message : 'Failed to get applications');
    }
  }
}

export const partyController = new PartyController();

// Validation middleware
export const validateCreateParty = (req: Request, res: Response, next: any) => {
  const { error } = createPartySchema.validate(req.body);
  if (error) {
    return sendError(res, error.details[0].message, 400);
  }
  next();
};

export const validateSearchParties = (req: Request, res: Response, next: any) => {
  const { error } = searchPartiesSchema.validate(req.query);
  if (error) {
    return sendError(res, error.details[0].message, 400);
  }
  next();
};

export const validateJoinParty = (req: Request, res: Response, next: any) => {
  const { error } = joinPartySchema.validate(req.body);
  if (error) {
    return sendError(res, error.details[0].message, 400);
  }
  next();
};

export const validateUpdatePartyStatus = (req: Request, res: Response, next: any) => {
  const { error } = updatePartyStatusSchema.validate(req.body);
  if (error) {
    return sendError(res, error.details[0].message, 400);
  }
  next();
};
