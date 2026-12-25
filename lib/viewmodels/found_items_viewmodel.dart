import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/api_service.dart';
import '../models/claim_request.dart';
import '../models/found_item.dart';

class FoundItemsViewModel extends ChangeNotifier {
  final ApiService _api;

  FoundItemsViewModel({ApiService? api}) : _api = api ?? ApiService();

  var items = <FoundItem>[];
  bool loading = true;
  String? errorText;

  Future<void> loadFoundItems() async {
    loading = true;
    errorText = null;
    notifyListeners();

    try {
      final res = await _api.getFoundItems();
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body) as List<dynamic>;
        items = decoded
            .where((e) => e is Map)
            .map((e) => FoundItem(Map<String, dynamic>.from(e as Map)))
            .toList();
      } else {
        errorText = 'Server returned ${res.statusCode}';
      }
    } catch (e) {
      errorText = 'Connection failed: $e';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<String> submitClaim(ClaimRequest claim) async {
    try {
      final res = await _api.submitClaim(claim);
      final ok = res.statusCode == 200 || res.statusCode == 201;
      return ok ? 'Claim submitted!' : 'Failed: ${res.body}';
    } catch (e) {
      return 'Error submitting claim: $e';
    }
  }
}