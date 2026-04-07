import 'package:firebase_database/firebase_database.dart';
import '../models/poll_model.dart';
import '../models/vote_model.dart';
import '../models/user_model.dart';
import 'poll_code_service.dart';

class DatabaseService {
  final FirebaseDatabase _database = FirebaseDatabase.instance;

  // ==================== POLL CRUD OPERATIONS ====================

  // Create a new poll
  Future<PollModel> createPoll({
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
      // Generate unique poll code
      String pollCode;
      bool isUnique = false;
      
      do {
        pollCode = PollCodeService.generatePollCode();
        final existing = await getPollByCode(pollCode);
        isUnique = existing == null;
      } while (!isUnique);

      // Determine status
      String status = 'active';
      if (startDateTime != null && DateTime.now().isBefore(startDateTime)) {
        status = 'scheduled';
      }

      // Create poll reference
      final pollRef = _database.ref('polls').push();
      
      final poll = PollModel(
        pollId: pollRef.key!,
        pollCode: pollCode,
        creatorId: creatorId,
        creatorName: creatorName,
        title: title,
        options: options,
        maxVotes: maxVotes,
        expiryDateTime: expiryDateTime,
        voteThreshold: voteThreshold,
        allowMultipleVotes: allowMultipleVotes,
        createdAt: DateTime.now(),
        status: status,
        category: category,
        startDateTime: startDateTime,
        voters: [],
        votes: {},
      );

      await pollRef.set(poll.toMap());
      return poll;
    } catch (e) {
      throw 'Failed to create poll: ${e.toString()}';
    }
  }

  // Get poll by ID
  Future<PollModel?> getPollById(String pollId) async {
    try {
      final snapshot = await _database.ref('polls/$pollId').get();
      if (!snapshot.exists) return null;
      
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      data['pollId'] = pollId;
      return PollModel.fromMap(data);
    } catch (e) {
      throw 'Failed to get poll: ${e.toString()}';
    }
  }

  // Get poll by code
  Future<PollModel?> getPollByCode(String pollCode) async {
    try {
      final snapshot = await _database
          .ref('polls')
          .orderByChild('pollCode')
          .equalTo(pollCode.toUpperCase())
          .limitToFirst(1)
          .get();

      if (!snapshot.exists) return null;
      
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      final pollEntry = data.entries.first;
      final pollData = Map<String, dynamic>.from(pollEntry.value as Map);
      pollData['pollId'] = pollEntry.key;
      
      return PollModel.fromMap(pollData);
    } catch (e) {
      throw 'Failed to get poll: ${e.toString()}';
    }
  }

  // Get polls created by user
  Stream<List<PollModel>> getUserCreatedPolls(String userId) {
    return _database
        .ref('polls')
        .orderByChild('creatorId')
        .equalTo(userId)
        .onValue
        .map((event) {
      if (!event.snapshot.exists) return <PollModel>[];
      
      final data = Map<String, dynamic>.from(event.snapshot.value as Map);
      final polls = <PollModel>[];
      
      data.forEach((key, value) {
        final pollData = Map<String, dynamic>.from(value as Map);
        pollData['pollId'] = key;
        polls.add(PollModel.fromMap(pollData));
      });
      
      polls.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return polls;
    });
  }

  // Get active polls
  Stream<List<PollModel>> getActivePolls() {
    return _database
        .ref('polls')
        .orderByChild('status')
        .equalTo('active')
        .limitToLast(20)
        .onValue
        .map((event) {
      if (!event.snapshot.exists) return <PollModel>[];
      
      final data = Map<String, dynamic>.from(event.snapshot.value as Map);
      final polls = <PollModel>[];
      
      data.forEach((key, value) {
        final pollData = Map<String, dynamic>.from(value as Map);
        pollData['pollId'] = key;
        polls.add(PollModel.fromMap(pollData));
      });
      
      polls.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return polls;
    });
  }

  // Update poll status
  Future<void> updatePollStatus(String pollId, String status) async {
    try {
      await _database.ref('polls/$pollId').update({
        'status': status,
      });
    } catch (e) {
      throw 'Failed to update poll status';
    }
  }

  // Delete poll
  Future<void> deletePoll(String pollId) async {
    try {
      // Delete poll and all its votes
      await _database.ref('polls/$pollId').remove();
      await _database.ref('votes/$pollId').remove();
    } catch (e) {
      throw 'Failed to delete poll';
    }
  }

  // ==================== VOTING OPERATIONS ====================

