import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';
import '../models/survey.dart';

class ApiService {
  static const String baseUrl = 'https://survey-api-luh9.onrender.com/api';

  // Get all surveys
  static Future<List<Survey>> getSurveys({bool activeOnly = false}) async {
    try {
      final url = Uri.parse('$baseUrl/surveys?active_only=${activeOnly ? "true" : "false"}');
      final response = await http.get(url);

      if (response.statusCode != 200) {
        throw Exception('Failed to load surveys: ${response.body}');
      }

      final document = XmlDocument.parse(response.body);
      final surveys = <Survey>[];

      for (final element in document.rootElement.children.whereType<XmlElement>()) {
        surveys.add(Survey.fromXml(element));
      }

      return surveys;
    } catch (e) {
      throw Exception('Error fetching surveys: $e');
    }
  }

  // Get single survey
  static Future<Survey> getSurvey(int id) async {
    try {
      final url = Uri.parse('$baseUrl/surveys/$id');
      final response = await http.get(url);

      if (response.statusCode != 200) {
        throw Exception('Failed to load survey: ${response.body}');
      }

      final document = XmlDocument.parse(response.body);
      return Survey.fromXml(document.rootElement);
    } catch (e) {
      throw Exception('Error fetching survey: $e');
    }
  }

  // Create survey
  static Future<Survey> createSurvey(String name, String description) async {
    try {
      final url = Uri.parse('$baseUrl/surveys');
      final response = await http.post(
        url,
        body: {
          'name': name,
          'description': description,
        },
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to create survey: ${response.body}');
      }

      final document = XmlDocument.parse(response.body);
      return Survey.fromXml(document.rootElement);
    } catch (e) {
      throw Exception('Error creating survey: $e');
    }
  }

  // Update survey
  static Future<Survey> updateSurvey(int id, {String? name, String? description, bool? isActive}) async {
    try {
      final url = Uri.parse('$baseUrl/surveys/$id');
      final body = <String, String>{};
      if (name != null) body['name'] = name;
      if (description != null) body['description'] = description;
      if (isActive != null) body['is_active'] = isActive ? 'true' : 'false';

      final response = await http.put(url, body: body);

      if (response.statusCode != 200) {
        throw Exception('Failed to update survey: ${response.body}');
      }

      final document = XmlDocument.parse(response.body);
      return Survey.fromXml(document.rootElement);
    } catch (e) {
      throw Exception('Error updating survey: $e');
    }
  }

