import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class SendOtpEvent extends AuthEvent {
  final String phoneNumber;
  SendOtpEvent(this.phoneNumber);

  @override
  List<Object?> get props => [phoneNumber];
}

class VerifyOtpEvent extends AuthEvent {
  final String phoneNumber;
  final String otp;
  VerifyOtpEvent(this.phoneNumber, this.otp);

  @override
  List<Object?> get props => [phoneNumber, otp];
}

class ResendOtpEvent extends AuthEvent {
  final String phoneNumber;
  ResendOtpEvent(this.phoneNumber);

  @override
  List<Object?> get props => [phoneNumber];
}

class ClearErrorEvent extends AuthEvent {}
