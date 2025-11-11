import 'dart:convert';

import 'package:chronos/shared/model/SpeedData.dart';
import 'package:chronos/shared/state/ApiEndpoint.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ApiManager {
  static final ApiManager _instance = ApiManager._internal();

  factory ApiManager() => _instance;

  ApiManager._internal();

  final String _baseUrl = 'http://192.168.1.100:3000';

  Map<String, String> get _defaultHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  /// Sends a GET request to the specified endpoint.
  Future<dynamic> get(String endpoint, {Map<String, String>? headers}) async {
    final uri = Uri.parse('$_baseUrl$endpoint');
    final response = await http.get(uri, headers: headers ?? _defaultHeaders);
    return _handleResponse(response);
  }

  /// Fetches a list of SpeedData from the specified API endpoint.
  Future<List<SpeedData>> fetchSpeedDataList(final ApiEndpoint endpoint) async {
    try {
      final response = await get(ApiEndpointExtension(endpoint).path);

      if (response is List) {
        return response.map((item) => SpeedData.fromJson(item)).toList();
      } else {
        throw Exception('Unexpected response format: expected List');
      }
    } catch (e) {
      debugPrint('Error fetching speed data: $e');
      rethrow;
    }
  }

  /// Fetch the last speed data
  Future<SpeedData> fetchLastSpeedData() async {
    try {
      final response = await get(
        ApiEndpointExtension(ApiEndpoint.getLastSpeed).path,
      );

      if (response is Map<String, dynamic>) {
        return SpeedData.fromJson(response);
      } else {
        throw Exception('Unexpected response format: expected Map');
      }
    } catch (e) {
      debugPrint('Error fetching last speed data: $e');
      rethrow;
    }
  }

  /// Check API health by returning true if the API is healthy.
  Future<bool> checkApiHealth() async {
    try {
      final response = await get(
        ApiEndpointExtension(ApiEndpoint.health).path,
      ).timeout(const Duration(seconds: 10));
      return response != null; // Assuming a non-null response indicates health
    } catch (e) {
      debugPrint('Error checking API health: $e');
      rethrow;
    }
  }

  /// Handles the HTTP response and returns the parsed data.
  dynamic _handleResponse(http.Response response) {
    final statusCode = response.statusCode;
    final body = response.body.isNotEmpty ? jsonDecode(response.body) : null;

    if (statusCode >= 200 && statusCode < 300) {
      return body;
    } else {
      throw Exception(
        'HTTP ${response.statusCode}: ${response.reasonPhrase}\n${response.body}',
      );
    }
  }
}
