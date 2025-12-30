import 'dart:async';

// यह क्लास OTP भेजने और सत्यापित करने की प्रक्रिया को सिम्युलेट करती है।
// (डेमो उद्देश्यों के लिए। वास्तविक ऐप में, इसे वास्तविक API से बदला जाएगा।)
class OtpService {
  // डेमो के लिए एक हार्डकोडेड OTP
  static const String _demoOtp = '123456';

  // --- 1. OTP भेजें (Simulate) ---
  Future<bool> sendOtp(String mobileNumber) async {
    // यहाँ वास्तविक API कॉल होगी।
    await Future.delayed(const Duration(seconds: 2)); //2

    // 10 अंकों के मोबाइल नंबर के लिए सफलता रिटर्न करें
    if (mobileNumber.length == 10) {
      print('OTP (Demo: $_demoOtp) sent successfully to $mobileNumber');
      return true;
    }
    return false;
  }

  // --- 2. OTP सत्यापित करें (Simulate) ---
  Future<bool> verifyOtp(String mobileNumber, String otp) async {
    await Future.delayed(const Duration(seconds: 1));

    // डेमो लॉजिक: जाँच करें कि OTP हार्डकोडेड डेमो OTP से मेल खाता है या नहीं।
    return otp == _demoOtp;
  }
}
