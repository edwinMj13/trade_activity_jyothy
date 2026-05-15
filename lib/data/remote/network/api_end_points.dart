class ApiEndPoints {
  // Define default Base URL
  static const String baseUrl = 'https://uat.jfsl.in/TradeActivityApi/api/API/';

  // Endpoints
  static const String sendOtp = 'TradeMarketingSendOTP';
  static const String verifyOtp = 'TradeMarketingVerifyOTP';

  // Geographic Data Endpoints
  static const String popupEndPoint = 'TradeMarketingDropdowns';
  static const String addActivityEndPoint = 'activities/create';
  static const String updateActivityEndPoint = 'activities/update';
  static const String getActivityEndPoint = 'activities/get';
  static const String approveActivityEndPoint = 'activities/action';
}
