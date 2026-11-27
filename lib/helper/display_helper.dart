
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ride_sharing_user_app/helper/responsive_helper.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/images.dart';
import 'package:ride_sharing_user_app/util/styles.dart';

// Global ScaffoldMessenger Key
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
GlobalKey<ScaffoldMessengerState>();

void customPrint(String message) {
  if (kDebugMode) {
    print(message);
  }
}

void showCustomSnackBar(
    String message, {
      bool isError = true,
      int seconds = 3,
      String? subMessage,
    }) {
  final messenger = scaffoldMessengerKey.currentState;

  if (messenger == null) {
    debugPrint('SnackBar skipped: ScaffoldMessenger is not ready');
    return;
  }

  try {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: seconds),
          backgroundColor: Get.isDarkMode
              ? Colors.white
              : Get.theme.textTheme.titleMedium!.color!,
          elevation: 0,
          margin: EdgeInsets.all(
            Dimensions.paddingSizeSmall,
          ).copyWith(
            right: ResponsiveHelper.isDesktop
                ? Get.width * 0.7
                : Dimensions.paddingSizeSmall,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              Dimensions.paddingSizeSmall,
            ),
          ),
          content: Row(
            children: [
              Image.asset(
                isError
                    ? Images.errorMessageIcon
                    : Images.successMessageIcon,
                height: 20,
                width: 20,
              ),

              const SizedBox(
                width: Dimensions.paddingSize,
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message,
                      style: textMedium.copyWith(
                        color: Get.isDarkMode
                            ? Get.theme.textTheme.titleMedium!.color
                            : Colors.white,
                      ),
                    ),

                    if (subMessage != null)
                      Text(
                        subMessage,
                        style: textMedium.copyWith(
                          color: Get.isDarkMode
                              ? Colors.black54
                              : Colors.white.withValues(alpha: 0.75),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
  } catch (e) {
    debugPrint('SnackBar Error: $e');
  }
}
