import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repository/api_repo.dart';
import 'login_event.dart';
import 'login_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;
  Timer? _countdownTimer;

  AuthBloc(this.authRepository) : super(const AuthState()) {
    on<SendOtpEvent>(_onSendOtp);
    on<VerifyOtpEvent>(_onVerifyOtp);
    on<ResendOtpEvent>(_onResendOtp);
    on<ResendTickEvent>(_onResendTick);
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
      _startResendTimer();
      emit(state.copyWith(isLoading: false, otpSent: true, resendTimer: 60, canResend: false));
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
      _startResendTimer();
      emit(state.copyWith(isLoading: false, otpSent: true, resendTimer: 60, canResend: false));
    } catch (e) {
      debugPrint("OTP Resend Failed: $e");
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  void _startResendTimer() {
    _countdownTimer?.cancel();
    int seconds = 60;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      seconds -= 1;
      add(ResendTickEvent(seconds));
      if (seconds <= 0) {
        timer.cancel();
      }
    });
  }

  void _onResendTick(ResendTickEvent event, Emitter<AuthState> emit) {
    if (event.secondsRemaining > 0) {
      emit(state.copyWith(resendTimer: event.secondsRemaining, canResend: false));
      debugPrint("Timer: ${event.secondsRemaining} seconds remaining");
    } else {
      emit(state.copyWith(resendTimer: 0, canResend: true));
      debugPrint("Timer finished, can resend now");
    }
  }

  @override
  Future<void> close() {
    _countdownTimer?.cancel();
    return super.close();
  }
}
