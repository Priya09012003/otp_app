import 'package:equatable/equatable.dart';

class AuthState extends Equatable {
  final bool isLoading;
  final bool otpSent;
  final bool otpVerified;
  final String? errorMessage;
  final int resendTimer;
  final bool canResend;

  const AuthState({
    this.isLoading = false,
    this.otpSent = false,
    this.otpVerified = false,
    this.errorMessage,
    this.resendTimer = 60,
    this.canResend = false,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? otpSent,
    bool? otpVerified,
    String? errorMessage,
    int? resendTimer,
    bool? canResend,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      otpSent: otpSent ?? this.otpSent,
      otpVerified: otpVerified ?? this.otpVerified,
      errorMessage: errorMessage,
      resendTimer: resendTimer ?? this.resendTimer,
      canResend: canResend ?? this.canResend,
    );
  }

  @override
  List<Object?> get props => [isLoading, otpSent, otpVerified, errorMessage, resendTimer, canResend];
}
