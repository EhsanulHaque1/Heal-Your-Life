import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BmiBmrCalculatorScreen extends StatefulWidget {
  const BmiBmrCalculatorScreen({super.key});

  @override
  State<BmiBmrCalculatorScreen> createState() => _BmiBmrCalculatorScreenState();
}

class _BmiBmrCalculatorScreenState extends State<BmiBmrCalculatorScreen> {
  int? _savedAge;
  String? _savedGender;
  double? _savedWeightKg;
  double? _savedHeightCm;
  double? _calculatedSavedBmi;
  double? _calculatedSavedBmr;

  final TextEditingController _manualAgeController = TextEditingController();
  final TextEditingController _manualWeightController = TextEditingController();
  final TextEditingController _manualHeightController = TextEditingController();
  String? _manualSelectedGender = 'Male';
  final List<String> _genderOptions = ['Male', 'Female'];
  double? _calculatedManualBmi;
  double? _calculatedManualBmr;

  bool _showManualInputs = false;
  bool _isLoadingSavedData = true;

  @override
  void initState() {
    super.initState();
    _loadSavedDataAndCalculate();
  }

  @override
  void dispose() {
    _manualAgeController.dispose();
    _manualWeightController.dispose();
    _manualHeightController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedDataAndCalculate() async {
    setState(() {
      _isLoadingSavedData = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _savedAge = prefs.getInt('user_age');
    _savedGender = prefs.getString('user_gender');
    _savedWeightKg = prefs.getDouble('user_weight');
    _savedHeightCm = prefs.getDouble('user_height');

    if (_savedWeightKg != null && _savedHeightCm != null) {
      _calculatedSavedBmi = _calculateBmi(_savedWeightKg!, _savedHeightCm!);
      if (_savedAge != null && _savedGender != null) {
        _calculatedSavedBmr = _calculateBmr(_savedWeightKg!, _savedHeightCm!, _savedAge!, _savedGender!);
      }
    }
    setState(() {
      _isLoadingSavedData = false;
    });
  }

  double? _calculateBmi(double weightKg, double heightCm) {
    if (heightCm <= 0 || weightKg <= 0) return null;
    double heightM = heightCm / 100.0;
    return weightKg / (heightM * heightM);
  }

  double? _calculateBmr(double weightKg, double heightCm, int age, String gender) {
    if (weightKg <= 0 || heightCm <= 0 || age <= 0) return null;
    if (gender.toLowerCase() == 'male') {
      return (10 * weightKg) + (6.25 * heightCm) - (5 * age) + 5;
    } else if (gender.toLowerCase() == 'female') {
      return (10 * weightKg) + (6.25 * heightCm) - (5 * age) - 161;
    }
    return null;
  }

  void _calculateForManualInputs() {
    final double? weight = double.tryParse(_manualWeightController.text);
    final double? height = double.tryParse(_manualHeightController.text);
    final int? age = int.tryParse(_manualAgeController.text);
    final String? gender = _manualSelectedGender;

    _calculatedManualBmi = null;
    _calculatedManualBmr = null;

    if (weight != null && height != null) {
      _calculatedManualBmi = _calculateBmi(weight, height);
      if (age != null && gender != null) {
        _calculatedManualBmr = _calculateBmr(weight, height, age, gender);
      }
    }
    setState(() {});
  }

  Widget _buildInfoRow(String label, String value, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          if (icon != null) Icon(icon, color: Theme.of(context).primaryColor),
          if (icon != null) const SizedBox(width: 10),
          Text('$label: ', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }

  Widget _buildResultCard(String title, double? bmi, double? bmr) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal)),
            const SizedBox(height: 10),
            _buildInfoRow('BMI', bmi != null ? bmi.toStringAsFixed(1) : 'N/A', icon: Icons.scale_outlined),
            _buildInfoRow('BMR (Calories/day)', bmr != null ? bmr.toStringAsFixed(0) : 'N/A', icon: Icons.local_fire_department_outlined),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE0F2F1),
      appBar: AppBar(
        title: const Text('BMI & BMR Calculator'),
          backgroundColor: Colors.teal
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Use Saved Data'),
                Switch(
                  value: _showManualInputs,
                  onChanged: (value) {
                    setState(() {
                      _showManualInputs = value;
                    });
                  },
                ),
                const Text('Enter Manually'),
              ],
            ),
            const SizedBox(height: 20),
            if (!_showManualInputs)
              _isLoadingSavedData
                  ? Center(child: CircularProgressIndicator())
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Using Your Saved Profile Data:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        if (_savedWeightKg == null || _savedHeightCm == null || _savedAge == null || _savedGender == null)
                          const Text(
                            'Saved profile data is incomplete. Please update your profile (Weight, Height, Age, Gender) for accurate BMR calculation.',
                            style: TextStyle(color: Colors.red),
                          ),
                        if (_savedWeightKg != null) _buildInfoRow('Weight', '${_savedWeightKg!.toStringAsFixed(1)} kg'),
                        if (_savedHeightCm != null) _buildInfoRow('Height', '${_savedHeightCm!.toStringAsFixed(0)} cm'),
                        if (_savedAge != null) _buildInfoRow('Age', '${_savedAge!} years'),
                        if (_savedGender != null) _buildInfoRow('Gender', _savedGender!),
                        _buildResultCard('Results (Saved Data)', _calculatedSavedBmi, _calculatedSavedBmr),
                      ],
                    ),
            if (_showManualInputs)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Manual Calculation:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _manualWeightController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Weight (kg)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _manualHeightController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Height (cm)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _manualAgeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Age (years)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Gender', border: OutlineInputBorder()),
                    initialValue: _manualSelectedGender,
                    items: _genderOptions.map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _manualSelectedGender = newValue;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _calculateForManualInputs,
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                    child: const Text('Calculate Manually', style: TextStyle(fontSize: 16)),
                  ),
                  if (_calculatedManualBmi != null || _calculatedManualBmr != null)
                     _buildResultCard('Results (Manual Input)', _calculatedManualBmi, _calculatedManualBmr),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
