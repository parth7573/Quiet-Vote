import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../models/poll_model.dart';
import '../../utils/constants.dart';
import '../../services/poll_code_service.dart';
import 'poll_details_screen.dart';

class PollCreatedScreen extends StatelessWidget {
  final PollModel poll;

  const PollCreatedScreen({Key? key, required this.poll}) : super(key: key);

  void _copyCode(BuildContext context) {
    Clipboard.setData(ClipboardData(text: poll.pollCode));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Poll code copied to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _sharePoll() {
    final formattedCode = PollCodeService.formatPollCode(poll.pollCode);
    final message = '''
🗳️ Join my poll on QuietVote!

"${poll.title}"

Poll Code: $formattedCode

Enter this code in QuietVote app to vote anonymously!
''';
    Share.share(message);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Poll Created'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Success Icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                size: 80,
                color: AppColors.success,
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // Success Message
            Text(
              'Poll Created Successfully!',
              style: AppTextStyles.heading2.copyWith(
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: AppSpacing.sm),

            Text(
              'Share this code with others to let them vote',
              style: AppTextStyles.body1.copyWith(
                color: AppColors.grey,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: AppSpacing.xxl),

            // Poll Code Display
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(
                  color: AppColors.primary,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'Poll Code',
                    style: AppTextStyles.body2.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    PollCodeService.formatPollCode(poll.pollCode),
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                      letterSpacing: 8,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // Copy Code Button
            OutlinedButton.icon(
              onPressed: () => _copyCode(context),
              icon: const Icon(Icons.copy),
              label: const Text('Copy Code'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // Share Button
            ElevatedButton.icon(
              onPressed: _sharePoll,
              icon: const Icon(Icons.share),
              label: const Text('Share Poll'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // View Poll Details
            TextButton(
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => PollDetailsScreen(pollId: poll.pollId),
                  ),
                );
              },
              child: const Text('View Poll Details'),
            ),

            // Done Button
            TextButton(
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}
