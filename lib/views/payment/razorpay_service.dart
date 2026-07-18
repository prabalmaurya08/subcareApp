// lib/features/razorpay_test/data/services/razorpay_api_service.dart

import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:subcare/views/payment/create_order_response.dart';



/// Thrown when the server returns a non-2xx status code.
class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException({required this.statusCode, required this.message});

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Thrown when the device has no internet or the server is unreachable.
class NetworkException implements Exception {
  final String message;
  const NetworkException(this.message);

  @override
  String toString() => 'NetworkException: $message';
}

class RazorpayApiService {
  // ── Base URL ──────────────────────────────────────────────────────────────
  static const String _baseUrl =
      'https://avert-hungry-rippling.ngrok-free.dev';

  static const String _createOrderEndpoint = '/api/create-order/';

  // Use a shared client for connection re-use.
  final http.Client _client;

  RazorpayApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Calls the Django create-order endpoint and returns a [CreateOrderResponse].
  ///
  /// Throws [ApiException] for HTTP-level errors and [NetworkException]
  /// for connectivity issues.
  Future<CreateOrderResponse> createOrder(CreateOrderRequest request) async {
    final uri = Uri.parse('$_baseUrl$_createOrderEndpoint');

    try {
      final response = await _client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              // ngrok requires this header to skip the browser warning page.
              'ngrok-skip-browser-warning': 'true',
            },
            body: jsonEncode(request.toJson()),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () => throw NetworkException(
              'Request timed out. Check your internet connection.',
            ),
          );

      debugLog('createOrder → status: ${response.statusCode}');
      debugLog('createOrder → body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        return CreateOrderResponse.fromJson(json);
      }

      // Attempt to extract a backend error message.
      String errorMessage = 'Something went wrong. Please try again.';
      try {
        final Map<String, dynamic> errorBody = jsonDecode(response.body);
        errorMessage =
            errorBody['message']?.toString() ??
            errorBody['detail']?.toString() ??
            errorBody['error']?.toString() ??
            errorMessage;
      } catch (_) {
        // Body is not valid JSON — use the default message.
      }

      throw ApiException(
        statusCode: response.statusCode,
        message: errorMessage,
      );
    } on ApiException {
      rethrow;
    } on NetworkException {
      rethrow;
    } on SocketException catch (e) {
      throw NetworkException(
        'No internet connection. Check your network. (${e.message})',
      );
    } on FormatException catch (e) {
      throw ApiException(
        statusCode: 0,
        message: 'Invalid response from server: ${e.message}',
      );
    } catch (e) {
      throw NetworkException('Unexpected error: ${e.toString()}');
    }
  }

  /// Prints to the debug console only in debug mode.
  void debugLog(String message) {
    assert(() {
      // ignore: avoid_print
      print('[RazorpayApiService] $message');
      return true;
    }());
  }

  void dispose() => _client.close();
}