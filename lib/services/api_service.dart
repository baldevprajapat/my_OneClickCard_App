import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart'; // For debugPrint
import 'api_constants.dart'; // Ensure this file exists

class ApiService {

  // 1. Send OTP Function (Updated for PHP JSON Input)
  Future<Map<String, dynamic>> sendOtp(String phone) async {
    try {
      debugPrint("Sending OTP to: $phone");

      final response = await http.post(
        Uri.parse(ApiConstants.loginEndpoint), // Make sure this points to send_otp.php

        // ✅ HEADER ZARURI HAI: PHP 'php://input' tabhi padhega jab ye header ho
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },

        // ✅ JSON ENCODE: Data ko JSON format mein bhejna hai
        // PHP code mein parameter 'phone' hai, 'mobile_number' nahi
        body: jsonEncode({
          'phone': phone,
          'mode': 'register', // Optional: PHP script default register leta hai
        }),
      );

      return _processResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Internet Connection Error: $e'};
    }
  }

  // 2. ✅ NEW: Verify OTP Function
  Future<Map<String, dynamic>> verifyOtp(String phone, String otp) async {
    try {
      debugPrint("Verifying OTP for: $phone");

      final response = await http.post(
        Uri.parse(ApiConstants.verifyOtpEndpoint),
        headers: {
          "Content-Type": "application/json", // PHP needs JSON
          "Accept": "application/json",
        },
        body: jsonEncode({
          'phone': phone,
          'otp': otp,
        }),
      );

      return _processResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Internet Connection Error: $e'};
    }
  }

  // 3. ✅ NEW: Resend OTP Function
  Future<Map<String, dynamic>> resendOtp(String phone) async {
    try {
      debugPrint("Resending OTP to: $phone");

      final response = await http.post(
        Uri.parse(ApiConstants.resendOtpEndpoint), // ✅ Naya Endpoint
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({
          'phone': phone, // PHP ko sirf phone chahiye
        }),
      );

      return _processResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Internet Connection Error: $e'};
    }
  }

  // ✅ NEW: Create PIN Function
  Future<Map<String, dynamic>> createPin(String token, String pin, String confirmPin) async {
    try {
      debugPrint("Setting PIN...");

      final response = await http.post(
        Uri.parse(ApiConstants.createPinEndpoint),
        headers: {
          "Content-Type": "application/json", // PHP Requirement
          "Accept": "application/json",
        },
        body: jsonEncode({
          'token': token,         // User ka Token (Jo verify OTP se mila tha)
          'pin': pin,             // 4 Digit PIN
          'pin_confirm': confirmPin // Confirmation PIN
        }),
      );

      return _processResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Internet Connection Error: $e'};
    }
  }

  // 2. Update Location Function
  Future<Map<String, dynamic>> updateLocation(String userId, double lat, double lng) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.updateLocationEndpoint),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({
          "user_id": userId,
          "latitude": lat,
          "longitude": lng,
        }),
      );

      return _processResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Internet Connection Error: $e'};
    }
  }

  // --- Helper Function (Response Checker) ---
  Map<String, dynamic> _processResponse(http.Response response) {
    debugPrint("API Response Code: ${response.statusCode}");
    debugPrint("API Response Body: ${response.body}");

    if (response.statusCode == 200) {
      try {
        final decodedData = jsonDecode(response.body);

        // ✅ PHP Compatibility Logic:
        // Agar PHP 'error' bhejta hai, toh usse 'message' mein copy kar do
        // Taaki UI mein humesha response['message'] use kar sakein.
        if (decodedData['status'] == false && decodedData.containsKey('error')) {
          decodedData['message'] = decodedData['error'];
        }
        return decodedData;
      } catch (e) {
        return {'status': false, 'message': 'Invalid JSON format from server'};
      }
    }
    // Handle Rate Limit (429) or Bad Request (400)
    else {
      try {
        final errorData = jsonDecode(response.body);
        // Agar PHP "Please wait X seconds" bhejta hai, toh wo yahan aayega
        if (errorData.containsKey('error')) {
          errorData['message'] = errorData['error'];
        }
        errorData['status'] = false;
        return errorData;
      } catch(e) {
        return {'status': false, 'message': 'Server Error: ${response.statusCode}'};
      }
    }
  }
}