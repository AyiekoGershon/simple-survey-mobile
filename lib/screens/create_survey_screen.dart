import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../models/survey.dart';
import '../services/api_service.dart';

class CreateSurveyScreen extends StatefulWidget {
  final Survey? survey;

  const CreateSurveyScreen({super.key, this.survey});

  @override
  State<CreateSurveyScreen> createState() => _CreateSurveyScreenState();
}

class _CreateSurveyScreenState extends State<CreateSurveyScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isCreating = false;
  bool get _isEditing => widget.survey != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _nameController.text = widget.survey!.name;
      _descriptionController.text = widget.survey!.description;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveSurvey() async {
    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();

    if (name.isEmpty) {
      Fluttertoast.showToast(msg: 'Survey name is required', backgroundColor: Colors.red);
      return;
    }

    setState(() => _isCreating = true);

    try {
      if (_isEditing) {
        await ApiService.updateSurvey(widget.survey!.id, name: name, description: description);
        if (mounted) {
          Fluttertoast.showToast(msg: 'Survey updated successfully!');
          Navigator.pop(context, true);
        }
      } else {
        await ApiService.createSurvey(name, description);
        if (mounted) {
          Fluttertoast.showToast(msg: 'Survey created successfully!');
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e', backgroundColor: Colors.red);
    } finally {
      setState(() => _isCreating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Survey' : 'Create Survey')),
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
                    const Text('Survey Name',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        hintText: 'e.g. Customer Satisfaction Survey',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      maxLength: 255,
                    ),
                    const SizedBox(height: 16),
                    const Text('Description',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        hintText: 'Describe the purpose of this survey...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isCreating ? null : _saveSurvey,
                        child: _isCreating
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(_isEditing ? 'Save Changes' : 'Create Survey'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
