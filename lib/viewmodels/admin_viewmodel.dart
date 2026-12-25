import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../models/api_service.dart';

class AdminViewModel extends ChangeNotifier {
  final ApiService _api;

  AdminViewModel({ApiService? api}) : _api = api ?? ApiService();

  String? jwt;
  File? foundImage;
  List<dynamic> postedItems = [];
  List<dynamic> allClaims = [];
  List<dynamic> lostReports = [];
  bool loadingItems = false;

  bool get isLoggedIn => jwt != null;

  void logout() {
    jwt = null;
    notifyListeners();
  }

  String? claimIdOf(Map<String, dynamic> claim) {
    final raw =
        claim['claimId'] ?? claim['ClaimId'] ?? claim['id'] ?? claim['Id'];
    if (raw == null) return null;
    final text = raw.toString().trim();
    return text.isEmpty ? null : text;
  }

  List claimsForItem(Map<String, dynamic> item) {
    final targetId = (item['itemId'] ??
            item['ItemId'] ??
            item['id'] ??
            item['Id'] ??
            '')
        .toString();
    final matched = [];

    final nested = item['claims'] ?? item['claimRequests'] ?? item['Claims'];
    if (nested is List) {
      for (final c in nested) {
        if (c is Map) matched.add(Map<String, dynamic>.from(c));
      }
    }

    if (targetId.isNotEmpty) {
      for (final raw in allClaims) {
        if (raw is Map) {
          final claimItemId = (raw['itemId'] ??
                  raw['ItemId'] ??
                  raw['foundItemId'] ??
                  raw['FoundItemId'] ??
                  '')
              .toString();
          if (claimItemId == targetId) {
            matched.add(Map<String, dynamic>.from(raw));
          }
        }
      }
    }
    return matched;
  }

  Future<void> pickFoundImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      foundImage = File(picked.path);
      notifyListeners();
    }
  }

  Future<String> login(String username, String password) async {
    try {
      final res = await _api.adminLogin(username.trim(), password);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        jwt = data['token'] as String;
        notifyListeners();
        await fetchPostedItemsAndClaims();
        return 'Admin logged in!';
      }
      return 'Login failed (${res.statusCode}): ${res.body}';
    } catch (e) {
      return 'Login error: $e';
    }
  }

  Future<String?> fetchPostedItemsAndClaims() async {
    loadingItems = true;
    notifyListeners();

    try {
      final itemsRes = await _api.getFoundItems();
      http.Response? claimsRes;
      http.Response? lostReportsRes;

      if (jwt != null) {
        claimsRes = await _api.getAdminClaims(jwt!);
        lostReportsRes = await _api.getAdminLostReports(jwt!);
      }

      if (itemsRes.statusCode == 200) {
        postedItems = jsonDecode(itemsRes.body) as List<dynamic>;
      }
      if (claimsRes != null && claimsRes.statusCode == 200) {
        final decoded = jsonDecode(claimsRes.body);
        if (decoded is List) {
          allClaims = List<dynamic>.from(decoded);
        } else if (decoded is Map) {
          final listVal =
              decoded['claims'] ?? decoded['data'] ?? decoded['items'];
          if (listVal is List) allClaims = List<dynamic>.from(listVal);
        }
      }
      if (lostReportsRes != null && lostReportsRes.statusCode == 200) {
        final decoded = jsonDecode(lostReportsRes.body);
        if (decoded is List) {
          lostReports = List<dynamic>.from(decoded);
        } else if (decoded is Map) {
          final listVal = decoded['reports'] ??
              decoded['lostReports'] ??
              decoded['data'] ??
              decoded['items'];
          if (listVal is List) lostReports = List<dynamic>.from(listVal);
        }
      }

      if (itemsRes.statusCode != 200) {
        return 'Items load failed (${itemsRes.statusCode}): ${itemsRes.body}';
      } else if (claimsRes != null && claimsRes.statusCode != 200) {
        return 'Claims load (${claimsRes.statusCode}): ${claimsRes.body}';
      } else if (lostReportsRes != null && lostReportsRes.statusCode != 200) {
        return 'Lost reports load (${lostReportsRes.statusCode}): ${lostReportsRes.body}';
      }
      return null;
    } catch (e) {
      return 'Refresh error: $e';
    } finally {
      loadingItems = false;
      notifyListeners();
    }
  }

  Future<String> postFoundItem(String itemName, String description) async {
    if (jwt == null || foundImage == null) {
      return 'Please log in and select an image first.';
    }
    try {
      final streamed = await _api.postFoundItem(
        jwt: jwt!,
        itemName: itemName.trim(),
        description: description.trim(),
        image: foundImage!,
      );
      final body = await streamed.stream.bytesToString();
      if (streamed.statusCode == 200 || streamed.statusCode == 201) {
        foundImage = null;
        notifyListeners();
        await fetchPostedItemsAndClaims();
        return 'Found item posted!';
      }
      return 'Post failed (${streamed.statusCode}): $body';
    } catch (e) {
      return 'Post error: $e';
    }
  }

  Future<String> updateFoundItem({
    required Map<String, dynamic> item,
    required String itemName,
    required String description,
    File? replacementPhoto,
  }) async {
    if (jwt == null) return 'Not authenticated.';
    try {
      final itemId = (item['itemId'] ??
              item['ItemId'] ??
              item['id'] ??
              item['Id'] ??
              '')
          .toString();
      final streamed = await _api.updateFoundItem(
        jwt: jwt!,
        itemId: itemId,
        itemName: itemName.trim(),
        description: description.trim(),
        replacementPhoto: replacementPhoto,
      );
      final body = await streamed.stream.bytesToString();
      final ok = streamed.statusCode == 200 || streamed.statusCode == 204;
      if (ok) {
        await fetchPostedItemsAndClaims();
        return 'Item updated successfully!';
      }
      return 'Update failed (${streamed.statusCode}): $body';
    } catch (e) {
      return 'Update exception: $e';
    }
  }

  Future<String> deleteClaim(Map<String, dynamic> claim) async {
    if (jwt == null) return 'Not authenticated.';
    final claimId = claimIdOf(claim);
    if (claimId == null) return 'Cannot delete claim: missing ID.';

    try {
      final res = await _api.deleteClaim(jwt!, claimId);
      if (res.statusCode == 200 || res.statusCode == 204) {
        allClaims.removeWhere(
          (c) => c is Map && claimIdOf(Map<String, dynamic>.from(c)) == claimId,
        );
        for (final rawItem in postedItems) {
          if (rawItem is Map) {
            for (final key in ['claims', 'claimRequests', 'Claims']) {
              final list = rawItem[key];
              if (list is List) {
                list.removeWhere(
                  (c) => c is Map && claimIdOf(Map<String, dynamic>.from(c)) == claimId,
                );
              }
            }
          }
        }
        notifyListeners();
        return 'Claim deleted.';
      }
      return 'Delete failed (${res.statusCode}): ${res.body}';
    } catch (e) {
      return 'Delete error: $e';
    }
  }

  Future<String> addAdmin(String username, String password) async {
    if (jwt == null) return 'Not authenticated.';
    try {
      final res = await _api.addAdmin(
        jwt: jwt!,
        username: username.trim(),
        password: password,
      );
      return res.statusCode == 200
          ? 'Admin added!'
          : 'Error (${res.statusCode}): ${res.body}';
    } catch (e) {
      return 'Add admin error: $e';
    }
  }
}