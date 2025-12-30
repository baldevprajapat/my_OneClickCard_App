class ApiConstants {
  // Base URL (Main website ka address)
  static const String baseUrl = "http://oneclickcard.in/api/endpoints";

  // Endpoints (Aage ke raaste)
  static const String loginEndpoint = "$baseUrl/auth/send_otp.php";
  static const String verifyOtpEndpoint = "$baseUrl/auth/verify_otp.php"; // Example
  static const String resendOtpEndpoint = "$baseUrl/auth/resend_otp.php"; // Example
  static const String createPinEndpoint = "$baseUrl/auth/create_pin.php"; // Example...............
  static const String changePinEndpoint = "$baseUrl/auth/change_pin.php"; // Example
  static const String sendOtpPinEndpoint = "$baseUrl/auth/send_otp.php";
  static const String forgotOtpEndpoint = "$baseUrl/auth/verify_otp.php"; // Example
  static const String resetPinEndpoint = "$baseUrl/auth/forgot_pin.php"; // Example
  static const String createProfileEndpoint = "$baseUrl/profile/create_profile.php"; // Example..................
  static const String createCardStep1Endpoint = "$baseUrl/card/create_step1.php"; // Example.................
  static const String getPackagesEndpoint = "$baseUrl/packages/get_package.php"; // Example.................


  // 🔥 NEW: Get Profile Endpoint
  static const String getProfileEndpoint = "$baseUrl/profile/get_profile.php";
  static const String updateProfileEndpoint = "$baseUrl/profile/edit_profile.php?user_id=13&&name=Tushar"; // Example
  // ✅ CLEAN URL
  static const String editProfileEndpoint = "$baseUrl/profile/edit_profile.php"; // update profile(post)

  static const String updateLocationEndpoint = "$baseUrl/gmap/update_location.php";
  static const String getUserProfile = "$baseUrl/user/get_profile.php"; // Example
}
