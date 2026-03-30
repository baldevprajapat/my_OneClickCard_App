class ApiConstants {
  // Base URL (Main website ka address isme (https) hoga)
  static const String baseUrl = "https://oneclickcard.in/api/endpoints";

  // Endpoints (Aage ke raaste)
  static const String loginEndpoint = "$baseUrl/auth/send_otp.php";
  static const String verifyOtpEndpoint = "$baseUrl/auth/verify_otp.php"; // Example
  static const String resendOtpEndpoint = "$baseUrl/auth/resend_otp.php"; // Example
  static const String createPinEndpoint = "$baseUrl/auth/create_pin.php"; // Example...............
  static const String changePinEndpoint = "$baseUrl/auth/change_pin.php"; // Example
  static const String sendOtpPinEndpoint = "$baseUrl/auth/send_otp.php";
  static const String forgotOtpEndpoint = "$baseUrl/auth/verify_otp.php"; // Example
  static const String forgotPinEndpoint = "$baseUrl/auth/forgot_pin.php"; // forgot pin
  static const String logoutEndpoint = "$baseUrl/auth/logout.php"; // logOut Url

  // create card form api.
  static const String createCardStep1Endpoint = "$baseUrl/card/create_card_step1.php"; // Example.................
  static const String createCardStep2 = "$baseUrl/card/create_card_step2.php";
  static const String createCardStep3 = "$baseUrl/card/create_card_step3.php";
  static const String createCardStep4 = "$baseUrl/card/create_card_step4.php";
  static const String getPackagesEndpoint = "$baseUrl/packages/get_package.php"; // Example.................
  static const String getCardDetailsEndpoit = "$baseUrl/card/get_card_all_details.php";
  static const String getCurrentPackageEndpoint = "$baseUrl/packages/get_active_package.php"; // current packages get


  //payment getway api link:
  static const String selectPackageEndpoint = "$baseUrl/packages/select_package.php";
  static const String paymentSuccessEndpoint = "$baseUrl/packages/payment_success.php";

  //prewview (web view)
  static const String previewCardButton = "$baseUrl/preview/view_card.php";

  //get card api;
  static const String getCardEndPoint = "$baseUrl/card/get_user_cards.php";

  //delete card api
  static const String deleteCardEndPoint = "$baseUrl/card/delete_card.php";



  //profile form api, NEW: Get Profile Endpoint...........
  static const String createProfileEndpoint = "$baseUrl/profile/create_profile.php"; // Example..................
  static const String getProfileEndpoint = "$baseUrl/profile/get_profile.php";
  //static const String updateProfileEndpoint = "$baseUrl/profile/edit_profile.php?user_id=13&&name=Tushar"; //....
  static const String editProfileEndpoint = "$baseUrl/profile/edit_profile.php"; // update profile(post).....

  static const String updateLocationEndpoint = "$baseUrl/gmap/update_location.php"; //..........
  static const String getLocationEndpoint = "$baseUrl/gmap/get_card_location.php"; //..........

  static const String getUserProfile = "$baseUrl/user/get_profile.php"; // Example


  // upload section
  static const String addMediaEndpoint = "$baseUrl/media/add_media.php"; // Example
  static const String addSocialEndpoint = "$baseUrl/media/add_social.php"; // Example
  static const String deleteMediaEndpoint = "$baseUrl/media/delete_media.php"; // Example
  static const String editMediaEndpoint = "$baseUrl/media/edit_media_title.php"; // Example
  static const String editSocialEndpoint = "$baseUrl/media/edit_social.php"; // Example
  static const String getCardMediaEndpoint = "$baseUrl/media/get_card_media.php"; // Example
  static const String getUserCardsEndpoint = "$baseUrl/media/get_user_cards_list.php"; // Example

  // Enquiries & feedback section
  static const String getEnquiryEndpoint =  "$baseUrl/enquiry/get_enquiries.php";
  static const String getFeedbackEndpoint =  "$baseUrl/feedback/get_feedbacks.php";

  //Nfc booking
  static const String getNfcEndpoint =  "$baseUrl/nfc_card/create_nfc_order.php";
  static const String verifyNfcEndpoint =  "$baseUrl/nfc_card/verify_nfc_payment.php";
  static const String getNfcPriceEndpoint =  "$baseUrl/nfc_card/get_nfc_price.php";
  static const String getNfcStatusEndpoint =  "$baseUrl/nfc_card/get_nfc_status.php";



  //Insights section
  static const String getInsightsEndpoint = "$baseUrl/insights/get_card_insights.php";


}
