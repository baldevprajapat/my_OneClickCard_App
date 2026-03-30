// import 'package:shared_preferences/shared_preferences.dart';
//
// class StorageService {
//   // Keys match honi chahiye
//   static const String KEY_IS_LOGGED_IN = 'is_logged_in';
//   static const String KEY_IS_PIN_CREATED = 'is_pin_created'; // Ye key PinService bhi use karega
//
//   // --- 1. Login Status Save Karen ---
//   // Is function ko OTP Verify hone ke baad call karein
//   Future<void> setLoginSuccess() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool(KEY_IS_LOGGED_IN, true);
//   }
//
//   // --- 2. App Flow Check Karen (Splash Screen ke liye) ---
//   Future<String> checkAppFlow() async {
//     final prefs = await SharedPreferences.getInstance();
//
//     // Data fetch karein
//     bool isLoggedIn = prefs.getBool(KEY_IS_LOGGED_IN) ?? false;
//
//     // Note: 'is_pin_created' ko humne PinService (encryptionPin.dart) me true set kiya tha
//     bool isPinCreated = prefs.getBool(KEY_IS_PIN_CREATED) ?? false;
//
//     // Logic Steps
//     if (!isLoggedIn) {
//       return 'LOGIN'; // 1. Agar Login hi nahi hai
//     } else if (isLoggedIn && !isPinCreated) {
//       return 'CREATE_PIN'; // 2. Login hai par PIN nahi banaya
//     } else {
//       return 'ENTER_PIN'; // 3. Login bhi hai aur PIN bhi hai -> Verify Screen
//     }
//   }
//
//   // Note: Logout ka function chahiye to wo bhi yahan ban sakta hai
//   Future<void> clearAll() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.clear();
//   }
// }

//upper code is correct.
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String KEY_IS_LOGGED_IN = 'is_logged_in';
  static const String KEY_IS_PIN_CREATED = 'is_pin_created';
  static const String KEY_AUTH_TOKEN = 'auth_token';

  // --- 1. Login Status Save Karen ---
  // ✅ FIX: Make sure wherever you call this, you pass the token string
  Future<void> setLoginSuccess(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(KEY_IS_LOGGED_IN, true);
    await prefs.setString(KEY_AUTH_TOKEN, token); // Is line pe token ab undefined nahi rahega
  }

  // --- 2. App Flow Check Karen ---
  Future<String> checkAppFlow() async {
    final prefs = await SharedPreferences.getInstance();

    // ✅ MARK: Variable 'token' define kiya gaya hai error hatane ke liye
    String? token = prefs.getString(KEY_AUTH_TOKEN);
    bool isLoggedIn = prefs.getBool(KEY_IS_LOGGED_IN) ?? false;

    // Check PIN status from both possible keys
    bool isPinCreated = prefs.getBool('is_pin_set') ?? prefs.getBool(KEY_IS_PIN_CREATED) ?? false;

    // Logic Steps
    // ✅ FIX: Ab 'token' undefined nahi hai, yahan use ho raha hai
    if (token == null || token.isEmpty || !isLoggedIn) {
      return 'LOGIN';
    } else if (!isPinCreated) {
      return 'CREATE_PIN';
    } else {
      return 'ENTER_PIN';
    }
  }

  // --- 3. Save PIN Locally ---
  Future<void> savePinLocally(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_pin_set', true);
    await prefs.setBool(KEY_IS_PIN_CREATED, true); // Dono keys sync rakhein
    await prefs.setString('user_pin', pin);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}