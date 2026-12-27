import 'package:rides_sharing/base/base_data_model.dart';

class ValidationErrorException implements Exception {
  final Map<String, dynamic> validationErrors;
  final String message;

  ValidationErrorException({
    required this.validationErrors,
    this.message = '',
  });

  /// All field validation errors joined by `\n` using [BaseDataModel.parseStringList].
  String get formattedMessage {
    final parsed = _ValidationErrorParser().parseStringList(
      validationErrors,
      separator: '\n',
    );
    if (parsed.isNotEmpty) return parsed;
    return message.isNotEmpty ? message : 'Validation failed.';
  }

  /// Extracts a [ValidationErrorException] from an API response map if
  /// `data.errors` or `errors` is a non-empty map; otherwise returns `null`.
  static ValidationErrorException? tryParse(
    dynamic raw, {
    String fallbackMessage = '',
  }) {
    if (raw is! Map) return null;

    final data = raw['data'];
    final dynamic errors =
        (data is Map && data['errors'] is Map) ? data['errors'] : raw['errors'];

    if (errors is! Map || errors.isEmpty) return null;

    final resolvedMessage =
        raw['message'] is String ? (raw['message'] as String) : fallbackMessage;

    return ValidationErrorException(
      validationErrors: Map<String, dynamic>.from(errors),
      message: resolvedMessage,
    );
  }

  @override
  String toString() => formattedMessage;
}

class _ValidationErrorParser extends BaseDataModel {}
