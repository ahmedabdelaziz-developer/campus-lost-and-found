import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'claim_request.dart';
import 'lost_report.dart';

class ApiService {
  static const String baseUrl = 'http://10.1.1.160:5240';
  static const String appTitle = 'HWU Lost & found';

  static const String editFoundItemUrl = '$baseUrl/api/admin/update-found-item';
  static const String adminClaimsUrl = '$baseUrl/api/admin/claims';
  static const String adminLostReportsUrl = '$baseUrl/api/admin/lost-reports';

  static String resolveUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return trimmed.startsWith('/') ? '$baseUrl$trimmed' : '$baseUrl/$trimmed';
  }

  Future<http.Response> getFoundItems() {
    return http.get(Uri.parse('$baseUrl/api/public/found-items'));
  }

  Future<http.Response> submitClaim(ClaimRequest claim) {
    return http.post(
      Uri.parse('$baseUrl/api/public/claim-item'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(claim.toJson()),
    );
  }

  Future<http.StreamedResponse> submitLostReport(LostReport report) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/api/public/report-lost'),
    )
      ..fields['fullName'] = report.fullName
      ..fields['faculty'] = report.faculty
      ..fields['yearOfStudy'] = report.yearOfStudy
      ..fields['lostItemName'] = report.lostItemName
      ..fields['description'] = report.description
      ..fields['mobileNumber'] = report.mobileNumber;

    if (report.oldPhoto != null) {
      request.files.add(
        await http.MultipartFile.fromPath('oldPhoto', report.oldPhoto!.path),
      );
    }
    return request.send();
  }

  Future<http.Response> adminLogin(String username, String password) {
    return http.post(
      Uri.parse('$baseUrl/api/admin/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
  }

  Future<http.Response> getAdminClaims(String jwt) {
    return http.get(
      Uri.parse(adminClaimsUrl),
      headers: {'Authorization': 'Bearer $jwt'},
    );
  }

  Future<http.Response> getAdminLostReports(String jwt) {
    return http.get(
      Uri.parse(adminLostReportsUrl),
      headers: {'Authorization': 'Bearer $jwt'},
    );
  }

  Future<http.Response> deleteClaim(String jwt, String claimId) {
    return http.delete(
      Uri.parse('$adminClaimsUrl/$claimId'),
      headers: {
        'Authorization': 'Bearer $jwt',
        'Accept': 'application/json',
      },
    );
  }

  Future<http.StreamedResponse> postFoundItem({
    required String jwt,
    required String itemName,
    required String description,
    required File image,
  }) async {
    final req = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/api/admin/post-found-item'),
    )
      ..headers['Authorization'] = 'Bearer $jwt'
      ..fields['itemName'] = itemName
      ..fields['description'] = description
      ..fields['dateFound'] = DateTime.now().toIso8601String()
      ..files.add(await http.MultipartFile.fromPath('animeImage', image.path));

    return req.send();
  }

  Future<http.StreamedResponse> updateFoundItem({
    required String jwt,
    required String itemId,
    required String itemName,
    required String description,
    File? replacementPhoto,
  }) async {
    final req = http.MultipartRequest(
      'POST',
      Uri.parse(editFoundItemUrl),
    )
      ..headers['Authorization'] = 'Bearer $jwt'
      ..fields['itemId'] = itemId
      ..fields['id'] = itemId
      ..fields['itemName'] = itemName
      ..fields['description'] = description;

    if (replacementPhoto != null) {
      req.files.add(
        await http.MultipartFile.fromPath('animeImage', replacementPhoto.path),
      );
    }
    return req.send();
  }

  Future<http.Response> addAdmin({
    required String jwt,
    required String username,
    required String password,
  }) {
    return http.post(
      Uri.parse('$baseUrl/api/admin/add-admin'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $jwt',
      },
      body: jsonEncode({'username': username, 'password': password}),
    );
  }
}
