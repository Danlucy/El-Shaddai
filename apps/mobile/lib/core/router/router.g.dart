// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'router.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [$homeRoute, $loginRoute, $noInternetRoute];

RouteBase get $homeRoute => GoRouteData.$route(
  path: '/',
  hasOverriddenOnExit: false,
  factory: $HomeRoute._fromState,
  routes: [
    GoRouteData.$route(
      path: 'booking',
      hasOverriddenOnExit: false,
      factory: $BookingRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'zoom',
      hasOverriddenOnExit: false,
      factory: $ZoomRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'profile',
      hasOverriddenOnExit: false,
      factory: $ProfileRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'contact-us',
      hasOverriddenOnExit: false,
      factory: $AboutUsRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'booking-list',
      hasOverriddenOnExit: false,
      factory: $BookingListRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'intercessors-feed',
      hasOverriddenOnExit: false,
      factory: $PrayerLeaderRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'settings',
      hasOverriddenOnExit: false,
      factory: $SettingsRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'user-management',
      hasOverriddenOnExit: false,
      factory: $UserManagementRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'organisations/:organizationId/users/:userId/history',
      hasOverriddenOnExit: false,
      factory: $UserBookingHistoryRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'organisations/:organizationId/bookings/:bookingId/history',
      hasOverriddenOnExit: false,
      factory: $BookingParticipationHistoryRoute._fromState,
    ),
  ],
);

mixin $HomeRoute on GoRouteData {
  static HomeRoute _fromState(GoRouterState state) => const HomeRoute();

  @override
  String get location => GoRouteData.$location('/');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $BookingRoute on GoRouteData {
  static BookingRoute _fromState(GoRouterState state) => const BookingRoute();

  @override
  String get location => GoRouteData.$location('/booking');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ZoomRoute on GoRouteData {
  static ZoomRoute _fromState(GoRouterState state) =>
      ZoomRoute(state.uri.queryParameters['url']);

  ZoomRoute get _self => this as ZoomRoute;

  @override
  String get location => GoRouteData.$location(
    '/zoom',
    queryParams: {if (_self.url != null) 'url': _self.url},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ProfileRoute on GoRouteData {
  static ProfileRoute _fromState(GoRouterState state) =>
      ProfileRoute(state.extra as UserModel?);

  ProfileRoute get _self => this as ProfileRoute;

  @override
  String get location => GoRouteData.$location('/profile');

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

mixin $AboutUsRoute on GoRouteData {
  static AboutUsRoute _fromState(GoRouterState state) => const AboutUsRoute();

  @override
  String get location => GoRouteData.$location('/contact-us');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $BookingListRoute on GoRouteData {
  static BookingListRoute _fromState(GoRouterState state) =>
      const BookingListRoute();

  @override
  String get location => GoRouteData.$location('/booking-list');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $PrayerLeaderRoute on GoRouteData {
  static PrayerLeaderRoute _fromState(GoRouterState state) =>
      const PrayerLeaderRoute();

  @override
  String get location => GoRouteData.$location('/intercessors-feed');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingsRoute on GoRouteData {
  static SettingsRoute _fromState(GoRouterState state) => const SettingsRoute();

  @override
  String get location => GoRouteData.$location('/settings');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $UserManagementRoute on GoRouteData {
  static UserManagementRoute _fromState(GoRouterState state) =>
      const UserManagementRoute();

  @override
  String get location => GoRouteData.$location('/user-management');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $UserBookingHistoryRoute on GoRouteData {
  static UserBookingHistoryRoute _fromState(GoRouterState state) =>
      UserBookingHistoryRoute(
        organizationId: state.pathParameters['organizationId']!,
        userId: state.pathParameters['userId']!,
      );

  UserBookingHistoryRoute get _self => this as UserBookingHistoryRoute;

  @override
  String get location => GoRouteData.$location(
    '/organisations/${Uri.encodeComponent(_self.organizationId)}/users/${Uri.encodeComponent(_self.userId)}/history',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $BookingParticipationHistoryRoute on GoRouteData {
  static BookingParticipationHistoryRoute _fromState(GoRouterState state) =>
      BookingParticipationHistoryRoute(
        organizationId: state.pathParameters['organizationId']!,
        bookingId: state.pathParameters['bookingId']!,
        userId: state.uri.queryParameters['user-id'],
      );

  BookingParticipationHistoryRoute get _self =>
      this as BookingParticipationHistoryRoute;

  @override
  String get location => GoRouteData.$location(
    '/organisations/${Uri.encodeComponent(_self.organizationId)}/bookings/${Uri.encodeComponent(_self.bookingId)}/history',
    queryParams: {if (_self.userId != null) 'user-id': _self.userId},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $loginRoute => GoRouteData.$route(
  path: '/login',
  hasOverriddenOnExit: false,
  factory: $LoginRoute._fromState,
);

mixin $LoginRoute on GoRouteData {
  static LoginRoute _fromState(GoRouterState state) =>
      LoginRoute(from: state.uri.queryParameters['from']);

  LoginRoute get _self => this as LoginRoute;

  @override
  String get location => GoRouteData.$location(
    '/login',
    queryParams: {if (_self.from != null) 'from': _self.from},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $noInternetRoute => GoRouteData.$route(
  path: '/no-internet',
  hasOverriddenOnExit: false,
  factory: $NoInternetRoute._fromState,
);

mixin $NoInternetRoute on GoRouteData {
  static NoInternetRoute _fromState(GoRouterState state) =>
      const NoInternetRoute();

  @override
  String get location => GoRouteData.$location('/no-internet');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}
