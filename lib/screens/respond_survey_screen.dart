import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:file_picker/file_picker.dart';
import '../models/survey.dart';
import '../services/api_service.dart';

class RespondSurveyScreen extends StatefulWidget {
  final int surveyId;

  const RespondSurveyScreen({super.key, required this.surveyId});

  @override
  State<RespondSurveyScreen> createState() => _RespondSurveyScreenState();
}

class _RespondSurveyScreenState extends State<RespondSurveyScreen> {
  late Future<Survey> _surveyFuture;
  late Future<List<Question>> _questionsFuture;
  String? _email;
  final Map<String, dynamic> _answers = {};
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _surveyFuture = ApiService.getSurvey(widget.surveyId);
    _questionsFuture = ApiService.getQuestions(widget.surveyId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Respond to Survey')),
      body: FutureBuilder<(Survey, List<Question>)>(
        future: Future.wait([_surveyFuture, _questionsFuture]).then(
          (results) => (results[0] as Survey, results[1] as List<Question>),
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Failed to load survey'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            );
          }

          final (survey, questions) = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          survey.name,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        if (survey.description.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(survey.description, style: const TextStyle(color: Colors.grey)),
                        ],
                        const SizedBox(height: 16),
                        TextField(
                          onChanged: (value) => _email = value,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: 'Your Email',
                            hintText: 'your@email.com',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...questions.map((question) => _buildQuestionWidget(question)),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isSubmitting ? null : () => _submitResponse(questions),
                            child: _isSubmitting
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Text('📨 Submit Response'),
                          ),
                        ),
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

  Widget _buildQuestionWidget(Question question) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        question.text,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                      ),
                    ),
                    if (question.required)
                      const Text('*', style: TextStyle(color: Colors.red, fontSize: 18)),
                  ],
                ),
                if (question.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(question.description, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
                const SizedBox(height: 12),
                if (question.type == 'short_text')
                  TextField(
                    onChanged: (value) => _answers[question.name] = value,
                    decoration: InputDecoration(
                      hintText: 'Your answer...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  )
                else if (question.type == 'long_text')
                  TextField(
                    onChanged: (value) => _answers[question.name] = value,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Your answer...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  )
                else if (question.type == 'email')
                  TextField(
                    onChanged: (value) => _answers[question.name] = value,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: 'email@example.com',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  )
                else if (question.type == 'single_choice')
                  RadioGroup<String>(
                    groupValue: _answers[question.name] as String?,
                    onChanged: (value) {
                      setState(() {
                        _answers[question.name] = value;
                      });
                    },
                    child: Column(
                      children: question.options
                          .map((option) => RadioListTile<String>(
                                title: Text(option.label),
                                value: option.value,
                                contentPadding: EdgeInsets.zero,
                              ))
                          .toList(),
                    ),
                  )
                else if (question.type == 'multiple_choice')
                  Column(
                    children: question.options
                        .map((option) {
                          final values = (_answers[question.name] as List<String>?) ?? [];
                          return CheckboxListTile(
                            title: Text(option.label),
                            value: values.contains(option.value),
                            onChanged: (checked) {
                              setState(() {
                                if (_answers[question.name] == null) {
                                  _answers[question.name] = <String>[];
                                }
                                final vals = _answers[question.name] as List<String>;
                                if (checked == true) {
                                  vals.add(option.value);
                                } else {
                                  vals.remove(option.value);
                                }
                              });
                            },
                            contentPadding: EdgeInsets.zero,
                          );
                        })
                        .toList(),
                  )
                else if (question.type == 'file')
                  ElevatedButton.icon(
                    onPressed: () async {
                      final result = await FilePicker.pickFiles();
                      if (result != null) {
                        setState(() {
                          _answers[question.name] = result.files.single;
                        });
                      }
                    },
                    icon: const Icon(Icons.upload_file),
                    label: Text(
                      _answers[question.name] != null ? 'File selected' : 'Choose file',
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  void _submitResponse(List<Question> questions) async {
    // Validate email
    if (_email == null || _email!.isEmpty) {
      Fluttertoast.showToast(msg: 'Please enter your email', backgroundColor: Colors.red);
      return;
    }

    // Validate required fields
    for (final question in questions) {
      if (question.required) {
        if (question.type == 'multiple_choice') {
          final values = _answers[question.name] as List<String>? ?? [];
          if (values.isEmpty) {
            Fluttertoast.showToast(
              msg: 'Please answer: ${question.text}',
              backgroundColor: Colors.red,
            );
            return;
          }
        } else if ((_answers[question.name] ?? '').toString().isEmpty) {
          Fluttertoast.showToast(
            msg: 'Please answer: ${question.text}',
            backgroundColor: Colors.red,
          );
          return;
        }
      }
    }

    setState(() => _isSubmitting = true);

    try {
      final stringAnswers = <String, String>{};
      String? filePath;

      for (final entry in _answers.entries) {
        if (entry.value is PlatformFile) {
          filePath = (entry.value as PlatformFile).path;
          stringAnswers[entry.key] = (entry.value as PlatformFile).name;
        } else if (entry.value is List) {
          stringAnswers[entry.key] = (entry.value as List<String>).join(',');
        } else {
          stringAnswers[entry.key] = entry.value.toString();
        }
      }

      await ApiService.submitResponse(
        widget.surveyId,
        _email!,
        stringAnswers,
        filePath: filePath,
      );

      Fluttertoast.showToast(msg: 'Response submitted successfully!');
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e', backgroundColor: Colors.red);
    } finally {
      setState(() => _isSubmitting = false);
    }
  }
}
