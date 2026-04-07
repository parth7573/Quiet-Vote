class VoteModel {
  final String voteId;
  final String pollId;
  final String userId;
  final String userName; // To display in creator's view
  final int optionIndex; // Which option was selected
  final DateTime votedAt;
  final DateTime? lastEditedAt; // For vote edit window feature

  VoteModel({
    required this.voteId,
    required this.pollId,
    required this.userId,
    required this.userName,
    required this.optionIndex,
    required this.votedAt,
    this.lastEditedAt,
  });

  // Convert VoteModel to Map for Database
  Map<String, dynamic> toMap() {
    return {
      'voteId': voteId,
      'pollId': pollId,
      'userId': userId,
      'userName': userName,
      'optionIndex': optionIndex,
      'votedAt': votedAt.millisecondsSinceEpoch,
      'lastEditedAt': lastEditedAt?.millisecondsSinceEpoch,
    };
  }

  // Create VoteModel from Map
  factory VoteModel.fromMap(Map<String, dynamic> map) {
    return VoteModel(
      voteId: map['voteId'] ?? '',
      pollId: map['pollId'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      optionIndex: map['optionIndex'] ?? 0,
      votedAt: DateTime.fromMillisecondsSinceEpoch(map['votedAt'] ?? 0),
      lastEditedAt: map['lastEditedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['lastEditedAt'])
          : null,
    );
  }

  // CopyWith method for immutability
  VoteModel copyWith({
    String? voteId,
    String? pollId,
    String? userId,
    String? userName,
    int? optionIndex,
    DateTime? votedAt,
    DateTime? lastEditedAt,
  }) {
    return VoteModel(
      voteId: voteId ?? this.voteId,
      pollId: pollId ?? this.pollId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      optionIndex: optionIndex ?? this.optionIndex,
      votedAt: votedAt ?? this.votedAt,
      lastEditedAt: lastEditedAt ?? this.lastEditedAt,
    );
  }

  // Check if vote is within edit window (5 minutes)
  bool get canEdit {
    final now = DateTime.now();
    final editDeadline = votedAt.add(const Duration(minutes: 5));
    return now.isBefore(editDeadline);
  }

  // Get remaining time to edit (in seconds)
  int get remainingEditTimeSeconds {
    if (!canEdit) return 0;
    final now = DateTime.now();
    final editDeadline = votedAt.add(const Duration(minutes: 5));
    return editDeadline.difference(now).inSeconds;
  }

  @override
  String toString() {
    return 'VoteModel(voteId: $voteId, userId: $userId, userName: $userName, optionIndex: $optionIndex)';
  }
}
