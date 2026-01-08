import 'package:flutter/services.dart';
import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import '../models/project.dart';
import '../models/vendor.dart';
import '../utils/risk_utils.dart';

class MockDataService {
  static List<Vendor>? _vendors;
  static List<Project>? _projects;

  /// Load all projects from the main dataset
  static Future<List<Project>> loadProjects() async {
    final List<Project> projects = [];

    try {
      projects.addAll(await _loadProjectsCSV('assets/data/mtanalysis.csv'));
    } catch (e) {
      print('Error loading mtanalysis.csv: $e');
    }

    if (projects.isEmpty) {
      throw Exception('No CSV data loaded. Please ensure mtanalysis.csv is present in assets/data/');
    }

    _vendors = generateVendors(projects);
    _projects = projects;

    return projects;
  }

  static List<Vendor> getVendors() {
    return _vendors ?? [];
  }

  static List<Vendor> getTopVendors() {
    final vendors = getVendors();
    vendors.sort((a, b) => b.integrityScore.compareTo(a.integrityScore));
    return vendors.take(5).toList();
  }

  /// Get sector averages for vendor comparison
  static Map<String, dynamic> getSectorAverages(String sector) {
    final projects = _projects ?? [];
    final sectorProjects = projects.where((p) => p.sector.toLowerCase() == sector.toLowerCase()).toList();
    if (sectorProjects.isEmpty) return {'error': 'Insufficient Data'};

    final vendors = generateVendors(sectorProjects);
    if (vendors.isEmpty) return {'error': 'Insufficient Data'};

    final avgIntegrity = vendors.map((v) => v.integrityScore).reduce((a, b) => a + b) / vendors.length;
    final avgContractValue = sectorProjects.map((p) => p.contractValue).reduce((a, b) => a + b) / sectorProjects.length;
    final avgRepeatedWins = vendors.map((v) => v.repeatedAgencyWins).reduce((a, b) => a + b) / vendors.length;

    return {
      'integrityScore': avgIntegrity,
      'contractValue': avgContractValue,
      'repeatedAgencyWins': avgRepeatedWins,
    };
  }

  /// Load and normalize the projects CSV dataset
  static Future<List<Project>> _loadProjectsCSV(String path) async {
    final raw = await rootBundle.loadString(path);
    final rows = const CsvToListConverter(eol: '\n').convert(raw);

    if (rows.isEmpty) return [];

    final headers = rows.first.map((e) => e.toString().toLowerCase()).toList();
    final dataRows = rows.skip(1);

    List<Project> projects = [];

    for (final row in dataRows) {
      // Skip empty rows
      if (row.every((cell) => cell.toString().trim().isEmpty)) {
        print('Skipping empty row in $path');
        continue;
      }

      try {
        final map = <String, dynamic>{};
        for (int i = 0; i < headers.length && i < row.length; i++) {
          map[headers[i]] = row[i];
        }

        final project = _mapRowToProject(map);
        if (project != null) {
          projects.add(project);
        } else {
          print('Skipping invalid row in $path: $row');
        }
      } catch (e) {
        print('Error processing row in $path: $e');
      }
    }

    return projects;
  }

