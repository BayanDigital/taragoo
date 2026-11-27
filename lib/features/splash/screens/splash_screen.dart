
import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/features/dashboard/screens/dashboard_screen.dart';
import 'package:ride_sharing_user_app/features/maintainance_mode/maintainance_screen.dart';
import 'package:ride_sharing_user_app/features/refund_request/controllers/refund_request_controller.dart';
import 'package:ride_sharing_user_app/features/splash/domain/models/config_model.dart';
import 'package:ride_sharing_user_app/features/splash/screens/app_version_warning_screen.dart';
import 'package:ride_sharing_user_app/features/trip/controllers/trip_controller.dart';
import 'package:ride_sharing_user_app/helper/firebase_helper.dart';
import 'package:ride_sharing_user_app/helper/notification_helper.dart';
import 'package:ride_sharing_user_app/helper/pusher_helper.dart';
import 'package:ride_sharing_user_app/util/app_constants.dart';
import 'package:ride_sharing_user_app/util/images.dart';
import 'package:ride_sharing_user_app/features/auth/controllers/auth_controller.dart';
import 'package:ride_sharing_user_app/features/auth/screens/sign_in_screen.dart';
import 'package:ride_sharing_user_app/features/location/controllers/location_controller.dart';
import 'package:ride_sharing_user_app/features/location/view/access_location_screen.dart';
import 'package:ride_sharing_user_app/features/profile/controllers/profile_controller.dart';
import 'package:ride_sharing_user_app/features/profile/screens/edit_profile_screen.dart';
import 'package:ride_sharing_user_app/features/splash/controllers/config_controller.dart';
import 'package:app_links/app_links.dart';

import '../../home/screens/home_screen.dart';
import '../../set_destination/screens/set_destination_screen.dart';
import 'choose_login.dart';

class SplashScreen extends StatefulWidget {
final Map<String, dynamic>? notificationData;
final String? userName;

const SplashScreen({
super.key,
this.notificationData,
this.userName,
});

@override
State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
with SingleTickerProviderStateMixin {

StreamSubscription<List<ConnectivityResult>>? _onConnectivityChanged;

final AppLinks _appLinks = AppLinks();

StreamSubscription? _sub;

late AnimationController _controller;
late Animation<double> _animation;

bool _startupStarted = false;

@override
void initState() {
super.initState();

_controller = AnimationController(
vsync: this,
duration: const Duration(seconds: 1),
);

_animation = Tween<double>(
begin: 0.0,
end: 1.0,
).animate(_controller)
..addListener(() {
if (mounted) {
setState(() {});
}
});

_controller.forward();

Get.find<ConfigController>().initSharedData();

_checkConnectivity();
}

// Check Internet Connection
void _checkConnectivity() async {

final connectivity = Connectivity();

final result = await connectivity.checkConnectivity();

bool isConnected =
result.contains(ConnectivityResult.wifi) ||
result.contains(ConnectivityResult.mobile) ||
result.contains(ConnectivityResult.ethernet);

if (isConnected) {
_startApp();
} else {
debugPrint('SPLASH: No Internet Connection');
}

_onConnectivityChanged =
connectivity.onConnectivityChanged.listen((result) {

bool isConnected =
result.contains(ConnectivityResult.wifi) ||
result.contains(ConnectivityResult.mobile) ||
result.contains(ConnectivityResult.ethernet);

debugPrint('CONNECTIVITY: $result');

if (isConnected && !_startupStarted) {
_startApp();
}

if (!isConnected && mounted) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text('no_connection'.tr),
backgroundColor: Colors.red,
duration: const Duration(seconds: 5),
),
);
}
});
}

void _startApp() {
if (_startupStarted) return;

_startupStarted = true;

debugPrint('SPLASH: Starting App');

_handleIncomingLinks();
}

// Handle Incoming Links and Config
void _handleIncomingLinks() {

debugPrint('SPLASH: Handle Incoming Links Started');

Get.find<TripController>().getRideCancellationReasonList();

Get.find<TripController>().getParcelCancellationReasonList();

Get.find<RefundRequestController>().getParcelRefundReasonList();

FirebaseHelper().subscribeFirebaseTopic();

Get.find<ConfigController>().getConfigData().then((value) {

debugPrint('SPLASH: Config Loaded');

final config = Get.find<ConfigController>().config;

if (config == null) {
debugPrint('SPLASH ERROR: Config is NULL');
return;
}

if (_isForceUpdate(config)) {

debugPrint('SPLASH: Force Update Required');

Get.offAll(() => const AppVersionWarningScreen());

} else {

debugPrint('SPLASH: Checking Deep Link');

_appLinks.getInitialLink().then((Uri? uri) {

if (uri != null) {

debugPrint('SPLASH: Deep Link Found: $uri');

_handleUri(uri);

} else {

debugPrint('SPLASH: No Deep Link - Routing');

_route();

if (GetPlatform.isIOS) {
_sub = _appLinks.uriLinkStream.listen((Uri? uri) {
if (uri != null) {
_handleUri(uri);
}
});
}
}

}).catchError((error) {

debugPrint('SPLASH DEEP LINK ERROR: $error');

_route();
});
}

}).catchError((error) {

debugPrint('SPLASH CONFIG ERROR: $error');

});
}

