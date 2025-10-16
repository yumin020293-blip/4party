import { Router } from 'express';
import { 
  partyController, 
  validateCreateParty, 
  validateSearchParties,
  validateJoinParty,
  validateUpdatePartyStatus
} from '../controllers/partyController';
import { authenticateToken, optionalAuth } from '../middleware/auth';

const router = Router();

// Public routes
router.get('/', optionalAuth, validateSearchParties, partyController.getParties);
router.get('/:id', optionalAuth, partyController.getPartyById);

// Protected routes (프로젝트 초기 단계용 - 인증 비활성화)
router.post('/', optionalAuth, validateCreateParty, partyController.createParty);
router.post('/join', authenticateToken, validateJoinParty, partyController.joinParty);
router.post('/leave', authenticateToken, validateJoinParty, partyController.leaveParty);
router.put('/:id/status', authenticateToken, validateUpdatePartyStatus, partyController.updatePartyStatus);
router.get('/my/applications', authenticateToken, partyController.getUserApplications);

export default router;
