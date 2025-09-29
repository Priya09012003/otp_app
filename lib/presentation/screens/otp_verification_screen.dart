import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:otp_app/presentation/screens/widgets/custom_button.dart';
import 'package:otp_app/presentation/screens/widgets/otp_input.dart';
import '../../utils/app_utility.dart';
import '../bloc/login_bloc.dart';
import '../bloc/login_event.dart';
import '../bloc/login_state.dart';
import 'package:otp_app/config/routes/route_names.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String phoneNumber;
  const OtpVerificationScreen({super.key, required this.phoneNumber});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final TextEditingController otpController = TextEditingController();
  final FocusNode otpFocusNode = FocusNode();
  // Removed local resend timer; countdown is driven by bloc state

  @override
  void initState() {
    super.initState();
    // Auto focus OTP field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(otpFocusNode);
    });
  }

  // Removed local _startTimer; bloc emits timer ticks

  @override
  void dispose() {
    otpController.dispose();
    otpFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: BlocConsumer<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state.otpVerified) {
                AppUtility.showSuccessToast("OTP verified successfully");
                Navigator.of(context).pushNamedAndRemoveUntil(RouteNames.main, (route) => false);
              }

              if (state.errorMessage != null) {
                AppUtility.showErrorToast(state.errorMessage!);
              }
            },
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.black87),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "OTP Verification",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "Enter the OTP sent to +91 ${widget.phoneNumber}",
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),

                  // OTP Input
                  SizedBox(
                    width: 200,
                    child: OtpInputField(
                      controller: otpController,
                      focusNode: otpFocusNode,
                      errorText: state.errorMessage,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Verify Button
                  CustomButton(
                    label: "VERIFY OTP",
                    isLoading: state.isLoading,
                    onPressed: state.isLoading
                        ? null
                        : () {
                            final otp = otpController.text.trim();
                            debugPrint("OTP entered: $otp");
                            if (otp.isEmpty) {
                              AppUtility.showErrorToast("OTP cannot be empty");
                              return;
                            }
                            if (otp.length != 6) {
                              AppUtility.showErrorToast("OTP must be 6 digits");
                              return;
                            }
                            context.read<AuthBloc>().add(VerifyOtpEvent(widget.phoneNumber, otp));
                          },
                  ),
                  const SizedBox(height: 16),

                  // Resend OTP Button with timer
                  BlocSelector<AuthBloc, AuthState, ({int resendTimer, bool canResend})>(
                    selector: (state) => (resendTimer: state.resendTimer, canResend: state.canResend),
                    builder: (context, s) {
                      if (!s.canResend) {
                        return Column(
                          children: [
                            const Text(
                              "Sending OTP...",
                              style: TextStyle(color: Colors.grey),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "Resend OTP in ${s.resendTimer} s",
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        );
                      }
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () {
                              context.read<AuthBloc>().add(ResendOtpEvent(widget.phoneNumber));
                              AppUtility.showSuccessToast("Resending OTP...");
                            },
                            child: const Text(
                              "Resend OTP",
                              style: TextStyle(color: Colors.blueAccent),
                            ),
                          ),
                          const SizedBox(width: 12),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pushNamedAndRemoveUntil(RouteNames.phone, (route) => false);
                            },
                            child: const Text(
                              "Change Number",
                              style: TextStyle(color: Colors.blueAccent),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
