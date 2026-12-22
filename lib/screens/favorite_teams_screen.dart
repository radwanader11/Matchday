import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FavoriteTeamsScreen extends StatefulWidget {
  const FavoriteTeamsScreen({super.key});

  @override
  State<FavoriteTeamsScreen> createState() => _FavoriteTeamsScreenState();
}

class _FavoriteTeamsScreenState extends State<FavoriteTeamsScreen> {
  final Set<String> selectedTeams = {};

  bool _isLoading = true;
  bool _isSaving = false;

  final List<Map<String, String>> teams = [
    {'name': 'Liverpool', 'logo': '40', 'league': 'Premier League'},
    {'name': 'Arsenal', 'logo': '42', 'league': 'Premier League'},
    {'name': 'Manchester City', 'logo': '50', 'league': 'Premier League'},
    {'name': 'Chelsea', 'logo': '49', 'league': 'Premier League'},
    {'name': 'Manchester United', 'logo': '33', 'league': 'Premier League'},
    {'name': 'Real Madrid', 'logo': '541', 'league': 'La Liga'},
    {'name': 'Barcelona', 'logo': '529', 'league': 'La Liga'},
    {'name': 'Bayern Munich', 'logo': '157', 'league': 'Bundesliga'},
    {'name': 'PSG', 'logo': '85', 'league': 'Ligue 1'},
  ];

  static const green = Color(0xFF20B26B);

  @override
  void initState() {
    super.initState();
    _loadFavoriteTeams();
  }

  // Load the user's saved teams from Firestore
  Future<void> _loadFavoriteTeams() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final document = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (document.exists) {
        final savedTeams = document.data()?['favoriteTeams'];

        if (savedTeams is List) {
          selectedTeams.clear();

          for (final team in savedTeams) {
            if (team is Map && team['name'] is String) {
              selectedTeams.add(team['name'] as String);
            }
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not load favorite teams.')),
        );
      }
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Save selected teams to the current user's Firestore document
  Future<void> _saveFavoriteTeams() async {
    if (selectedTeams.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one team.')),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please login first.')));
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final favoriteTeamsData = teams
          .where((team) => selectedTeams.contains(team['name']))
          .toList();

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'favoriteTeams': favoriteTeamsData,
      }, SetOptions(merge: true));

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${selectedTeams.length} teams saved successfully!'),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save teams. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101A17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101A17),
        foregroundColor: Colors.white,
        title: const Text(
          'Favorite Teams',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Choose Your Teams ⚽',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Select the teams you love to follow.',
                  style: TextStyle(color: Colors.white60),
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    const Icon(
                      Icons.favorite,
                      color: Colors.redAccent,
                      size: 19,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${selectedTeams.length} Teams Selected',
                      style: const TextStyle(
                        color: green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: green))
                : GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    itemCount: teams.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 13,
                          mainAxisSpacing: 13,
                          childAspectRatio: 1.15,
                        ),
                    itemBuilder: (context, index) {
                      final team = teams[index];
                      final name = team['name']!;
                      final isSelected = selectedTeams.contains(name);

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              selectedTeams.remove(name);
                            } else {
                              selectedTeams.add(name);
                            }
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF244C3B)
                                : const Color(0xFF1B2923),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isSelected ? green : Colors.white10,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Stack(
                            children: [
                              Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.network(
                                      'https://media.api-sports.io/football/teams/${team['logo']}.png',
                                      width: 55,
                                      height: 55,
                                      fit: BoxFit.contain,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            return const Icon(
                                              Icons.shield,
                                              color: green,
                                              size: 55,
                                            );
                                          },
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      name,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      team['league']!,
                                      style: const TextStyle(
                                        color: Colors.white54,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                const Positioned(
                                  top: 10,
                                  right: 10,
                                  child: Icon(
                                    Icons.check_circle,
                                    color: green,
                                    size: 23,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          Padding(
            padding: const EdgeInsets.all(18),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: (_isLoading || _isSaving)
                    ? null
                    : _saveFavoriteTeams,
                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Save Favorite Teams',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
