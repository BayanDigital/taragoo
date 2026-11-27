
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';

import 'package:ride_sharing_user_app/common_widgets/custom_search_field.dart';
import 'package:ride_sharing_user_app/common_widgets/divider_widget.dart';
import 'package:ride_sharing_user_app/features/location/controllers/location_controller.dart';
import 'package:ride_sharing_user_app/features/location/view/pick_map_screen.dart';
import 'package:ride_sharing_user_app/features/ride/controllers/ride_controller.dart';
import 'package:ride_sharing_user_app/features/splash/controllers/config_controller.dart';
import 'package:ride_sharing_user_app/helper/display_helper.dart';
import 'package:ride_sharing_user_app/helper/route_helper.dart';
import 'package:ride_sharing_user_app/localization/localization_controller.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/images.dart';
import 'package:ride_sharing_user_app/util/styles.dart';
import 'package:ride_sharing_user_app/features/set_destination/widget/input_field_for_set_route.dart';

import '../../address/domain/models/address_model.dart';

class TripLocationWidget extends StatelessWidget {
  final LocationController locationController;
  final RideController rideController;
  final FocusNode pickLocationFocus;
  final FocusNode destinationLocationFocus;

  const TripLocationWidget({
    super.key,
    required this.locationController,
    required this.rideController,
    required this.pickLocationFocus,
    required this.destinationLocationFocus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(
          Dimensions.paddingSizeSmall,
        ),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Dimensions.paddingSizeSmall,
                  Dimensions.paddingSizeLarge,
                  0,
                  0,
                ),
                child: Column(
                  children: [
                    SizedBox(
                      width: Dimensions.iconSizeLarge,
                      child: Image.asset(
                        Images.currentLocation,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(
                      height: 60,
                      width: 10,
                      child: CustomDivider(
                        height: 5,
                        dashWidth: .75,
                        axis: Axis.vertical,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(
                      width: Dimensions.iconSizeMedium,
                      child: Transform(
                        alignment: Alignment.center,
                        transform: Get.find<LocalizationController>().isLtr
                            ? Matrix4.rotationY(0)
                            : Matrix4.rotationY(math.pi),
                        child: Image.asset(
                          Images.activityDirection,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(
                    Dimensions.paddingSizeDefault,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('from'.tr),
                      _buildLocationField(
                        context: context,
                        controller: locationController.pickupLocationController,
                        focusNode: pickLocationFocus,
                        hint: 'pick_location'.tr,
                        onChanged: (value) {
                          return locationController.searchLocation(
                            context,
                            value,
                            type: LocationType.from,
                          );
                        },
                        onMapTap: () {
                          if (rideController.rideDetails != null) {
                            _showOngoingMessage();
                          } else {
                            RouteHelper.goPageAndHideTextField(
                              context,
                              PickMapScreen(
                                type: LocationType.from,
                                address: locationController.fromAddress,
                              ),
                            );
                          }
                        },
                      ),

                      _buildLabel('to'.tr),

                      if (locationController.extraOneRoute)
                        _buildExtraField(
                          context: context,
                          controller: locationController.extraRouteOneController,
                          hint: 'extra_route_one'.tr,
                          type: LocationType.extraOne,
                          address: locationController.extraRouteAddress,
                          onRemove: () {
                            locationController.setExtraRoute(remove: true);
                          },
                        ),

                      SizedBox(
                        height: locationController.extraOneRoute
                            ? Dimensions.paddingSizeDefault
                            : 0,
                      ),

                      if (locationController.extraTwoRoute)
                        _buildExtraField(
                          context: context,
                          controller: locationController.extraRouteTwoController,
                          hint: 'extra_route_two'.tr,
                          type: LocationType.extraTwo,
                          address: locationController.extraRouteTwoAddress,
                          onRemove: () {
                            locationController.setExtraRoute(remove: true);
                          },
                        ),

                      SizedBox(
                        height: locationController.extraTwoRoute
                            ? Dimensions.paddingSizeDefault
                            : 0,
                      ),

                      Row(
                        children: [
                          Expanded(
                            child: _buildLocationField(
                              context: context,
                              controller: locationController.destinationLocationController,
                              focusNode: destinationLocationFocus,
                              hint: 'destination'.tr,
                              onChanged: (value) {
                                return locationController.searchLocation(
                                  context,
                                  value.trim(),
                                  type: LocationType.to,
                                );
                              },
                              onMapTap: () {
                                if (rideController.rideDetails != null) {
                                  _showOngoingMessage();
                                } else {
                                  RouteHelper.goPageAndHideTextField(
                                    context,
                                    PickMapScreen(
                                      type: LocationType.to,
                                      address: locationController.toAddress,
                                    ),
                                  );
                                }
                              },
                              isLoading: locationController.selecting,
                            ),
                          ),
                          if (!locationController.extraTwoRoute &&
                              (Get.find<ConfigController>()
                                  .config
                                  ?.addIntermediatePoint ??
                                  false))
                            InkWell(
                              onTap: () {
                                locationController.setExtraRoute();
                              },
                              child: Container(
                                height: 35,
                                width: 35,
                                margin: const EdgeInsets.only(
                                  right: Dimensions.paddingSizeSmall,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).primaryColor,
                                  borderRadius: BorderRadius.circular(
                                    Dimensions.paddingSizeExtraSmall,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.add,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(
                        height: Dimensions.paddingSizeDefault,
                      ),

                      if (locationController.addEntrance)
                        SizedBox(
                          width: 200,
                          height: 40,
                          child: InputField(
                            showSuffix: false,
                            controller: locationController.entranceController,
                            node: locationController.entranceNode,
                            hint: 'enter_entrance'.tr,
                          ),
                        )
                      else
                        InkWell(
                          onTap: () {
                            locationController.setAddEntrance();
                          },
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              SizedBox(
                                height: 30,
                                child: Transform(
                                  alignment: Alignment.center,
                                  transform:
                                  Get.find<LocalizationController>().isLtr
                                      ? Matrix4.rotationY(0)
                                      : Matrix4.rotationY(math.pi),
                                  child: Image.asset(
                                    Images.curvedArrow,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(
                                width: Dimensions.paddingSizeSmall,
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Icon(
                                    Icons.add,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: Dimensions.paddingSizeDefault,
                                    ),
                                    child: Text(
                                      'add_entrance'.tr,
                                      style: textRegular.copyWith(
                                        color: Colors.white,
                                        fontSize: Dimensions.fontSizeSmall,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Dimensions.paddingSizeExtraLarge,
              0,
              Dimensions.paddingSizeExtraLarge,
              Dimensions.paddingSizeSmall,
            ),
            child: Text(
              'you_can_add_multiple_route_to'.tr,
              style: textRegular.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: Dimensions.fontSizeSmall,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: Dimensions.paddingSizeExtraSmall,
      ),
      child: Text(
        title,
        style: textRegular.copyWith(color: Colors.white),
      ),
    );
  }

  Widget _buildLocationField({
    required BuildContext context,
    required TextEditingController controller,
    required String hint,
    required Function(String) onChanged,
    required VoidCallback onMapTap,
    FocusNode? focusNode,
    bool isLoading = false,
  }) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeSmall,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: Dimensions.paddingSizeExtraSmall,
          ),
          Expanded(
            child: CustomSearchField(
              isReadOnly: rideController.rideDetails != null,
              focusNode: focusNode,
              controller: controller,
              hint: hint,
              onChanged: onChanged,
              onTap: () {
                if (rideController.rideDetails != null) {
                  _showOngoingMessage();
                }
              },
            ),
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),
          isLoading
              ? SpinKitCircle(
            color: Theme.of(context).primaryColor,
            size: 20,
          )
              : InkWell(
            onTap: onMapTap,
            child: Icon(
              Icons.place_outlined,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExtraField({
    required BuildContext context,
    required TextEditingController controller,
    required String hint,
    required LocationType type,
    required Address? address,
    required VoidCallback onRemove,
  }) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeSmall,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
      ),
      child: Row(
        children: [
          const SizedBox(width: Dimensions.paddingSizeExtraSmall),
          Expanded(
            child: CustomSearchField(
              isReadOnly: rideController.rideDetails != null,
              controller: controller,
              hint: hint,
              onChanged: (value) {
                return locationController.searchLocation(
                  context,
                  value,
                  type: type,
                );
              },
              onTap: () {
                if (rideController.rideDetails != null) {
                  _showOngoingMessage();
                }
              },
            ),
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),
          InkWell(
            onTap: () {
              if (rideController.rideDetails != null) {
                _showOngoingMessage();
              } else {
                RouteHelper.goPageAndHideTextField(
                  context,
                  PickMapScreen(
                    type: type,
                    address: address,
                  ),
                );
              }
            },
            child: Icon(
              Icons.place_outlined,
              color: Theme.of(context).primaryColor,
            ),
          ),
          InkWell(
            onTap: onRemove,
            child: Icon(
              Icons.clear,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  void _showOngoingMessage() {
    showCustomSnackBar(
      'your_ride_is_ongoing_complete'.tr,
      isError: true,
    );
  }
}
