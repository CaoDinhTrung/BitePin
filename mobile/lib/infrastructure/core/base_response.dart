class BaseResponse<T> {
  const BaseResponse({
    required this.success,
    required this.code,
    required this.message,
    required this.data,
    this.meta,
    this.error,
  });

  final bool success;
  final String code;
  final String message;
  final T? data;
  final Object? meta;
  final Object? error;

  factory BaseResponse.fromMap(
    dynamic source, {
    required T Function(dynamic rawData) dataParser,
  }) {
    final map = source is Map<String, dynamic>
        ? source
        : Map<String, dynamic>.from(source as Map);

    return BaseResponse<T>(
      success: map['success'] as bool? ?? false,
      code: map['code'] as String? ?? '',
      message: map['message'] as String? ?? '',
      data: map['data'] == null ? null : dataParser(map['data']),
      meta: map['meta'],
      error: map['error'],
    );
  }

  T requireData([String? fallbackMessage]) {
    final value = data;
    if (value == null) {
      throw FormatException(fallbackMessage ?? 'Response data is missing');
    }
    return value;
  }
}

class PaginatedResponse<T> {
  const PaginatedResponse({
    required this.success,
    required this.code,
    required this.message,
    required this.items,
    required this.meta,
    this.error,
  });

  final bool success;
  final String code;
  final String message;
  final List<T> items;
  final Map<String, dynamic> meta;
  final Object? error;

  factory PaginatedResponse.fromMap(
    dynamic source, {
    required T Function(dynamic rawItem) itemParser,
  }) {
    final map = source is Map<String, dynamic>
        ? source
        : Map<String, dynamic>.from(source as Map);
    final rawItems = (map['data'] as List?) ?? const [];

    return PaginatedResponse<T>(
      success: map['success'] as bool? ?? false,
      code: map['code'] as String? ?? '',
      message: map['message'] as String? ?? '',
      items: rawItems.map((item) => itemParser(item)).toList(),
      meta: map['meta'] is Map<String, dynamic>
          ? map['meta'] as Map<String, dynamic>
          : map['meta'] is Map
          ? Map<String, dynamic>.from(map['meta'] as Map)
          : const <String, dynamic>{},
      error: map['error'],
    );
  }
}
