import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repository/api_repo.dart';
import 'login_event.dart';
import 'login_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc(this.authRepository) : super(const AuthState()) {
    on<SendOtpEvent>(_onSendOtp);
    on<VerifyOtpEvent>(_onVerifyOtp);
    on<ResendOtpEvent>(_onResendOtp);
    on<ClearErrorEvent>((event, emit) {
      if (state.errorMessage != null) {
        emit(state.copyWith(errorMessage: null));
      }
    });
  }

  Future<void> _onSendOtp(SendOtpEvent event, Emitter<AuthState> emit) async {
    debugPrint("SendOtpEvent received for number: ${event.phoneNumber}");
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      await authRepository.sendOtp(event.phoneNumber);
      debugPrint("OTP Sent Successfully");
      // Emit OTP sent state and start timer
      await _startResendTimer(emit);
    } catch (e) {
      debugPrint("OTP Send Failed: $e");
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onVerifyOtp(VerifyOtpEvent event, Emitter<AuthState> emit) async {
    debugPrint("VerifyOtpEvent received for number: ${event.phoneNumber} and OTP: ${event.otp}");
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final success = await authRepository.verifyOtp(event.phoneNumber, event.otp);
      debugPrint("VerifyOtp result: $success");

      if (success) {
        emit(state.copyWith(isLoading: false, otpVerified: true));
        debugPrint("OTP Verified Successfully");
      } else {
        emit(state.copyWith(isLoading: false, errorMessage: "Invalid OTP"));
        debugPrint("OTP Verification Failed: Invalid OTP");
      }
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
      debugPrint("OTP Verification Error: $e");
    }
  }

  Future<void> _onResendOtp(ResendOtpEvent event, Emitter<AuthState> emit) async {
    debugPrint("ResendOtpEvent received for number: ${event.phoneNumber}");
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      await authRepository.sendOtp(event.phoneNumber);
      debugPrint("OTP Resent Successfully");
      await _startResendTimer(emit);
    } catch (e) {
      debugPrint("OTP Resend Failed: $e");
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _startResendTimer(Emitter<AuthState> emit) async {
    emit(state.copyWith(isLoading: false, otpSent: true, resendTimer: 60, canResend: false));

    for (int i = 59; i >= 0; i--) {
      await Future.delayed(const Duration(seconds: 1));
      emit(state.copyWith(resendTimer: i, canResend: false));
      debugPrint("Timer: $i seconds remaining");
    }

    emit(state.copyWith(resendTimer: 0, canResend: true));
    debugPrint("Timer finished, can resend now");
  }

  @override
  Future<void> close() {
    return super.close();
  }
}
