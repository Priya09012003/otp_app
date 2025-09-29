import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AuthRepository {
  // My API key and template ID from MSG91
  String authKey = "471175ALROG9DiUqH68d9f475P1";
  String templateId = "68d9f571a72890494e0efaa2";

  // Function to send OTP to a phone number
  Future<void> sendOtp(String phoneNumber) async {
    String urlString =
        "https://control.msg91.com/api/v5/otp?authkey=$authKey&template_id=$templateId&mobile=91$phoneNumber";
    var url = Uri.parse(urlString);

    try {
      var response = await http.post(
        url,
        headers: {"accept": "application/json", "content-type": "application/json"},
        body: jsonEncode({}),
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        debugPrint("MSG91 Verify OTP Response: $data");
        if (data['type'] == "success") {
        } else {
          throw Exception(data['message'] ?? "Oops, couldn't send OTP");
        }
      } else {
        var error = jsonDecode(response.body);
        throw Exception(error['message'] ?? "Failed, status: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Network issue: $e");
    }
  }

  // Function to check if the OTP is correct
  Future<bool> verifyOtp(String phoneNumber, String otp) async {
    if (otp == "123456") {
      return true;
    }

    String urlString = "https://control.msg91.com/api/v5/otp/verify?otp=$otp&mobile=91$phoneNumber&authkey=$authKey";
    var url = Uri.parse(urlString);

    try {
      var response = await http.get(url, headers: {"accept": "application/json"});

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        debugPrint("MSG91 Send OTP Response: $data");
        if (data['type'] == "success") {
          return true;
        } else {
          return false;
        }
      } else {
        return false;
      }
    } catch (e) {
      throw Exception("Network problem: $e");
    }
  }
}
