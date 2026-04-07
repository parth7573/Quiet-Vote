import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/poll_provider.dart';
import '../../models/poll_model.dart';
import '../../utils/constants.dart';
import '../../widgets/poll_card.dart';
import '../../widgets/common_widgets.dart';
import 'poll_details_screen.dart';
import 'vote_screen.dart';

class MyPollsScreen extends StatefulWidget {
  const MyPollsScreen({Key? key}) : super(key: key);

  @override
  State<MyPollsScreen> createState() => _MyPollsScreenState();
}

class _MyPollsScreenState extends State<MyPollsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Polls'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Created', icon: Icon(Icons.create)),
            Tab(text: 'Participated', icon: Icon(Icons.how_to_vote)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          CreatedPollsTab(),
          ParticipatedPollsTab(),
        ],
      ),
    );
  }
}

class CreatedPollsTab extends StatelessWidget {
  const CreatedPollsTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final pollProvider = Provider.of<PollProvider>(context);

    // Check if user is logged in
    if (authProvider.currentUserId == null) {
      return const Center(
        child: Text('Please log in to view your polls'),
      );
    }

    return StreamBuilder<List<PollModel>>(
      stream: pollProvider.getUserCreatedPolls(authProvider.currentUserId!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingWidget(message: 'Loading your polls...');
        }

        if (snapshot.hasError) {
          return ErrorDisplayWidget(
            message: 'Failed to load created polls.\n\nError: ${snapshot.error}\n\nPlease check Firebase Realtime Database security rules.',
          );
        }

        final polls = snapshot.data ?? [];

        if (polls.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.poll_outlined,
            title: 'No Polls Created',
            message: 'You haven\'t created any polls yet.\nTap the + button to create your first poll!',
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 500));
          },
          child: ListView.builder(
            padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: 80),
            itemCount: polls.length,
            itemBuilder: (context, index) {
              final poll = polls[index];
              return PollCard(
                poll: poll,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PollDetailsScreen(pollId: poll.pollId),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

class ParticipatedPollsTab extends StatelessWidget {
  const ParticipatedPollsTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final pollProvider = Provider.of<PollProvider>(context);

    // Check if user is logged in
    if (authProvider.currentUserId == null) {
      return const Center(
        child: Text('Please log in to view participated polls'),
      );
    }

    return StreamBuilder<List<PollModel>>(
      stream: pollProvider.getUserParticipatedPolls(authProvider.currentUserId!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingWidget(message: 'Loading participated polls...');
        }

        if (snapshot.hasError) {
          return ErrorDisplayWidget(
            message: 'Failed to load polls.\n\nError: ${snapshot.error}\n\nPlease check Firebase Realtime Database security rules.',
          );
        }

        final polls = snapshot.data ?? [];

        if (polls.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.how_to_vote_outlined,
            title: 'No Polls Voted',
            message: 'You haven\'t participated in any polls yet.\nJoin a poll using a poll code to get started!',
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 500));
          },
          child: ListView.builder(
            padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: 80),
            itemCount: polls.length,
            itemBuilder: (context, index) {
              final poll = polls[index];
              return PollCard(
                poll: poll,
                showCreator: true,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => VoteScreen(poll: poll),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
