import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ApiException implements Exception {
  ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  void close() => _client.close();

  static const String _baseUrl = 'https://fakestoreapi.com';
  static const Duration _timeout = Duration(seconds: 10);

  Future<List<Product>> fetchProducts() async {
    try {
      final response =
          await _client.get(Uri.parse('$_baseUrl/products')).timeout(_timeout);

      if (response.statusCode != 200) {
        throw ApiException('Server error (${response.statusCode})');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw ApiException('Unexpected response format from server.');
      }
      return decoded.map((item) {
        if (item is! Map<String, dynamic>) {
          throw ApiException('Unexpected product format from server.');
        }
        return Product.fromJson(item);
      }).toList();
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('Request timed out. Check your connection.');
    } on FormatException {
      throw ApiException('Unexpected response from server.');
    } on TypeError {
      throw ApiException('Unexpected response format from server.');
    } catch (_) {
      // SocketException / ClientException when Wi-Fi is off, etc.
      throw ApiException('No internet connection.');
    }
  }
}
