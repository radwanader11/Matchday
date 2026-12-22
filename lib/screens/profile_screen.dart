import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'favorite_teams_screen.dart';
import 'login_screen.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class ProfileScreen extends StatelessWidget {
  final Widget homeScreen;

  const ProfileScreen({super.key, required this.homeScreen});

  static const green = Color(0xFF20B26B);
  static const cardColor = Color(0xFF1B2923);

  static final AuthService _authService = AuthService();

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        title: const Text('Log Out', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Are you sure you want to log out?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Log Out',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _authService.logout();

      if (!context.mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => LoginScreen(homeScreen: homeScreen),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Logout failed. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    final userDocument = user == null
        ? null
        : FirebaseFirestore.instance.collection('users').doc(user.uid);

    return Scaffold(
      backgroundColor: const Color(0xFF101A17),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 15),

            const Text(
              'My Profile',
              style: TextStyle(
                color: Colors.white,
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 25),

            const ProfileAvatar(),

            const SizedBox(height: 15),

            FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              future: userDocument?.get(),
              builder: (context, snapshot) {
                String name = user?.displayName ?? 'Football Fan';

                if (snapshot.hasData && snapshot.data!.exists) {
                  final data = snapshot.data!.data();
                  name = data?['name'] ?? name;
                }

                return Column(
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      user?.email ?? 'No email available',
                      style: const TextStyle(color: Colors.white60),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 25),

            Row(
              children: [
                Expanded(child: _statCard('12', 'Predictions')),
                const SizedBox(width: 12),
                Expanded(child: _statCard('8', 'Correct')),
                const SizedBox(width: 12),
                Expanded(
                  child: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                    future: userDocument?.get(),
                    builder: (context, snapshot) {
                      int teamCount = 0;

                      if (snapshot.hasData && snapshot.data!.exists) {
                        final data = snapshot.data!.data();
                        final favorites = data?['favoriteTeams'];

                        if (favorites is List) {
                          teamCount = favorites.length;
                        }
                      }

                      return _statCard(teamCount.toString(), 'Teams');
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            _sectionTitle('My Favorite Teams'),

            const SizedBox(height: 10),

            OutlinedButton.icon(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FavoriteTeamsScreen(),
                  ),
                );

                (context as Element).markNeedsBuild();
              },
              icon: const Icon(Icons.edit, color: green),
              label: const Text(
                'Manage Favorite Teams',
                style: TextStyle(color: Colors.white),
              ),
            ),

            const SizedBox(height: 15),

            FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              future: userDocument?.get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(color: green),
                  );
                }

                if (!snapshot.hasData || !snapshot.data!.exists) {
                  return const Text(
                    'No favorite teams selected yet.',
                    style: TextStyle(color: Colors.white60),
                  );
                }

                final data = snapshot.data!.data();
                final favorites = data?['favoriteTeams'];

                if (favorites is! List || favorites.isEmpty) {
                  return const Text(
                    'No favorite teams selected yet.',
                    style: TextStyle(color: Colors.white60),
                  );
                }

                return Column(
                  children: favorites.map<Widget>((team) {
                    if (team is! Map) {
                      return const SizedBox.shrink();
                    }

                    final name = team['name']?.toString() ?? '';
                    final logo = team['logo']?.toString() ?? '';

                    if (name.isEmpty || logo.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return _teamTile(
                      name,
                      'https://media.api-sports.io/football/teams/$logo.png',
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 25),

            _sectionTitle('Account Settings'),

            const SizedBox(height: 12),

            _settingTile(Icons.person_outline, 'Edit Profile'),
            _settingTile(Icons.notifications_none, 'Notifications'),
            _settingTile(Icons.lock_outline, 'Privacy & Security'),
            _settingTile(Icons.help_outline, 'Help & Support'),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout, color: Colors.redAccent),
                label: const Text(
                  'Log Out',
                  style: TextStyle(color: Colors.redAccent),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.redAccent),
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  static Widget _statCard(String number, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text(
            number,
            style: const TextStyle(
              color: green,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(color: Colors.white60, fontSize: 11),
          ),
        ],
      ),
    );
  }

  static Widget _sectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  static Widget _teamTile(String name, String imageUrl) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          ClipOval(
            child: Image.network(
              imageUrl,
              width: 38,
              height: 38,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.shield, color: green, size: 38);
              },
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Icon(Icons.favorite, color: Colors.redAccent, size: 20),
        ],
      ),
    );
  }

  static Widget _settingTile(IconData icon, String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(13),
      ),
      child: ListTile(
        leading: Icon(icon, color: green),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: Colors.white54,
          size: 15,
        ),
      ),
    );
  }
}

class ProfileAvatar extends StatefulWidget {
  const ProfileAvatar({super.key});

  @override
  State<ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends State<ProfileAvatar> {
  final StorageService _storageService = StorageService();

  String? imageUrl;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadSavedImage();
  }

  Future<void> loadSavedImage() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    try {
      final document = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!mounted) return;

      setState(() {
        imageUrl = document.data()?['profileImageUrl'] as String?;
      });
    } catch (e) {
      debugPrint('Could not load profile image: $e');
    }
  }

  Future<void> pickImage() async {
    try {
      setState(() => isLoading = true);

      final url = await _storageService.pickAndUploadProfileImage();

      if (url == null) {
        if (mounted) {
          setState(() => isLoading = false);
        }
        return;
      }

      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('Please login first.');
      }

      await FirebaseFirestore.instance.collection('users').doc(user.uid).update(
        {'profileImageUrl': url},
      );

      if (!mounted) return;

      setState(() {
        imageUrl = url;
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile picture uploaded successfully!')),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Image upload failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.7, end: 1),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: GestureDetector(
        onTap: isLoading ? null : pickImage,
        child: Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF20B26B), width: 3),
              ),
              child: CircleAvatar(
                radius: 55,
                backgroundColor: const Color(0xFF1B2923),
                child: ClipOval(
                  child: imageUrl != null
                      ? Image.network(
                          imageUrl!,
                          width: 110,
                          height: 110,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 65,
                            );
                          },
                        )
                      : const Icon(Icons.person, color: Colors.white, size: 65),
                ),
              ),
            ),
            Positioned(
              bottom: 3,
              right: 3,
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: const BoxDecoration(
                  color: Color(0xFF20B26B),
                  shape: BoxShape.circle,
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 17,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