  // Submit a vote
  Future<void> submitVote({
    required String pollId,
    required String userId,
    required String userName,
    required int optionIndex,
  }) async {
    try {
      final pollRef = _database.ref('polls/$pollId');
      final voteRef = _database.ref('votes/$pollId/$userId');

      // Get current poll data
      final pollSnapshot = await pollRef.get();
      if (!pollSnapshot.exists) {
        throw 'Poll not found';
      }

      final pollData = Map<String, dynamic>.from(pollSnapshot.value as Map);
      pollData['pollId'] = pollId;
      final poll = PollModel.fromMap(pollData);

      // Check if user already voted
      if (poll.hasUserVoted(userId) && !poll.allowMultipleVotes) {
        throw 'You have already voted on this poll';
      }

      // Check if poll is active
      if (!poll.isActive) {
        throw 'This poll is no longer active';
      }

      // Check if max votes reached
      if (poll.maxVotes != null && poll.totalVotes >= poll.maxVotes!) {
        throw 'Maximum votes reached for this poll';
      }

      // Create vote model
      final vote = VoteModel(
        voteId: userId,
        pollId: pollId,
        userId: userId,
        userName: userName,
        optionIndex: optionIndex,
        votedAt: DateTime.now(),
      );

      // Update vote
      await voteRef.set(vote.toMap());

      // Update poll - get fresh data to ensure we have latest votes
      final freshPollSnapshot = await pollRef.get();
      final freshPollData = Map<String, dynamic>.from(freshPollSnapshot.value as Map);
      freshPollData['pollId'] = pollId;
      final freshPoll = PollModel.fromMap(freshPollData);
      
      print('DEBUG: Current poll votes before update: ${freshPoll.votes}');
      print('DEBUG: Current poll voters before update: ${freshPoll.voters}');

      // Update poll
      final updatedVoters = List<String>.from(freshPoll.voters);
      if (!updatedVoters.contains(userId)) {
        updatedVoters.add(userId);
      }

      final updatedVotes = Map<String, int>.from(freshPoll.votes);
      final key = optionIndex.toString();
      updatedVotes[key] = (updatedVotes[key] ?? 0) + 1;
      
      print('DEBUG: Updated votes to save: $updatedVotes');
      print('DEBUG: Updated voters to save: $updatedVoters');

      await pollRef.update({
        'voters': updatedVoters,
        'votes': updatedVotes,
      });
    } catch (e) {
      throw e.toString();
    }
  }

  // Edit vote (within 5 minutes)
  Future<void> editVote({
    required String pollId,
    required String userId,
    required int newOptionIndex,
  }) async {
    try {
      final voteRef = _database.ref('votes/$pollId/$userId');
      final pollRef = _database.ref('polls/$pollId');

      // Get current vote
      final voteSnapshot = await voteRef.get();
      if (!voteSnapshot.exists) {
        throw 'Vote not found';
      }

      final voteData = Map<String, dynamic>.from(voteSnapshot.value as Map);
      final vote = VoteModel.fromMap(voteData);

      // Check if vote can be edited
      if (!vote.canEdit) {
        throw 'Vote edit window has expired';
      }

      // Get poll data
      final pollSnapshot = await pollRef.get();
      final pollData = Map<String, dynamic>.from(pollSnapshot.value as Map);
      pollData['pollId'] = pollId;
      final poll = PollModel.fromMap(pollData);

      final oldOptionIndex = vote.optionIndex;

      // Update vote
      await voteRef.update({
        'optionIndex': newOptionIndex,
      });

      // Update poll votes
      final updatedVotes = Map<String, int>.from(poll.votes);
      final oldKey = oldOptionIndex.toString();
      final newKey = newOptionIndex.toString();
      
      updatedVotes[oldKey] = (updatedVotes[oldKey] ?? 1) - 1;
      if (updatedVotes[oldKey]! <= 0) {
        updatedVotes.remove(oldKey);
      }
      updatedVotes[newKey] = (updatedVotes[newKey] ?? 0) + 1;

      await pollRef.update({'votes': updatedVotes});
    } catch (e) {
      throw e.toString();
    }
  }

