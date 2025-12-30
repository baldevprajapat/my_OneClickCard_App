import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart'; // For debugPrint
import 'api_constants.dart'; // Ensure this file exists
import 'package:http_parser/http_parser.dart';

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
      debugPrint("Setting PIN... : $token"); // Debugging ke liye

      final response = await http.post(
        Uri.parse(ApiConstants.createPinEndpoint),
        headers: {
          "Content-Type": "application/json", // PHP Requirement
          "Accept": "application/json",
          "Authorization": "Bearer $token", // ✅ NEW: Token yahan Header mein jayega
        },
        body: jsonEncode({
          'pin': pin,       // 4 Digit PIN
          'pin_confirm': confirmPin // Confirmation PIN
        }),
      );

      return _processResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Internet Connection Error: $e'};
    }
  }

  //post profile create function..........................

  // Profile Create Function
  Future<Map<String, dynamic>> createProfile({
    required String token,
    required String name,
    required String jobTitle,
    required String businessName,
    required String email,
    File? imageFile,
  }) async {
    // 1. URL Setup
    var uri = Uri.parse(ApiConstants.createProfileEndpoint);


    // 2. Multipart Request
    var request = http.MultipartRequest('POST', uri);

    // ---------------------------------------------------------
    // ✅ CHANGE 1: Token ko HEADER mein dalein
    // ---------------------------------------------------------
    request.headers.addAll({
      "Authorization": "Bearer $token", // Bearer ke baad space zaroori hai
      "Content-Type": "multipart/form-data", // Waise http package ye khud handle kar leta hai, par safe side ke liye
      "Accept": "application/json",
    });

    // 3. Text Fields Add karein
    request.fields['name'] = name;
    request.fields['job_title'] = jobTitle;
    request.fields['company'] = businessName; // PHP mein key 'company' hai ya 'business_name' check kar lena
    request.fields['email'] = email;

    // 4. Image File Add karein
    if (imageFile != null) {
      var stream = http.ByteStream(imageFile.openRead());
      var length = await imageFile.length();

      var multipartFile = http.MultipartFile(
        'profile_image', // PHP $_FILES key
        stream,
        length,
        filename: imageFile.path.split('/').last,
      );
      request.files.add(multipartFile);
    }

    try {
      // 5. Send Request
      var streamedResponse = await request.send();

      // 6. Response Read karein
      var response = await http.Response.fromStream(streamedResponse);

      debugPrint("Profile API Status: ${response.statusCode}");
      debugPrint("Profile API Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          "status": false,
          "message": "Server Error: ${response.statusCode}"
        };
      }
    } catch (e) {
      return {"status": false, "message": "Connection Error: $e"};
    }
  }

  // FIXED: Get Profile Data (With Token)
  Future<Map<String, dynamic>> getUserProfile(String userId, String token) async {
    try {
      final uri = Uri.parse("${ApiConstants.getProfileEndpoint}?user_id=$userId");

      debugPrint("Fetching: $uri");

      final response = await http.get(
        uri,
        // ✅ NEW: Headers add kiye (Authorization Token)
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("Get Profile Status: ${response.statusCode}");
      debugPrint("Get Profile Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {'status': false, 'message': 'Server Error: ${response.statusCode}'};
      }
    } catch (e) {
      return {'status': false, 'message': 'Connection Error: $e'};
    }
  }

  // 🔥 FINAL: Update Profile (Text Only - Matches your PHP JSON Code)
  // ---------------------------------------------------------
  Future<Map<String, dynamic>> updateProfile({
    required String userId,
    required String token,
    required String name,
    required String jobTitle,
    required String businessName,
    required String email,
    File? imageFile, // Abhi ke liye ye ignore hoga, sirf text jayega
  }) async {

    try {
      // 1. URL Setup
      // Note: User ID URL mein bhi bhej rahe hain safety ke liye
      var uri = Uri.parse("${ApiConstants.editProfileEndpoint}?user_id=$userId");

      debugPrint("Sending JSON Update to: $uri");

      // 2. Simple POST Request (Multipart hata diya hai)
      final response = await http.post(
        uri,
        // ✅ IMPORTANT: Header mein JSON batana zaroori hai
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
        // ✅ Body ko JSON Encode karke bhejein (Taaki PHP usse padh sake)
        body: jsonEncode({
          "name": name,
          "job_title": jobTitle,
          "company": businessName, // PHP mein key 'company' hai
          "email": email,
          // "phone": "..." // Agar phone number update karna ho to yahan add karein
        }),
      );

      debugPrint("Update Response Code: ${response.statusCode}");
      debugPrint("Update Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        // Error handling
        try {
          final errorData = jsonDecode(response.body);
          return {
            'status': false,
            'message': errorData['error'] ?? 'Server Error: ${response.statusCode}'
          };
        } catch (e) {
          return {'status': false, 'message': 'Server Error: ${response.statusCode}'};
        }
      }
    } catch (e) {
      return {'status': false, 'message': 'Connection Error: $e'};
    }
  }

  //......................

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

  // ✅ NEW 1: Get Packages (Plans)
  // ---------------------------------------------------------
  Future<Map<String, dynamic>> getPackages() async {
    try {
      final response = await http.get(Uri.parse(ApiConstants.getPackagesEndpoint));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {'status': false, 'message': 'Server Error: ${response.statusCode}'};
      }
    } catch (e) {
      return {'status': false, 'message': 'Connection Error: $e'};
    }
  }

  // ---------------------------------------------------------
  // ✅ NEW 2: Create Card (Step 1 - Multipart Request)
  // ---------------------------------------------------------
  Future<Map<String, dynamic>> createCard({
    required String token,
    required String packageId,
    // Step 1: Personal
    required String fullName,
    required String jobTitle,
    required String mobileNumber,
    File? ownerImage,
    // Step 2: Business
    required String businessName,
    required String tagline,
    required String email,
    required String address,
    File? businessLogo,
    // Step 3: Theme & Media
    required String primaryColor,
    required String secondaryColor,
    required String facebookLink,
    required String instagramLink,
    required String whatsappNumber,
    File? videoFile,
    List<File>? galleryImages, // List of images
    // Step 4: Content (JSON Strings)
    required String aboutSectionJson,
    required String serviceSectionJson,
  }) async {

    var uri = Uri.parse(ApiConstants.createCardStep1Endpoint);
    var request = http.MultipartRequest('POST', uri);

    // --- 1. Add Text Fields ---
    request.fields['token'] = token;
    request.fields['package_id'] = packageId;

    request.fields['full_name'] = fullName;
    request.fields['job_title'] = jobTitle;
    request.fields['mobile_number'] = mobileNumber;

    request.fields['business_name'] = businessName;
    request.fields['tagline'] = tagline;
    request.fields['email'] = email;
    request.fields['address'] = address;

    request.fields['primary_color'] = primaryColor;
    request.fields['secondary_color'] = secondaryColor;

    request.fields['facebook_link'] = facebookLink;
    request.fields['instagram_link'] = instagramLink;
    request.fields['whatsapp_number'] = whatsappNumber;

    // JSON Encoded Strings passed from UI
    request.fields['about_section'] = aboutSectionJson;
    request.fields['service_section'] = serviceSectionJson;

    // --- 2. Add Single Files ---
    if (ownerImage != null) {
      request.files.add(await http.MultipartFile.fromPath('owner_image', ownerImage.path));
    }
    if (businessLogo != null) {
      request.files.add(await http.MultipartFile.fromPath('business_logo', businessLogo.path));
    }
    if (videoFile != null) {
      request.files.add(await http.MultipartFile.fromPath('video_file', videoFile.path));
    }

    // --- 3. Add Multiple Gallery Images ---
    // Note: PHP mein name 'gallery_images[]' hona chahiye array ke liye
    if (galleryImages != null && galleryImages.isNotEmpty) {
      for (var img in galleryImages) {
        request.files.add(await http.MultipartFile.fromPath(
            'gallery_images[]', // PHP array syntax zaroori hai
            img.path
        ));
      }
    }

    // --- 4. Send Request ---
    try {
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      return _processResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Connection Error: $e'};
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