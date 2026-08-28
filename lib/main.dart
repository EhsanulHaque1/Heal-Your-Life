import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:healyourlife/profile_screen.dart';
import 'package:healyourlife/splash_screen.dart';
import 'package:healyourlife/user_setup_screen.dart';
import "package:shared_preferences/shared_preferences.dart";
import 'package:healyourlife/feature_placeholder_screen.dart';
import 'package:healyourlife/bmi_bmr_calculator_screen.dart';
import 'package:healyourlife/pill_reminder_screen.dart';
import 'package:healyourlife/emergency_info_screen.dart';
import 'dart:convert';
import 'package:healyourlife/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  SharedPreferences prefs = await SharedPreferences.getInstance();
  bool isProfileSetupComplete = prefs.getBool('userProfileSetupComplete') ?? false;
  runApp(MyApp(isProfileSetupComplete: isProfileSetupComplete));
}

class MyApp extends StatelessWidget {
  final bool isProfileSetupComplete;

  const MyApp({super.key, required this.isProfileSetupComplete});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HealYourLife',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      debugShowCheckedModeBanner: false,
      home: SplashScreen(isProfileSetupComplete: isProfileSetupComplete),
      routes: {
        '/home': (context) => const HomeScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/setup': (context) => const UserSetupScreen(),
      },
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _profileImagePath;
  String? _profileImageBase64;
  double? _bmi;

  @override
  void initState() {
    super.initState();
    _loadHomeScreenData();
  }

  Future<void> _loadHomeScreenData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? loadedPath;
    String? loadedBase64;

    if (kIsWeb) {
      loadedBase64 = prefs.getString('user_profile_picture_data');
      print('DEBUG HomeScreen: Loaded Base64 image data (length: \${loadedBase64?.length})');
    } else {
      loadedPath = prefs.getString('user_profile_picture_path');
      print('DEBUG HomeScreen: Loaded image path from prefs: $loadedPath');
    }

    double? weight = prefs.getDouble('user_weight');
    double? height = prefs.getDouble('user_height');
    double? calculatedBmi;

    if (weight != null && height != null && height > 0 && weight > 0) {
      double heightInMeters = height / 100.0;
      calculatedBmi = weight / (heightInMeters * heightInMeters);
    }

    setState(() {
      if (kIsWeb) {
        _profileImageBase64 = loadedBase64;
      } else {
        _profileImagePath = loadedPath;
      }
      _bmi = calculatedBmi;
    });
  }

  void _navigateToProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    ).then((_) {
      _loadHomeScreenData();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      print('DEBUG HomeScreen (build): Current _profileImageBase64: \${_profileImageBase64?.length}');
    } else {
      print('DEBUG HomeScreen (build): Current _profileImagePath: $_profileImagePath');
    }
    final List<FeatureItem> features = [
      FeatureItem(
        title: 'Pill Reminder',
        icon: Icons.medication_outlined,
        color: Colors.redAccent,
        onTap: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => PillReminderScreen()));
        },
      ),
      FeatureItem(
        title: 'Exercise',
        icon: Icons.fitness_center_outlined,
        color: Colors.green,
        onTap: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) =>
                  const FeaturePlaceholderScreen(featureName: 'Exercise')));
        },
      ),
      FeatureItem(
        title: 'Donate Medicine',
        icon: Icons.volunteer_activism_outlined,
        color: Colors.blueAccent,
        onTap: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const FeaturePlaceholderScreen(
                      featureName: 'Unused Medicine Donation')));
        },
      ),
      FeatureItem(
        title: 'Blood Donation',
        icon: Icons.bloodtype_outlined,
        color: Colors.pinkAccent,
        onTap: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const FeaturePlaceholderScreen(
                      featureName: 'Blood Donation')));
        },
      ),
      FeatureItem(
        title: 'Emergency Info',
        icon: Icons.emergency_outlined,
        color: Colors.orangeAccent,
        onTap: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) =>
                  const EmergencyInfoScreen()));
        },
      ),

      FeatureItem(
        title: 'Diet Plan',
        icon: Icons.restaurant_menu_outlined,
        color: Colors.purpleAccent,
        onTap: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) =>
                  const FeaturePlaceholderScreen(featureName: 'Diet Plan')));
        },
      ),
      FeatureItem(
        title: 'BMI Calculator',
        icon: Icons.calculate_outlined,
        color: Colors.cyan,
        onTap: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => BmiBmrCalculatorScreen()));
        },
      ),
    ];
    return Scaffold(
      backgroundColor: const Color(0xFFE0F2F1),
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Image.asset(
              'assets/images/hyl.png',
              height: 30,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.image_not_supported, size: 30);
              },
            ),
            const SizedBox(width: 8),
            const Text('HealYourLife', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Profile',
            onPressed: _navigateToProfile,
            icon: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.grey[300],
              child: kIsWeb
                  ? (_profileImageBase64 != null && _profileImageBase64!.isNotEmpty
                      ? ClipOval(
                          child: SizedBox(
                            width: 36, height: 36,
                            child: Image.memory(
                              base64Decode(_profileImageBase64!),
                              fit: BoxFit.cover, width: 36, height: 36,
                              errorBuilder: (context, error, stackTrace) => const Icon(Icons.error_outline, size: 24, color: Colors.white70),
                            ),
                          ),
                        )
                      : const Icon(Icons.account_circle_outlined, size: 24, color: Colors.white70))
                  : (_profileImagePath != null && _profileImagePath!.isNotEmpty
                      ? ClipOval(
                          child: SizedBox(
                            width: 36, height: 36,
                            child: Image.file(
                              File(_profileImagePath!),
                              fit: BoxFit.cover, width: 36, height: 36,
                              errorBuilder: (context, error, stackTrace) => const Icon(Icons.error_outline, size: 24, color: Colors.white70),
                            ),
                          ),
                        )
                      : const Icon(Icons.account_circle_outlined, size: 24, color: Colors.white70)),
            ),
          ),
        ],
          backgroundColor: Colors.teal
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Welcome!',
                style: TextStyle(fontSize: 28.0, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8.0),
              Text(
                'How can we help you today?',
                style: TextStyle(fontSize: 18.0, color: Colors.grey[700]),
              ),
              const SizedBox(height: 24.0),

              Card(
                elevation: 2.0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Your BMI',
                            style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _bmi != null ? _bmi!.toStringAsFixed(1) : '--.--',
                            style: const TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold, color: Colors.teal),
                          ),
                          if (_bmi == null)
                            const Text(
                              '(Update in Profile)',
                              style: TextStyle(fontSize: 12.0, color: Colors.grey),
                            ),
                        ],
                      ),
                      const Icon(Icons.monitor_weight_outlined, size: 40.0, color: Colors.teal),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24.0),

              const Text(
                'Features',
                style: TextStyle(fontSize: 22.0, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16.0),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16.0,
                  mainAxisSpacing: 16.0,
                  childAspectRatio: 1.2,
                ),
                itemCount: features.length,
                itemBuilder: (context, index) {
                  final feature = features[index];
                  return FeatureCard(
                    title: feature.title,
                    icon: feature.icon,
                    color: feature.color,
                    onTap: feature.onTap,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FeatureItem {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  FeatureItem({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}
class FeatureCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const FeatureCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 40.0, color: color),
              const SizedBox(height: 12.0),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
