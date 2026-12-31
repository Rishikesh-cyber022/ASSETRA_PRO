/// Top-level navigation stages in Assetra.
enum AppStage {
  splash,
  login,
  main,
}

/// Named route identifiers for reference and deep linking.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const main = '/app';
  static const dashboard = '/app/dashboard';
  static const calculator = '/app/calculator';
  static const history = '/app/history';
  static const guide = '/app/guide';
}