// Force Update Check
bool _isForceUpdate(ConfigModel? config) {

double minimumVersion = Platform.isAndroid
? config?.androidAppMinimumVersion ?? 0
    : Platform.isIOS
? config?.iosAppMinimumVersion ?? 0
    : 0;

return minimumVersion > 0 &&
minimumVersion > AppConstants.appVersion;
}

// Handle Deep Link
void _handleUri(Uri uri) {

final String? fromMartPhone = uri.queryParameters['phone'];

final String? fromMartPassword = uri.queryParameters['password'];

final String? fromCountryCode = uri.queryParameters['country_code'];

if (Get.find<AuthController>().getUserToken().isNotEmpty) {

Get.find<ProfileController>().getProfileInfo().then((value) {

if (value.statusCode == 200) {

Get.find<AuthController>().updateToken();

if (Get.find<ProfileController>().profileModel?.data?.phone ==
'+${fromCountryCode!.trim()}$fromMartPhone') {

_route();

} else {

Get.find<AuthController>().externalLogin(
'+${fromCountryCode.trim()}',
fromMartPhone!,
fromMartPassword!,
);
}
}
});

} else {

Get.find<AuthController>().externalLogin(
'+${fromCountryCode!.trim()}',
fromMartPhone!,
fromMartPassword!,
);
}
}

// App Routing
void _route() async {

debugPrint('SPLASH ROUTE: Started');

if (Get.find<AuthController>().getUserToken().isNotEmpty) {
PusherHelper.initializePusher();
}

await Future.delayed(const Duration(seconds: 3));

if (!mounted) return;

bool loggedIn = Get.find<AuthController>().isLoggedIn();

debugPrint('SPLASH ROUTE: Logged In = $loggedIn');

if (loggedIn) {

debugPrint('SPLASH ROUTE: Going To Login User Route');

forLoginUserRoute();

} else {

debugPrint('SPLASH ROUTE: Going To Not Login User Route');

forNotLoginUserRoute();
}
}

// Not Logged In User Routing
void forNotLoginUserRoute() {

final config = Get.find<ConfigController>().config;

final maintenanceMode = config?.maintenanceMode;

final maintenanceSystem =
maintenanceMode?.selectedMaintenanceSystem;

final isMaintenance =
maintenanceMode?.maintenanceStatus == 1 &&
maintenanceSystem?.userApp == 1;

if (isMaintenance) {

Get.offAll(() => const MaintenanceScreen());

} else {

if (Get.find<ConfigController>().showIntro()) {

Get.offAll(() => const WelcomeScreen());

} else {

Get.offAll(() => const SignInScreen());

}
}
}

// Logged In User Routing
void forLoginUserRoute() {

if (widget.notificationData != null) {

NotificationHelper.notificationRouteCheck(
widget.notificationData!,
formSplash: true,
userName: widget.userName,
);

} else if (
Get.find<LocationController>().getUserAddress() != null &&
Get.find<LocationController>().getUserAddress()!.address != null &&
Get.find<LocationController>()
    .getUserAddress()!
    .address!
    .isNotEmpty
) {

Get.find<ProfileController>().getProfileInfo().then((value) {

if (value.statusCode == 200) {

Get.find<AuthController>().updateToken();

if (value.body['data']['is_profile_verified'] == 1) {

Get.find<AuthController>().remainingFindingRideTime();

Get.offAll(() => const DashboardScreen());

} else {

Get.offAll(
() => const EditProfileScreen(fromLogin: true),
);
}
}
});

} else {

Get.offAll(() => const AccessLocationScreen());
}
}

@override
void dispose() {

_controller.dispose();

_onConnectivityChanged?.cancel();

_sub?.cancel();

super.dispose();
}

@override
Widget build(BuildContext context) {

return Scaffold(
backgroundColor: const Color(0xFFEEEBFF),

body: Container(
alignment: Alignment.center,

child: Column(
mainAxisSize: MainAxisSize.min,
mainAxisAlignment: MainAxisAlignment.end,

children: [

Stack(
alignment: AlignmentDirectional.bottomCenter,

children: [

Container(
transform: Matrix4.translationValues(
0,
320 - (320 * _animation.value),
0,
),

child: Column(
children: [

Opacity(
opacity: _animation.value,

child: Padding(
padding: EdgeInsets.only(
left: 120 - (120 * _animation.value),
),

child: Image.asset(
Images.logo,
width: 160,
),
),
),

const SizedBox(height: 50),
],
),
),
],
),
],
),
),
);
}
}
