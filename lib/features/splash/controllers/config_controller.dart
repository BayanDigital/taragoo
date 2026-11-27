
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'package:ride_sharing_user_app/features/splash/domain/models/config_model.dart';
import 'package:ride_sharing_user_app/data/api_checker.dart';
import 'package:ride_sharing_user_app/features/splash/domain/services/config_service_interface.dart';

class ConfigController extends GetxController implements GetxService {

final ConfigServiceInterface configServiceInterface;

ConfigController({
required this.configServiceInterface,
});

ConfigModel? _config;

ConfigModel? get config => _config;

bool isShowToolTips = true;

bool loading = false;

// Get Configuration Data
Future<bool> getConfigData({bool reload = false}) async {

loading = true;
update();

try {

debugPrint('========== CONFIG REQUEST ==========');

Response response =
await configServiceInterface.getConfigData();

debugPrint('CONFIG STATUS CODE: ${response.statusCode}');
debugPrint('CONFIG RESPONSE BODY: ${response.body}');

if (response.statusCode == 200 && response.body != null) {

_config = ConfigModel.fromJson(response.body);

loading = false;

debugPrint('CONFIG: Model Loaded Successfully');

update();

return true;

} else {

loading = false;

debugPrint('CONFIG ERROR: API Request Failed');

ApiChecker.checkApi(response);

update();

return false;
}

} catch (e, stackTrace) {

loading = false;

debugPrint('CONFIG EXCEPTION: $e');
debugPrint('CONFIG STACKTRACE: $stackTrace');

update();

return false;
}
}

// Initialize Shared Data
Future<bool> initSharedData() {
return configServiceInterface.initSharedData();
}

// Remove Shared Data
Future<bool> removeSharedData() {
return configServiceInterface.removeSharedData();
}

// Show Intro
bool showIntro() {
return configServiceInterface.showIntro() ?? true;
}

// Disable Intro
void disableIntro() {
configServiceInterface.disableIntro();
}

// Pusher Connection Status
String? _pusherConnectionStatus;

String? get pusherConnectionStatus => _pusherConnectionStatus;

void setPusherStatus(String? connection) {
_pusherConnectionStatus = connection;
}

// Check Ongoing Rides
bool haveOngoingRides() {
return configServiceInterface.haveOngoingRides();
}

// Save Ongoing Rides
void saveOngoingRides(bool value) {
configServiceInterface.saveOngoingRides(value);
}

// Hide Tool Tips
void hideToolTips() {
isShowToolTips = false;
update();
}
}
