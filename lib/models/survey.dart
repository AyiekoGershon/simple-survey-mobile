import 'package:xml/xml.dart';

/// Helper to find a child element by tag name (safe for web)
/// Avoids using findElements/querySelector which conflicts with browser DOM API
String _childText(XmlElement parent, String tagName) {
  for (final child in parent.children.whereType<XmlElement>()) {
    if (child.name.local == tagName) {
      return child.innerText;
    }
  }
  return '';
}

/// Helper to find first child element by tag name (safe for web)
XmlElement? _findChild(XmlElement parent, String tagName) {
  for (final child in parent.children.whereType<XmlElement>()) {
    if (child.name.local == tagName) {
      return child;
    }
  }
  return null;
}

class Survey {
  final int id;
  final String name;
  final String description;
  final String createdAt;
  final bool isActive;

  Survey({
    required this.id,
    required this.name,
    required this.description,
    required this.createdAt,
    required this.isActive,
  });

  factory Survey.fromXml(dynamic xml) {
    final element = xml as XmlElement;
    final id = int.tryParse(element.getAttribute('id') ?? '0') ?? 0;
    final name = _childText(element, 'name');
    final description = _childText(element, 'description');
    final createdAt = _childText(element, 'created_at');
    final isActiveStr = _childText(element, 'is_active');
    final isActive = isActiveStr.toLowerCase() == 'true';

    return Survey(
      id: id,
      name: name,
      description: description,
      createdAt: createdAt,
      isActive: isActive,
    );
  }
}

class Question {
  final int id;
  final String name;
  final String type;
  final String text;
  final String description;
  final bool required;
  final List<QuestionOption> options;
  final Map<String, dynamic>? fileProperties;

  Question({
    required this.id,
    required this.name,
    required this.type,
    required this.text,
    required this.description,
    required this.required,
    required this.options,
    this.fileProperties,
  });

  factory Question.fromXml(dynamic xml) {
    final element = xml as XmlElement;
    final id = int.tryParse(element.getAttribute('id') ?? '0') ?? 0;
    final name = element.getAttribute('name') ?? '';
    final type = element.getAttribute('type') ?? '';
    final text = _childText(element, 'text');
    final description = _childText(element, 'description');
    final required = element.getAttribute('required') == 'yes';

    final options = <QuestionOption>[];
    final optionsEl = _findChild(element, 'options');
    if (optionsEl != null) {
      for (final opt in optionsEl.children.whereType<XmlElement>()) {
        options.add(QuestionOption(
          value: opt.getAttribute('value') ?? '',
          label: opt.innerText,
        ));
      }
    }

    return Question(
      id: id,
      name: name,
      type: type,
      text: text,
      description: description,
      required: required,
      options: options,
    );
  }
}

class QuestionOption {
  final String value;
  final String label;

  QuestionOption({
    required this.value,
    required this.label,
  });
}

class Response {
  final int id;
  final String email;
  final String date;
  final Map<String, String> answers;
  final List<Certificate> certificates;

  Response({
    required this.id,
    required this.email,
    required this.date,
    required this.answers,
    required this.certificates,
  });

  factory Response.fromXml(dynamic xml) {
    final element = xml as XmlElement;
    final id = int.tryParse(_childText(element, 'response_id')) ?? 0;
    final email = _childText(element, 'email_address');
    final date = _childText(element, 'date_responded');

    final answers = <String, String>{};
    final certificates = <Certificate>[];

    for (final field in element.children.whereType<XmlElement>()) {
      final tag = field.name.local;

      if (tag == 'certificates') {
        for (final cert in field.children.whereType<XmlElement>()) {
          final certId = cert.getAttribute('id');
          final filename = cert.getAttribute('filename') ?? cert.innerText;
          if (certId != null) {
            certificates.add(Certificate(
              id: int.tryParse(certId) ?? 0,
              filename: filename,
            ));
          }
        }
      } else if (!['response_id', 'email_address', 'date_responded'].contains(tag)) {
        answers[tag] = field.innerText;
      }
    }

    return Response(
      id: id,
      email: email,
      date: date,
      answers: answers,
      certificates: certificates,
    );
  }
}

class Certificate {
  final int id;
  final String filename;

  Certificate({
    required this.id,
    required this.filename,
  });
}