  /// Normalize CSV row → Project
  static Project? _mapRowToProject(Map<String, dynamic> row) {
    final projectId = row['project_id']?.toString().trim() ?? '';
    final projectName = row['project_name']?.toString().trim() ?? 'Unnamed Project';
    final governmentAgency = row['government_agency']?.toString().trim() ?? 'Unknown Agency';
    final vendorName = row['vendor_name']?.toString().trim() ?? 'Unknown Vendor';
    final sector = row['sector']?.toString().trim() ?? '';
    final region = row['region']?.toString().trim() ?? 'India';

    // Contract value: use contract_value_inr if available, else estimate
    double contractValue = 0.0;
    final valueInr = row['contract_value_inr']?.toString().trim();
    if (valueInr != null && valueInr.isNotEmpty) {
      contractValue = double.tryParse(valueInr.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    } else {
      // Fallback estimation based on sector
      switch (sector.toLowerCase()) {
        case 'infrastructure':
          contractValue = 50_000_000;
          break;
        case 'health':
          contractValue = 20_000_000;
          break;
        case 'education':
          contractValue = 15_000_000;
          break;
        default:
          contractValue = 10_000_000;
      }
    }

    final issueDate = _parseDate(row['issue_date']);
    final deadlineDate = _parseDate(row['deadline_date']);

    final riskHint = row['risk_hint']?.toString().trim() ?? '';

    // Calculate base risk
    final risk = RiskUtils.calculateRisk(
      contractValue: contractValue,
      issueDate: issueDate,
      deadlineDate: deadlineDate,
      vendor: vendorName,
      agency: governmentAgency,
    );

    // Add risk hint to reasons
    final riskReasons = [...risk.reasons];
    if (riskHint.isNotEmpty) {
      riskReasons.add(riskHint);
    }

    return Project(
      id: projectId.isNotEmpty ? projectId : '${vendorName}_${projectName.hashCode}',
      projectName: projectName,
      vendorName: vendorName,
      governmentAgency: governmentAgency,
      sector: sector,
      region: region,
      contractValue: contractValue,
      issueDate: issueDate,
      deadlineDate: deadlineDate,
      riskScore: risk.score,
      riskReasons: riskReasons,
      spendingTimeline: _generateSpendingTimeline(contractValue),
    );
  }

  /// Vendor analytics derived from projects
  static List<Vendor> generateVendors(List<Project> projects) {
    final Map<String, List<Project>> grouped = {};

    for (final p in projects) {
      grouped.putIfAbsent(p.vendorName, () => []).add(p);
    }

    return grouped.entries.map((entry) {
      final vendorProjects = entry.value;

      final repeatedAgencyWins = _countRepeats(
        vendorProjects.map((p) => p.governmentAgency),
      );

      final repeatedRegionWins = _countRepeats(
        vendorProjects.map((p) => p.region),
      );

      final avgDeviation = RiskUtils.averagePriceDeviation(vendorProjects);

      final integrityScore = RiskUtils.calculateVendorIntegrity(
        totalContracts: vendorProjects.length,
        repeatedAgencyWins: repeatedAgencyWins,
        repeatedRegionWins: repeatedRegionWins,
        avgPriceDeviation: avgDeviation,
      );

      return Vendor(
        name: entry.key,
        integrityScore: integrityScore,
        totalContracts: vendorProjects.length,
        avgPriceDeviation: avgDeviation,
        repeatedAgencyWins: repeatedAgencyWins,
        repeatedRegionWins: repeatedRegionWins,
      );
    }).toList();
  }

  // ----------------- HELPERS -----------------

  static DateTime _parseDate(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return DateTime.now();
    }

    final str = value.toString().trim();

    // Try common formats
    final formats = [
      'dd/MM/yyyy', // 15/12/2023
      'dd-MM-yyyy', // 15-12-2023
      'yyyy-MM-dd', // 2023-12-15
      'MM/dd/yyyy', // 12/15/2023
      'yyyy/MM/dd', // 2023/12/15
      'dd MMM yyyy', // 15 Dec 2023
      'MMM dd, yyyy', // Dec 15, 2023
    ];

    for (final format in formats) {
      try {
        final date = DateFormat(format).parse(str);
        return date;
      } catch (_) {
        // Continue to next format
      }
    }

    // Try ISO format
    try {
      return DateTime.parse(str);
    } catch (_) {
      // Fallback to now
    }

    return DateTime.now();
  }

  static int _countRepeats(Iterable<String> values) {
    final counts = <String, int>{};
    for (final v in values) {
      counts[v] = (counts[v] ?? 0) + 1;
    }
    return counts.values.where((c) => c > 1).fold(0, (a, b) => a + b);
  }

  static List<double> _generateSpendingTimeline(double total) {
    if (total <= 0) return [];
    return [
      total * 0.15,
      total * 0.35,
      total * 0.65,
      total * 1.0,
    ];
  }
}
