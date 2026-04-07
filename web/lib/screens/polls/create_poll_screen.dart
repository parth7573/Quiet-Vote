import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/poll_provider.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import 'poll_created_screen.dart';

class CreatePollScreen extends StatefulWidget {
  const CreatePollScreen({Key? key}) : super(key: key);

  @override
  State<CreatePollScreen> createState() => _CreatePollScreenState();
}

class _CreatePollScreenState extends State<CreatePollScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final List<TextEditingController> _optionControllers = [
    TextEditingController(),
    TextEditingController(),
  ];

  String _selectedCategory = 'Personal';
  DateTime _expiryDateTime = DateTime.now().add(const Duration(days: 7));
  DateTime? _startDateTime;
  int _voteThreshold = 2;
  int? _maxVotes;
  bool _allowMultipleVotes = false;
  bool _isScheduled = false;

  @override
  void dispose() {
    _titleController.dispose();
    for (var controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addOption() {
    if (_optionControllers.length < AppConstants.maxPollOptions) {
      setState(() {
        _optionControllers.add(TextEditingController());
      });
    }
  }

  void _removeOption(int index) {
    if (_optionControllers.length > AppConstants.minPollOptions) {
      setState(() {
        _optionControllers[index].dispose();
        _optionControllers.removeAt(index);
      });
    }
  }

  Future<void> _selectExpiryDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _expiryDateTime,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_expiryDateTime),
      );

      if (time != null) {
        setState(() {
          _expiryDateTime = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _selectStartDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startDateTime ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: _expiryDateTime,
    );

    if (date != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (time != null) {
        setState(() {
          _startDateTime = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _createPoll() async {
    if (!_formKey.currentState!.validate()) return;

    // Validate options
    final options = _optionControllers
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    if (options.length < AppConstants.minPollOptions) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least 2 options'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final pollProvider = Provider.of<PollProvider>(context, listen: false);

    final poll = await pollProvider.createPoll(
      creatorId: authProvider.currentUserId!,
      creatorName: authProvider.user!.name,
      title: _titleController.text.trim(),
      options: options,
      maxVotes: _maxVotes,
      expiryDateTime: _expiryDateTime,
      voteThreshold: _voteThreshold,
      allowMultipleVotes: _allowMultipleVotes,
      category: _selectedCategory,
      startDateTime: _isScheduled ? _startDateTime : null,
    );

    if (!mounted) return;

    if (poll != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => PollCreatedScreen(poll: poll),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(pollProvider.error ?? 'Failed to create poll'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Poll'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // Poll Title
            CustomTextField(
              label: 'Poll Question',
              hint: 'What would you like to ask?',
              controller: _titleController,
              prefixIcon: Icons.question_answer,
              maxLength: 200,
              validator: Validators.validatePollTitle,
            ),

            const SizedBox(height: AppSpacing.lg),

            // Category Selection
            Text(
              'Category',
              style: AppTextStyles.body1.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: AppConstants.pollCategories.map((category) {
                return ChoiceChip(
                  label: Text(category),
                  selected: _selectedCategory == category,
                  onSelected: (selected) {
                    setState(() {
                      _selectedCategory = category;
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Options Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Options',
                  style: AppTextStyles.heading3.copyWith(
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                Text(
                  '${_optionControllers.length}/${AppConstants.maxPollOptions}',
                  style: AppTextStyles.body2,
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.md),

            // Option Fields
            ..._optionControllers.asMap().entries.map((entry) {
              final index = entry.key;
              final controller = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: controller,
                        decoration: InputDecoration(
                          hintText: 'Option ${index + 1}',
                          prefixIcon: const Icon(Icons.circle_outlined),
                          suffixIcon: _optionControllers.length > 2
                              ? IconButton(
                                  icon: const Icon(Icons.close),
                                  onPressed: () => _removeOption(index),
                                )
                              : null,
                        ),
                        validator: Validators.validatePollOption,
                        maxLength: 100,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),

            // Add Option Button
            if (_optionControllers.length < AppConstants.maxPollOptions)
              OutlinedButton.icon(
                onPressed: _addOption,
                icon: const Icon(Icons.add),
                label: const Text('Add Option'),
              ),

            const SizedBox(height: AppSpacing.lg),

            // Settings Section
            Text(
              'Settings',
              style: AppTextStyles.heading3.copyWith(
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // Expiry Date/Time
            ListTile(
              leading: const Icon(Icons.event),
              title: const Text('Expiry Date & Time'),
              subtitle: Text(
                DateFormat('MMM dd, yyyy • hh:mm a').format(_expiryDateTime),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: _selectExpiryDateTime,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                side: BorderSide(color: AppColors.grey.withOpacity(0.3)),
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // Schedule Poll
            SwitchListTile(
              title: const Text('Schedule Poll'),
              subtitle: Text(
                _isScheduled
                    ? 'Starts: ${DateFormat('MMM dd, yyyy • hh:mm a').format(_startDateTime ?? DateTime.now())}'
                    : 'Start immediately',
              ),
              value: _isScheduled,
              onChanged: (value) {
                setState(() {
                  _isScheduled = value;
                  if (value && _startDateTime == null) {
                    _startDateTime = DateTime.now().add(const Duration(hours: 1));
                  }
                });
                if (value) {
                  _selectStartDateTime();
                }
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                side: BorderSide(color: AppColors.grey.withOpacity(0.3)),
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // Vote Threshold
            ListTile(
              leading: const Icon(Icons.visibility),
              title: const Text('Vote Threshold'),
              subtitle: Text('Results visible after $_voteThreshold votes'),
              trailing: SizedBox(
                width: 60,
                child: TextFormField(
                  initialValue: _voteThreshold.toString(),
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 8),
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (value) {
                    final threshold = int.tryParse(value);
                    if (threshold != null && threshold > 0) {
                      setState(() {
                        _voteThreshold = threshold;
                      });
                    }
                  },
                ),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                side: BorderSide(color: AppColors.grey.withOpacity(0.3)),
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // Allow Multiple Votes
            SwitchListTile(
              title: const Text('Allow Multiple Votes'),
              subtitle: const Text('Users can vote more than once'),
              value: _allowMultipleVotes,
              onChanged: (value) {
                setState(() {
                  _allowMultipleVotes = value;
                });
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                side: BorderSide(color: AppColors.grey.withOpacity(0.3)),
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // Create Button
            Consumer<PollProvider>(
              builder: (context, pollProvider, child) {
                return CustomButton(
                  text: 'Create Poll',
                  onPressed: _createPoll,
                  isLoading: pollProvider.isLoading,
                  icon: Icons.add_task,
                );
              },
            ),

            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}
