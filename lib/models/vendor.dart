class Vendor {
  String name;
  int integrityScore;
  int totalContracts;
  double avgPriceDeviation;
  int repeatedAgencyWins;
  int repeatedRegionWins;

  Vendor({
    required this.name,
    required this.integrityScore,
    required this.totalContracts,
    required this.avgPriceDeviation,
    required this.repeatedAgencyWins,
    required this.repeatedRegionWins,
  });
}