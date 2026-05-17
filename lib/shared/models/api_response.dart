/// Generic wrapper for all API/repository responses.
/// Replaces raw exceptions with typed results throughout the app.
class ApiResponse<T> {
  final T? data;
  final String? message;
  final String? errorCode;
  final bool success;

  const ApiResponse._({
    this.data,
    this.message,
    this.errorCode,
    required this.success,
  });

  /// Successful response with data.
  factory ApiResponse.success(T data, {String? message}) => ApiResponse._(
        data: data,
        message: message,
        success: true,
      );

  /// Successful response with no data (e.g. DELETE, logout).
  factory ApiResponse.empty({String? message}) => ApiResponse._(
        message: message,
        success: true,
      );

  /// Error response.
  factory ApiResponse.error(String message, {String? errorCode}) =>
      ApiResponse._(
        message: message,
        errorCode: errorCode,
        success: false,
      );

  bool get hasData => data != null;
  bool get isError  => !success;

  /// Execute [onSuccess] or [onError] based on result.
  R fold<R>({
    required R Function(T? data, String? message) onSuccess,
    required R Function(String message, String? code) onError,
  }) {
    if (success) return onSuccess(data, message);
    return onError(message ?? 'Unknown error', errorCode);
  }

  @override
  String toString() =>
      'ApiResponse(success: $success, message: $message, data: $data)';
}

/// Paginated list response
class PaginatedResponse<T> {
  final List<T> items;
  final int total;
  final int page;
  final int pageSize;
  final bool hasMore;

  const PaginatedResponse({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.hasMore,
  });

  factory PaginatedResponse.fromList(List<T> all, {int page = 1, int pageSize = 20}) {
    final start  = (page - 1) * pageSize;
    final end    = (start + pageSize).clamp(0, all.length);
    final slice  = all.sublist(start.clamp(0, all.length), end);
    return PaginatedResponse(
      items: slice,
      total: all.length,
      page: page,
      pageSize: pageSize,
      hasMore: end < all.length,
    );
  }
}
