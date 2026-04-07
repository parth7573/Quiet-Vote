class PollModel {
  final String pollId;
  final String pollCode;
  final String creatorId;
  final String title;
  final List<String> options;
  final int? maxVotes;
  final DateTime expiryDateTime;
  final int voteThreshold;
  final bool allowMultipleVotes;
  final DateTime createdAt;
  final String status; // active, closed, expired, scheduled
  final String category;
  final List<String> voters; // List of userIds who voted
  final Map<String, int> votes; // Map of optionIndex -> voteCount
  final DateTime? startDateTime; // For scheduled polls
  final String? creatorName; // Optional: to display creator name

  PollModel({
    required this.pollId,
    required this.pollCode,
    required this.creatorId,
    required this.title,
    required this.options,
    this.maxVotes,
    required this.expiryDateTime,
    this.voteThreshold = 2,
    this.allowMultipleVotes = false,
    required this.createdAt,
    this.status = 'active',
    this.category = 'Personal',
    this.voters = const [],
    this.votes = const {},
    this.startDateTime,
    this.creatorName,
  });

  // Convert PollModel to Map for Database
  Map<String, dynamic> toMap() {
    return {
      'pollId': pollId,
      'pollCode': pollCode,
      'creatorId': creatorId,
      'title': title,
      'options': options,
      'maxVotes': maxVotes,
      'expiryDateTime': expiryDateTime.millisecondsSinceEpoch,
      'voteThreshold': voteThreshold,
      'allowMultipleVotes': allowMultipleVotes,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'status': status,
      'category': category,
      'voters': voters,
      'votes': votes,
      'startDateTime': startDateTime?.millisecondsSinceEpoch,
      'creatorName': creatorName,
    };
  }

  // Create PollModel from Map
  factory PollModel.fromMap(Map<String, dynamic> map) {
    return PollModel(
      pollId: map['pollId'] ?? '',
      pollCode: map['pollCode'] ?? '',
      creatorId: map['creatorId'] ?? '',
      title: map['title'] ?? '',
      options: List<String>.from(map['options'] ?? []),
      maxVotes: map['maxVotes'],
      expiryDateTime: DateTime.fromMillisecondsSinceEpoch(map['expiryDateTime'] ?? 0),
      voteThreshold: map['voteThreshold'] ?? 2,
      allowMultipleVotes: map['allowMultipleVotes'] ?? false,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      status: map['status'] ?? 'active',
      category: map['category'] ?? 'Personal',
      voters: List<String>.from(map['voters'] ?? []),
      votes: _parseVotes(map['votes']),
      startDateTime: map['startDateTime'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['startDateTime'])
          : null,
      creatorName: map['creatorName'],
    );
  }

  // CopyWith method for immutability
  PollModel copyWith({
    String? pollId,
    String? pollCode,
    String? creatorId,
    String? title,
    List<String>? options,
    int? maxVotes,
    DateTime? expiryDateTime,
    int? voteThreshold,
    bool? allowMultipleVotes,
    DateTime? createdAt,
    String? status,
    String? category,
    List<String>? voters,
    Map<String, int>? votes,
    DateTime? startDateTime,
    String? creatorName,
  }) {
    return PollModel(
      pollId: pollId ?? this.pollId,
      pollCode: pollCode ?? this.pollCode,
      creatorId: creatorId ?? this.creatorId,
      title: title ?? this.title,
      options: options ?? this.options,
      maxVotes: maxVotes ?? this.maxVotes,
      expiryDateTime: expiryDateTime ?? this.expiryDateTime,
      voteThreshold: voteThreshold ?? this.voteThreshold,
      allowMultipleVotes: allowMultipleVotes ?? this.allowMultipleVotes,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      category: category ?? this.category,
      voters: voters ?? this.voters,
      votes: votes ?? this.votes,
      startDateTime: startDateTime ?? this.startDateTime,
      creatorName: creatorName ?? this.creatorName,
    );
  }

  // Get total vote count
  int get totalVotes {
    return votes.values.fold(0, (sum, count) => sum + count);
  }

  // Check if poll is expired
  bool get isExpired {
    return DateTime.now().isAfter(expiryDateTime);
  }

  // Check if poll is active
  bool get isActive {
    if (startDateTime != null && DateTime.now().isBefore(startDateTime!)) {
      return false; // Scheduled poll not started yet
    }
    return status == 'active' && !isExpired;
  }

  // Check if user has voted
  bool hasUserVoted(String userId) {
    return voters.contains(userId);
  }

  // Check if results should be visible
  bool get shouldShowResults {
    return totalVotes >= voteThreshold;
  }

  // Get remaining votes needed to show results
  int get votesNeededForResults {
    return voteThreshold - totalVotes;
  }

  // Helper method to safely parse votes from Firebase
  static Map<String, int> _parseVotes(dynamic votesData) {
    if (votesData == null) {
      print('DEBUG: votesData is null');
      return {};
    }
    
    print('DEBUG: votesData type: ${votesData.runtimeType}, value: $votesData');
    
    final Map<String, int> result = {};
    if (votesData is Map) {
      votesData.forEach((key, value) {
        final stringKey = key.toString();
        int intValue = 0;
        
        if (value is int) {
          intValue = value;
        } else if (value is double) {
          intValue = value.toInt();
        } else if (value is String) {
          intValue = int.tryParse(value) ?? 0;
        } else {
          print('DEBUG: Unknown vote value type: ${value.runtimeType}, value: $value');
          intValue = 0;
        }
        
        print('DEBUG: Parsed vote - key: $stringKey, value: $intValue');
        result[stringKey] = intValue;
      });
    } else {
      print('DEBUG: votesData is not a Map, it is: ${votesData.runtimeType}');
    }
    
    print('DEBUG: Final parsed votes: $result');
    return result;
  }

  @override
  String toString() {
    return 'PollModel(pollId: $pollId, pollCode: $pollCode, title: $title, status: $status)';
  }
}
