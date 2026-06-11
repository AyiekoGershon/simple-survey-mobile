import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../models/survey.dart';
import '../services/api_service.dart';
import 'respond_survey_screen.dart';

class RespondScreen extends StatefulWidget {
  final Map<String, dynamic>? userInfo;

  const RespondScreen({super.key, this.userInfo});

  @override
  State<RespondScreen> createState() => _RespondScreenState();
}

class _RespondScreenState extends State<RespondScreen> {
  late Future<List<Survey>> _surveysFuture;
  List<Survey> _surveys = [];
  int? _selectedSurveyId;

  @override
  void initState() {
    super.initState();
    _loadSurveys();
  }

  void _loadSurveys() {
    _surveysFuture = ApiService.getSurveys(activeOnly: true).then((surveys) {
      setState(() {
        _surveys = surveys;
      });
      return surveys;
    }).catchError((e) {
      Fluttertoast.showToast(msg: 'Error: $e', backgroundColor: Colors.red);
      return <Survey>[];
    });
  }

  @override
  Widget build(BuildContext context) {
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
                  const Text('✏️ Respond to Survey', style: TextStyle(fontSize: 20)),
                  const SizedBox(height: 16),
                  const Text('No active surveys available'),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _loadSurveys();
                      });
                    },
                    child: const Text('Refresh'),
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
                const Text(
                  '✏️ Respond to Survey',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Select a Survey',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 12),
                        DropdownButton<int>(
                          isExpanded: true,
                          hint: const Text('-- Choose a survey --'),
                          value: _selectedSurveyId,
                          onChanged: (value) {
                            setState(() {
                              _selectedSurveyId = value;
                            });
                          },
                          items: _surveys.map((survey) {
                            return DropdownMenuItem<int>(
                              value: survey.id,
                              child: Text('${survey.name} (ID: ${survey.id})'),
                            );
                          }).toList(),
                        ),
                        if (_selectedSurveyId != null) ...[
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => RespondSurveyScreen(
                                      surveyId: _selectedSurveyId!,
                                    ),
                                  ),
                                );
                              },
                              child: const Text('Start Survey'),
                            ),
                          ),
                        ],
                      ],
                    ),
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
