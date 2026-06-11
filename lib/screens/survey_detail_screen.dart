import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../models/survey.dart';
import '../services/api_service.dart';
import 'add_question_screen.dart';

class SurveyDetailScreen extends StatefulWidget {
  final int surveyId;
  final Map<String, dynamic>? userInfo;

  const SurveyDetailScreen({super.key, required this.surveyId, this.userInfo});

  @override
  State<SurveyDetailScreen> createState() => _SurveyDetailScreenState();
}

class _SurveyDetailScreenState extends State<SurveyDetailScreen> {
  late Future<Survey> _surveyFuture;
  late Future<List<Question>> _questionsFuture;
  late Future<Map<String, dynamic>> _responsesFuture;
  int _selectedTab = 0;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _isAdmin = widget.userInfo?['role'] == 'admin';
    _loadData();
  }

  void _loadData() {
    _surveyFuture = ApiService.getSurvey(widget.surveyId);
    _questionsFuture = ApiService.getQuestions(widget.surveyId);
    _responsesFuture = ApiService.getResponses(widget.surveyId, page: 1, pageSize: 100);
  }

  void _copyShareLink() {
    final url = 'https://survey-api-luh9.onrender.com/respond?survey_id=${widget.surveyId}';
    Clipboard.setData(ClipboardData(text: url));
    Fluttertoast.showToast(msg: 'Survey link copied!');
  }

  void _editQuestion(Question question) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddQuestionScreen(
          surveyId: widget.surveyId,
          question: question,
        ),
      ),
    );
    if (result == true) setState(() => _loadData());
  }

  void _viewResponseDetail(Response response) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Response #${response.id}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _detailRow('Email', response.email),
              _detailRow('Date', response.date),
              const Divider(),
              const Text('Answers', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              ...response.answers.entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.key, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                    const SizedBox(height: 2),
                    Text(e.value, style: const TextStyle(fontSize: 14)),
                  ],
                ),
              )),
              if (response.certificates.isNotEmpty) ...[
                const Divider(),
                const Text('Uploaded Files', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                ...response.certificates.map((cert) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.attach_file, size: 16),
                      const SizedBox(width: 8),
                      Expanded(child: Text(cert.filename, style: const TextStyle(fontSize: 12))),
                      TextButton.icon(
                        onPressed: () {
                          final downloadUrl = '${ApiService.baseUrl}/certificates/${cert.id}/download';
                          Clipboard.setData(ClipboardData(text: downloadUrl));
                          Fluttertoast.showToast(msg: 'Download link copied!');
                        },
                        icon: const Icon(Icons.download, size: 16),
                        label: const Text('Copy Link', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                )),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text('$label:', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Survey Details')),
      body: FutureBuilder<(Survey, List<Question>, Map<String, dynamic>)>(
        future: Future.wait([_surveyFuture, _questionsFuture, _responsesFuture]).then(
          (results) => (
            results[0] as Survey,
            results[1] as List<Question>,
            results[2] as Map<String, dynamic>,
          ),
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

          final (survey, questions, responseData) = snapshot.data!;
          final responses = responseData['responses'] as List<Response>;
          final totalResponses = responseData['total'] as int;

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
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                survey.name,
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.share),
                              tooltip: 'Copy share link',
                              onPressed: _copyShareLink,
                            ),
                          ],
                        ),
                        if (survey.description.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(survey.description, style: const TextStyle(color: Colors.grey)),
                        ],
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  Text(questions.length.toString(),
                                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                  const Text('Questions'),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                children: [
                                  Text(totalResponses.toString(),
                                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                  const Text('Responses'),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (_isAdmin) ...[
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    final result = await Navigator.push<bool>(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AddQuestionScreen(surveyId: widget.surveyId),
                                      ),
                                    );
                                    if (result == true) setState(() => _loadData());
                                  },
                                  icon: const Icon(Icons.add),
                                  label: const Text('Add Question'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _copyShareLink,
                                  icon: const Icon(Icons.link),
                                  label: const Text('Share'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedTab = 0),
                          child: Column(
                            children: [
                              Text(
                                'Questions (${questions.length})',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: _selectedTab == 0 ? Colors.blue : Colors.grey,
                                ),
                              ),
                              if (_selectedTab == 0)
                                Container(
                                  height: 2,
                                  color: Colors.blue,
                                  margin: const EdgeInsets.only(top: 8),
                                )
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedTab = 1),
                          child: Column(
                            children: [
                              Text(
                                'Responses (${responses.length})',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: _selectedTab == 1 ? Colors.blue : Colors.grey,
                                ),
                              ),
                              if (_selectedTab == 1)
                                Container(
                                  height: 2,
                                  color: Colors.blue,
                                  margin: const EdgeInsets.only(top: 8),
                                )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (_selectedTab == 0)
                  if (questions.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Text('No questions yet'),
                      ),
                    )
                  else
                    Column(
                      children: questions
                          .map((q) => Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              q.text,
                                              style: const TextStyle(fontWeight: FontWeight.w600),
                                            ),
                                          ),
                                          Chip(
                                            label: Text(q.type.replaceAll('_', ' ')),
                                            backgroundColor: Colors.blue.withValues(alpha: 0.1),
                                          ),
                                        ],
                                      ),
                                      if (q.description.isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        Text(q.description, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                      ],
                                      if (q.options.isNotEmpty) ...[
                                        const SizedBox(height: 12),
                                        ...q.options.map((opt) => Padding(
                                              padding: const EdgeInsets.only(bottom: 4),
                                              child: Text('• ${opt.label}',
                                                  style: const TextStyle(fontSize: 12)),
                                            )),
                                      ],
                                      const SizedBox(height: 12),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(q.required ? '✅ Required' : '❌ Optional',
                                              style: const TextStyle(fontSize: 12)),
                                          Row(
                                            children: [
                                              if (_isAdmin) ...[
                                                TextButton.icon(
                                                  onPressed: () => _editQuestion(q),
                                                  icon: const Icon(Icons.edit, size: 16),
                                                  label: const Text('Edit', style: TextStyle(fontSize: 12)),
                                                ),
                                                const SizedBox(width: 4),
                                              ],
                                              TextButton.icon(
                                                onPressed: () async {
                                                  if (await showDialog<bool>(
                                                    context: context,
                                                    builder: (context) => AlertDialog(
                                                      title: const Text('Delete Question'),
                                                      content: const Text('Are you sure?'),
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
                                                      await ApiService.deleteQuestion(q.id);
                                                      Fluttertoast.showToast(msg: 'Question deleted');
                                                      setState(() => _loadData());
                                                    } catch (e) {
                                                      Fluttertoast.showToast(
                                                        msg: 'Error: $e',
                                                        backgroundColor: Colors.red,
                                                      );
                                                    }
                                                  }
                                                },
                                                icon: const Icon(Icons.delete, size: 16),
                                                label: const Text('Delete', style: TextStyle(fontSize: 12)),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ))
                          .toList(),
                    )
                else
                  if (responses.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Text('No responses yet'),
                      ),
                    )
                  else
                    Column(
                      children: responses
                          .map((r) => Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text('#${r.id}',
                                                  style: const TextStyle(fontWeight: FontWeight.w600)),
                                              Text(r.email, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                            ],
                                          ),
                                          Row(
                                            children: [
                                              Text(r.date, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                              const SizedBox(width: 8),
                                              TextButton(
                                                onPressed: () => _viewResponseDetail(r),
                                                child: const Text('View', style: TextStyle(fontSize: 12)),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      ...r.answers.entries.take(3).map((entry) => Padding(
                                            padding: const EdgeInsets.only(bottom: 8),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(entry.key,
                                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                                Text(entry.value,
                                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis),
                                              ],
                                            ),
                                          )),
                                      if (r.answers.length > 3)
                                        Text('+${r.answers.length - 3} more answers',
                                            style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                    ],
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}
