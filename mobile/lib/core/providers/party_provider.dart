import 'package:flutter/foundation.dart';
import '../models/party_model.dart';
import '../models/application_model.dart';
import '../services/party_service.dart';

class PartyProvider extends ChangeNotifier {
  final PartyService _partyService = PartyService();
  
  List<Party> _parties = [];
  List<Application> _applications = [];
  Party? _selectedParty;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Party> get parties => _parties;
  List<Application> get applications => _applications;
  Party? get selectedParty => _selectedParty;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Filtered parties getters
  List<Party> get recruitingParties => _parties.where((p) => p.isRecruiting).toList();
  List<Party> get confirmedParties => _parties.where((p) => p.isConfirmed).toList();
  List<Party> get myParties {
    // Assuming we have user ID from auth provider
    return _parties.where((p) => _applications.any((a) => a.partyId == p.id && a.isConfirmed)).toList();
  }

  Future<void> loadParties({
    String? departureTime,
    String? course,
    String? status,
    int? limit,
    int? offset,
  }) async {
    _setLoading(true);
    _clearError();
    
    try {
      final parties = await _partyService.getParties(
        departureTime: departureTime,
        course: course,
        status: status,
        limit: limit,
        offset: offset,
      );
      
      _parties = parties;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadPartyById(String partyId) async {
    _setLoading(true);
    _clearError();
    
    try {
      final party = await _partyService.getPartyById(partyId);
      _selectedParty = party;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> createParty({
    required DateTime departureTime,
    required int minParticipants,
    required int maxParticipants,
    required String course,
    required String meetingLocation,
    required String identificationInfo,
    required String kakaoChatUrl,
  }) async {
    _setLoading(true);
    _clearError();
    
    try {
      final newParty = await _partyService.createParty(
        departureTime: departureTime,
        minParticipants: minParticipants,
        maxParticipants: maxParticipants,
        course: course,
        meetingLocation: meetingLocation,
        identificationInfo: identificationInfo,
        kakaoChatUrl: kakaoChatUrl,
      );
      
      _parties.insert(0, newParty);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> joinParty(String partyId) async {
    _setLoading(true);
    _clearError();
    
    try {
      final success = await _partyService.joinParty(partyId);
      
      if (success) {
        // Refresh parties to get updated participant list
        await loadParties();
        // Refresh applications
        await loadUserApplications();
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> leaveParty(String partyId) async {
    _setLoading(true);
    _clearError();
    
    try {
      final success = await _partyService.leaveParty(partyId);
      
      if (success) {
        // Refresh parties to get updated participant list
        await loadParties();
        // Refresh applications
        await loadUserApplications();
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updatePartyStatus(String partyId, String status) async {
    _setLoading(true);
    _clearError();
    
    try {
      final success = await _partyService.updatePartyStatus(partyId, status);
      
      if (success) {
        // Update local party data
        final index = _parties.indexWhere((p) => p.id == partyId);
        if (index != -1) {
          _parties[index] = _parties[index].copyWith(status: status);
          notifyListeners();
        }
        
        // Update selected party if it's the same
        if (_selectedParty?.id == partyId) {
          _selectedParty = _selectedParty!.copyWith(status: status);
          notifyListeners();
        }
        
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadUserApplications() async {
    _setLoading(true);
    _clearError();
    
    try {
      final applications = await _partyService.getUserApplications();
      _applications = applications;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  void clearSelectedParty() {
    _selectedParty = null;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _clearError();
  }
}
