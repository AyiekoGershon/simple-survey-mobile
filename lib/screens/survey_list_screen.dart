import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../models/survey.dart';
import '../services/api_service.dart';
import 'survey_detail_screen.dart';
import 'create_survey_screen.dart';

class SurveyListScreen extends StatefulWidget {
  final Map<String, dynamic>? userInfo;

  const SurveyListScreen({super.key, this.userInfo});

  @override
  State<SurveyListScreen> createState() => _SurveyListScreenState();
}

class _SurveyListScreenState extends State<SurveyListScreen> {
  late Future<List<Survey>> _surveysFuture;
  List<Survey> _surveys = [];
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _isAdmin = widget.userInfo?['role'] == 'admin';
    _loadSurveys();
  }

  void _loadSurveys() {
    _surveysFuture = ApiService.getSurveys(activeOnly: false).then((surveys) {
      setState(() {
        _surveys = surveys;
      });
      return surveys;
    }).catchError((e) {
      Fluttertoast.showToast(msg: 'Error: $e', backgroundColor: Colors.red);
      return <Survey>[];
    });
  }

  Future<void> _editSurvey(Survey survey) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateSurveyScreen(survey: survey),
      ),
    );
    if (result == true) _loadSurveys();
  }

  @override
  Widget build(BuildContext context) {
    final activeSurveys = _surveys.where((s) => s.isActive).toList();
    final inactiveSurveys = _surveys.where((s) => !s.isActive).toList();

    return Scaffold(
      body: FutureBuilder<List<Survey>>(
        future: _surveysFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Failed to load surveys'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _loadSurveys();
                      });
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (_surveys.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('📝 No surveys yet', style: TextStyle(fontSize: 20)),
                  const SizedBox(height: 16),
                  const Text('Create your first survey to start collecting responses'),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () async {
                      final result = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(builder: (_) => const CreateSurveyScreen()),
                      );
                      if (result == true) {
                        _loadSurveys();
                      }
                    },
                    child: const Text('Create Survey'),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '📊 Survey Management',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final result = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(builder: (_) => const CreateSurveyScreen()),
                        );
                        if (result == true) {
                          _loadSurveys();
                        }
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('New Survey'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if (activeSurveys.isNotEmpty) ...[
                  Text(
                    'Active Surveys (${activeSurveys.length})',
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  ...activeSurveys.map((survey) => _buildSurveyCard(survey, true)),
                ],
                if (inactiveSurveys.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    'Recently Deleted (${inactiveSurveys.length})',
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  ...inactiveSurveys.map((survey) => _buildSurveyCard(survey, false)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSurveyCard(Survey survey, bool isActive) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        survey.name,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Chip(
                      label: Text(isActive ? 'Active' : 'Deleted'),
                      backgroundColor: isActive
                          ? Colors.green.withValues(alpha: 0.2)
                          : Colors.red.withValues(alpha: 0.2),
                      labelStyle: TextStyle(
                        color: isActive ? Colors.green[700] : Colors.red[700],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  survey.description.isEmpty ? 'No description' : survey.description,
                  style: const TextStyle(color: Colors.grey),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      '📅 ${survey.createdAt}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      '🆔 #${survey.id}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (isActive) ...[
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                        builder: (_) => SurveyDetailScreen(surveyId: survey.id, userInfo: widget.userInfo),
                        ),
                      );
                    },
                    child: const Text('View'),
                  ),
                  if (_isAdmin) ...[
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => _editSurvey(survey),
                      child: const Text('✏️ Edit'),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () async {
                        if (await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Delete Survey'),
                            content: const Text(
                              'Are you sure you want to delete this survey?\n\n'
                              'Tap OK to permanently delete or Cancel to soft delete.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Soft Delete'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Permanent'),
                              ),
                            ],
                          ),
                        ) !=
                            null) {
                          if (!mounted) return;
                          final hardDelete = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Confirm Delete'),
                              content: const Text('This action cannot be undone.'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          );

                          if (hardDelete == true) {
                            try {
                              await ApiService.deleteSurvey(survey.id, softDelete: false);
                              Fluttertoast.showToast(msg: 'Survey permanently deleted');
                              _loadSurveys();
                            } catch (e) {
                              Fluttertoast.showToast(msg: 'Error: $e', backgroundColor: Colors.red);
                            }
                          }
                        }
                      },
                      child: const Text('Delete', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ] else ...[
                  TextButton(
                    onPressed: () async {
                      try {
                        await ApiService.updateSurvey(survey.id, isActive: true);
                        Fluttertoast.showToast(msg: 'Survey restored');
                        _loadSurveys();
                      } catch (e) {
                        Fluttertoast.showToast(msg: 'Error: $e', backgroundColor: Colors.red);
                      }
                    },
                    child: const Text('Restore'),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () async {
                      if (await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Permanently Delete'),
                          content: const Text('This action cannot be undone.'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      ) ==
                          true) {
                        try {
                          await ApiService.deleteSurvey(survey.id, softDelete: false);
                          Fluttertoast.showToast(msg: 'Survey permanently deleted');
                          _loadSurveys();
                        } catch (e) {
                          Fluttertoast.showToast(msg: 'Error: $e', backgroundColor: Colors.red);
                        }
                      }
                    },
                    child: const Text('Delete', style: TextStyle(color: Colors.red)),
                  ),
                ],

              ],
            ),
          ),
        ],
      ),
    );
  }
}
