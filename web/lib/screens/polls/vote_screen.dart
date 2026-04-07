import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/poll_provider.dart';
import '../../models/poll_model.dart';
import '../../models/vote_model.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import 'poll_results_screen.dart';

class VoteScreen extends StatefulWidget {
  final PollModel poll;

  const VoteScreen({Key? key, required this.poll}) : super(key: key);

  @override
  State<VoteScreen> createState() => _VoteScreenState();
}

class _VoteScreenState extends State<VoteScreen> {
  int? _selectedOption;
  VoteModel? _userVote;
  bool _hasVoted = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkUserVote();
  }

  Future<void> _checkUserVote() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final pollProvider = Provider.of<PollProvider>(context, listen: false);

    final vote = await pollProvider.getUserVote(
      widget.poll.pollId,
      authProvider.currentUserId!,
    );

    setState(() {
      _userVote = vote;
      _hasVoted = vote != null;
      _selectedOption = vote?.optionIndex;
      _isLoading = false;
    });
  }

  Future<void> _submitVote() async {
    if (_selectedOption == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an option'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final pollProvider = Provider.of<PollProvider>(context, listen: false);

    final success = await pollProvider.submitVote(
      pollId: widget.poll.pollId,
      userId: authProvider.currentUserId!,
      userName: authProvider.user!.name,
      optionIndex: _selectedOption!,
    );

    if (!mounted) return;

    if (success) {
      setState(() {
        _hasVoted = true;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vote submitted successfully!'),
          backgroundColor: AppColors.success,
        ),
      );

      // Navigate to results
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => PollResultsScreen(pollId: widget.poll.pollId),
            ),
          );
        }
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(pollProvider.error ?? 'Failed to submit vote'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _editVote() async {
    if (_selectedOption == null || _selectedOption == _userVote?.optionIndex) {
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final pollProvider = Provider.of<PollProvider>(context, listen: false);

    final success = await pollProvider.editVote(
      pollId: widget.poll.pollId,
      userId: authProvider.currentUserId!,
      newOptionIndex: _selectedOption!,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vote updated successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
      
      _checkUserVote();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(pollProvider.error ?? 'Failed to update vote'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vote'),
        actions: [
          if (_hasVoted)
            IconButton(
              icon: const Icon(Icons.analytics),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PollResultsScreen(pollId: widget.poll.pollId),
                  ),
                );
              },
              tooltip: 'View Results',
            ),
        ],
      ),
      body: StreamBuilder<PollModel?>(
        stream: Provider.of<PollProvider>(context).getPollStream(widget.poll.pollId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && _isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final poll = snapshot.data ?? widget.poll;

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
                        // Category Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Text(
                            poll.category,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                        const SizedBox(height: AppSpacing.md),

                        // Poll Title
                        Text(
                          poll.title,
                          style: AppTextStyles.heading2.copyWith(
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),

                        const SizedBox(height: AppSpacing.md),

                        // Poll Info
                        Row(
                          children: [
                            Icon(
                              Icons.how_to_vote_outlined,
                              size: 16,
                              color: AppColors.grey,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              '${poll.totalVotes} ${poll.totalVotes == 1 ? 'vote' : 'votes'}',
                              style: AppTextStyles.body2,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Icon(
                              Icons.access_time,
                              size: 16,
                              color: AppColors.grey,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              'Expires ${DateFormat('MMM dd, hh:mm a').format(poll.expiryDateTime)}',
                              style: AppTextStyles.body2,
                            ),
                          ],
                        ),

                        if (poll.creatorName != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              Icon(
                                Icons.person_outline,
                                size: 14,
                                color: AppColors.grey,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                'Created by ${poll.creatorName}',
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                // Vote Edit Window Notice
                if (_hasVoted && _userVote != null && _userVote!.canEdit)
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    margin: const EdgeInsets.only(bottom: AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.accent),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: AppColors.accent),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'You can change your vote within 5 minutes',
                            style: AppTextStyles.body2.copyWith(
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Options Section
                Text(
                  _hasVoted ? 'Your Vote:' : 'Choose an option:',
                  style: AppTextStyles.heading3.copyWith(
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                // Options List
                ...poll.options.asMap().entries.map((entry) {
                  final index = entry.key;
                  final option = entry.value;
                  final isSelected = _selectedOption == index;
                  final canEdit = _hasVoted && _userVote != null && _userVote!.canEdit;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: InkWell(
                      onTap: (!_hasVoted || canEdit)
                          ? () {
                              setState(() {
                                _selectedOption = index;
                              });
                            }
                          : null,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary.withOpacity(0.1)
                              : null,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.grey.withOpacity(0.3),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.grey,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                option,
                                style: AppTextStyles.body1.copyWith(
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  color: isSelected
                                      ? AppColors.primary
                                      : Theme.of(context).textTheme.bodyLarge?.color,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),

                const SizedBox(height: AppSpacing.xl),

                // Vote Button
                Consumer<PollProvider>(
                  builder: (context, pollProvider, child) {
                    if (_hasVoted && _userVote != null && _userVote!.canEdit) {
                      return CustomButton(
                        text: 'Update Vote',
                        onPressed: _editVote,
                        isLoading: pollProvider.isLoading,
                        icon: Icons.check_circle,
                      );
                    } else if (!_hasVoted) {
                      return CustomButton(
                        text: 'Submit Vote',
                        onPressed: _submitVote,
                        isLoading: pollProvider.isLoading,
                        icon: Icons.how_to_vote,
                      );
                    } else {
                      return CustomButton(
                        text: 'View Results',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => PollResultsScreen(pollId: poll.pollId),
                            ),
                          );
                        },
                        icon: Icons.analytics,
                      );
                    }
                  },
                ),

                const SizedBox(height: AppSpacing.md),

                // Anonymous Notice
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_user,
                        color: AppColors.success,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Your vote is anonymous. No one can see who voted for what.',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.success,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
