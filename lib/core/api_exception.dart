import 'package:dio/dio.dart';

/// Foydalanuvchiga ko'rsatsa bo'ladigan xatolik.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  factory ApiException.fromDio(DioException e) {
    final status = e.response?.statusCode;
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          'Server javob bermadi. Qayta urinib ko\'ring.',
        );
      case DioExceptionType.connectionError:
        return const ApiException('Internet aloqasini tekshiring.');
      default:
        break;
    }
    final parsed = _parseBody(e.response?.data);
    if (parsed != null) return ApiException(parsed, statusCode: status);

    final message = switch (status) {
      400 => 'Ma\'lumotlar noto\'g\'ri kiritildi.',
      401 => 'Avtorizatsiyadan o\'ting.',
      404 => 'Ma\'lumot topilmadi.',
      != null && >= 500 => 'Serverda xatolik ($status).',
      _ => 'Kutilmagan xatolik yuz berdi.',
    };
    return ApiException(message, statusCode: status);
  }

  /// Django REST Framework xatolari: `{"detail": "..."}` yoki
  /// `{"maydon": ["xato matni"]}`.
  static String? _parseBody(Object? data) {
    if (data is Map) {
      for (final key in ['detail', 'message', 'error']) {
        if (data[key] is String) return data[key] as String;
      }
      final lines = <String>[];
      data.forEach((key, value) {
        final text = value is List ? value.join(' ') : '$value';
        lines.add(key == 'non_field_errors' ? text : '$key: $text');
      });
      return lines.isEmpty ? null : lines.join('\n');
    }
    if (data is List && data.isNotEmpty) return data.join('\n');
    // HTML xato sahifalarini ko'rsatmaymiz.
    if (data is String && data.isNotEmpty && !data.trimLeft().startsWith('<')) {
      return data;
    }
    return null;
  }

  @override
  String toString() => message;
}
