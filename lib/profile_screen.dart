import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'user_setup_screen.dart';
import 'dart:convert';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _nickname = 'Loading...';
  String _gender = 'Loading...';
  int _age = 0;
  double _weight = 0.0;
  double _height = 0.0;
  String? _profileImagePath;
  double? _bmi;
  bool _isLoading = true;
  String? _profileImageBase64;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    final nickname = prefs.getString('user_nickname') ?? 'Not set';
    final gender = prefs.getString('user_gender') ?? 'Not set';
    final age = prefs.getInt('user_age') ?? 0;
    final weight = prefs.getDouble('user_weight') ?? 0.0;
    final height = prefs.getDouble('user_height') ?? 0.0;

    String? loadedPath;
    String? loadedBase64;

    if (kIsWeb) {
      loadedBase64 = prefs.getString('user_profile_picture_data');
      print('DEBUG ProfileScreen: Loaded Base64 image data (length: ${loadedBase64?.length})');
    } else {
      loadedPath = prefs.getString('user_profile_picture_path');
      print('DEBUG ProfileScreen: Loaded image path: $loadedPath');
    }

    double? calculatedBmi;
    if (height > 0 && weight > 0) {
      final double heightInMeters = height / 100.0;
      calculatedBmi = weight / (heightInMeters * heightInMeters);
    }

    setState(() {
      _nickname = nickname;
      _gender = gender;
      _age = age;
      _weight = weight;
      _height = height;
      if (kIsWeb) {
        _profileImageBase64 = loadedBase64;
        _profileImagePath = null;
      } else {
        _profileImagePath = loadedPath;
        _profileImageBase64 = null;
      }
      _bmi = calculatedBmi;
      _isLoading = false;
    });
  }


  void _editProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const UserSetupScreen()),
    ).then((_) => _loadProfileData());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE0F2F1),
      appBar: AppBar(
        title: const Text('Your Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Profile',
            onPressed: _editProfile,
          ),
        ],
          backgroundColor: Colors.teal
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Center(
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.grey[300],
                      child: kIsWeb
                          ? (_profileImageBase64 != null && _profileImageBase64!.isNotEmpty
                          ? ClipOval(
                        child: SizedBox(
                          width: 100, height: 100,
                          child: Image.memory(
                            base64Decode(_profileImageBase64!),
                            fit: BoxFit.cover, width: 100, height: 100,
                            errorBuilder: (context, error, stackTrace) {
                              print('DEBUG ProfileScreen: Error loading Base64 image: $error');
                              return const Icon(Icons.broken_image_outlined, size: 50, color: Colors.white70);
                            },
                          ),
                        ),
                      )
                          : const Icon(Icons.camera_alt, size: 50, color: Colors.white70))
                          : (_profileImagePath != null && _profileImagePath!.isNotEmpty
                          ? ClipOval(
                        child: SizedBox(
                          width: 100, height: 100,
                          child: Image.file(
                            File(_profileImagePath!),
                            fit: BoxFit.cover, width: 100, height: 100,
                            errorBuilder: (context, error, stackTrace) {
                              print('DEBUG ProfileScreen: Error loading file image: $error');
                              return const Icon(Icons.broken_image_outlined, size: 50, color: Colors.white70);
                            },
                          ),
                        ),
                      )
                          : const Icon(Icons.camera_alt, size: 50, color: Colors.white70)),

                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildProfileDetailRow(Icons.person_pin_outlined, 'Nickname', _nickname),
                  _buildProfileDetailRow(Icons.wc_outlined, 'Gender', _gender),
                  _buildProfileDetailRow(Icons.cake_outlined, 'Age', '$_age years'),
                  _buildProfileDetailRow(Icons.monitor_weight_outlined, 'Weight', '$_weight kg'),
                  _buildProfileDetailRow(Icons.height_outlined, 'Height', '$_height cm'),
                  _buildProfileDetailRow(
                    Icons.scale,
                    'BMI',
                    _bmi != null ? _bmi!.toStringAsFixed(1) : 'Not available',
                  ),
                  const SizedBox(height: 32),
                  Center(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit Your Details'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                        textStyle: const TextStyle(fontSize: 16)
                      ),
                      onPressed: _editProfile,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 28, color: Colors.teal),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
