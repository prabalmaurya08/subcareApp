abstract class Routes {
  Routes(_);

  static const SPLASH = _Path.SPLASH;
  static const LOGIN = _Path.LOGIN;
  static const HOME = _Path.HOME;
  static const DASHBOARD = _Path.DASHBOARD;

  static const LOGINEMAILPASSWORD = _Path.LOGINEMAILPASSWORD;
  static const SIGNUPEMAILPASSWORD = _Path.SIGNUPEMAILPASSWORD;

  static const CHARTVIEW = _Path.CHARTVIEW;
  static const TESTIMONIALS = _Path.TESTIMONIALS;
  static const MAINSCREEN = _Path.MAINSCREEN;

  //profile
  static const PROFILE = _Path.PROFILE;
  static const PROFILEINFO = _Path.PROFILEINFO;
  static const UPDATEADDRESS = _Path.UPDATEADDRESS;
  static const CHANGEPASSWORD = _Path.CHANGEPASSWORD;
  static const SOCIALACCOUNTS = _Path.SOCIALACCOUNTS;
  static const LOGOUT = _Path.LOGOUT;
  static const USERTREE = _Path.USERTREE;
  static const PACKAGEDETAIL = _Path.PACKAGEDETAIL;
}

abstract class _Path {
  _Path(_);

  static const SPLASH = "/splash";
  static const LOGIN = "/login";
  static const LOGINEMAILPASSWORD = "/login_email_password";
  static const SIGNUPEMAILPASSWORD = "/signup_email_password";

  static const MAINSCREEN = "/main_screen";

  static const HOME = "/home";
  static const DASHBOARD = "/dashboard";
  static const TESTIMONIALS = "/testimonials";
  static const CHARTVIEW = "/chart_view";

  static const PACKAGEDETAIL = "/package_detail";

  //profile
  static const PROFILE = "/profile";
  static const PROFILEINFO = "/profile_info";
  static const UPDATEADDRESS = "/update_address";
  static const CHANGEPASSWORD = "/change_password";
  static const SOCIALACCOUNTS = "/social_accounts";

  static const USERTREE = "/user_tree";
  static const LOGOUT = "/logout";
}
