// ═══════════════════════════════════════════════════════
//  Failures — Domain Error Types
// ═══════════════════════════════════════════════════════

import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final int? statusCode;

  const Failure({required this.message, this.statusCode});

  @override
  List<Object?> get props => [message, statusCode];
}

// ── Network Failures ──────────────────────────────────
class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'تحقق من اتصالك بالإنترنت', super.statusCode});
}

class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.statusCode});
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({super.message = 'انتهت جلستك، يرجى تسجيل الدخول مجدداً', super.statusCode = 401});
}

class NotFoundFailure extends Failure {
  const NotFoundFailure({super.message = 'العنصر غير موجود', super.statusCode = 404});
}

class ValidationFailure extends Failure {
  final Map<String, dynamic>? errors;
  const ValidationFailure({required super.message, this.errors, super.statusCode = 422});
}

// ── Local Failures ────────────────────────────────────
class CacheFailure extends Failure {
  const CacheFailure({super.message = 'خطأ في التخزين المحلي'});
}

class ParseFailure extends Failure {
  const ParseFailure({super.message = 'خطأ في معالجة البيانات'});
}

// ── Auth Failures ─────────────────────────────────────
class AuthFailure extends Failure {
  const AuthFailure({required super.message});
}

class WrongCredentialsFailure extends Failure {
  const WrongCredentialsFailure({super.message = 'البريد أو كلمة المرور غير صحيحة'});
}
