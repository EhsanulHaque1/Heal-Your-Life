import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart';

class UserSetupScreen extends StatefulWidget {
  const UserSetupScreen({super.key});

  @override
  State<UserSetupScreen> createState() => _UserSetupScreenState();
}

class _UserSetupScreenState extends State<UserSetupScreen> {
  String? _profileImageBase64;
  final _formKey = GlobalKey<FormState>();
  String? _gender;
  String? _profileImagePath;
  final _nicknameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();

  final List<String> _genderOptions = ['Male', 'Female'];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _nicknameController.text = prefs.getString('user_nickname') ?? '';
      _ageController.text = prefs.getInt('user_age')?.toString() ?? '';
      _weightController.text = prefs.getDouble('user_weight')?.toString() ?? '';
      _heightController.text = prefs.getDouble('user_height')?.toString() ?? '';

      if (kIsWeb) {
        _profileImageBase64 = prefs.getString('user_profile_picture_data');
        print('DEBUG UserSetupScreen: Loaded Base64 image data (length: ${_profileImageBase64?.length})');
      } else {
        _profileImagePath = prefs.getString('user_profile_picture_path');
        print('DEBUG UserSetupScreen: Loaded image path: $_profileImagePath');
      }

      String? userGender = prefs.getString('user_gender');
      if (userGender != null && _genderOptions.contains(userGender)) {
        _gender = userGender;
      } else {
        _gender = null;
      }
    });
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      if (kIsWeb) {
        final Uint8List imageBytes = await pickedFile.readAsBytes();
        setState(() {
          _profileImageBase64 = base64Encode(imageBytes);
           _profileImagePath = null; 
        });
      } else {
        setState(() {
          _profileImagePath = pickedFile.path;
          _profileImageBase64 = null;
        });
      }
    }
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_nickname', _nicknameController.text);
      if (_gender != null) {
        await prefs.setString('user_gender', _gender!);
      } else {
        await prefs.remove('user_gender');
      }
      if (_ageController.text.isNotEmpty) {
        await prefs.setInt('user_age', int.parse(_ageController.text));
      }
      if (_weightController.text.isNotEmpty) {
        await prefs.setDouble('user_weight', double.parse(_weightController.text));
      }
      if (_heightController.text.isNotEmpty) {
        await prefs.setDouble('user_height', double.parse(_heightController.text));
      }

      if (kIsWeb) {
        if (_profileImageBase64 != null) {
          await prefs.setString('user_profile_picture_data', _profileImageBase64!);
          print('DEBUG UserSetupScreen: Saved Base64 image data.');
        } else {
          await prefs.remove('user_profile_picture_data');
        }
        await prefs.remove('user_profile_picture_path');
      } else { // Not web (mobile)
        if (_profileImagePath != null) {
          await prefs.setString('user_profile_picture_path', _profileImagePath!);
          print('DEBUG UserSetupScreen: Saving image path: $_profileImagePath');
        } else {
          await prefs.remove('user_profile_picture_path');
        }
        await prefs.remove('user_profile_picture_data');
      }

      await prefs.setBool('userProfileSetupComplete', true);
      print('DEBUG UserSetupScreen: userProfileSetupComplete set to true');
      bool checkVal = prefs.getBool('userProfileSetupComplete') ?? false;
      print('DEBUG UserSetupScreen: VERIFY userProfileSetupComplete from prefs = $checkVal');

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE0F2F1),
      appBar: AppBar(
        title: const Text('Setup Your Profile'),
        automaticallyImplyLeading: false,
        backgroundColor: Colors.teal
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                GestureDetector(
                  onTap: _pickImage,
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
                                  ),
                                ),
                              )
                            : const Icon(Icons.camera_alt, size: 50, color: Colors.white70))
                        : (_profileImagePath != null && _profileImagePath!.isNotEmpty // Mobile
                            ? ClipOval(
                                child: SizedBox(
                                  width: 100, height: 100,
                                  child: Image.file(File(_profileImagePath!), fit: BoxFit.cover, width: 100, height: 100),
                                ),
                              )
                            : const Icon(Icons.camera_alt, size: 50, color: Colors.white70)),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Tap icon to choose a profile picture (Optional)',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _nicknameController,
                  decoration: const InputDecoration(
                    labelText: 'Nickname',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your nickname';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Gender',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.wc),
                  ),
                  initialValue: _gender,
                  hint: const Text('Select Gender'),
                  items: _genderOptions.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _gender = newValue;
                    });
                  },
                  validator: (value) => value == null ? 'Please select your gender' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _ageController,
                  decoration: const InputDecoration(
                    labelText: 'Age (Years)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.cake_outlined),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your age';
                    }
                    if (int.tryParse(value) == null || int.parse(value) <= 0) {
                      return 'Please enter a valid age';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _weightController,
                  decoration: const InputDecoration(
                    labelText: 'Weight (kg)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.monitor_weight_outlined),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your weight';
                    }
                    if (double.tryParse(value) == null || double.parse(value) <= 0) {
                      return 'Please enter a valid weight';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _heightController,
                  decoration: const InputDecoration(
                    labelText: 'Height (cm)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.height_outlined),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your height';
                    }
                    if (double.tryParse(value) == null || double.parse(value) <= 0) {
                      return 'Please enter a valid height';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                  onPressed: _saveProfile,
                  child: const Text('Save and Continue'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
