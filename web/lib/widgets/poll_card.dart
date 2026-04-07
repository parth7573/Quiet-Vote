import 'package:flutter/material.dart';
import '../models/poll_model.dart';
import '../utils/constants.dart';

class PollCard extends StatelessWidget {
  final PollModel poll;
  final VoidCallback onTap;
  final bool showCreator;

  const PollCard({
    Key? key,
    required this.poll,
    required this.onTap,
    this.showCreator = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  // Category Badge
                  _buildCategoryBadge(poll.category),
                  const SizedBox(width: AppSpacing.sm),
                  // Status Badge
                  _buildStatusBadge(poll.status, poll.isExpired),
                  const Spacer(),
                  // Poll Code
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
                      poll.pollCode,
                      style: AppTextStyles.body2.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: AppSpacing.md),
              
              // Poll Title
              Text(
                poll.title,
                style: AppTextStyles.heading3,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              
              const SizedBox(height: AppSpacing.md),
              
              // Poll Info Row
              Row(
                children: [
                  // Total Votes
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
                  
                  // Options Count
                  Icon(
                    Icons.ballot_outlined,
                    size: 16,
                    color: AppColors.grey,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '${poll.options.length} options',
                    style: AppTextStyles.body2,
                  ),
                  
                  const Spacer(),
                  
                  // Expiry Time
                  if (!poll.isExpired)
                    _buildExpiryChip(poll.expiryDateTime),
                ],
              ),
              
              // Creator Info (if showCreator is true)
              if (showCreator && poll.creatorName != null) ...[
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
    );
  }

  Widget _buildCategoryBadge(String category) {
    Color categoryColor;
    IconData categoryIcon;

    switch (category) {
      case 'Work':
        categoryColor = AppColors.secondary;
        categoryIcon = Icons.work_outline;
        break;
      case 'Friends':
        categoryColor = AppColors.accent;
        categoryIcon = Icons.group_outlined;
        break;
      case 'Public':
        categoryColor = AppColors.success;
        categoryIcon = Icons.public;
        break;
      default: // Personal
        categoryColor = AppColors.primary;
        categoryIcon = Icons.person_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: categoryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(categoryIcon, size: 14, color: categoryColor),
          const SizedBox(width: AppSpacing.xs),
          Text(
            category,
            style: AppTextStyles.caption.copyWith(
              color: categoryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status, bool isExpired) {
    Color statusColor;
    String statusText;

    if (isExpired) {
      statusColor = AppColors.error;
      statusText = 'Expired';
    } else {
      switch (status) {
        case 'active':
          statusColor = AppColors.success;
          statusText = 'Active';
          break;
        case 'closed':
          statusColor = AppColors.error;
          statusText = 'Closed';
          break;
        case 'scheduled':
          statusColor = AppColors.warning;
          statusText = 'Scheduled';
          break;
        default:
          statusColor = AppColors.grey;
          statusText = status;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        statusText,
        style: AppTextStyles.caption.copyWith(
          color: statusColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildExpiryChip(DateTime expiryDateTime) {
    final now = DateTime.now();
    final difference = expiryDateTime.difference(now);
    
    String timeText;
    Color chipColor;

    if (difference.inDays > 0) {
      timeText = '${difference.inDays}d left';
      chipColor = AppColors.success;
    } else if (difference.inHours > 0) {
      timeText = '${difference.inHours}h left';
      chipColor = AppColors.warning;
    } else if (difference.inMinutes > 0) {
      timeText = '${difference.inMinutes}m left';
      chipColor = AppColors.error;
    } else {
      timeText = 'Expired';
      chipColor = AppColors.error;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: chipColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.access_time, size: 12, color: chipColor),
          const SizedBox(width: AppSpacing.xs),
          Text(
            timeText,
            style: AppTextStyles.caption.copyWith(
              color: chipColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
