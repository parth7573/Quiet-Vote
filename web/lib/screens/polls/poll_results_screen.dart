import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/poll_provider.dart';
import '../../models/poll_model.dart';
import '../../utils/constants.dart';
import '../../widgets/common_widgets.dart';

class PollResultsScreen extends StatelessWidget {
  final String pollId;

  const PollResultsScreen({Key? key, required this.pollId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final pollProvider = Provider.of<PollProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Poll Results'),
      ),
      body: StreamBuilder<PollModel?>(
        stream: pollProvider.getPollStream(pollId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Loading results...');
          }

          if (snapshot.hasError) {
            return ErrorDisplayWidget(
              message: 'Failed to load results',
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

          // Check if results should be visible
          if (!poll.shouldShowResults) {
            return _buildThresholdNotMet(poll);
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                        _buildInfoRow(
                          Icons.how_to_vote_outlined,
                          'Total Votes',
                          '${poll.totalVotes}',
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _buildInfoRow(
                          Icons.people_outline,
                          'Participants',
                          '${poll.voters.length}',
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _buildInfoRow(
                          Icons.category_outlined,
                          'Category',
                          poll.category,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                // Results Section
                Text(
                  'Results',
                  style: AppTextStyles.heading3.copyWith(
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                // Results List
                ...poll.options.asMap().entries.map((entry) {
                  final index = entry.key;
                  final option = entry.value;
                  final voteCount = poll.votes[index.toString()] ?? 0;
                  final percentage = poll.totalVotes > 0
                      ? (voteCount / poll.totalVotes * 100)
                      : 0.0;
                  final isWinning = voteCount > 0 &&
                      voteCount ==
                          poll.votes.values.reduce(
                            (a, b) => a > b ? a : b,
                          );

                  return _buildResultOption(
                    option: option,
                    voteCount: voteCount,
                    percentage: percentage,
                    isWinning: isWinning,
                  );
                }).toList(),

                const SizedBox(height: AppSpacing.xl),

                // Share Results Button
                OutlinedButton.icon(
                  onPressed: () {
                    // TODO: Implement share results
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Share feature coming soon!'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.share),
                  label: const Text('Share Results'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildThresholdNotMet(PollModel poll) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_outline,
              size: 100,
              color: AppColors.grey.withOpacity(0.5),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Results Not Available Yet',
              style: AppTextStyles.heading2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Waiting for ${poll.votesNeededForResults} more ${poll.votesNeededForResults == 1 ? 'vote' : 'votes'} to display results',
              style: AppTextStyles.body1.copyWith(
                color: AppColors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Current votes: ${poll.totalVotes} / Threshold: ${poll.voteThreshold}',
              style: AppTextStyles.body2,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.grey),
        const SizedBox(width: AppSpacing.xs),
        Text(
          '$label: ',
          style: AppTextStyles.body2,
        ),
        Text(
          value,
          style: AppTextStyles.body2.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildResultOption({
    required String option,
    required int voteCount,
    required double percentage,
    required bool isWinning,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  option,
                  style: AppTextStyles.body1.copyWith(
                    fontWeight: isWinning ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '$voteCount ${voteCount == 1 ? 'vote' : 'votes'}',
                style: AppTextStyles.body2.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Stack(
            children: [
              Container(
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.grey.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              FractionallySizedBox(
                widthFactor: percentage / 100,
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: isWinning
                        ? AppColors.primaryGradient
                        : LinearGradient(
                            colors: [
                              AppColors.secondary,
                              AppColors.secondary.withOpacity(0.8),
                            ],
                          ),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Center(
                    child: Text(
                      '${percentage.toStringAsFixed(1)}%',
                      style: AppTextStyles.body2.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
