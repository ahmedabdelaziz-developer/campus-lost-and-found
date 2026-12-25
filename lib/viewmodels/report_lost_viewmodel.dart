import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../models/api_service.dart';
import '../models/lost_report.dart';

class ReportLostViewModel extends ChangeNotifier {
  final ApiService _api;

  ReportLostViewModel({ApiService? api}) : _api = api ?? ApiService();

  File? photo;
  bool submitting = false;

  Future<void> pickPhoto() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      photo = File(picked.path);
      notifyListeners();
    }
  }

  Future<String> submitReport(LostReport report) async {
    submitting = true;
    notifyListeners();

    try {
      final streamed = await _api.submitLostReport(report);
      final body = await streamed.stream.bytesToString();
      return streamed.statusCode == 200 ? 'Report submitted!' : 'Error: $body';
    } finally {
      submitting = false;
      notifyListeners();
    }
  }
}

String formatReportLostApiError(int statusCode, String body) {
  if (statusCode != 400) {
    return 'Request failed ($statusCode): $body';
  }

  try {
    final decoded = jsonDecode(body);
    if (decoded is Map && decoded['errors'] is Map) {
      final errors = decoded['errors'] as Map;
      final messages = <String>[];
      for (final entry in errors.entries) {
        final label = _prettyLostFieldName(entry.key.toString());
        final val = entry.value;
        if (val is List && val.isNotEmpty) {
          messages.add('$label: ${val.first}');
        } else if (val != null) {
          messages.add('$label: $val');
        }
      }
      if (messages.isNotEmpty) {
        return messages.join('\n');
      }
    }
  } catch (_) {}

  return 'Validation failed: $body';
}

String _prettyLostFieldName(String key) {
  switch (key.toLowerCase()) {
    case 'fullname':
      return 'Full Name';
    case 'faculty':
      return 'Faculty';
    case 'yearofstudy':
      return 'Year of Study';
    case 'lostitemname':
      return 'Lost Item Name';
    case 'description':
      return 'Description';
    case 'mobilenumber':
      return 'Mobile Number';
    default:
      return key;
  }
}
