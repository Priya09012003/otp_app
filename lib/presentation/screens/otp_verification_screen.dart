import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:otp_app/presentation/screens/widgets/custom_button.dart';
import 'package:otp_app/presentation/screens/widgets/cutom_textfeild.dart';

import '../../utils/app_utility.dart';
import '../bloc/login_bloc.dart';
import '../bloc/login_event.dart';
import '../bloc/login_state.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String phoneNumber;
  const OtpVerificationScreen({super.key, required this.phoneNumber});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final TextEditingController otpController = TextEditingController();
  final FocusNode otpFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Auto-focus the OTP field after the screen is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(otpFocusNode);
    });
  }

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
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          child: BlocConsumer<AuthBloc, AuthState>(
            listener: (context, state) {
              // OTP verified
              if (state.otpVerified) {
                Navigator.pushReplacementNamed(context, '/mainScreen');
              }

              // Error
              if (state.errorMessage != null) {
                AppUtility.showErrorToast(state.errorMessage!);
              }

              // OTP sent
              if (state.otpSent) {
                AppUtility.showSuccessToast("OTP sent successfully");
              }
            },
            builder: (context, state) {
              final canResend = state.canResend;
              final errorMessage = state.errorMessage;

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

                  // --- OTP Field: isolate from rebuilds ---
                  SizedBox(
                    width: 200,
                    child: CustomTextField(
                      controller: otpController,
                      focusNode: otpFocusNode,
                      autofocus: true,
                      hintText: "Enter OTP",
                      keyboardType: TextInputType.number,
                      isNumberInput: true,
                      maxLength: 6,
                      errorText: errorMessage,
                      onChanged: (value) {
                        if (errorMessage != null) {
                          context.read<AuthBloc>().add(ClearErrorEvent());
                        }
                      },
                    ),
                  ),

                  const SizedBox(height: 32),

                  // --- Verify Button ---
                  CustomButton(
                    label: "VERIFY OTP",
                    isLoading: state.isLoading,
                    onPressed: state.isLoading
                        ? null
                        : () {
                            final otp = otpController.text.trim();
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

                  // --- Resend OTP Timer ---
                  BlocSelector<AuthBloc, AuthState, int>(
                    selector: (state) => state.resendTimer,
                    builder: (context, resendTimer) {
                      final canResend = context.read<AuthBloc>().state.canResend;
                      return TextButton(
                        onPressed: canResend
                            ? () => context.read<AuthBloc>().add(ResendOtpEvent(widget.phoneNumber))
                            : null,
                        child: Text(
                          canResend ? "Resend OTP" : "Resend OTP in $resendTimer s",
                          style: TextStyle(color: canResend ? Colors.blueAccent : Colors.grey),
                        ),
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
