import 'package:flutter/foundation.dart';
import '../models/poll_model.dart';
import '../models/vote_model.dart';
import '../services/database_service.dart';

class PollProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  
  PollModel? _currentPoll;
  List<PollModel> _userPolls = [];
  List<PollModel> _participatedPolls = [];
  String? _error;
  bool _isLoading = false;

  // Getters
  PollModel? get currentPoll => _currentPoll;
  List<PollModel> get userPolls => _userPolls;
  List<PollModel> get participatedPolls => _participatedPolls;
  String? get error => _error;
  bool get isLoading => _isLoading;

  // Create poll
  Future<PollModel?> createPoll({
    required String creatorId,
    required String creatorName,
    required String title,
    required List<String> options,
    int? maxVotes,
    required DateTime expiryDateTime,
    int voteThreshold = 2,
    bool allowMultipleVotes = false,
    String category = 'Personal',
    DateTime? startDateTime,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final poll = await _databaseService.createPoll(
        creatorId: creatorId,
        creatorName: creatorName,
        title: title,
        options: options,
        maxVotes: maxVotes,
        expiryDateTime: expiryDateTime,
        voteThreshold: voteThreshold,
        allowMultipleVotes: allowMultipleVotes,
        category: category,
        startDateTime: startDateTime,
      );

      _currentPoll = poll;
      _isLoading = false;
      notifyListeners();
      return poll;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Get poll by code
  Future<PollModel?> getPollByCode(String pollCode) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final poll = await _databaseService.getPollByCode(pollCode);
      
      if (poll == null) {
        _error = 'Poll not found. Please check the code.';
      } else if (poll.isExpired) {
        _error = 'This poll has expired.';
      } else {
        _currentPoll = poll;
      }

      _isLoading = false;
      notifyListeners();
      return poll;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Get poll by ID
  Future<PollModel?> getPollById(String pollId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final poll = await _databaseService.getPollById(pollId);
      
      if (poll == null) {
        _error = 'Poll not found.';
      } else {
        _currentPoll = poll;
      }

      _isLoading = false;
      notifyListeners();
      return poll;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Submit vote
  Future<bool> submitVote({
    required String pollId,
    required String userId,
    required String userName,
    required int optionIndex,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _databaseService.submitVote(
        pollId: pollId,
        userId: userId,
        userName: userName,
        optionIndex: optionIndex,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Edit vote
  Future<bool> editVote({
    required String pollId,
    required String userId,
    required int newOptionIndex,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _databaseService.editVote(
        pollId: pollId,
        userId: userId,
        newOptionIndex: newOptionIndex,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Remove vote (creator only)
  Future<bool> removeVote(String pollId, String userId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _databaseService.removeVote(pollId: pollId, userId: userId);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Close poll
  Future<bool> closePoll(String pollId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _databaseService.updatePollStatus(pollId, 'closed');

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Delete poll
  Future<bool> deletePoll(String pollId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _databaseService.deletePoll(pollId);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Get user's vote
  Future<VoteModel?> getUserVote(String pollId, String userId) async {
    try {
      return await _databaseService.getUserVote(pollId, userId);
    } catch (e) {
      return null;
    }
  }

  // Set current poll
  void setCurrentPoll(PollModel? poll) {
    _currentPoll = poll;
    notifyListeners();
  }

  // Clear current poll
  void clearCurrentPoll() {
    _currentPoll = null;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Listen to user created polls
  Stream<List<PollModel>> getUserCreatedPolls(String userId) {
    return _databaseService.getUserCreatedPolls(userId);
  }

  // Listen to user participated polls
  Stream<List<PollModel>> getUserParticipatedPolls(String userId) {
    return _databaseService.getUserParticipatedPolls(userId);
  }

  // Listen to poll updates
  Stream<PollModel?> getPollStream(String pollId) {
    return _databaseService.getPollStream(pollId);
  }

  // Listen to poll voters
  Stream<List<VoteModel>> getPollVoters(String pollId) {
    return _databaseService.getPollVoters(pollId);
  }

  // Listen to active polls
  Stream<List<PollModel>> getActivePolls() {
    return _databaseService.getActivePolls();
  }
}
