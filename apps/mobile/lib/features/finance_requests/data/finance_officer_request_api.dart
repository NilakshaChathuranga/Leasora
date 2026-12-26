import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../../shared/data/api_config.dart';

class FinanceOfficerRequestApi {
  const FinanceOfficerRequestApi();

  static const _storage = FlutterSecureStorage();

  Future<List<Map<String, dynamic>>> getRequests() async {
    final token = await _storage.read(key: 'customer_access_token');

    if (token == null || token.isEmpty) {
      throw Exception('Please sign in again.');
    }

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/finance-officer/finance-requests'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 401) {
      throw Exception('Please sign in again.');
    }

    if (response.statusCode == 403) {
      throw Exception('Your account cannot view these requests.');
    }

    if (response.statusCode != 200) {
      throw Exception('Could not load finance requests.');
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data.cast<Map<String, dynamic>>();
  }
}
