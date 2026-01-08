import 'package:flutter/material.dart';
import '../models/project.dart';

class RiskResult {
  final int score;
  final List<String> reasons;

  RiskResult(this.score, this.reasons);
}

class RiskUtils {
  /// Returns the color based on risk score
  static Color getRiskColor(int score) {
    if (score > 70) return Colors.red;
    if (score >= 40) return Colors.orange;
    return Colors.green;
  }

  /// Returns the risk level string
  static String getRiskLevel(int score) {
    if (score > 70) return 'High';
    if (score >= 40) return 'Medium';
    return 'Low';
  }

  /// Calculate risk for a project
  static RiskResult calculateRisk({
    required double contractValue,
    required DateTime issueDate,
    required DateTime deadlineDate,
    required String vendor,
    required String agency,
  }) {
    int score = 0;
    List<String> reasons = [];

    if (contractValue > 1000000) {
      score += 20;
      reasons.add('Large contract value');
    }

    final duration = deadlineDate.difference(issueDate).inDays;
    if (duration < 30) {
      score += 30;
      reasons.add('Short tender period');
    }

    // Add more rules as needed

    if (reasons.isEmpty) {
      reasons.add('No significant risk factors');
    }

    return RiskResult(score.clamp(0, 100), reasons);
  }

  /// Calculate average price deviation for vendor projects
  static double averagePriceDeviation(List<Project> projects) {
    if (projects.isEmpty) return 0.0;
    // Simple calculation, assume average deviation
    return 0.1; // Placeholder
  }

  /// Calculate vendor integrity score
  static int calculateVendorIntegrity({
    required int totalContracts,
    required int repeatedAgencyWins,
    required int repeatedRegionWins,
    required double avgPriceDeviation,
  }) {
    double score = 100;
    score -= avgPriceDeviation * 100;
    score -= repeatedAgencyWins * 5;
    score -= repeatedRegionWins * 3;
    return score.clamp(0, 100).toInt();
  }
}