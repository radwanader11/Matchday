import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/standings_provider.dart';

class StandingsScreen extends StatefulWidget {
  const StandingsScreen({super.key});

  @override
  State<StandingsScreen> createState() => _StandingsScreenState();
}

class _StandingsScreenState extends State<StandingsScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final provider = context.read<StandingsProvider>();

      if (provider.standings.isEmpty && !provider.isLoading) {
        provider.fetchStandings();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StandingsProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF101A17),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(StandingsProvider provider) {
    if (provider.isLoading && provider.standings.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF20B26B)),
      );
    }

    if (provider.errorMessage != null && provider.standings.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, color: Colors.white54, size: 55),
              const SizedBox(height: 15),
              const Text(
                'Could not load standings',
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
                  context.read<StandingsProvider>().fetchStandings();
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

    if (provider.standings.isEmpty) {
      return const Center(
        child: Text(
          'No standings available.',
          style: TextStyle(color: Colors.white60),
        ),
      );
    }

    final teams = provider.standings;

    return RefreshIndicator(
      color: const Color(0xFF20B26B),
      onRefresh: () {
        return context.read<StandingsProvider>().fetchStandings();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'League Standings 🏆',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Check the latest league rankings.',
              style: TextStyle(color: Colors.white60),
            ),
            const SizedBox(height: 25),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFF1B2923),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Row(
                children: [
                  Icon(Icons.emoji_events, color: Color(0xFF20B26B), size: 30),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Premier League',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Icon(Icons.keyboard_arrow_down, color: Colors.white70),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
              decoration: BoxDecoration(
                color: const Color(0xFF244C3B),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  SizedBox(
                    width: 30,
                    child: Text('POS', style: TextStyle(color: Colors.white)),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text('TEAM', style: TextStyle(color: Colors.white)),
                  ),
                  Expanded(
                    child: Text(
                      'MP',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'W',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'D',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'L',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'PTS',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            ...teams.map((team) {
              final position = team.position;

              return TweenAnimationBuilder<double>(
                key: ValueKey(team.teamName),
                tween: Tween(begin: 0, end: 1),
                duration: Duration(milliseconds: 500 + position * 100),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, 25 * (1 - value)),
                      child: child,
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B2923),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 30,
                        child: Text(
                          '$position',
                          style: TextStyle(
                            color: position <= 4
                                ? const Color(0xFF20B26B)
                                : Colors.white70,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Row(
                          children: [
                            TeamLogo(imageUrl: team.teamCrest),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                team.teamName,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _number(team.playedGames),
                      _number(team.won),
                      _number(team.draw),
                      _number(team.lost),
                      Expanded(
                        child: Text(
                          '${team.points}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF20B26B),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 15),
            const Text(
              'Top 4 teams qualify for the Champions League.',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _number(int value) {
    return Expanded(
      child: Text(
        '$value',
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white),
      ),
    );
  }
}

class TeamLogo extends StatelessWidget {
  final String? imageUrl;

  const TeamLogo({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return const Icon(Icons.shield, color: Color(0xFF20B26B), size: 30);
    }

    return ClipOval(
      child: Image.network(
        imageUrl!,
        width: 30,
        height: 30,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.shield, color: Color(0xFF20B26B), size: 30);
        },
      ),
    );
  }
}
