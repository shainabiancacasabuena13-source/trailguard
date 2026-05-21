import 'package:flutter/material.dart'; // ✅ Added import that was missing

class AppConstants {
  static const String appName = "Trail Guard";
  static const String emergencyContact = "+639123456789"; // Change to your number

  // ✅ Fixed: proper const Color values
  static const Color primaryColor = Color(0xFF2E7D32);
  static const Color emergencyColor = Color(0xFFD32F2F);
}