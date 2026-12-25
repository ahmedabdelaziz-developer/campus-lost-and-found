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
