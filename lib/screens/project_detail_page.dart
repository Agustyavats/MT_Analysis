import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/project.dart';
import '../models/vendor.dart';
import '../services/mock_data_service.dart';
import '../utils/risk_utils.dart';
import '../utils/format_utils.dart';

class ProjectDetailPage extends StatefulWidget {
  final Project project;

  const ProjectDetailPage({super.key, required this.project});

  @override
  State<ProjectDetailPage> createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends State<ProjectDetailPage> {
  Vendor? _getVendor() {
    final vendors = MockDataService.getVendors();
    return vendors.firstWhere((v) => v.name == widget.project.vendorName);
  }

  Widget _buildDetailRow(String label, String value, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: onTap != null
                ? GestureDetector(
                    onTap: onTap,
                    child: Text(
                      value,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  )
                : Text(
                    value,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
          ),
        ],
      ),
    );
  }

  void _showVendorComparison(String vendorName, String sector) {
    final vendor = _getVendor();
    final sectorAvg = MockDataService.getSectorAverages(sector);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Vendor Comparison (Integrity-Based)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Selected Vendor vs Sector Average',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Divider(),
              _buildComparisonRow('Integrity Score', vendor?.integrityScore.toString() ?? 'N/A', sectorAvg['integrityScore']?.toStringAsFixed(1) ?? sectorAvg['error']),
              _buildComparisonRow('Average Contract Value', FormatUtils.formatINR(vendor != null ? MockDataService.getVendors().firstWhere((v) => v.name == vendorName).totalContracts > 0 ? _calculateVendorAvgValue(vendorName) : 0 : 0), FormatUtils.formatINR(sectorAvg['contractValue'] ?? 0)),
              _buildComparisonRow('Repeated Wins with Same Agency', vendor?.repeatedAgencyWins.toString() ?? 'N/A', sectorAvg['repeatedAgencyWins']?.toStringAsFixed(1) ?? sectorAvg['error']),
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

  double _calculateVendorAvgValue(String vendorName) {
    // Simplified calculation
    final projects = MockDataService.getVendors().where((v) => v.name == vendorName);
    if (projects.isEmpty) return 0;
    // Placeholder: in real app, calculate average contract value for vendor
    return 15000000; // Placeholder value
  }

  List<String> _getSectorComparisons() {
    final sectorAvg = MockDataService.getSectorAverages(widget.project.sector);
    if (sectorAvg.containsKey('error')) {
      return ['Sector average unavailable'];
    }

    final comparisons = <String>[];
    final vendor = _getVendor();

    // Contract value comparison
    final avgContractValue = sectorAvg['contractValue'] as double? ?? 0;
    if (widget.project.contractValue > avgContractValue) {
      comparisons.add('This contract value is higher than the sector average.');
    } else if (widget.project.contractValue < avgContractValue) {
      comparisons.add('This contract value is lower than the sector average.');
    } else {
      comparisons.add('This contract value matches the sector average.');
    }

    // Vendor wins comparison
    if (vendor != null) {
      final avgRepeatedWins = sectorAvg['repeatedAgencyWins'] as double? ?? 0;
      if (vendor.repeatedAgencyWins > avgRepeatedWins) {
        comparisons.add('This vendor has more repeated wins than the typical vendor in this sector.');
      } else if (vendor.repeatedAgencyWins < avgRepeatedWins) {
        comparisons.add('This vendor has fewer repeated wins than the typical vendor in this sector.');
      } else {
        comparisons.add('This vendor has typical repeated wins for this sector.');
      }
    }

    return comparisons;
  }

  List<String> _getHumanCostComparisons() {
    final value = widget.project.contractValue;
    final comparisons = <String>[];

    // Approximate calculations (rough estimates)
    final schoolClassrooms = (value / 50000).round(); // Assuming ~₹50k per classroom
    if (schoolClassrooms > 0) {
      comparisons.add('This amount could have funded approximately $schoolClassrooms primary school classrooms.');
    }

    final hospitals = (value / 50000000).round(); // Assuming ~₹5 crore per district hospital
    if (hospitals > 0) {
      comparisons.add('This amount is equivalent to building $hospitals district hospitals.');
    }

    if (comparisons.isEmpty) {
      comparisons.add('This amount represents significant public investment potential.');
    }

    return comparisons.take(2).toList(); // Limit to 1-2
  }

  List<String> _getPriceBenchmarkComparisons() {
    final sectorAvg = MockDataService.getSectorAverages(widget.project.sector);
    if (sectorAvg.containsKey('error')) {
      return ['Price comparison unavailable due to insufficient sector data.'];
    }

    final avgContractValue = sectorAvg['contractValue'] as double? ?? 0;
    if (avgContractValue == 0) return ['Price comparison unavailable.'];

    final ratio = widget.project.contractValue / avgContractValue;
    final comparisons = <String>[];

    if (ratio > 1.5) {
      comparisons.add('This project is priced higher than the average for similar projects in this sector.');
      comparisons.add('Cost is approximately ${ratio.toStringAsFixed(1)}× the sector baseline.');
    } else if (ratio < 0.8) {
      comparisons.add('This project is priced lower than the average for similar projects in this sector.');
      comparisons.add('Cost is approximately ${ratio.toStringAsFixed(1)}× the sector baseline.');
    } else {
      comparisons.add('This project is priced within the typical range for similar projects in this sector.');
    }

    return comparisons;
  }

  String _getTimelineSignals() {
    final duration = widget.project.deadlineDate.difference(widget.project.issueDate).inDays;
    final signal = 'Awarded in $duration days';

    if (duration < 7) {
      return '$signal (Unusually Short Duration)';
    } else if (duration > 365) {
      return '$signal (Extended Timeline)';
    }
    return signal;
  }

  @override
  Widget build(BuildContext context) {
    final vendor = _getVendor();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Details', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Contract Overview
            const Text(
              'Contract Overview',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            const SizedBox(height: 8),
            _buildDetailRow('Project', widget.project.projectName),
            _buildDetailRow('Vendor', widget.project.vendorName, onTap: () => _showVendorComparison(widget.project.vendorName, widget.project.sector)),
            _buildDetailRow('Agency', widget.project.governmentAgency),
            _buildDetailRow('Total Cost', FormatUtils.formatINR(widget.project.contractValue)),
            _buildDetailRow('Issue Date', widget.project.issueDate.toString().split(' ')[0]),
            _buildDetailRow('Deadline', widget.project.deadlineDate.toString().split(' ')[0]),
            _buildDetailRow('Region', widget.project.region),
            const SizedBox(height: 16),

            // Risk Analysis
            const Text(
              'Risk Analysis',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            const SizedBox(height: 8),
            _buildDetailRow('Corruption Risk Level', RiskUtils.getRiskLevel(widget.project.riskScore).toUpperCase()),
            _buildDetailRow('Corruption Risk Indicator', '${widget.project.riskScore}/100'),
            for (final reason in widget.project.riskReasons) _buildDetailRow('Reason', reason),
            const SizedBox(height: 16),

            // Human Cost Calculator (only for High Risk)
            if (widget.project.riskScore >= 70) ...[
              const Text(
                'What Else Could This Money Have Funded?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Divider(),
              const SizedBox(height: 8),
              const Text(
                'Illustrative comparisons (approximate values):',
                style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 8),
              for (final comparison in _getHumanCostComparisons())
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    comparison,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              const SizedBox(height: 16),
            ],

            // Price Benchmark Story
            const Text(
              'Price Comparison with Similar Projects',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            const SizedBox(height: 8),
            for (final comparison in _getPriceBenchmarkComparisons())
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  comparison,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            const SizedBox(height: 16),

            // Red-Flag Sprints
            const Text(
              'Project Timeline Signals',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            const SizedBox(height: 8),
            _buildDetailRow('Tender Published', widget.project.issueDate.toString().split(' ')[0]),
            _buildDetailRow('Deadline', widget.project.deadlineDate.toString().split(' ')[0]),
            _buildDetailRow('Duration', _getTimelineSignals()),
            const SizedBox(height: 8),
            const Text(
              'Rapid approvals may reduce competition and oversight.',
              style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 16),

            // Explainability
            const Text(
              'How this Corruption Risk Indicator was calculated',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            const SizedBox(height: 8),
            const Text(
              'This indicator is based on ethical AI analysis of procurement patterns:',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 8),
            for (final reason in widget.project.riskReasons)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontSize: 14)),
                    Expanded(
                      child: Text(
                        reason,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),

            // Spending Timeline
            const Text(
              'Spending Timeline',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            const SizedBox(height: 8),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  barGroups: widget.project.spendingTimeline.asMap().entries.map((entry) {
                    return BarChartGroupData(
                      x: entry.key,
                      barRods: [
                        BarChartRodData(
                          toY: entry.value,
                          color: Colors.blue,
                        ),
                      ],
                    );
                  }).toList(),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) => Text('M${value.toInt() + 1}'),
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(show: false),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Sector Comparison
            const Text(
              'Sector Comparison',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            const SizedBox(height: 8),
            for (final comparison in _getSectorComparisons())
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  comparison,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            const SizedBox(height: 16),

            // Vendor Analysis
            if (vendor != null) ...[
              const Text(
                'Vendor Analysis',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Divider(),
              const SizedBox(height: 8),
              _buildDetailRow('Vendor Score', '${vendor.integrityScore}/100'),
              _buildDetailRow('Total Contracts', vendor.totalContracts.toString()),
              _buildDetailRow('Repeated Agency Wins', vendor.repeatedAgencyWins.toString()),
              _buildDetailRow('Repeated Region Wins', vendor.repeatedRegionWins.toString()),
              _buildDetailRow('Pricing Fairness', vendor.avgPriceDeviation < 0.1 ? 'Fair' : 'Above average'),
              const SizedBox(height: 16),
            ],

            // Immutable Record Notice
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.blue[50],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'This record is immutable after publication (simulated). All changes are logged for public review.',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Published on: ${widget.project.issueDate.toString().split(' ')[0]}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Change Log:',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const Text('• Record created', style: TextStyle(fontSize: 12)),
                  const Text('• Deadline published', style: TextStyle(fontSize: 12)),
                  const Text('• Vendor assigned', style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Disclaimer
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.grey[100],
              child: const Text(
                'Disclaimer: This system highlights risk patterns, not criminal guilt. All assessments are based on available data and should be verified through official channels.',
                style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
              ),
            ),
            const SizedBox(height: 16),

            // Export / Share Simulation
            Center(
              child: ElevatedButton(
                onPressed: null, // Disabled
                child: const Text('Export Risk Summary (PDF) — Coming Soon'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}