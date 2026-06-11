import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../models/survey.dart';
import '../services/api_service.dart';

class AddQuestionScreen extends StatefulWidget {
  final int surveyId;
  final Question? question;

  const AddQuestionScreen({super.key, required this.surveyId, this.question});

  @override
  State<AddQuestionScreen> createState() => _AddQuestionScreenState();
}

class _AddQuestionScreenState extends State<AddQuestionScreen> {
  final _nameController = TextEditingController();
  final _textController = TextEditingController();
  final _descriptionController = TextEditingController();
  late String _selectedType;
  late bool _isRequired;
  List<Map<String, String>> _options = [];
  String _selectedFileFormat = '.pdf';
  int _maxFileSize = 5;
  bool _allowMultipleFiles = true;
  bool _isSubmitting = false;
  bool get _isEditing => widget.question != null;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.question?.type ?? 'short_text';
    _isRequired = widget.question?.required ?? true;
    if (_isEditing) {
      final q = widget.question!;
      _nameController.text = q.name;
      _textController.text = q.text;
      _descriptionController.text = q.description;
      _options = q.options.map((o) => {'value': o.value, 'label': o.label}).toList();
      // Parse file properties if any
      if (q.fileProperties != null) {
        _selectedFileFormat = (q.fileProperties!['format'] as String?) ?? '.pdf';
        _maxFileSize = (q.fileProperties!['max_size_mb'] as int?) ?? 5;
        _allowMultipleFiles = (q.fileProperties!['multiple'] as bool?) ?? true;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _textController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _addOption() {
    setState(() {
      _options.add({'value': '', 'label': ''});
    });
  }

  void _removeOption(int index) {
    setState(() {
      _options.removeAt(index);
    });
  }

  void _saveQuestion() async {
    final name = _nameController.text.trim();
    final text = _textController.text.trim();

    if (name.isEmpty) {
      Fluttertoast.showToast(msg: 'Field name is required', backgroundColor: Colors.red);
      return;
    }

    if (text.isEmpty) {
      Fluttertoast.showToast(msg: 'Question text is required', backgroundColor: Colors.red);
      return;
    }

    if ((_selectedType == 'single_choice' || _selectedType == 'multiple_choice') && _options.isEmpty) {
      Fluttertoast.showToast(msg: 'Please add at least one option', backgroundColor: Colors.red);
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      if (_isEditing) {
        await ApiService.updateQuestion(
          widget.question!.id,
          name,
          _selectedType,
          text,
          description: _descriptionController.text.trim(),
          required: _isRequired,
          options: (_selectedType == 'single_choice' || _selectedType == 'multiple_choice') ? _options : null,
          fileProperties: _selectedType == 'file'
              ? {
                  'format': _selectedFileFormat,
                  'max_size_mb': _maxFileSize,
                  'multiple': _allowMultipleFiles,
                }
              : null,
        );
        if (mounted) {
          Fluttertoast.showToast(msg: 'Question updated successfully!');
          Navigator.pop(context, true);
        }
      } else {
        await ApiService.createQuestion(
          widget.surveyId,
          name,
          _selectedType,
          text,
          description: _descriptionController.text.trim(),
          required: _isRequired,
          options: (_selectedType == 'single_choice' || _selectedType == 'multiple_choice') ? _options : null,
          fileProperties: _selectedType == 'file'
              ? {
                  'format': _selectedFileFormat,
                  'max_size_mb': _maxFileSize,
                  'multiple': _allowMultipleFiles,
                }
              : null,
        );
        if (mounted) {
          Fluttertoast.showToast(msg: 'Question added successfully!');
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e', backgroundColor: Colors.red);
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Question' : 'Add Question')),
      body: SingleChildScrollView(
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
                    const Text('Field Name', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        hintText: 'e.g. full_name',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      maxLength: 100,
                    ),
                    const SizedBox(height: 8),
                    const Text('Used as the form field key (no spaces)',
                        style: TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 16),
                    const Text('Question Type', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    DropdownButton<String>(
                      isExpanded: true,
                      value: _selectedType,
                      onChanged: _isEditing ? null : (value) {
                        setState(() => _selectedType = value ?? 'short_text');
                      },
                      items: ['short_text', 'long_text', 'email', 'single_choice', 'multiple_choice', 'file']
                          .map((type) => DropdownMenuItem(
                                value: type,
                                child: Text(type.replaceAll('_', ' ')),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 16),
                    const Text('Question Text', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _textController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        hintText: 'What is your full name?',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Description (optional)', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _descriptionController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        hintText: 'Provide additional instructions...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    CheckboxListTile(
                      title: const Text('Required question'),
                      value: _isRequired,
                      onChanged: (value) {
                        setState(() => _isRequired = value ?? true);
                      },
                      contentPadding: EdgeInsets.zero,
                    ),
                    if (_selectedType == 'single_choice' || _selectedType == 'multiple_choice') ...[
                      const SizedBox(height: 16),
                      const Text('Options', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      ..._options.asMap().entries.map((entry) {
                        final idx = entry.key;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: TextEditingController(text: _options[idx]['value']),
                                  onChanged: (value) {
                                    _options[idx]['value'] = value;
                                  },
                                  decoration: InputDecoration(
                                    hintText: 'Value (e.g. yes)',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: TextEditingController(text: _options[idx]['label']),
                                  onChanged: (value) {
                                    _options[idx]['label'] = value;
                                  },
                                  decoration: InputDecoration(
                                    hintText: 'Label (e.g. Yes)',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () => _removeOption(idx),
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: _addOption,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Option'),
                      ),
                    ],
                    if (_selectedType == 'file') ...[
                      const SizedBox(height: 16),
                      const Text('File Format', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      DropdownButton<String>(
                        isExpanded: true,
                        value: _selectedFileFormat,
                        onChanged: (value) {
                          setState(() => _selectedFileFormat = value ?? '.pdf');
                        },
                        items: ['.pdf', '.jpg', '.png', '.doc', '.csv']
                            .map((format) => DropdownMenuItem(
                                  value: format,
                                  child: Text(format),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                      const Text('Max Size (MB)', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: TextEditingController(text: _maxFileSize.toString()),
                        keyboardType: TextInputType.number,
                        onChanged: (value) {
                          _maxFileSize = int.tryParse(value) ?? 5;
                        },
                        decoration: InputDecoration(
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      CheckboxListTile(
                        title: const Text('Allow multiple files'),
                        value: _allowMultipleFiles,
                        onChanged: (value) {
                          setState(() => _allowMultipleFiles = value ?? true);
                        },
                        contentPadding: EdgeInsets.zero,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _saveQuestion,
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isEditing ? 'Save Changes' : 'Add Question'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
