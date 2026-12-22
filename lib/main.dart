import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:provider/provider.dart';

import 'firebase_options.dart';

import 'screens/matches_screen.dart';
import 'screens/standings_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/chat_screen.dart';

import 'providers/matches_provider.dart';
import 'providers/standings_provider.dart';

import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Keep Firebase Storage Emulator
  FirebaseStorage.instance.useStorageEmulator('127.0.0.1', 9199);

  // Initialize notifications after authentication
  if (kIsWeb) {
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      if (user != null) {
        await NotificationService().initialize();
      }
    });
  }

  runApp(const MatchDayApp());
}

class MatchDayApp extends StatelessWidget {
  const MatchDayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MatchesProvider()),
        ChangeNotifierProvider(create: (_) => StandingsProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'MatchDay',
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF101A17),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF20B26B),
            brightness: Brightness.dark,
          ),
        ),
        home: const SplashScreen(nextScreen: HomeScreen()),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF101A17),
        title: const Row(
          children: [
            Icon(Icons.sports_soccer, color: Color(0xFF20B26B), size: 30),
            SizedBox(width: 10),
            Text(
              'MatchDay',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(
              backgroundColor: Color(0xFF244C3B),
              child: Icon(Icons.person, color: Colors.white),
            ),
          ),
        ],
      ),

      body: selectedIndex == 0
          ? const HomeContent()
          : selectedIndex == 1
          ? const MatchesScreen()
          : selectedIndex == 2
          ? const StandingsScreen()
          : selectedIndex == 3
          ? const ProfileScreen(homeScreen: HomeScreen())
          : ChatScreen(),

      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF192721),
        indicatorColor: const Color(0xFF285A40),
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.sports_soccer),
            label: 'Matches',
          ),
          NavigationDestination(
            icon: Icon(Icons.leaderboard_outlined),
            label: 'Standings',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat),
            label: 'Chat',
          ),
        ],
      ),
    );
  }
}

class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome Back, Fan! ⚽',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Stay connected with your favorite teams.',
            style: TextStyle(color: Colors.white60),
          ),
          const SizedBox(height: 25),
          const Text(
            'Live Matches 🔴',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          const MatchCard(),
          const SizedBox(height: 30),
          const Text(
            "Today's Matches",
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          const UpcomingMatchCard(
            homeTeam: 'Real Madrid',
            awayTeam: 'Barcelona',
            time: '09:00 PM',
          ),
          const SizedBox(height: 12),
          const UpcomingMatchCard(
            homeTeam: 'Liverpool',
            awayTeam: 'Chelsea',
            time: '10:00 PM',
          ),
          const SizedBox(height: 25),
        ],
      ),
    );
  }
}

class MatchCard extends StatelessWidget {
  const MatchCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF285A40), Color(0xFF173629)],
        ),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.circle, color: Colors.redAccent, size: 10),
              SizedBox(width: 7),
              Text(
                'LIVE NOW',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              TeamInfo(name: 'Arsenal', icon: Icons.shield),
              Text(
                '2 - 1',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              TeamInfo(name: 'Liverpool', icon: Icons.sports_soccer),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Premier League • 65 min',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class TeamInfo extends StatelessWidget {
  final String name;
  final IconData icon;

  const TeamInfo({super.key, required this.name, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 38, color: Colors.white),
        const SizedBox(height: 8),
        Text(
          name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class UpcomingMatchCard extends StatelessWidget {
  final String homeTeam;
  final String awayTeam;
  final String time;

  const UpcomingMatchCard({
    super.key,
    required this.homeTeam,
    required this.awayTeam,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2923),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          const Icon(Icons.sports_soccer, color: Color(0xFF20B26B), size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '$homeTeam vs $awayTeam',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          Text(
            time,
            style: const TextStyle(
              color: Color(0xFF20B26B),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
