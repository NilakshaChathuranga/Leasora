import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../../shared/data/api_config.dart';

class FinanceOfferApi {
  const FinanceOfferApi();

  static const _storage = FlutterSecureStorage();

  Future<Map<String, dynamic>> getLimits() async {
    final token = await _storage.read(key: 'customer_access_token');
    if (token == null || token.isEmpty) {
      throw Exception('Please sign in again.');
    }
    final response = await http
        .get(
          Uri.parse(
            '${ApiConfig.baseUrl}/api/finance-officer/finance-requests/offer-limits',
          ),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Could not load offer limits.');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getDetails(String requestId) async {
    final token = await _storage.read(key: 'customer_access_token');
    if (token == null || token.isEmpty) {
      throw Exception('Please sign in again.');
    }
    final response = await http
        .get(
          Uri.parse(
            '${ApiConfig.baseUrl}/api/finance-officer/finance-requests/${Uri.encodeComponent(requestId)}',
          ),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode == 401) {
      throw Exception('Please sign in again.');
    }
    if (response.statusCode == 403) {
      throw Exception('Your account cannot view this request.');
    }
    if (response.statusCode == 404) {
      throw Exception('This request is no longer available.');
    }
    if (response.statusCode != 200) {
      throw Exception('Could not load request details.');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> create({
    required String requestId,
    required double annualInterestRate,
    required int durationMonths,
    required double upfrontFeeLkr,
  }) async {
    final token = await _storage.read(key: 'customer_access_token');
    if (token == null || token.isEmpty) {
      throw Exception('Please sign in again.');
    }
    final response = await http
        .post(
          Uri.parse(
            '${ApiConfig.baseUrl}/api/finance-officer/finance-requests/${Uri.encodeComponent(requestId)}/offers',
          ),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'annualInterestRate': annualInterestRate,
            'durationMonths': durationMonths,
            'upfrontFeeLkr': upfrontFeeLkr,
          }),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode == 401) {
      throw Exception('Please sign in again.');
    }
    if (response.statusCode == 403) {
      throw Exception('Your account cannot create offers.');
    }
    if (response.statusCode == 404) {
      throw Exception('This request is no longer available.');
    }
    if (response.statusCode == 409) {
      throw Exception('An offer already exists or this request is closed.');
    }
    if (response.statusCode == 400) {
      throw Exception('Check the offer terms and try again.');
    }
    if (response.statusCode != 201) {
      throw Exception('Could not create the offer.');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
