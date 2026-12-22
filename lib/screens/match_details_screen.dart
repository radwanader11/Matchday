import 'package:flutter/material.dart';

class MatchDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> match;

  const MatchDetailsScreen({super.key, required this.match});

  static const green = Color(0xFF20B26B);
  static const background = Color(0xFF101A17);
  static const cardColor = Color(0xFF1B2923);

  @override
  Widget build(BuildContext context) {
    final home = match['home'] ?? 'Home Team';
    final away = match['away'] ?? 'Away Team';
    final homeScore = match['homeScore'] ?? 0;
    final awayScore = match['awayScore'] ?? 0;
    final status = match['status'] ?? 'Upcoming';
    final time = match['time'] ?? '';
    final league = match['league'] ?? 'Football League';

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: Colors.white,
        title: const Text(
          'Match Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stadium Banner
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  Image.network(
                    'https://images.unsplash.com/photo-1522778119026-d647f0596c20?w=1200',
                    height: 190,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 190,
                        color: const Color(0xFF244C3B),
                        child: const Center(
                          child: Icon(
                            Icons.stadium,
                            size: 70,
                            color: Colors.white54,
                          ),
                        ),
                      );
                    },
                  ),

                  Container(
                    height: 190,
                    width: double.infinity,
                    color: Colors.black.withValues(alpha: 0.55),
                  ),

                  Positioned.fill(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          league,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Icon(Icons.sports_soccer, color: green, size: 35),
                        const SizedBox(height: 8),
                        Text(
                          status.toString().toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // Teams and Score
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _team(home),
                      Column(
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.7, end: 1),
                            duration: const Duration(milliseconds: 700),
                            curve: Curves.easeOutBack,
                            builder: (context, value, child) {
                              return Transform.scale(
                                scale: value,
                                child: child,
                              );
                            },
                            child: Text(
                              status == 'Upcoming'
                                  ? 'VS'
                                  : '$homeScore - $awayScore',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            time,
                            style: const TextStyle(
                              color: green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      _team(away),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Statistics
            const Text(
              'Match Statistics',
              style: TextStyle(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            _statRow('Ball Possession', '58%', '42%', 0.58),
            _statRow('Shots', '14', '9', 0.61),
            _statRow('Shots on Target', '6', '4', 0.60),
            _statRow('Corners', '7', '3', 0.70),

            const SizedBox(height: 28),

            // Match Events
            const Text(
              'Match Events',
              style: TextStyle(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            _eventTile(
              'Goal',
              '$home scored',
              '23\'',
              Icons.sports_soccer,
              green,
            ),

            _eventTile(
              'Yellow Card',
              '$away player',
              '38\'',
              Icons.square,
              Colors.amber,
            ),

            _eventTile(
              'Goal',
              '$home scored again',
              '52\'',
              Icons.sports_soccer,
              green,
            ),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFF244C3B),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite, color: Colors.white),
                  SizedBox(width: 10),
                  Text(
                    'Follow this Match',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _team(String name) {
    return Expanded(
      child: Column(
        children: [
          const Icon(Icons.shield, size: 48, color: green),
          const SizedBox(height: 10),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statRow(
    String title,
    String homeValue,
    String awayValue,
    double homePercentage,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                homeValue,
                style: const TextStyle(
                  color: green,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                title,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              Text(
                awayValue,
                style: const TextStyle(
                  color: green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Row(
              children: [
                Expanded(
                  flex: (homePercentage * 100).round(),
                  child: Container(height: 7, color: green),
                ),
                Expanded(
                  flex: 100 - (homePercentage * 100).round(),
                  child: Container(height: 7, color: Colors.white24),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _eventTile(
    String title,
    String description,
    String minute,
    IconData icon,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  description,
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            minute,
            style: const TextStyle(color: green, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
