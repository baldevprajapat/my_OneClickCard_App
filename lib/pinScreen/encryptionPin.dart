import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

// PinService क्लास PIN-संबंधित सभी सुरक्षित ऑपरेशन्स को संभालती है।
class PinService {
  // FlutterSecureStorage का इंस्टेंस, PIN को एन्क्रिप्टेड स्टोर करने के लिए।
  final _storage = const FlutterSecureStorage();

  // PIN को स्टोर करने के लिए उपयोग की जाने वाली एक स्थिर कुंजी (key).
  static const String _pinKey = 'user_app_secure_pin';
  static const String _pinStatusKey = 'is_pin_created';

  // --- 1. PIN सेट/सेव करें (पहली बार) ---
  // CreatePinScreen द्वारा उपयोग किया जाता है।
  Future<void> savePin(String pin) async {
    await _storage.write(key: _pinKey, value: pin);

    // Isse Splash Screen ko pata chalega ki user ne PIN bana liya hai
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_pinStatusKey, true);
  }

  // --- 2. PIN पढ़ें (जाँच के लिए) ---
  Future<String?> readPin() async {
    return await _storage.read(key: _pinKey);
  }

  // --- 3. PIN बदलें/अपडेट करें (ChangePinScreen द्वारा उपयोग किया जाता है) ---
  // यह जांचता है कि currentPin सही है या नहीं, और फिर नए PIN को सेव करता है।
  // सफलता पर true और असफलता (गलत currentPin) पर false रिटर्न करता है।
  Future<bool> updatePin({
    required String currentPin,
    required String newPin,
  }) async {
    // 3.1. वर्तमान में स्टोर किया गया PIN पढ़ें
    final storedPin = await readPin();

    // 3.2. जाँच करें कि PIN मौजूद है और currentPin मैच करता है या नहीं
    if (storedPin == null || storedPin != currentPin) {
      // यदि वर्तमान PIN गलत है, तो असफलता (false) रिटर्न करें
      return false;
    }

    // 3.3. यदि Verification पास हो जाता है, तो नए PIN को सेव करें (पुराने को ओवरराइट करें)
    await savePin(newPin);
    return true; // अपडेट सफल
  }

  // --- 4. PIN हटाएं (जैसे कि लॉगआउट के लिए) ---
  Future<void> deletePin() async {
    await _storage.delete(key: _pinKey);
    // Shared Preferences se Flag hatayein
    // Taaki agli baar app khulne par wapas Login/Create PIN flow aaye
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pinStatusKey);
  }
  // Ye function aap Splash Screen me use karoge ye check karne ke liye ki kaha jana hai
  Future<bool> isPinCreated() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_pinStatusKey) ?? false;
  }
}
