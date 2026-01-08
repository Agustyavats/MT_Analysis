class Project {
  final String id;
  final String projectName;
  final String vendorName;
  final String governmentAgency;
  final String sector;
  final String region;
  final double contractValue;
  final DateTime issueDate;
  final DateTime deadlineDate;
  int riskScore;
  List<String> riskReasons;
  final List<double> spendingTimeline;

  Project({
    required this.id,
    required this.projectName,
    required this.vendorName,
    required this.governmentAgency,
    required this.sector,
    required this.region,
    required this.contractValue,
    required this.issueDate,
    required this.deadlineDate,
    required this.riskScore,
    required this.riskReasons,
    required this.spendingTimeline,
  });
}