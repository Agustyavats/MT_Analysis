import 'package:flutter/material.dart';
import '../services/mock_data_service.dart';

class TopVendorsPage extends StatefulWidget {
  const TopVendorsPage({super.key});

  @override
  State<TopVendorsPage> createState() => _TopVendorsPageState();
}

class _TopVendorsPageState extends State<TopVendorsPage> {
  void _showVendorComparison(String vendorName) {
    final vendors = MockDataService.getVendors();
    final vendor = vendors.firstWhere((v) => v.name == vendorName);

    // Calculate overall averages
    final allVendors = vendors;
    final avgIntegrity = allVendors.map((v) => v.integrityScore).reduce((a, b) => a + b) / allVendors.length;
    final avgContractValue = allVendors.map((v) => v.totalContracts).reduce((a, b) => a + b) / allVendors.length; // Simplified
    final avgRepeatedWins = allVendors.map((v) => v.repeatedAgencyWins).reduce((a, b) => a + b) / allVendors.length;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Vendor Comparison (Integrity-Based)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Selected Vendor vs Overall Average',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Divider(),
              _buildComparisonRow('Integrity Score', vendor.integrityScore.toString(), avgIntegrity.toStringAsFixed(1)),
              _buildComparisonRow('Total Contracts', vendor.totalContracts.toString(), avgContractValue.toStringAsFixed(1)),
              _buildComparisonRow('Repeated Wins with Same Agency', vendor.repeatedAgencyWins.toString(), avgRepeatedWins.toStringAsFixed(1)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonRow(String metric, String vendorValue, String avgValue) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(metric, style: const TextStyle(fontWeight: FontWeight.w500))),
          Expanded(child: Text(vendorValue, textAlign: TextAlign.center)),
          Expanded(child: Text(avgValue, textAlign: TextAlign.center)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topVendors = MockDataService.getTopVendors();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Top Vendors', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: topVendors.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final vendor = topVendors[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                // Rank
                SizedBox(
                  width: 40,
                  child: Text(
                    '#${index + 1}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                ),
                // Name
                Expanded(
                  flex: 3,
                  child: GestureDetector(
                    onTap: () => _showVendorComparison(vendor.name),
                    child: Text(
                      vendor.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
                // Score
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${vendor.integrityScore}/100',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        '${vendor.totalContracts} contracts',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}