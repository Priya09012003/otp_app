import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'app_colors.dart';

class AppUtility {
  //Toast message for errors
  static showErrorToast(String msg) {
    Fluttertoast.showToast(msg: msg, backgroundColor: AppColors.errorColor, textColor: AppColors.lightOnPrimaryColor);
  }

  static showInfoToast(String msg) {
    Fluttertoast.showToast(
      msg: msg,
      backgroundColor: AppColors.lightOnSecondaryColor,
      textColor: AppColors.lightOnPrimaryColor,
    );
  }

  static showSuccessToast(String msg) {
    Fluttertoast.showToast(msg: msg, backgroundColor: AppColors.successColor, textColor: AppColors.lightOnPrimaryColor);
  }
}
