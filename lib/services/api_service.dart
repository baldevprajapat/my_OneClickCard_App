import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart'; // For debugPrint
import 'package:visiting_card/cards/my_cards_screen.dart';
import 'api_constants.dart'; // Ensure this file exists
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http_parser/http_parser.dart';

class ApiService {
  // 1. Send OTP Function (Updated for PHP JSON Input)
  Future<Map<String, dynamic>> sendOtp(String phone,
      {String mode = 'register'}) async {
    try {
      debugPrint("Sending OTP to: $phone with mode: $mode");

      final response = await http.post(
        Uri.parse(ApiConstants.loginEndpoint),
        // Make sure this points to send_otp.php

        // ✅ HEADER ZARURI HAI: PHP 'php://input' tabhi padhega jab ye header ho
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },

        // ✅ JSON ENCODE: Data ko JSON format mein bhejna hai
        // PHP code mein parameter 'phone' hai, 'mobile_number' nahi
        body: jsonEncode({
          'phone': phone,
          'mode':
              mode, // 'register' 'forgot' Optional: PHP script default register leta hai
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

  // NEW: Reset PIN Function
  // ✅ CHANGED: This single API now handles both OTP verification and PIN reset
  Future<Map<String, dynamic>> resetPin({
    required String phone,
    required String otp,
    required String newPin,
    required String confirmPin,
  }) async {
    try {
      debugPrint("Attempting PIN Reset for: $phone with OTP: $otp");

      final response = await http.post(
        Uri.parse(ApiConstants.forgotPinEndpoint),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({
          'phone': phone,
          'otp': otp,
          'new_pin': newPin,
          'confirm_pin': confirmPin,
        }),
      );

      return _processResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Internet Connection Error: $e'};
    }
  }

  // login time Create PIN Function
  Future<Map<String, dynamic>> createPin(
      String token, String pin, String confirmPin) async {
    try {
      debugPrint("Setting PIN... : $token");
      final response = await http.post(
        Uri.parse(ApiConstants.createPinEndpoint),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          'pin': pin, // 4 Digit PIN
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
      "Authorization": "Bearer $token",
      // Bearer ke baad space zaroori hai
      "Content-Type": "multipart/form-data",
      // Waise http package ye khud handle kar leta hai, par safe side ke liye
      "Accept": "application/json",
    });

    // 3. Text Fields Add karein
    request.fields['name'] = name;
    request.fields['job_title'] = jobTitle;
    request.fields['company'] =
        businessName; // PHP mein key 'company' hai ya 'business_name' check kar lena
    request.fields['email'] = email;

    // 4. Image File Add karein
    if (imageFile != null) {
      var stream = http.ByteStream(imageFile.openRead());
      var length = await imageFile.length();

      var multipartFile = http.MultipartFile(
        'profile_pic', // PHP $_FILES key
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
  Future<Map<String, dynamic>> getUserProfile(
      String userId, String token) async {
    try {
      final uri =
          Uri.parse("${ApiConstants.getProfileEndpoint}?user_id=$userId");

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
        return {
          'status': false,
          'message': 'Server Error: ${response.statusCode}'
        };
      }
    } catch (e) {
      return {'status': false, 'message': 'Connection Error: $e'};
    }
  }

  // 🔥 UPDATE PROFILE FUNCTION
  Future<Map<String, dynamic>> updateProfile({
    required String token,
    required String name,
    required String jobTitle,
    required String company,
    required String email,
    String? phone,
    File? imageFile,
  }) async {
    // 1. Endpoint (🔥 CHANGED: Using ApiConstants now)
    var uri = Uri.parse(ApiConstants.editProfileEndpoint);

    // 2. Prepare Multipart Request
    var request = http.MultipartRequest('POST', uri);

    // 3. Headers
    request.headers.addAll({
      "Authorization": "Bearer $token",
    });

    // 4. Text Fields
    request.fields['name'] = name;
    request.fields['job_title'] = jobTitle;
    request.fields['company'] = company;
    request.fields['email'] = email;
    if (phone != null) request.fields['phone'] = phone;

    // 5. Image File
    if (imageFile != null) {
      request.files.add(
          await http.MultipartFile.fromPath('profile_pic', imageFile.path));
    }

    // 6. Send & Parse
    try {
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      debugPrint("Update Response: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          'status': false,
          'message': 'Server Error: ${response.statusCode}'
        };
      }
    } catch (e) {
      return {'status': false, 'message': 'Connection Error: $e'};
    }
  }

  //..................

  //logOut
  Future<bool> logoutUser(BuildContext context) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      String? userId = prefs.getString('user_id');

      // Call URL from ApiConstants
      var response = await http.post(
        // Yahan 'ApiConstants' class ka use kiya hai
        Uri.parse(ApiConstants.logoutEndpoint),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "user_id": userId,
        }),
      );

      if (response.statusCode == 200) {
        print("Server Logout Success: ${response.body}");
        await prefs.clear();
        return true;
      } else {
        print("Logout Failed: ${response.body}");
        return false;
      }
    } catch (e) {
      print("Error during logout: $e");
      return false;
    }
  }

  //.........................

  // 🎉 MARK: Get Card Location API
  Future<Map<String, dynamic>> getCardLocation(int userId, int cardId) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      final response = await http.post(
        Uri.parse(ApiConstants.getLocationEndpoint),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token", // ✅ Security added
        },
        body: jsonEncode({
          'user_id': userId,
          'card_id': cardId,
        }),
      );
      return _processResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Error: $e'};
    }
  }

  // 🎉 MARK: Update Card Location API
  Future<Map<String, dynamic>> updateCardLocation({
    required int userId,
    required int cardId,
    required String latitude,
    required String longitude,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      final response = await http.post(
        Uri.parse(ApiConstants.updateLocationEndpoint),
        headers: {
          "Content-Type": "application/json",
          //"Accept": "application/json",
          "Authorization": "Bearer $token", // ✅ Security added
        },
        body: jsonEncode({
          'user_id': userId,
          'card_id': cardId,
          'latitude': latitude,
          'longitude': longitude,
        }),
      );
      return _processResponse(response);
    }catch (e) {
      return {'status': false, 'message': 'Internet Connection Error: $e'};
    }
  }

  // Future<Map<String, dynamic>> updateLocation(String userId, double lat,
  //     double lng) async {
  //   try {
  //     final response = await http.post(
  //       Uri.parse(ApiConstants.updateLocationEndpoint),
  //       headers: {
  //         "Content-Type": "application/json",
  //         "Accept": "application/json",
  //       },
  //       body: jsonEncode({
  //         "user_id": userId,
  //         "latitude": lat,
  //         "longitude": lng,
  //       }),
  //     );
  //
  //     return _processResponse(response);
  //   } catch (e) {
  //     return {'status': false, 'message': 'Internet Connection Error: $e'};
  //   }
  // }

  //.........................

  // 💎 1. GET PACKAGES (PHP RESPONSE FIX)
  Future<List<dynamic>> getPackages() async {
    try {
      // URL handle karein (HTTP/HTTPS)
      String urlString = ApiConstants.getPackagesEndpoint;
      // if (urlString.startsWith("http://")) urlString = urlString.replaceFirst("http://", "https://");

      final response = await http.get(Uri.parse(urlString));

      debugPrint("📦 API Raw Body: ${response.body}"); // 🔥 Debugging ke liye

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // 🔥 MATCHED WITH PHP:
        // PHP bhej raha hai: { "status": true, "packages": [...] }
        if (data['status'] == true && data['packages'] != null) {
          return data['packages']; // ✅ Correct List Return kar rahe hain
        }
      }
      return [];
    } catch (e) {
      debugPrint("❌ Error fetching packages: $e");
      return [];
    }
  }

  // ---------------------------------------------------------
  // 2. SUBMIT STEP 1 (Personal Info & Owner Image)
  // ---------------------------------------------------------
  Future<Map<String, dynamic>> submitStep1({
    required String token,
    required String fullName,
    required String jobTitle,
    required String mobile,
    File? ownerImage,
    String? cardId,
  }) async {
    var uri = Uri.parse(ApiConstants.createCardStep1Endpoint);
    var request = http.MultipartRequest('POST', uri);

    request.headers['Authorization'] =
        "Bearer $token"; // Pass Token if your utils.php expects it in header
    // Or if utils.php checks $_POST['token'], add it to fields:
    // request.fields['token'] = token;

    request.fields['owner_name'] = fullName;
    request.fields['job_title'] = jobTitle;
    request.fields['phone'] = mobile;

    // Agar ID hai (Edit mode), to bhej do
    if (cardId != null) {
      request.fields['card_id'] = cardId;
    }

    if (ownerImage != null) {
      request.files.add(
          await http.MultipartFile.fromPath('owner_image', ownerImage.path));
    }

    try {
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      return jsonDecode(response.body);
    } catch (e) {
      return {'status': false, 'message': e.toString()};
    }
  }

  // ---------------------------------------------------------
  // 3. SUBMIT STEP 2 (Business Info & Logo)
  // ---------------------------------------------------------
  Future<Map<String, dynamic>> submitStep2({
    required String token,
    required String cardId,
    required String businessName,
    required String tagline,
    required String email,
    required String address,
    File? businessLogo,
  }) async {
    var uri = Uri.parse(ApiConstants.createCardStep2);
    var request = http.MultipartRequest('POST', uri);

    request.headers['Authorization'] = "Bearer $token";
    request.fields['card_id'] = cardId;
    request.fields['business_name'] = businessName;
    request.fields['business_tagline'] = tagline;
    request.fields['email'] = email;
    request.fields['address'] = address;

    if (businessLogo != null) {
      request.files.add(await http.MultipartFile.fromPath(
          'business_logo', businessLogo.path));
    }

    try {
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      return jsonDecode(response.body);
    } catch (e) {
      return {'status': false, 'message': e.toString()};
    }
  }

  // ---------------------------------------------------------
  // 4. SUBMIT STEP 3 (Theme, Media, Social)
  // ---------------------------------------------------------
  Future<Map<String, dynamic>> submitStep3({
    required String token,
    required String cardId,
    required String primaryColor,
    required String secondaryColor,
    List<File>? galleryImages,
    //File? videoFile,
    // 🔥 FIXED: New List parameter for multiple videos
    List<File>? videoFiles,
    required String socialLinksJson, // We will build this JSON in UI
  }) async {
    var uri = Uri.parse(ApiConstants.createCardStep3);
    var request = http.MultipartRequest('POST', uri);

    request.headers['Authorization'] = "Bearer $token";
    request.fields['card_id'] = cardId;

    // PHP expects colors as Hex Strings
    request.fields['primary_color'] = primaryColor;
    request.fields['secondary_color'] = secondaryColor;

    // PHP expects 'social_links' as a JSON String
    request.fields['social_links'] = socialLinksJson;

    // Multiple Images
    if (galleryImages != null) {
      for (var img in galleryImages) {
        request.files.add(
            await http.MultipartFile.fromPath('gallery_images[]', img.path));
      }
    }

    // 🔥 FIXED: New Multiple Videos Logic (Loop)
    if (videoFiles != null) {
      for (var video in videoFiles) {
        // Note: Backend must accept 'videos[]' as an array
        request.files
            .add(await http.MultipartFile.fromPath('videos[]', video.path));
      }
    }

    // // Video
    // if (videoFile != null) {
    //   request.files.add(
    //       await http.MultipartFile.fromPath('videos[]', videoFile.path));
    // }

    try {
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      return jsonDecode(response.body);
    } catch (e) {
      return {'status': false, 'message': e.toString()};
    }
  }

  // ---------------------------------------------------------
  // 5. SUBMIT STEP 4 (Content: About & Services)
  // ---------------------------------------------------------
  Future<Map<String, dynamic>> submitStep4({
    required String token,
    required String cardId,
    required String aboutJson,
    required String servicesJson,
  }) async {
    var uri = Uri.parse(ApiConstants.createCardStep4);

    // This is a standard POST, no files usually, but using Multipart is safe or standard Post
    var response = await http.post(uri, headers: {
      "Authorization": "Bearer $token",
    }, body: {
      'card_id': cardId,
      'about': aboutJson,
      'services': servicesJson,
    });

    try {
      return jsonDecode(response.body);
    } catch (e) {
      return {'status': false, 'message': e.toString()};
    }
  }

  // 💎 PAYMENT STEP 1: SELECT PACKAGE & INITIATE
  Future<Map<String, dynamic>> initiatePayment({
    required String token,
    required String cardId,
    required String packageId,
  }) async {
    try {
      // 🔥 CHANGED: URL ab Constant se aa raha hai
      var uri = Uri.parse(ApiConstants.selectPackageEndpoint);

      final response = await http.post(
        uri,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json"
        },
        body: jsonEncode(
            {"token": token, "card_id": cardId, "package_id": packageId}),
      );
      return _processResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Connection Error: $e'};
    }
  }

  // 💎 PAYMENT STEP 2: VERIFY & ACTIVATE
  Future<Map<String, dynamic>> verifyPayment(String orderId) async {
    try {
      // 🔥 CHANGED: URL ab Constant se aa raha hai
      var uri = Uri.parse(ApiConstants.paymentSuccessEndpoint);

      debugPrint("🚀 Verifying Payment for Order: $orderId");

      final response = await http.post(
        uri,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({
          "order_id": orderId,
        }),
      );

      debugPrint("Payment Verify Response: ${response.body}");
      return _processResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Connection Error: $e'};
    }
  }

  //..............................

  // 1. GET USER CARDS (Updated for get_user_cards.php)
  // -------------------------------------------------------------
  Future<List<CardData>> getUserCards(BuildContext context) async {
    List<CardData> cardList = [];

    try {
      // 1. User Token Nikalo
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      // Agar token nahi hai, to khali list bhej do
      if (token == null) {
        debugPrint("Token not found");
        return [];
      }

      // 2. API Call (Header mein Token bhej rahe hain)
      // Make sure ApiConstants.getUserCardsEndpoint mein sahi URL ho
      final response = await http.post(
        Uri.parse(ApiConstants.getCardEndPoint),
        headers: {
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("Fetch Cards Response: ${response.body}"); // Debugging ke liye

      // 3. Data Parse karo
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        if (jsonResponse['status'] == true) {
          List<dynamic> data = jsonResponse['data'];

          // JSON List ko CardData Objects mein badalna
          cardList = data.map((item) => CardData.fromJson(item)).toList();
        } else {
          debugPrint("API Message: ${jsonResponse['message']}");
        }
      } else {
        debugPrint("Server Error: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Exception fetching cards: $e");
    }

    return cardList;
  }

  // 🔥 Function: Construct URL with Subdomain & Card ID(preview button.........)
  static String getPreviewUrl(
      {required String subdomain, required String cardId}) {
    // 1. Base URL (from constant)
    String url = ApiConstants.previewCardButton;

    // 2. Query Parameters jodein
    return "$url?subdomain=$subdomain&card_id=$cardId";
  }

  static Future<Map<String, String>> getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('auth_token');

    return {
      "Authorization": "Bearer $token",
    };
  }

  // 🟢 GET SINGLE CARD DETAILS (For Editing)
  // -------------------------------------------------------------
  Future<Map<String, dynamic>?> getCardDetails(String cardId) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      // 🔥 FIXED: Hardcoded URL hataya -> ApiConstants use kiya
      final uri =
          Uri.parse("${ApiConstants.getCardDetailsEndpoit}?card_id=$cardId");

      debugPrint("Fetching Details: $uri");

      final response = await http.get(
        uri,
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json"
        },
      );

      debugPrint("Card Details Response: ${response.body}");

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['status'] == true) {
          return json['data']; // Returns full card object
        }
      }
    } catch (e) {
      debugPrint("Error fetching card details: $e");
    }
    return null;
  }

  //delete card.............
  // 🔥 UPDATED DELETE FUNCTION
  Future<bool> deleteCard(String cardId) async {
    try {
      Map<String, String> headers = await getAuthHeaders();

      // ✅ CHANGE IS HERE:
      // Humne 'baseUrl' hata diya kyunki 'ApiConstants.deleteCard' me wo pehle se hai.
      // Sirf query parameter (?card_id=...) joda hai.

      String url = "${ApiConstants.deleteCardEndPoint}?card_id=$cardId";

      print(
          "🗑️ Requesting: $url"); // Console me check karein, ab ye perfect hoga

      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        if (data['status'] == true) {
          return true;
        } else {
          print("API Error: ${data['message']}");
          return false;
        }
      } else {
        print("Server Error: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      print("Exception: $e");
      return false;
    }
  }

  // 🔴 CHANGE: Fetch User Cards List
  static Future<Map<String, dynamic>> fetchUserCards() async {
    try {
      // Token retrieval (Assuming you store token in SharedPreferences)
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token =
          prefs.getString('auth_token'); // Ensure key matches your login logic

      final response = await http.get(
        Uri.parse(ApiConstants.getUserCardsEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'status': false,
          'message': 'Server error: ${response.statusCode}'
        };
      }
    } catch (e) {
      return {'status': false, 'message': 'Error: $e'};
    }
  }

  // CHANGE: New Function to fetch Media (Images, Videos, Social)
  static Future<Map<String, dynamic>> fetchCardMedia(String cardId) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      // Card ID ko URL parameters mein bhejna hai (GET Request)
      final uri =
          Uri.parse('${ApiConstants.getCardMediaEndpoint}?card_id=$cardId');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'status': false,
          'message': 'Server error: ${response.statusCode}'
        };
      }
    } catch (e) {
      return {'status': false, 'message': 'Error: $e'};
    }
  }

  // 😎 CHANGE: Upload Media (Image or Video)
  static Future<Map<String, dynamic>> uploadMedia(
      File file, String cardId, String type) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      var request = http.MultipartRequest(
          'POST', Uri.parse(ApiConstants.addMediaEndpoint));

      // Headers
      request.headers['Authorization'] = 'Bearer $token';

      // Fields
      request.fields['card_id'] = cardId;
      request.fields['type'] = type; // 'image' or 'video'

      // File - Note: PHP expects 'files[]' or 'files' depending on helper.
      // Usually upload_multiple expects array syntax.
      request.files
          .add(await http.MultipartFile.fromPath('files[]', file.path));

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'status': false,
          'message': 'Server Error: ${response.statusCode}'
        };
      }
    } catch (e) {
      return {'status': false, 'message': 'Error: $e'};
    }
  }

  // 😎 CHANGE: Add Social Link
  static Future<Map<String, dynamic>> addSocialLink(
      String cardId, String platform, String url) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      final response = await http.post(
        Uri.parse(ApiConstants.addSocialEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'card_id': cardId,
          'platform': platform,
          'url': url,
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'status': false,
          'message': 'Server Error: ${response.statusCode}'
        };
      }
    } catch (e) {
      return {'status': false, 'message': 'Error: $e'};
    }
  }

  // Delete Media Function
  static Future<Map<String, dynamic>> deleteItem(String id, String type) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      // PHP expects GET request with query params: ?id=123&type=image
      final uri =
          Uri.parse('${ApiConstants.deleteMediaEndpoint}?id=$id&type=$type');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'status': false,
          'message': 'Server Error: ${response.statusCode}'
        };
      }
    } catch (e) {
      return {'status': false, 'message': 'Error: $e'};
    }
  }

  // ✏️ CHANGE: Edit Media Title (Image or Video)
  static Future<Map<String, dynamic>> editMediaTitle(
      String id, String type, String newTitle) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      final response = await http.post(
        Uri.parse(ApiConstants.editMediaEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'id': id,
          'type': type, // 'image' or 'video'
          'title': newTitle,
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'status': false,
          'message': 'Server Error: ${response.statusCode}'
        };
      }
    } catch (e) {
      return {'status': false, 'message': 'Error: $e'};
    }
  }

  // ✏️ CHANGE: Update Existing Social Link
  static Future<Map<String, dynamic>> updateSocialLink(
      String id, String platform, String url) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      final response = await http.post(
        Uri.parse(ApiConstants.editSocialEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'id': id,
          'platform': platform,
          'url': url,
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'status': false,
          'message': 'Server Error: ${response.statusCode}'
        };
      }
    } catch (e) {
      return {'status': false, 'message': 'Error: $e'};
    }
  }

  // 💕 CHANGE: Fetch Enquiries
  static Future<Map<String, dynamic>> fetchEnquiries(String cardId) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      final uri =
          Uri.parse('${ApiConstants.getEnquiryEndpoint}?card_id=$cardId');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'status': false,
          'message': 'Server error: ${response.statusCode}'
        };
      }
    } catch (e) {
      return {'status': false, 'message': 'Error: $e'};
    }
  }

  // 💕 CHANGE: Fetch Feedbacks
  static Future<Map<String, dynamic>> fetchFeedbacks(String cardId) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      final uri =
          Uri.parse('${ApiConstants.getFeedbackEndpoint}?card_id=$cardId');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'status': false,
          'message': 'Server error: ${response.statusCode}'
        };
      }
    } catch (e) {
      return {'status': false, 'message': 'Error: $e'};
    }
  }

  // 💕 CHANGE: Fetch Card Insights
  static Future<Map<String, dynamic>> fetchCardInsights(String cardId) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      final uri =
          Uri.parse('${ApiConstants.getInsightsEndpoint}?card_id=$cardId');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'status': false,
          'message': 'Server error: ${response.statusCode}'
        };
      }
    } catch (e) {
      return {'status': false, 'message': 'Error: $e'};
    }
  }

  /// 1. Create NFC Order & Get Payment Session
  static Future<Map<String, dynamic>> createNfcOrder({
    required String token,
    required String cardId, // Keeping as String to match your model
    required String fullName,
    required String phone,
    required String address,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.getNfcEndpoint),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "token": token,
          "card_id": cardId,
          "full_name": fullName,
          "phone": phone,
          "address": address,
        }),
      );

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

  // 2. Verify NFC Payment
  static Future<Map<String, dynamic>> verifyNfcPayment(String orderId) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.verifyNfcEndpoint),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "order_id": orderId,
        }),
      );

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

  // ✅ NEW: Fetch NFC Price
  static Future<Map<String, dynamic>> getNfcPrice() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.getNfcPriceEndpoint),
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          "status": false,
          "nfc_price": 499.00, // Default fallback
          "symbol": "₹"
        };
      }
    } catch (e) {
      return {
        "status": false,
        "nfc_price": 499.00, // Default fallback on error
        "symbol": "₹"
      };
    }
  }

  // ✅ NEW: Fetch Real-time NFC Status
  static Future<Map<String, dynamic>> getNfcStatus(String token, String cardId) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.getNfcStatusEndpoint),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "token": token,
          "card_id": int.tryParse(cardId) ?? 0, // PHP expects Integer
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          "status": false,
          "error": "Server Error: ${response.statusCode}"
        };
      }
    } catch (e) {
      return {"status": false, "error": "Connection Error: $e"};
    }
  }

  // API Service for Fetching Active current Plan
  static Future<Map<String, dynamic>> fetchActivePlan() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      if (token == null) {
        return {'status': false, 'message': 'Auth token missing'};
      }
      final url = Uri.parse(ApiConstants.getCurrentPackageEndpoint);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {'status': false, 'message': 'Server Error: ${response.statusCode}'};
      }
    } catch (e) {
      debugPrint("API Error (fetchActivePlan): $e");
      return {'status': false, 'message': 'Connection Error'};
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
        if (decodedData['status'] == false &&
            decodedData.containsKey('error')) {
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
      } catch (e) {
        return {
          'status': false,
          'message': 'Server Error: ${response.statusCode}'
        };
      }
    }
  }
}
