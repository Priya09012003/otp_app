import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AuthRepository {
  String authKey = "471175ALROG9DiUqH68d9f475P1";
  String templateId = "68daca6d2fbff27c8e14573c";

  Future<void> sendOtp(String phoneNumber) async {
    const String testOtp = "123456";

    String urlString =
        "https://control.msg91.com/api/v5/otp?authkey=$authKey&template_id=$templateId&mobile=91$phoneNumber&otp=$testOtp";
    var url = Uri.parse(urlString);

    try {
      var response = await http.post(url, headers: {"accept": "application/json", "content-type": "application/json"}, body: jsonEncode({}));

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        debugPrint("MSG91 Send OTP Response: $data");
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
