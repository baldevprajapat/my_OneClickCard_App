// import 'dart:convert';
// import 'package:flutter/foundation.dart'; // For debugPrint
// import 'package:http/http.dart' as http;
//
// class LocationService {
//   // Aapka API URL
//   final String apiUrl = "https://oneclickcard.in/api/endpoints/gmap/update_location.php";
//
//   Future<bool> updateCardLocation({
//     required int userId,   // API ko int chahiye
//     required int cardId,   // API ko int chahiye
//     required double lat,
//     required double lng,
//   }) async {
//     try {
//       final Uri uri = Uri.parse(apiUrl);
//
//       // Data jo API maang rahi hai
//       final Map<String, dynamic> bodyData = {
//         "user_id": userId,
//         "card_id": cardId,
//         "latitude": lat,   // API string handle kar legi, par double bhejna safe hai
//         "longitude": lng,
//       };
//
//       debugPrint("🚀 Sending Data to: $apiUrl");
//       debugPrint("📦 Body: $bodyData");
//
//       final response = await http.post(
//         uri,
//         headers: {
//           "Content-Type": "application/json",
//           "Accept": "application/json",
//         },
//         body: jsonEncode(bodyData),
//       );
//
//       debugPrint("📥 Response Code: ${response.statusCode}");
//       debugPrint("📄 Response Body: ${response.body}");
//
//       if (response.statusCode == 200) {
//         final jsonResponse = jsonDecode(response.body);
//         // API returns 'status': true on success
//         if (jsonResponse['status'] == true) {
//           return true;
//         } else {
//           debugPrint("❌ API Error Message: ${jsonResponse['error']}");
//           return false;
//         }
//       } else {
//         return false;
//       }
//     } catch (e) {
//       debugPrint("❌ Exception: $e");
//       return false;
//     }
//   }
// }


//..............................................................................
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class LocationService {
  final String apiUrl = "https://oneclickcard.in/api/endpoints/gmap/update_location.php";

  Future<bool> updateCardLocation({
    required int userId,
    required int cardId,
    required double lat,
    required double lng,
  }) async {
    try {
      final Uri uri = Uri.parse(apiUrl);

      // CHANGE: Lat/Lng ko String mein convert kar rahe hain taaki PHP ka trim() error na de
      final Map<String, dynamic> bodyData = {
        "user_id": userId,
        "card_id": cardId,
        "latitude": lat.toString(), // Convert to String
        "longitude": lng.toString(), // Convert to String
      };

      debugPrint("🚀 Sending Data: $bodyData");

      final response = await http.post(
        uri,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(bodyData),
      );

      debugPrint("📥 Server Response: ${response.body}");

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        if (jsonResponse['status'] == true) {
          return true;
        } else {
          // Server ne mana kar diya (Check Console for this message)
          debugPrint("❌ Server Error Message: ${jsonResponse['error']}");
          return false;
        }
      } else {
        debugPrint("❌ HTTP Error: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      debugPrint("❌ Exception: $e");
      return false;
    }
  }
}