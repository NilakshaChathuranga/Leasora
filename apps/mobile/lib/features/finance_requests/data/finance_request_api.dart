import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../../shared/data/api_config.dart';

class FinanceRequestApi {
  const FinanceRequestApi();

  static const _storage = FlutterSecureStorage();

  Future<String> submit({
    required String financeNeed,
    required String location,
    required double amountLkr,
    required double monthlyPaymentLkr,
  }) async {
    final token = await _storage.read(key: 'customer_access_token');

    if (token == null || token.isEmpty) {
      throw Exception('Please sign in again.');
    }

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/finance-requests'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'financeNeed': financeNeed,
        'location': location,
        'amountLkr': amountLkr,
        'monthlyPaymentLkr': monthlyPaymentLkr,
      }),
    );

    if (response.statusCode == 401) {
      throw Exception('Please sign in again.');
    }

    if (response.statusCode != 200) {
      throw Exception('Could not submit the request.');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['id'] as String;
  }

  Future<List<Map<String, dynamic>>> getMine() async {
    final token = await _storage.read(key: 'customer_access_token');

    if (token == null || token.isEmpty) {
      throw Exception('Please sign in again.');
    }

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/finance-requests'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 401) {
      throw Exception('Please sign in again.');
    }

    if (response.statusCode != 200) {
      throw Exception('Could not load finance requests.');
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getMyOffers() async {
    final token = await _storage.read(key: 'customer_access_token');

    if (token == null || token.isEmpty) {
      throw Exception('Please sign in again.');
    }

    final response = await http
        .get(
          Uri.parse('${ApiConfig.baseUrl}/api/customer/finance-offers'),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 401) {
      throw Exception('Please sign in again.');
    }

    if (response.statusCode != 200) {
      throw Exception('Could not load finance offers.');
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data.cast<Map<String, dynamic>>();
  }

  Future<void> respondToOffer(String id, {required bool accept}) async {
    final token = await _storage.read(key: 'customer_access_token');
    if (token == null || token.isEmpty) {
      throw Exception('Please sign in again.');
    }
    final action = accept ? 'accept' : 'reject';
    final response = await http
        .post(
          Uri.parse(
            '${ApiConfig.baseUrl}/api/customer/finance-offers/${Uri.encodeComponent(id)}/$action',
          ),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Please sign in again.');
    }
    if (response.statusCode == 409 || response.statusCode == 404) {
      throw Exception(
        'This offer is no longer available. Refresh and try again.',
      );
    }
    if (response.statusCode != 200) {
      throw Exception(
        'Could not update the offer. Please refresh before retrying.',
      );
    }
  }
}
