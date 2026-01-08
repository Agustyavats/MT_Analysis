import 'package:flutter/material.dart';
import '../models/project.dart';
import '../services/mock_data_service.dart';
import '../utils/risk_utils.dart';
import '../utils/format_utils.dart';
import 'project_detail_page.dart';
import 'top_vendors_page.dart';
import 'methodology_screen.dart';

class ProjectSearchDelegate extends SearchDelegate<Project?> {
  final List<Project> projects;

  ProjectSearchDelegate(this.projects);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = projects.where((project) {
      return project.projectName.toLowerCase().contains(query.toLowerCase()) ||
          project.vendorName.toLowerCase().contains(query.toLowerCase()) ||
          project.governmentAgency.toLowerCase().contains(query.toLowerCase());
    }).toList();

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final project = results[index];
        return ListTile(
          title: Text(project.projectName),
          subtitle: Text('${project.governmentAgency} • ${FormatUtils.formatINR(project.contractValue)}'),
          onTap: () {
            close(context, project);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProjectDetailPage(project: project),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = projects.where((project) {
      return project.projectName.toLowerCase().contains(query.toLowerCase()) ||
          project.vendorName.toLowerCase().contains(query.toLowerCase()) ||
          project.governmentAgency.toLowerCase().contains(query.toLowerCase());
    }).toList();

    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final project = suggestions[index];
        return ListTile(
          title: Text(project.projectName),
          subtitle: Text('${project.governmentAgency} • ${FormatUtils.formatINR(project.contractValue)}'),
          onTap: () {
            query = project.projectName;
            showResults(context);
          },
        );
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Project> _allProjects = [];
  List<Project> _filteredProjects = [];
  String _selectedRiskLevel = 'All';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    _allProjects = await MockDataService.loadProjects();
    _filteredProjects = _allProjects;
    setState(() {});
  }

  void _filterProjects() {
    setState(() {
      _filteredProjects = _allProjects.where((project) {
        return _selectedRiskLevel == 'All' || RiskUtils.getRiskLevel(project.riskScore) == _selectedRiskLevel;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FraudGuard', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(context: context, delegate: ProjectSearchDelegate(_allProjects));
            },
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MethodologyScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filters
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Wrap(
              spacing: 8.0,
              children: ['All', 'Low', 'Medium', 'High'].map((level) {
                return ChoiceChip(
                  label: Text(level),
                  selected: _selectedRiskLevel == level,
                  onSelected: (selected) {
                    setState(() {
                      _selectedRiskLevel = level;
                      _filterProjects();
                    });
                  },
                );
              }).toList(),
            ),
          ),
          // Projects list
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _filteredProjects.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final project = _filteredProjects[index];
                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProjectDetailPage(project: project),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        // Left side: Name and agency
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                project.projectName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                project.governmentAgency,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Right side: Value and risk
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                FormatUtils.formatINR(project.contractValue),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.green,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: RiskUtils.getRiskColor(project.riskScore),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  RiskUtils.getRiskLevel(project.riskScore).toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // Navigation
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TopVendorsPage()),
                );
              },
              child: const Text('Top Vendors'),
            ),
          ),
          // Risk Color Legend
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Green — Low Risk', style: TextStyle(fontSize: 12, color: Colors.green)),
                SizedBox(width: 16),
                Text('Orange — Medium Risk', style: TextStyle(fontSize: 12, color: Colors.orange)),
                SizedBox(width: 16),
                Text('Red — High Risk', style: TextStyle(fontSize: 12, color: Colors.red)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}