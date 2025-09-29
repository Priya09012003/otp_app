import 'package:flutter/material.dart';
import 'package:otp_app/config/routes/route_names.dart';
import 'package:otp_app/presentation/screens/login_screen.dart';
import 'package:otp_app/presentation/screens/main_screen.dart';
import 'package:otp_app/presentation/screens/otp_verification_screen.dart';

class AppRoutes {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.phone:
        return MaterialPageRoute(builder: (_) => const PhoneNumberScreen());
      case RouteNames.otp:
        final args = settings.arguments as String?; // phone number
        return MaterialPageRoute(builder: (_) => OtpVerificationScreen(phoneNumber: args ?? ''));
      case RouteNames.main:
        return MaterialPageRoute(builder: (_) => const MainScreen());
      default:
        return MaterialPageRoute(builder: (_) => const PhoneNumberScreen());
    }
  }
}


