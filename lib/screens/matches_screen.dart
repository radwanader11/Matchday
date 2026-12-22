import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/football_match.dart';
import '../providers/matches_provider.dart';
import 'match_details_screen.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  String selectedFilter = 'All';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final provider = context.read<MatchesProvider>();

      if (provider.matches.isEmpty && !provider.isLoading) {
        provider.fetchMatches();
      }
    });
  }

  String _displayStatus(String apiStatus) {
    switch (apiStatus) {
      case 'IN_PLAY':
      case 'PAUSED':
      case 'LIVE':
        return 'Live';

      case 'FINISHED':
        return 'Finished';

      case 'SCHEDULED':
      case 'TIMED':
      case 'POSTPONED':
      case 'SUSPENDED':
      case 'CANCELLED':
      default:
        return 'Upcoming';
    }
  }

  String _formatTime(DateTime? date, String status) {
    if (status == 'Finished') return 'Finished';
    if (date == null) return 'Time unavailable';

    final localDate = date.toLocal();

    final hour = localDate.hour % 12 == 0 ? 12 : localDate.hour % 12;
    final minute = localDate.minute.toString().padLeft(2, '0');
    final period = localDate.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  Map<String, dynamic> _toMatchMap(FootballMatch match) {
    final status = _displayStatus(match.status);

    return {
      'home': match.homeTeam,
      'away': match.awayTeam,
      'homeScore': match.homeScore ?? 0,
      'awayScore': match.awayScore ?? 0,
      'time': _formatTime(match.utcDate, status),
      'status': status,
      'league': match.competition,
    };
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MatchesProvider>();

    final matches = provider.matches.map(_toMatchMap).toList();

    final filteredMatches = selectedFilter == 'All'
        ? matches
        : matches.where((match) => match['status'] == selectedFilter).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF101A17),
      body: _buildBody(provider, filteredMatches),
    );
  }

  Widget _buildBody(
    MatchesProvider provider,
    List<Map<String, dynamic>> filteredMatches,
  ) {
    if (provider.isLoading && provider.matches.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF20B26B)),
      );
    }

    if (provider.errorMessage != null && provider.matches.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, color: Colors.white54, size: 55),
              const SizedBox(height: 15),
              const Text(
                'Could not load matches',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Error: ${provider.errorMessage}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white60),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  context.read<MatchesProvider>().fetchMatches();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF20B26B),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF20B26B),
      onRefresh: () {
        return context.read<MatchesProvider>().fetchMatches();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Matches ⚽',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Follow all your favorite football matches.',
              style: TextStyle(color: Colors.white60),
            ),
            const SizedBox(height: 25),
            const Text(
              'Match Status',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 15),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: ['All', 'Live', 'Upcoming', 'Finished'].map((filter) {
                final isSelected = selectedFilter == filter;

                return ChoiceChip(
                  label: Text(filter),
                  selected: isSelected,
                  selectedColor: const Color(0xFF20B26B),
                  backgroundColor: const Color(0xFF1B2923),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.white70,
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (selected) {
                    setState(() {
                      selectedFilter = filter;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'All Matches',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '${filteredMatches.length} Matches',
                  style: const TextStyle(color: Color(0xFF20B26B)),
                ),
              ],
            ),
            const SizedBox(height: 15),
            if (filteredMatches.isEmpty)
              Padding(
                padding: const EdgeInsets.all(30),
                child: Center(
                  child: Text(
                    selectedFilter == 'Live'
                        ? 'No live matches right now ⚽'
                        : selectedFilter == 'Upcoming'
                        ? 'No upcoming matches right now.'
                        : selectedFilter == 'Finished'
                        ? 'No finished matches yet.'
                        : 'No matches found.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white60, fontSize: 15),
                  ),
                ),
              ),
            ...filteredMatches.map((match) => MatchListCard(match: match)),
          ],
        ),
      ),
    );
  }
}

class MatchListCard extends StatelessWidget {
  final Map<String, dynamic> match;

  const MatchListCard({super.key, required this.match});

  @override
  Widget build(BuildContext context) {
    final status = match['status'];

    final isLive = status == 'Live';
    final isFinished = status == 'Finished';

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return MatchDetailsScreen(match: match);
            },
          ),
        );
      },
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF1B2923),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    match['league'] ?? 'Football',
                    style: const TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                ),
                Text(
                  status.toString().toUpperCase(),
                  style: TextStyle(
                    color: isLive
                        ? Colors.redAccent
                        : isFinished
                        ? Colors.white54
                        : const Color(0xFF20B26B),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(child: TeamColumn(name: match['home'] ?? 'Home')),
                Column(
                  children: [
                    Text(
                      isLive || isFinished
                          ? '${match['homeScore']} - ${match['awayScore']}'
                          : 'VS',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      match['time'] ?? '',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                Expanded(child: TeamColumn(name: match['away'] ?? 'Away')),
              ],
            ),
            const SizedBox(height: 12),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.touch_app_outlined,
                  color: Color(0xFF20B26B),
                  size: 16,
                ),
                SizedBox(width: 5),
                Text(
                  'Tap for match details',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class TeamColumn extends StatelessWidget {
  final String name;

  const TeamColumn({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.shield, color: Color(0xFF20B26B), size: 35),
        const SizedBox(height: 8),
        Text(
          name,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
