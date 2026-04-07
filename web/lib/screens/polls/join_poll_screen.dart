import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/poll_provider.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import 'vote_screen.dart';

class JoinPollScreen extends StatefulWidget {
  const JoinPollScreen({Key? key}) : super(key: key);

  @override
  State<JoinPollScreen> createState() => _JoinPollScreenState();
}

class _JoinPollScreenState extends State<JoinPollScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _joinPoll() async {
    if (!_formKey.currentState!.validate()) return;

    final pollProvider = Provider.of<PollProvider>(context, listen: false);
    
    final poll = await pollProvider.getPollByCode(
      _codeController.text.trim().toUpperCase(),
    );

    if (!mounted) return;

    if (poll != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => VoteScreen(poll: poll),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(pollProvider.error ?? 'Poll not found'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Join Poll'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.login,
                  size: 60,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Title
              Text(
                'Enter Poll Code',
                style: AppTextStyles.heading2.copyWith(
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),

              const SizedBox(height: AppSpacing.sm),

              Text(
                'Enter the 6-digit code to join a poll',
                style: AppTextStyles.body1.copyWith(
                  color: AppColors.grey,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppSpacing.xxl),

              // Code Input
              TextFormField(
                controller: _codeController,
                decoration: InputDecoration(
                  hintText: 'ABC123',
                  prefixIcon: const Icon(Icons.confirmation_number),
                  counterText: '',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 8,
                ),
                maxLength: 6,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                  UpperCaseTextFormatter(),
                ],
                validator: Validators.validatePollCode,
              ),

              const SizedBox(height: AppSpacing.xl),

              // Join Button
              Consumer<PollProvider>(
                builder: (context, pollProvider, child) {
                  return CustomButton(
                    text: 'Join Poll',
                    onPressed: _joinPoll,
                    isLoading: pollProvider.isLoading,
                    icon: Icons.arrow_forward,
                  );
                },
              ),

              const SizedBox(height: AppSpacing.md),

              // Info Text
              Text(
                'Make sure you have the correct poll code',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Custom text formatter to uppercase
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}
