import 'package:flutter/material.dart';

class MethodologyScreen extends StatelessWidget {
  const MethodologyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Methodology & Assumptions', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Data Sources
            const Text(
              'Data Sources',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            const SizedBox(height: 8),
            const Text(
              'Public tender datasets, government portals, and open civic datasets.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),

            // Assumptions
            const Text(
              'Assumptions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            const SizedBox(height: 8),
            const Text(
              '• Some contract values are estimated due to incomplete disclosures.',
              style: TextStyle(fontSize: 14),
            ),
            const Text(
              '• Vendor classification may rely on historical patterns.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),

            // What This System Does NOT Do
            const Text(
              'What This System Does NOT Do',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            const SizedBox(height: 8),
            const Text(
              '• This system does not allege corruption or criminal intent.',
              style: TextStyle(fontSize: 14),
            ),
            const Text(
              '• Risk indicators highlight patterns, not guilt.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),

            // Ethical Safeguards
            const Text(
              'Ethical Safeguards',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            const SizedBox(height: 8),
            const Text(
              '• All risk indicators are explainable and contestable.',
              style: TextStyle(fontSize: 14),
            ),
            const Text(
              '• The platform prioritizes transparency and public trust.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}