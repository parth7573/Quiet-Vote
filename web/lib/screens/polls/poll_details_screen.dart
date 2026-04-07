import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/auth_provider.dart';
import '../../providers/poll_provider.dart';
import '../../models/poll_model.dart';
import '../../models/vote_model.dart';
import '../../utils/constants.dart';
import '../../services/poll_code_service.dart';
import '../../widgets/common_widgets.dart';
import 'poll_results_screen.dart';

class PollDetailsScreen extends StatelessWidget {
  final String pollId;

  const PollDetailsScreen({Key? key, required this.pollId}) : super(key: key);

  Future<void> _closePoll(BuildContext context, PollModel poll) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Close Poll'),
        content: const Text('Are you sure you want to close this poll? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Close Poll'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final pollProvider = Provider.of<PollProvider>(context, listen: false);
      final success = await pollProvider.closePoll(pollId);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Poll closed successfully' : 'Failed to close poll'),
            backgroundColor: success ? AppColors.success : AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _deletePoll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Poll'),
        content: const Text('Are you sure you want to delete this poll? All votes will be lost. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final pollProvider = Provider.of<PollProvider>(context, listen: false);
      final success = await pollProvider.deletePoll(pollId);

      if (context.mounted) {
        if (success) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Poll deleted successfully'),
              backgroundColor: AppColors.success,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to delete poll'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _removeVote(BuildContext context, String userId, String userName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Vote'),
        content: Text('Remove vote from $userName?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final pollProvider = Provider.of<PollProvider>(context, listen: false);
      final success = await pollProvider.removeVote(pollId, userId);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Vote removed successfully' : 'Failed to remove vote'),
            backgroundColor: success ? AppColors.success : AppColors.error,
          ),
        );
      }
    }
  }

  void _sharePoll(PollModel poll) {
    final formattedCode = PollCodeService.formatPollCode(poll.pollCode);
    final message = '''
🗳️ Join my poll on QuietVote!

"${poll.title}"

Poll Code: $formattedCode

Enter this code in QuietVote app to vote anonymously!
''';
    Share.share(message);
  }

  void _copyCode(BuildContext context, String code) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Poll code copied to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final pollProvider = Provider.of<PollProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Poll Details'),
        actions: [
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'share',
                child: Row(
                  children: [
                    Icon(Icons.share),
                    SizedBox(width: 8),
                    Text('Share'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'close',
                child: Row(
                  children: [
                    Icon(Icons.lock),
                    SizedBox(width: 8),
                    Text('Close Poll'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: AppColors.error),
                    SizedBox(width: 8),
                    Text('Delete Poll', style: TextStyle(color: AppColors.error)),
                  ],
                ),
              ),
            ],
            onSelected: (value) async {
              final poll = await pollProvider.getPollById(pollId);
              if (poll == null || !context.mounted) return;

              switch (value) {
                case 'share':
                  _sharePoll(poll);
                  break;
                case 'close':
                  _closePoll(context, poll);
                  break;
                case 'delete':
                  _deletePoll(context);
                  break;
              }
            },
          ),
        ],
      ),
      body: StreamBuilder<PollModel?>(
        stream: pollProvider.getPollStream(pollId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Loading poll details...');
          }

          if (snapshot.hasError) {
            return ErrorDisplayWidget(
              message: 'Failed to load poll details',
              onRetry: () {},
            );
          }

          final poll = snapshot.data;
          if (poll == null) {
            return const EmptyStateWidget(
              icon: Icons.poll_outlined,
              title: 'Poll Not Found',
              message: 'This poll may have been deleted',
            );
          }

          final isCreator = poll.creatorId == authProvider.currentUserId;

          return RefreshIndicator(
            onRefresh: () async {
              await Future.delayed(const Duration(milliseconds: 500));
            },
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                // Poll Code Card
                Card(
                  color: AppColors.primary,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      children: [
                        Text(
                          'Poll Code',
                          style: AppTextStyles.body2.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          PollCodeService.formatPollCode(poll.pollCode),
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                            letterSpacing: 8,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TextButton.icon(
                              onPressed: () => _copyCode(context, poll.pollCode),
                              icon: const Icon(Icons.copy, color: AppColors.white, size: 16),
                              label: const Text('Copy', style: TextStyle(color: AppColors.white)),
                            ),
                            TextButton.icon(
                              onPressed: () => _sharePoll(poll),
                              icon: const Icon(Icons.share, color: AppColors.white, size: 16),
                              label: const Text('Share', style: TextStyle(color: AppColors.white)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                // Poll Info Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          poll.title,
                          style: AppTextStyles.heading2.copyWith(
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _buildInfoRow(Icons.category, 'Category', poll.category),
                        _buildInfoRow(Icons.calendar_today, 'Created', DateFormat('MMM dd, yyyy').format(poll.createdAt)),
                        _buildInfoRow(Icons.event, 'Expires', DateFormat('MMM dd, yyyy • hh:mm a').format(poll.expiryDateTime)),
                        _buildInfoRow(Icons.info, 'Status', poll.status.toUpperCase()),
                        _buildInfoRow(Icons.how_to_vote, 'Total Votes', '${poll.totalVotes}'),
                        _buildInfoRow(Icons.people, 'Voters', '${poll.voters.length}'),
                        _buildInfoRow(Icons.visibility, 'Vote Threshold', '${poll.voteThreshold}'),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                // View Results Button
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PollResultsScreen(pollId: pollId),
                      ),
                    );
                  },
                  icon: const Icon(Icons.analytics),
                  label: const Text('View Results'),
                ),

                if (isCreator) ...[
                  const SizedBox(height: AppSpacing.lg),

                  // Voters Section (Creator Only)
                  Text(
                    'Voters (${poll.voters.length})',
                    style: AppTextStyles.heading3.copyWith(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.sm),

                  StreamBuilder<List<VoteModel>>(
                    stream: pollProvider.getPollVoters(pollId),
                    builder: (context, votersSnapshot) {
                      if (!votersSnapshot.hasData || votersSnapshot.data!.isEmpty) {
                        return const Card(
                          child: Padding(
                            padding: EdgeInsets.all(AppSpacing.lg),
                            child: Center(
                              child: Text('No votes yet'),
                            ),
                          ),
                        );
                      }

                      final voters = votersSnapshot.data!;

                      return Card(
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: voters.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final vote = voters[index];
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppColors.primary.withOpacity(0.1),
                                child: Text(
                                  vote.userName[0].toUpperCase(),
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(vote.userName),
                              subtitle: Text(
                                'User ID: ${vote.userId.substring(0, 8)}...',
                                style: AppTextStyles.caption,
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline, color: AppColors.error),
                                onPressed: () => _removeVote(context, vote.userId, vote.userName),
                                tooltip: 'Remove vote',
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.grey),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '$label: ',
            style: AppTextStyles.body2,
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.body2.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
