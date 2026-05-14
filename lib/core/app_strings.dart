class AppStrings {
  static const appName = "SubCare";
  static const login = "Login";
  static const register = "Create Account";
  static const email = "Email";
  static const password = "Password";
  static const forgotPassword = "Forgot Password?";

  static const appLogo = "assets/images/subcarelogo.png";
}

const String baseUrl = 'https://subcare.onrender.com';

const String loginUrl = "$baseUrl/api/user/login";
const String registerurl = "$baseUrl/api/user/register";
const String subscriptionsUrl = "$baseUrl/api/subscription";
const String summaryUrl = "$baseUrl/api/subscription/summary";
const String upcomingUrl = "$baseUrl/api/subscription/upcoming";
const String profileUrl = "$baseUrl/api/user/profile";
