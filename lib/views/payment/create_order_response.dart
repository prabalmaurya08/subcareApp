// lib/features/razorpay_test/data/models/create_order_response.dart

class CreateOrderResponse {
  final String status;
  final String message;
  final String orderId;
  final int amount;
  final String key;

  const CreateOrderResponse({
    required this.status,
    required this.message,
    required this.orderId,
    required this.amount,
    required this.key,
  });

 factory CreateOrderResponse.fromJson(Map<String, dynamic> json) {
  // Django wraps order fields inside a "data" object.
  // Falls back to top-level so both shapes work.
  final data = (json['data'] is Map<String, dynamic>)
      ? json['data'] as Map<String, dynamic>
      : json;

  return CreateOrderResponse(
    status: json['status']?.toString() ?? '',
    message: json['message']?.toString() ?? '',
    orderId: data['order_id']?.toString() ?? '',
    amount: _parseInt(data['amount']),
    key: data['key']?.toString() ?? '',
  );
}

  /// Safely parse amount which may arrive as int or string from the backend.
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  @override
  String toString() =>
      'CreateOrderResponse(status: $status, message: $message, '
      'orderId: $orderId, amount: $amount, key: $key)';
}

// lib/features/razorpay_test/data/models/create_order_request.dart

class CreateOrderRequest {
  final int amount;

  const CreateOrderRequest({required this.amount});

  Map<String, dynamic> toJson() => {'amount': amount};
}