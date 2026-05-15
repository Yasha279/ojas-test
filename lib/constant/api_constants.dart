// API Constants for OJAS TEST App
class ApiConstants {
  // Base URL - Change this to your production URL when deploying
  static const String baseUrl = 'https://api.ojastest.net';
  //static const String baseUrl = 'http://10.0.2.2:4000';

  // Razorpay Live Key ID (Key Secret is used on backend server)
  static const String razorpayKey = 'rzp_live_jzywpJBnLa5oSL';

  // Auth Endpoints
  static const String sendOtpEndpoint = '$baseUrl/api/auth/send-otp';
  static const String verifyOtpEndpoint = '$baseUrl/api/auth/verify-otp';
  static const String logoutEndpoint = '$baseUrl/api/auth/logout';

  // Home Endpoint
  static const String homeEndpoint = '$baseUrl/api/home';

  // Course Endpoints
  static String courseDetailEndpoint(String courseId) => '$baseUrl/api/courses/$courseId';
  static String courseAccessEndpoint(String courseId) => '$baseUrl/api/purchases/courses/$courseId/access';
  static String courseTestsEndpoint(String courseId) => '$baseUrl/api/tests/course/$courseId';

  // Payment Endpoints
  static const String validateCouponEndpoint = '$baseUrl/api/coupons/validate';
  static const String createOrderEndpoint = '$baseUrl/api/purchases/create-order';
  static const String verifyPaymentEndpoint = '$baseUrl/api/purchases/verify';
  
  // Attempt Endpoints
  static const String startAttemptEndpoint = '$baseUrl/api/attempts/start';
  static String saveAnswersEndpoint(String attemptId) => '$baseUrl/api/attempts/$attemptId/answers';
  static String submitAttemptEndpoint(String attemptId) => '$baseUrl/api/attempts/$attemptId/submit';
  static String reviewAttemptEndpoint(String attemptId) => '$baseUrl/api/attempts/$attemptId/review';

  // Purchases Endpoints
  static const String userPurchasesEndpoint = '$baseUrl/api/purchases/user/purchases';

 // Notifications Endpoints
  static const String notificationsEndpoint = '$baseUrl/api/notifications';
  static String markNotificationReadEndpoint(String id) => '$baseUrl/api/notifications/$id/read';
  static const String markAllNotificationsReadEndpoint = '$baseUrl/api/notifications/read-all';

  // Profile Endpoints
  static const String profileEndpoint = '$baseUrl/api/profile/me/profile';

  // Support Tickets Endpoints
  static const String ticketsEndpoint = '$baseUrl/api/tickets';
  static String ticketDetailEndpoint(String id) => '$baseUrl/api/tickets/$id';
  static String ticketMessagesEndpoint(String id) => '$baseUrl/api/tickets/$id/messages';

  // SharedPreferences Keys
  static const String userIdKey = 'user_id';
  static const String tokenKey = 'auth_token';
  static const String userEmailKey = 'user_email';
  static const String isLoggedInKey = 'is_logged_in';
}
