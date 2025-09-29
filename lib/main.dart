import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:otp_app/presentation/bloc/login_bloc.dart';
import 'package:otp_app/presentation/screens/login_screen.dart';
import 'package:otp_app/presentation/screens/main_screen.dart';
import 'package:otp_app/repository/api_repo.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [BlocProvider(create: (_) => AuthBloc(AuthRepository()))],
      child: MaterialApp(
        initialRoute: '/phoneNumber',
        routes: {
          '/phoneNumber': (context) => const PhoneNumberScreen(),
          '/mainScreen': (context) => const MainScreen(), // Define your MainScreen
        },
        debugShowCheckedModeBanner: false,
        theme: ThemeData(primarySwatch: Colors.blue),
        home: const PhoneNumberScreen(),
      ),
    );
  }
}
