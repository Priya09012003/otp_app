import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:otp_app/presentation/screens/widgets/custom_button.dart';
import 'package:otp_app/presentation/screens/widgets/cutom_textfeild.dart';

import '../../utils/app_utility.dart';
import '../bloc/login_bloc.dart';
import '../bloc/login_event.dart';
import '../bloc/login_state.dart';
import 'otp_verification_screen.dart';
import 'package:otp_app/config/routes/route_names.dart';

class PhoneNumberScreen extends StatefulWidget {
  const PhoneNumberScreen({super.key});

  @override
  State<PhoneNumberScreen> createState() => _PhoneNumberScreenState();
}

class _PhoneNumberScreenState extends State<PhoneNumberScreen> {
  final TextEditingController phoneController = TextEditingController();
  final FocusNode phoneFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Auto-focus phone input
    WidgetsBinding.instance.addPostFrameCallback((_) {
      phoneFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    phoneController.dispose();
    phoneFocusNode.dispose();
    super.dispose();
  }

  /// Validates phone number: exactly 10 numeric digits
  bool _isValidPhone(String phone) {
    final regex = RegExp(r'^[0-9]{10}$');
    return regex.hasMatch(phone);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: BlocConsumer<AuthBloc, AuthState>(
            listener: (context, state) {
              // OTP sent successfully → navigate to OTP screen
              if (state.otpSent) {
                AppUtility.showSuccessToast("OTP sent successfully...");
                Future.delayed(const Duration(milliseconds: 200), () {
                  Navigator.of(context).pushNamed(
                    RouteNames.otp,
                    arguments: phoneController.text.trim(),
                  );
                });
              }

              // Error from BLoC
              if (state.errorMessage != null) {
                AppUtility.showErrorToast(state.errorMessage!);
              }
            },
            builder: (context, state) {
              final errorMessage = state.errorMessage;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                      TextButton(
                        onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(RouteNames.main, (route) => false),
                        child: const Text(
                          "SKIP",
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Icon(Icons.phone_android, size: 100, color: Colors.blueAccent),
                  const SizedBox(height: 20),
                  const Text(
                    "Enter your Phone Number",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "We will send you a 6-digit verification code",
                    style: TextStyle(color: Colors.black54),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),

                  // Phone input
                  CustomTextField(
                    controller: phoneController,
                    hintText: "Enter your 10-digit number",
                    prefixText: "+91 ",
                    keyboardType: TextInputType.phone,
                    isNumberInput: true,
                    errorText: errorMessage,
                    onChanged: (value) {
                      if (errorMessage != null) {
                        context.read<AuthBloc>().add(ClearErrorEvent());
                      }
                    },
                  ),
                  const SizedBox(height: 20),

                  // Generate OTP button
                  CustomButton(
                    label: "GENERATE OTP",
                    isLoading: state.isLoading,
                    onPressed: state.isLoading
                        ? null
                        : () {
                            final phone = phoneController.text.trim();

                            if (_isValidPhone(phone)) {
                              context.read<AuthBloc>().add(SendOtpEvent(phone));
                            } else {
                              context.read<AuthBloc>().add(ClearErrorEvent());
                              AppUtility.showErrorToast("Please enter a valid 10-digit number");
                            }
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