  // Remove vote
  Future<void> removeVote({
    required String pollId,
    required String userId,
  }) async {
    try {
      final voteRef = _database.ref('votes/$pollId/$userId');
      final pollRef = _database.ref('polls/$pollId');

      // Get vote data
      final voteSnapshot = await voteRef.get();
      if (!voteSnapshot.exists) {
        throw 'Vote not found';
      }

      final voteData = Map<String, dynamic>.from(voteSnapshot.value as Map);
      final vote = VoteModel.fromMap(voteData);

      // Get poll data
      final pollSnapshot = await pollRef.get();
      final pollData = Map<String, dynamic>.from(pollSnapshot.value as Map);
      pollData['pollId'] = pollId;
      final poll = PollModel.fromMap(pollData);

      // Remove vote
      await voteRef.remove();

      // Update poll
      final updatedVoters = List<String>.from(poll.voters);
      updatedVoters.remove(userId);

      final updatedVotes = Map<String, int>.from(poll.votes);
      final key = vote.optionIndex.toString();
      updatedVotes[key] = (updatedVotes[key] ?? 1) - 1;
      if (updatedVotes[key]! <= 0) {
        updatedVotes.remove(key);
      }

      await pollRef.update({
        'voters': updatedVoters,
        'votes': updatedVotes,
      });
    } catch (e) {
      throw 'Failed to remove vote';
    }
  }

  // Get user's vote for a poll
  Future<VoteModel?> getUserVote(String pollId, String userId) async {
    try {
      final snapshot = await _database.ref('votes/$pollId/$userId').get();
      if (!snapshot.exists) return null;
      
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      return VoteModel.fromMap(data);
    } catch (e) {
      return null;
    }
  }

  // Get all votes for a poll
  Future<List<VoteModel>> getPollVotes(String pollId) async {
    try {
      final snapshot = await _database.ref('votes/$pollId').get();
      if (!snapshot.exists) return [];
      
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      final votes = <VoteModel>[];
      
      data.forEach((key, value) {
        final voteData = Map<String, dynamic>.from(value as Map);
        votes.add(VoteModel.fromMap(voteData));
      });
      
      return votes;
    } catch (e) {
      return [];
    }
  }

  // Get polls user has voted in
  Stream<List<PollModel>> getUserParticipatedPolls(String userId) async* {
    try {
      // Get all polls
      final pollsSnapshot = await _database.ref('polls').get();
      if (!pollsSnapshot.exists) {
        yield [];
        return;
      }

      final pollsData = Map<String, dynamic>.from(pollsSnapshot.value as Map);
      final participatedPolls = <PollModel>[];

      for (var entry in pollsData.entries) {
        final pollData = Map<String, dynamic>.from(entry.value as Map);
        pollData['pollId'] = entry.key;
        final poll = PollModel.fromMap(pollData);
        
        if (poll.hasUserVoted(userId)) {
          participatedPolls.add(poll);
        }
      }

      participatedPolls.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      yield participatedPolls;
    } catch (e) {
      yield [];
    }
  }

  // ==================== USER OPERATIONS ====================

  // Create or update user
  Future<void> saveUser(UserModel user) async {
    try {
      await _database.ref('users/${user.userId}').set(user.toMap());
    } catch (e) {
      throw 'Failed to save user data';
    }
  }

  // Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      final snapshot = await _database.ref('users/$userId').get();
      if (!snapshot.exists) return null;
      
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      return UserModel.fromMap(data);
    } catch (e) {
      return null;
    }
  }

  // Update user data
  Future<void> updateUser(String userId, Map<String, dynamic> updates) async {
    try {
      await _database.ref('users/$userId').update(updates);
    } catch (e) {
      throw 'Failed to update user data';
    }
  }

  // Delete user data
  Future<void> deleteUser(String userId) async {
    try {
      await _database.ref('users/$userId').remove();
    } catch (e) {
      throw 'Failed to delete user data';
    }
  }

  // Get poll stream
  Stream<PollModel?> getPollStream(String pollId) {
    return _database.ref('polls/$pollId').onValue.map((event) {
      if (!event.snapshot.exists) return null;
      
      final data = Map<String, dynamic>.from(event.snapshot.value as Map);
      data['pollId'] = pollId;
      return PollModel.fromMap(data);
    });
  }

  // Get poll voters stream
  Stream<List<VoteModel>> getPollVoters(String pollId) {
    return _database.ref('votes/$pollId').onValue.map((event) {
      if (!event.snapshot.exists) return [];
      
      final data = Map<String, dynamic>.from(event.snapshot.value as Map);
      final votes = <VoteModel>[];
      
      data.forEach((key, value) {
        final voteData = Map<String, dynamic>.from(value as Map);
        votes.add(VoteModel.fromMap(voteData));
      });
      
      return votes;
    });
  }
}