  // Delete survey
  static Future<void> deleteSurvey(int id, {bool softDelete = true}) async {
    try {
      final url = Uri.parse('$baseUrl/surveys/$id?soft_delete=${softDelete ? "true" : "false"}');
      final response = await http.delete(url);

      if (response.statusCode != 200) {
        throw Exception('Failed to delete survey: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error deleting survey: $e');
    }
  }

  // Get questions for survey
  static Future<List<Question>> getQuestions(int surveyId) async {
    try {
      final url = Uri.parse('$baseUrl/surveys/$surveyId/questions');
      final response = await http.get(url);

      if (response.statusCode != 200) {
        throw Exception('Failed to load questions: ${response.body}');
      }

      final document = XmlDocument.parse(response.body);
      final questions = <Question>[];

      for (final element in document.rootElement.children.whereType<XmlElement>()) {
        questions.add(Question.fromXml(element));
      }

      return questions;
    } catch (e) {
      throw Exception('Error fetching questions: $e');
    }
  }

  // Create question
  static Future<void> createQuestion(
    int surveyId,
    String name,
    String type,
    String text, {
    String description = '',
    bool required = true,
    List<Map<String, String>>? options,
    Map<String, dynamic>? fileProperties,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/surveys/$surveyId/questions');
      final body = <String, String>{
        'name': name,
        'type': type,
        'text': text,
        'description': description,
        'required': required ? 'yes' : 'no',
      };

      if (options != null) {
        body['options'] = _listToJson(options);
      }

      if (fileProperties != null) {
        body['file_properties'] = _mapToJson(fileProperties);
      }

      final response = await http.post(url, body: body);

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Failed to create question: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error creating question: $e');
    }
  }

  // Update question
  static Future<void> updateQuestion(
    int questionId,
    String name,
    String type,
    String text, {
    String description = '',
    bool required = true,
    List<Map<String, String>>? options,
    Map<String, dynamic>? fileProperties,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/questions/$questionId');
      final body = <String, String>{
        'name': name,
        'type': type,
        'text': text,
        'description': description,
        'required': required ? 'yes' : 'no',
      };

      if (options != null) {
        body['options'] = _listToJson(options);
      }

      if (fileProperties != null) {
        body['file_properties'] = _mapToJson(fileProperties);
      }

      final response = await http.put(url, body: body);

      if (response.statusCode != 200) {
        throw Exception('Failed to update question: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error updating question: $e');
    }
  }

  // Delete question
  static Future<void> deleteQuestion(int questionId) async {
    try {
      final url = Uri.parse('$baseUrl/questions/$questionId');
      final response = await http.delete(url);

      if (response.statusCode != 200) {
        throw Exception('Failed to delete question: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error deleting question: $e');
    }
  }

  // Get responses for survey
  static Future<Map<String, dynamic>> getResponses(
    int surveyId, {
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/surveys/$surveyId/responses?page=$page&pageSize=$pageSize');
      final response = await http.get(url);

      if (response.statusCode != 200) {
        throw Exception('Failed to load responses: ${response.body}');
      }

      final document = XmlDocument.parse(response.body);
      final root = document.rootElement;

      final total = int.tryParse(root.getAttribute('total') ?? '0') ?? 0;
      final pageNum = int.tryParse(root.getAttribute('page') ?? '1') ?? 1;
      final pageSizeVal = int.tryParse(root.getAttribute('page_size') ?? '10') ?? 10;

      final responses = <Response>[];
      for (final element in root.children.whereType<XmlElement>()) {
        responses.add(Response.fromXml(element));
      }

      return {
        'responses': responses,
        'total': total,
        'page': pageNum,
        'pageSize': pageSizeVal,
      };
    } catch (e) {
      throw Exception('Error fetching responses: $e');
    }
  }

  // Submit response
  static Future<void> submitResponse(
    int surveyId,
    String email,
    Map<String, String> answers, {
    String? filePath,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/surveys/$surveyId/responses');
      
      var request = http.MultipartRequest('POST', url);
      request.fields['email'] = email;

      for (final entry in answers.entries) {
        request.fields['answer_${entry.key}'] = entry.value;
      }

      if (filePath != null) {
        request.files.add(await http.MultipartFile.fromPath('file', filePath));
      }

      final response = await request.send();

      if (response.statusCode != 200 && response.statusCode != 201) {
        final body = await response.stream.bytesToString();
        throw Exception('Failed to submit response: $body');
      }
    } catch (e) {
      throw Exception('Error submitting response: $e');
    }
  }

  // Download certificate
  static Future<String> downloadCertificate(int certificateId) async {
    try {
      final url = Uri.parse('$baseUrl/certificates/$certificateId/download');
      final response = await http.get(url);

      if (response.statusCode != 200) {
        throw Exception('Failed to download certificate: ${response.body}');
      }

      return response.body;
    } catch (e) {
      throw Exception('Error downloading certificate: $e');
    }
  }

  // Helper functions for JSON conversion
  static String _listToJson(List<Map<String, String>> list) {
    return '[${list.map((e) => '{"value":"${e['value']}","label":"${e['label']}"}').join(',')}]';
  }

  static String _mapToJson(Map<String, dynamic> map) {
    final entries = <String>[];
    map.forEach((key, value) {
      if (value is String) {
        entries.add('"$key":"$value"');
      } else {
        entries.add('"$key":$value');
      }
    });
    return '{${entries.join(',')}}';
  }
}
