import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyInfoScreen extends StatelessWidget {
  const EmergencyInfoScreen({super.key});

  Future<void> _launchUrlHelper(BuildContext context, String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch $urlString')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error launching $urlString: $e')),
      );
    }
  }

  Widget _buildInfoCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    Color iconColor = Colors.blue,
    List<Widget>? actions,
    String? singleActionText,
    String? singleActionUrl,
    IconData? singleActionIcon,
  }) {
    return Card(
      elevation: 2.0,
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: [
                Icon(icon, color: iconColor, size: 28.0),
                const SizedBox(width: 16.0),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            if (actions != null && actions.isNotEmpty) ...[
              const SizedBox(height: 16.0),
              ...actions,
            ] else if (singleActionText != null && singleActionUrl != null) ...[
              const SizedBox(height: 16.0),
              Center(
                child: ElevatedButton.icon(
                  icon: Icon(singleActionIcon ?? Icons.launch),
                  label: Text(singleActionText),
                  onPressed: () => _launchUrlHelper(context, singleActionUrl),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 40),
                  ),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildAlMarkazulCard(BuildContext context) {
    return Card(
      elevation: 2.0,
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: [
                const Icon(Icons.business_outlined, color: Colors.teal, size: 28.0),
                const SizedBox(width: 16.0),
                Expanded(
                  child: Text(
                    "Al Markazul Islami",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10.0),
            ListTile(
              leading: const Icon(Icons.local_hospital_outlined, color: Colors.redAccent),
              title: const Text('Hospital Service'),
              subtitle: const Text('01755515556'),
              trailing: IconButton(
                icon: const Icon(Icons.call, color: Colors.green),
                tooltip: 'Call Hospital Service',
                onPressed: () => _launchUrlHelper(context, 'tel:01755515556'),
              ),
              dense: true,
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.directions_car_outlined, color: Colors.blueAccent),
              title: const Text('Ambulance & Corpse Shower'),
              subtitle: const Text('01316111688'),
              trailing: IconButton(
                icon: const Icon(Icons.call, color: Colors.green),
                tooltip: 'Call Ambulance Service',
                onPressed: () => _launchUrlHelper(context, 'tel:01316111688'),
              ),
              dense: true,
            ),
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
        title: const Text('Emergency Info'),
        backgroundColor: Colors.teal,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        children: <Widget>[
          _buildInfoCard(
            context: context,
            title: 'Emergency Line',
            icon: Icons.emergency_share_outlined,
            iconColor: Colors.red,
            singleActionText: 'Call 999',
            singleActionUrl: 'tel:999',
            singleActionIcon: Icons.call,
          ),
          _buildInfoCard(
            context: context,
            title: 'Health Call Centre',
            icon: Icons.phone_in_talk_outlined,
            iconColor: Colors.green,
            singleActionText: 'Call 16263',
            singleActionUrl: 'tel:16263',
            singleActionIcon: Icons.call,
          ),
          _buildInfoCard(
            context: context,
            title: 'Nearby Pharmacies',
            icon: Icons.local_pharmacy_outlined,
            iconColor: Colors.orange,
            singleActionText: 'Find',
            singleActionUrl:
            'https://www.google.com/maps/search/pharmacy/@23.7922219,90.3601449,16.82z/data=!4m2!2m1!6e2?entry=ttu&g_ep=EgoyMDI1MDkwOS4wIKXMDSoASAFQAw%3D%3D',
            singleActionIcon: Icons.map_outlined,
          ),
          _buildInfoCard(
            context: context,
            title: 'Nearby Hospitals',
            icon: Icons.local_hospital_outlined,
            iconColor: Colors.blue,
            singleActionText: 'Find',
            singleActionUrl:
            'https://www.google.com/maps/search/hospital+dhaka/@23.8923485,90.2907142,13.82z?entry=ttu&g_ep=EgoyMDI1MDkwOS4wIKXMDSoASAFQAw%3D%3D',
            singleActionIcon: Icons.map_outlined,
          ),
          _buildAlMarkazulCard(context),
        ],
      ),
    );
  }
}
