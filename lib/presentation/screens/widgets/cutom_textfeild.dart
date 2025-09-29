import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final String? prefixText;
  final String? errorText;
  final TextInputType keyboardType;
  final bool isNumberInput;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode; // Add this
  final bool autofocus; // Add this

  const CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.prefixText,
    this.errorText,
    this.keyboardType = TextInputType.text,
    this.isNumberInput = false,
    this.maxLength,
    this.onChanged,
    this.focusNode, // Initialize
    this.autofocus = false, // Default false
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 2,
      shadowColor: Colors.black12,
      borderRadius: BorderRadius.circular(12),
      child: TextField(
        controller: controller,
        focusNode: focusNode, // Pass here
        autofocus: autofocus, // Pass here
        keyboardType: keyboardType,
        maxLength: maxLength,
        inputFormatters: isNumberInput ? [FilteringTextInputFormatter.digitsOnly] : null,
        decoration: InputDecoration(
          prefixText: prefixText,
          hintText: hintText,
          errorText: errorText,
          counterText: "",
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white,
        ),
        onChanged: (value) => onChanged?.call(value),
      ),
    );
  }
}
