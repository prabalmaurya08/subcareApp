class ApiResponse<T> {
  final bool status;
  final String message;
  final T? data;



  ApiResponse({
    required this.status,
    required this.message,
    this.data,
  });



  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic json)? fromJsonT,
  ) {
    return ApiResponse<T>(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'],
    );
  }

  Map<String, dynamic> toJson(Object? Function(T value)? toJsonT) {
    return {
      'status': status,
      'message': message,
      'data': data != null && toJsonT != null
          ? toJsonT(data as T)
          : data,
    };
  }
}