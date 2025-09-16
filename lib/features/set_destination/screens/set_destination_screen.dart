import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ride_sharing_user_app/common_widgets/button_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/custom_search_field.dart';
import 'package:ride_sharing_user_app/features/drawer/drawer.dart';
import 'package:ride_sharing_user_app/features/map/screens/map_screen.dart';
import 'package:ride_sharing_user_app/features/parcel/controllers/parcel_controller.dart';
import 'package:ride_sharing_user_app/features/ride/widgets/ride_category.dart';
import 'package:ride_sharing_user_app/features/set_destination/widget/input_field_for_set_route.dart';
import 'package:ride_sharing_user_app/helper/display_helper.dart';
import 'package:ride_sharing_user_app/helper/route_helper.dart';
import 'package:ride_sharing_user_app/localization/localization_controller.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/images.dart';
import 'package:ride_sharing_user_app/util/styles.dart';
import 'package:ride_sharing_user_app/features/address/domain/models/address_model.dart';
import 'package:ride_sharing_user_app/features/location/controllers/location_controller.dart';
import 'package:ride_sharing_user_app/features/location/view/pick_map_screen.dart';
import 'package:ride_sharing_user_app/features/map/controllers/map_controller.dart';
import 'package:ride_sharing_user_app/features/ride/controllers/ride_controller.dart';
import 'package:ride_sharing_user_app/features/splash/controllers/config_controller.dart';
import 'package:ride_sharing_user_app/common_widgets/app_bar_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/body_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/divider_widget.dart';
import 'dart:math' as math;

import '../../../helper/home_screen_helper.dart';
import '../../../helper/pusher_helper.dart';
import '../../../theme/theme_controller.dart';
import '../../../util/app_constants.dart';
import '../../address/controllers/address_controller.dart';
import '../../coupon/controllers/coupon_controller.dart';
import '../../home/controllers/banner_controller.dart';
import '../../home/controllers/category_controller.dart';
import '../../my_offer/controller/offer_controller.dart';
import '../../parcel/screens/ongoing_parcel_list_view.dart';

import 'package:just_the_tooltip/just_the_tooltip.dart';

import 'package:ride_sharing_user_app/features/parcel/widgets/driver_request_dialog.dart';

import '../../profile/controllers/profile_controller.dart';
import '../../safety_setup/controllers/safety_alert_controller.dart';

class SetDestinationScreenn extends StatefulWidget {
  final Address? address;
  final String? searchText;
  const SetDestinationScreenn({super.key, this.address,this.searchText});

  @override
  State<SetDestinationScreenn> createState() => _SetDestinationScreennState();
}

class _SetDestinationScreennState extends State<SetDestinationScreenn> {
  JustTheController rideShareToolTip = JustTheController();
  JustTheController parcelDeliveryToolTip = JustTheController();
  final ScrollController _scrollController = ScrollController();
  bool _isShowRideIcon = true;
  FocusNode pickLocationFocus = FocusNode();
  FocusNode destinationLocationFocus = FocusNode();
  GoogleMapController? _mapController;


  @override
  void initState() {
    super.initState();
    Get.find<AddressController>().updateLastLocation();

    _scrollController.addListener((){
      if(_scrollController.offset > 20){
        setState(() {
          _isShowRideIcon = false;
        });

      }else{
        setState(() {
          _isShowRideIcon = true;
        });

      }
    });

    loadData();
    Get.find<LocationController>().initAddLocationData();
    Get.find<LocationController>().initTextControllers();
    Get.find<RideController>().clearExtraRoute();
    Get.find<MapController>().initializeData();
    Get.find<RideController>().initData();
    Get.find<ParcelController>().updatePaymentPerson(false,notify: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<LocationController>().setPickUp(Get.find<LocationController>().getUserAddress());

      if(widget.address != null) {
        Get.find<LocationController>().setDestination(widget.address);
      }

      if(widget.searchText != null){
        Get.find<LocationController>().setDestination(Address(address: widget.searchText));
        Future.delayed(const Duration(seconds: 1)).then((_){
          Get.find<LocationController>().searchLocation(Get.context!, widget.searchText ?? '', type: LocationType.to);
        });
      }
    });


  }
  Future<void> loadData({bool isReload = false}) async{

    if(isReload) {
      Get.find<ConfigController>().getConfigData();
    }

    Get.find<ParcelController>().getUnpaidParcelList();
    Get.find<BannerController>().getBannerList();
    Get.find<CategoryController>().getCategoryList();
    Get.find<AddressController>().getAddressList(1);
    Get.find<CouponController>().getCouponList(1, isUpdate: false);
    Get.find<OfferController>().getOfferList(1);

    if(Get.find<ProfileController>().profileModel == null){
      Get.find<ProfileController>().getProfileInfo();
    }

    await Get.find<RideController>().getCurrentRide();
    if(Get.find<RideController>().rideDetails != null){
      Get.find<RideController>().getBiddingList(Get.find<RideController>().rideDetails!.id!, 1);

      if(Get.find<RideController>().rideDetails?.currentStatus == 'ongoing'){
        if(Get.find<RideController>().rideDetails?.customerSafetyAlert != null){
          Get.find<SafetyAlertController>().updateSafetyAlertState(SafetyAlertState.afterSendAlert);
        }else{
          Get.find<RideController>().remainingDistance(Get.find<RideController>().rideDetails!.id!);
          Get.find<SafetyAlertController>().checkDriverNeedSafety();
        }
      }

      PusherHelper().pusherDriverStatus(Get.find<RideController>().rideDetails!.id!);
    }else{
      Get.find<RideController>().clearBiddingList();
    }


    await Get.find<ParcelController>().getOngoingParcelList();
    if(Get.find<ParcelController>().parcelListModel!.data!.isNotEmpty){
      for (var element in Get.find<ParcelController>().parcelListModel!.data!) {
        PusherHelper().pusherDriverStatus(element.id!);
      }
    }

    await Get.find<RideController>().getNearestDriverList(
      Get.find<LocationController>().getUserAddress()!.latitude!.toString(),
      Get.find<LocationController>().getUserAddress()!.longitude!.toString(),
    );

    HomeScreenHelper.checkMaintanceMode();
  }
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        drawer: AppDrawer(),

            body: GetBuilder<LocationController>(builder: (locationController) {
              return GetBuilder<RideController>(builder: (rideController) {
                return GetBuilder<MapController>(builder: (mapController) {
                  return Builder(
                    builder: (scaffoldContext) {
                      return Stack( children: [
                        GoogleMap(
                            style: Get.isDarkMode ?
                            Get
                                .find<ThemeController>()
                                .darkMap : Get
                                .find<ThemeController>()
                                .lightMap,
                            initialCameraPosition: CameraPosition(
                              target: rideController.tripDetails
                                  ?.pickupCoordinates != null ?
                              LatLng(
                                rideController.tripDetails!.pickupCoordinates!
                                    .coordinates![1],
                                rideController.tripDetails!.pickupCoordinates!
                                    .coordinates![0],
                              ) :
                              Get
                                  .find<LocationController>()
                                  .initialPosition,
                              zoom: 16,
                            ),
                            onMapCreated: (GoogleMapController controller) {
                              mapController.mapController = controller;
                              if (
                              rideController.currentRideState.name ==
                                  'findingRider' ||
                                  rideController.currentRideState.name ==
                                      'riseFare'
                              ) {
                                mapController.initializeData();
                                mapController.setOwnCurrentLocation(
                                    LatLng(
                                      rideController.tripDetails!
                                          .pickupCoordinates!.coordinates![1],
                                      rideController.tripDetails!
                                          .pickupCoordinates!.coordinates![0],
                                    )
                                );
                              } else if (rideController.currentRideState.name ==
                                  'initial') {
                                mapController.getPolyline();
                              } else if (rideController.currentRideState.name ==
                                  'completeRide') {
                                mapController.initializeData();
                              } else {
                                mapController.initializeData();
                                mapController.setMarkersInitialPosition();
                                rideController.startLocationRecord();
                              }
                              _mapController = controller;
                            },
                            minMaxZoomPreference: const MinMaxZoomPreference(
                                0, AppConstants.mapZoom),
                            markers: Set<Marker>.of(mapController.markers),
                            polylines: Set<Polyline>.of(
                                mapController.polylines.values),
                            zoomControlsEnabled: false,
                            compassEnabled: false,
                            trafficEnabled: mapController.isTrafficEnable,
                            indoorViewEnabled: true,
                            mapToolbarEnabled: true),
                        Positioned(
                          top: 40,
                          left: 20,
                          child: InkWell(
                            onTap: () {
                              Scaffold.of(scaffoldContext).openDrawer();                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child:  Icon(Icons.menu,color: Theme.of(context).primaryColor,),
                            ),
                          ),
                        ),
                        Align(
                         alignment: Alignment.bottomCenter,

                          child: SingleChildScrollView(child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.only(topLeft: Radius.circular(25),topRight: Radius.circular(25)),
                              color: Theme.of(context).primaryColor
                            ),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  RideCategoryWidget(),
                                  const SizedBox(height: Dimensions.paddingSizeSmall),

                                  const SizedBox(height: Dimensions.paddingSizeSmall),

                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                          Dimensions.paddingSizeSmall),
                                    ),
                                    child: Column(children: [
                                      Row(crossAxisAlignment: CrossAxisAlignment
                                          .start, children: [
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              Dimensions.paddingSizeSmall,
                                              Dimensions.paddingSizeLarge, 0, 0),
                                          child: Column(children: [
                                            SizedBox(width: Dimensions.iconSizeLarge,
                                              child: Image.asset(
                                                Images.currentLocation,
                                                color: Colors.white
                                              ),
                                            ),

                                            SizedBox(height: 60,
                                                width: 10,
                                                child: CustomDivider(
                                                  height: 5, dashWidth: .75,
                                                  axis: Axis.vertical,
                                                  color: Colors.white
                                                )),

                                            SizedBox(width: Dimensions.iconSizeMedium,
                                              child: Transform(alignment: Alignment
                                                  .center,
                                                transform: Get
                                                    .find<LocalizationController>()
                                                    .isLtr ?
                                                Matrix4.rotationY(0) :
                                                Matrix4.rotationY(math.pi),
                                                child: Image.asset(
                                                  Images.activityDirection,
                                                  color: Colors.white
                                                ),
                                              ),
                                            ),
                                          ]),
                                        ),

                                        Expanded(child: Padding(
                                          padding: const EdgeInsets.all(
                                              Dimensions.paddingSizeDefault),
                                          child: Column(
                                              crossAxisAlignment: CrossAxisAlignment
                                                  .start, children: [
                                            Padding(
                                              padding: const EdgeInsets.symmetric(
                                                vertical: Dimensions
                                                    .paddingSizeExtraSmall,
                                              ),
                                              child: Text(
                                                'from'.tr,
                                                style: textRegular.copyWith(
                                                    color: Colors.white),
                                              ),
                                            ),
                                            Container(
                                              height: 40,
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: Dimensions
                                                      .paddingSizeSmall),
                                              decoration: BoxDecoration(
                                                color: Theme
                                                    .of(context)
                                                    .cardColor,
                                                borderRadius: BorderRadius.circular(
                                                    Dimensions.radiusSmall),
                                              ),
                                              child: Row(children: [
                                                const SizedBox(width: Dimensions
                                                    .paddingSizeExtraSmall),

                                                Expanded(child: CustomSearchField(
                                                    isReadOnly: rideController
                                                        .rideDetails == null
                                                        ? false
                                                        : true,
                                                    focusNode: pickLocationFocus,
                                                    controller: locationController
                                                        .pickupLocationController,
                                                    hint: 'pick_location'.tr,

                                                    onChanged: (value) async {
                                                      return await Get
                                                          .find<
                                                          LocationController>()
                                                          .searchLocation(
                                                        context, value,
                                                        type: LocationType.from,
                                                      );
                                                    },
                                                    onTap: () {
                                                      if (rideController
                                                          .rideDetails != null) {
                                                        showCustomSnackBar(
                                                            'your_ride_is_ongoing_complete'
                                                                .tr, isError: true);
                                                      }
                                                    }
                                                )),
                                                const SizedBox(width: Dimensions
                                                    .paddingSizeSmall),

                                                InkWell(
                                                  onTap: () {
                                                    if (rideController.rideDetails !=
                                                        null) {
                                                      showCustomSnackBar(
                                                          'your_ride_is_ongoing_complete'
                                                              .tr, isError: true);
                                                    } else {
                                                      RouteHelper
                                                          .goPageAndHideTextField(
                                                          context, PickMapScreen(
                                                          type: LocationType.from,
                                                          address: locationController
                                                              .fromAddress
                                                      ));
                                                    }
                                                  },
                                                  child: Icon(Icons.place_outlined,
                                                      color: Theme
                                                          .of(context)
                                                          .primaryColor),
                                                ),

                                              ]),
                                            ),

                                            Padding(
                                              padding: const EdgeInsets.symmetric(
                                                vertical: Dimensions
                                                    .paddingSizeExtraSmall,
                                              ),
                                              child: Text(
                                                'to'.tr,
                                                style: textRegular.copyWith(
                                                    color:Colors.white),
                                              ),
                                            ),

                                            if(locationController.extraOneRoute)
                                              Container(height: 40,
                                                padding: const EdgeInsets.symmetric(
                                                    horizontal: Dimensions
                                                        .paddingSizeSmall),
                                                decoration: BoxDecoration(
                                                  color: Theme
                                                      .of(context)
                                                      .cardColor,
                                                  borderRadius: BorderRadius.circular(
                                                      Dimensions.radiusSmall),
                                                ),
                                                child: Row(children: [
                                                  const SizedBox(width: Dimensions
                                                      .paddingSizeExtraSmall),

                                                  Expanded(child: CustomSearchField(
                                                      isReadOnly: rideController
                                                          .rideDetails == null
                                                          ? false
                                                          : true,
                                                      controller: locationController
                                                          .extraRouteOneController,
                                                      hint: 'extra_route_one'.tr,
                                                      onChanged: (value) async {
                                                        return await Get
                                                            .find<
                                                            LocationController>()
                                                            .searchLocation(
                                                          context, value,
                                                          type: LocationType.extraOne,
                                                        );
                                                      },
                                                      onTap: () {
                                                        if (rideController
                                                            .rideDetails != null) {
                                                          showCustomSnackBar(
                                                              'your_ride_is_ongoing_complete'
                                                                  .tr, isError: true);
                                                        }
                                                      }
                                                  )),
                                                  const SizedBox(width: Dimensions
                                                      .paddingSizeSmall),

                                                  InkWell(
                                                    onTap: () {
                                                      if (rideController
                                                          .rideDetails != null) {
                                                        showCustomSnackBar(
                                                            'your_ride_is_ongoing_complete'
                                                                .tr, isError: true);
                                                      } else {
                                                        RouteHelper
                                                            .goPageAndHideTextField(
                                                            context,
                                                            PickMapScreen(
                                                                type: LocationType
                                                                    .extraOne,
                                                                address: locationController
                                                                    .extraRouteAddress
                                                            ));
                                                      }
                                                    },
                                                    child: Icon(
                                                      Icons.place_outlined,
                                                      color: Theme
                                                          .of(context)
                                                          .primaryColor,
                                                    ),
                                                  ),

                                                  InkWell(
                                                    onTap: () =>
                                                        locationController
                                                            .setExtraRoute(
                                                            remove: true),
                                                    child: Icon(
                                                        Icons.clear, color: Theme
                                                        .of(context)
                                                        .primaryColor),
                                                  ),

                                                ]),
                                              ),
                                            SizedBox(
                                              height: locationController.extraOneRoute
                                                  ?
                                              Dimensions.paddingSizeDefault
                                                  : 0,
                                            ),

                                            locationController.extraTwoRoute ?
                                            Container(height: 40,
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: Dimensions
                                                    .paddingSizeSmall,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Theme
                                                    .of(context)
                                                    .cardColor,
                                                borderRadius: BorderRadius.circular(
                                                    Dimensions.radiusSmall),
                                              ),
                                              child: Row(children: [
                                                const SizedBox(width: Dimensions
                                                    .paddingSizeExtraSmall),

                                                Expanded(child: CustomSearchField(
                                                    isReadOnly: rideController
                                                        .rideDetails == null
                                                        ? false
                                                        : true,
                                                    controller: locationController
                                                        .extraRouteTwoController,
                                                    hint: 'extra_route_two'.tr,
                                                    onChanged: (value) async {
                                                      return await Get
                                                          .find<
                                                          LocationController>()
                                                          .searchLocation(
                                                        context, value,
                                                        type: LocationType.extraTwo,
                                                      );
                                                    },
                                                    onTap: () {
                                                      if (rideController
                                                          .rideDetails != null) {
                                                        showCustomSnackBar(
                                                            'your_ride_is_ongoing_complete'
                                                                .tr, isError: true);
                                                      }
                                                    }
                                                )),
                                                const SizedBox(width: Dimensions
                                                    .paddingSizeSmall),

                                                InkWell(
                                                  onTap: () {
                                                    if (rideController.rideDetails !=
                                                        null) {
                                                      showCustomSnackBar(
                                                          'your_ride_is_ongoing_complete'
                                                              .tr, isError: true);
                                                    } else {
                                                      RouteHelper
                                                          .goPageAndHideTextField(
                                                          context,
                                                          PickMapScreen(
                                                              type: LocationType
                                                                  .extraTwo,
                                                              address: locationController
                                                                  .extraRouteTwoAddress
                                                          ));
                                                    }
                                                  },
                                                  child: Icon(Icons.place_outlined,
                                                      color: Theme
                                                          .of(context)
                                                          .primaryColor),
                                                ),


                                                InkWell(
                                                  onTap: () =>
                                                      locationController
                                                          .setExtraRoute(
                                                          remove: true),
                                                  child: Icon(
                                                      Icons.clear, color: Theme
                                                      .of(context)
                                                      .primaryColor),
                                                ),

                                              ]),
                                            ) :
                                            const SizedBox(),

                                            SizedBox(height: locationController
                                                .extraTwoRoute ? Dimensions
                                                .paddingSizeDefault : 0),

                                            Row(children: [
                                              Expanded(
                                                child: Container(
                                                  height: 40,
                                                  padding: const EdgeInsets.symmetric(
                                                      horizontal: Dimensions
                                                          .paddingSizeSmall),
                                                  decoration: BoxDecoration(
                                                    color: Theme
                                                        .of(context)
                                                        .cardColor,
                                                    borderRadius: BorderRadius
                                                        .circular(
                                                        Dimensions.radiusSmall),
                                                  ),
                                                  child: Row(children: [
                                                    const SizedBox(width: Dimensions
                                                        .paddingSizeExtraSmall),

                                                    Expanded(child: CustomSearchField(
                                                        isReadOnly: rideController
                                                            .rideDetails == null
                                                            ? false
                                                            : true,
                                                        focusNode: destinationLocationFocus,
                                                        controller: locationController
                                                            .destinationLocationController,
                                                        hint: 'destination'.tr,
                                                        onChanged: (value) async {
                                                          return await Get
                                                              .find<
                                                              LocationController>()
                                                              .searchLocation(
                                                              context, value.trim(),
                                                              type: LocationType.to);
                                                        },
                                                        onTap: () {
                                                          if (rideController
                                                              .rideDetails != null) {
                                                            showCustomSnackBar(
                                                                'your_ride_is_ongoing_complete'
                                                                    .tr,
                                                                isError: true);
                                                          }
                                                        }
                                                    )),
                                                    const SizedBox(width: Dimensions
                                                        .paddingSizeSmall),

                                                    locationController.selecting ?
                                                    SpinKitCircle(color: Theme
                                                        .of(context)
                                                        .primaryColor, size: 20) :
                                                    InkWell(
                                                      onTap: () {
                                                        if (rideController
                                                            .rideDetails != null) {
                                                          showCustomSnackBar(
                                                              'your_ride_is_ongoing_complete'
                                                                  .tr, isError: true);
                                                        } else {
                                                          RouteHelper
                                                              .goPageAndHideTextField(
                                                            context,
                                                            PickMapScreen(
                                                                type: LocationType.to,
                                                                address: locationController
                                                                    .toAddress
                                                            ),
                                                          );
                                                        }
                                                      },
                                                      child: Icon(
                                                          Icons.place_outlined,
                                                          color: Theme
                                                              .of(context)
                                                              .primaryColor),
                                                    ),

                                                  ]),
                                                ),
                                              ),

                                              SizedBox(
                                                width: locationController
                                                    .extraTwoRoute ?
                                                0 : Dimensions.paddingSizeSmall,
                                              ),
                                              (!Get
                                                  .find<ConfigController>()
                                                  .config!
                                                  .addIntermediatePoint! ||
                                                  locationController.extraTwoRoute) ?
                                              const SizedBox() :
                                              InkWell(
                                                onTap: () =>
                                                    locationController
                                                        .setExtraRoute(),
                                                child: Container(
                                                  height: 35, width: 35,
                                                  decoration: BoxDecoration(
                                                    color: Theme
                                                        .of(context)
                                                        .primaryColor,
                                                    borderRadius: BorderRadius
                                                        .circular(Dimensions
                                                        .paddingSizeExtraSmall),
                                                  ),
                                                  child: const Icon(
                                                      Icons.add, color: Colors.white),
                                                ),
                                              ),
                                            ]),
                                            const SizedBox(height: Dimensions
                                                .paddingSizeDefault),

                                            locationController.addEntrance ?
                                            SizedBox(width: 200,
                                                height: 40,
                                                child: InputField(
                                                  showSuffix: false,
                                                  controller: locationController
                                                      .entranceController,
                                                  node: locationController
                                                      .entranceNode,
                                                  hint: 'enter_entrance'.tr,
                                                )) :
                                            InkWell(
                                              onTap: () =>
                                                  locationController.setAddEntrance(),
                                              child: Row(
                                                  crossAxisAlignment: CrossAxisAlignment
                                                      .end, children: [
                                                SizedBox(height: 30, child: Transform(
                                                  alignment: Alignment.center,
                                                  transform: Get
                                                      .find<LocalizationController>()
                                                      .isLtr ?
                                                  Matrix4.rotationY(0) :
                                                  Matrix4.rotationY(math.pi),
                                                  child: Image.asset(
                                                      Images.curvedArrow, color: Colors.white),
                                                )),
                                                const SizedBox(width: Dimensions
                                                    .paddingSizeSmall),

                                                Row(crossAxisAlignment: CrossAxisAlignment
                                                    .end, children: [
                                                  Icon(Icons.add, color: Colors.white, size: 16),

                                                  Padding(
                                                    padding: const EdgeInsets.only(
                                                        top: Dimensions
                                                            .paddingSizeDefault),
                                                    child: Text(
                                                      'add_entrance'.tr,
                                                      style: textRegular.copyWith(
                                                        color: Theme
                                                            .of(context)
                                                            .primaryColor,
                                                        fontSize: Dimensions
                                                            .fontSizeSmall,
                                                      ),
                                                    ),
                                                  ),
                                                ]),
                                              ]),
                                            ),
                                          ]),
                                        )),
                                      ]),

                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          Dimensions.paddingSizeExtraLarge, 0,
                                          Dimensions.paddingSizeExtraLarge,
                                          Dimensions.paddingSizeSmall,
                                        ),
                                        child: Text(
                                          'you_can_add_multiple_route_to'.tr,
                                          style: textRegular.copyWith(
                                            fontWeight: FontWeight.bold,
                                            fontSize: Dimensions.fontSizeSmall,
                                            color:Colors.white

                                          ),
                                        ),
                                      ),
                                    ]),
                                  ),
                                ]),
                          )),
                        ),

                        locationController.resultShow ?
                        Positioned(top: 0, left: 0, right: 0,
                          child: InkWell(
                            onTap: () =>
                                locationController.setSearchResultShowHide(
                                    show: false),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Get.isDarkMode ?
                                Theme
                                    .of(context)
                                    .canvasColor :
                                Theme
                                    .of(context)
                                    .cardColor,
                                borderRadius: BorderRadius.circular(
                                    Dimensions.paddingSizeDefault),
                              ),
                              margin: EdgeInsets.fromLTRB(
                                  30, locationController.topPosition, 30, 0),
                              child: ListView.builder(
                                itemCount: locationController.predictionList?.data
                                    ?.suggestions?.length ?? 0,
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                physics: const NeverScrollableScrollPhysics(),
                                itemBuilder: (context, index) {
                                  return InkWell(
                                    onTap: () {
                                      Get.find<LocationController>().setLocation(
                                        fromSearch: true,
                                        locationController.predictionList?.data
                                            ?.suggestions?[index].placePrediction
                                            ?.placeId ?? '',
                                        locationController.predictionList?.data
                                            ?.suggestions?[index].placePrediction
                                            ?.text?.text ?? '', null,
                                        type: locationController.locationType,
                                      );
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: Dimensions.paddingSizeDefault,
                                        horizontal: Dimensions.paddingSizeSmall,
                                      ),
                                      child: Row(children: [
                                        const Icon(Icons.location_on),

                                        Expanded(child: Text(
                                          locationController.predictionList?.data
                                              ?.suggestions?[index].placePrediction
                                              ?.text?.text ?? '',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme
                                              .of(context)
                                              .textTheme
                                              .displayMedium!
                                              .copyWith(
                                            color: Theme
                                                .of(context)
                                                .textTheme
                                                .bodyLarge!
                                                .color,
                                            fontSize: Dimensions.fontSizeDefault,
                                          ),
                                        )),
                                      ]),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ) :
                        const SizedBox(),
                      ]);
                    }
                  );
                });
              });
            }),
        bottomNavigationBar: GetBuilder<RideController>(builder: (rideController){
          return GetBuilder<LocationController>(builder: (locationController){
            return Container(color: Theme.of(context).primaryColor,
              child: Column(mainAxisSize: MainAxisSize.min,children: [
                GetBuilder<RideController>(builder: (rideController){
                  if(Get.find<ConfigController>().isShowToolTips){
                    showToolTips();
                  }
                  return Align(
                    alignment: Alignment.bottomLeft,
                    child: Column(mainAxisSize:MainAxisSize.min, children: [
                      (Get.find<ParcelController>().parcelListModel?.totalSize ?? 0) > 0 && _isShowRideIcon ?
                      Padding(
                        padding: EdgeInsets.only(
                            bottom:rideController.biddingList.isEmpty && (HomeScreenHelper.getRideCount() == 0) ? Get.height * 0.08 : 0
                        ),
                        child: JustTheTooltip(
                          backgroundColor: Get.isDarkMode ?
                          Theme.of(context).primaryColor :
                          Theme.of(context).textTheme.bodyMedium!.color,
                          controller: parcelDeliveryToolTip,
                          preferredDirection: AxisDirection.right,
                          tailLength: 10,
                          tailBaseWidth: 20,
                          content: Container(width: 150,
                            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                            child: Text(
                              'parcel_delivery'.tr,
                              style: textRegular.copyWith(
                                color: Colors.white, fontSize: Dimensions.fontSizeDefault,
                              ),
                            ),
                          ),
                          child: InkWell(
                            onTap: ()=> Get.to(()=> const  OngoingParcelListView(title: 'ongoing_parcel_list')),
                            child: Stack(children: [
                              Container(height: 38,width: 38,
                                padding: EdgeInsets.all(Dimensions.paddingSizeSmall),
                                margin: EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Theme.of(context).primaryColor
                                ),
                                child: Image.asset(Images.parcelDeliveryIcon),
                              ),

                              Positioned(right: 0,top: 0,
                                child: Container(height: 20,width: 20,
                                  decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Theme.of(context).cardColor
                                  ),

                                  child: Center(
                                    child: Container(height: 18,width: 18,
                                      decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Theme.of(context).colorScheme.error
                                      ),
                                      child: Center(child: Text(
                                        '${Get.find<ParcelController>().parcelListModel?.totalSize}',
                                        style: textRegular.copyWith(color: Theme.of(context).cardColor,fontSize: Dimensions.fontSizeSmall),
                                      )),
                                    ),
                                  ),
                                ),
                              )
                            ]),
                          ),
                        ),
                      ) :
                      const SizedBox(),
                      const SizedBox(height: Dimensions.paddingSizeSmall),

                      HomeScreenHelper.getRideCount() > 0 && _isShowRideIcon ?
                      Padding(
                        padding: EdgeInsets.only(bottom: rideController.biddingList.isEmpty ? Get.height * 0.08 : 0),
                        child: JustTheTooltip(
                          backgroundColor: Get.isDarkMode ?
                          Theme.of(context).primaryColor :
                          Theme.of(context).textTheme.bodyMedium!.color,
                          controller: rideShareToolTip,
                          preferredDirection: AxisDirection.right,
                          tailLength: 10,
                          tailBaseWidth: 20,
                          content: Container(width: 100,
                            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                            child: Text(
                              'ride_share'.tr,
                              style: textRegular.copyWith(
                                color: Colors.white, fontSize: Dimensions.fontSizeDefault,
                              ),
                            ),
                          ),
                          child: InkWell(
                            onTap: () async {
                              await rideController.getCurrentRideStatus(fromRefresh: true);
                            },
                            child: Image.asset(Images.rideShareIcon,height: 60,width: 60),
                          ),
                        ),
                      ) :
                      const SizedBox(),

                      rideController.biddingList.isNotEmpty && _isShowRideIcon ?
                      Padding(
                        padding: EdgeInsets.only(bottom: Get.height * 0.08),
                        child: InkWell(
                          onTap: (){
                            if(!rideController.isLoading){
                              rideController.getBiddingList(
                                  rideController.currentTripDetails!.id!, 1
                              ).then((value) {
                                if(rideController.biddingList.isNotEmpty){

                                  Get.dialog(
                                      barrierDismissible: true,
                                      barrierColor: Colors.black.withValues(alpha:0.5),
                                      transitionDuration: const Duration(milliseconds: 500),
                                      DriverRideRequestDialog(tripId: Get.find<RideController>().currentTripDetails!.id!)
                                  );
                                }
                              });
                            }
                          },
                          child: Image.asset(Images.biddingIcon,height: 60,width: 60),
                        ),
                      ) :
                      const SizedBox()
                    ]),
                  );
                }),
                rideController.loading ?
                SpinKitCircle(color: Theme.of(context).primaryColor, size: 40.0) :
                ButtonWidget(
                textColor:_isProceedButtonActive(locationController) ?
                Theme.of(context).primaryColor:
                Theme.of(context).primaryColor,
                  onPressed: () {
                    if(Get.find<ConfigController>().config!.maintenanceMode != null &&
                        Get.find<ConfigController>().config!.maintenanceMode!.maintenanceStatus == 1 &&
                        Get.find<ConfigController>().config!.maintenanceMode!.selectedMaintenanceSystem!.userApp == 1
                    ){
                      showCustomSnackBar('maintenance_mode_on_for_ride'.tr,isError: true);
                    }else{
                      if(locationController.fromAddress == null ||
                          locationController.fromAddress!.address == null ||
                          locationController.fromAddress!.address!.isEmpty) {
                        showCustomSnackBar('pickup_location_is_required'.tr);
                        FocusScope.of(context).requestFocus(pickLocationFocus);
                      }else if(locationController.pickupLocationController.text.isEmpty) {
                        showCustomSnackBar('pickup_location_is_required'.tr);
                        FocusScope.of(context).requestFocus(pickLocationFocus);
                      }else if(locationController.toAddress == null ||
                          locationController.toAddress!.address == null ||
                          locationController.toAddress!.address!.isEmpty) {
                        showCustomSnackBar('destination_location_is_required'.tr);
                        FocusScope.of(context).requestFocus(destinationLocationFocus);
                      }else if(locationController.destinationLocationController.text.isEmpty) {
                        showCustomSnackBar('destination_location_is_required'.tr);
                        FocusScope.of(context).requestFocus(destinationLocationFocus);
                      }else{
                        rideController.getEstimatedFare(false).then((value) {
                          if(value.statusCode == 200) {
                            Get.find<LocationController>().initAddLocationData();
                            Get.to(() => const MapScreen(
                              fromScreen: MapScreenType.ride,
                              isShowCurrentPosition: false,
                            ));
                            Get.find<RideController>().updateRideCurrentState(RideState.initial);
                          }
                        });

                      }
                    }
                  },
                  buttonText: 'proceed_to_next'.tr,
                  margin: EdgeInsets.all(Dimensions.paddingSizeSmall),
                  backgroundColor: _isProceedButtonActive(locationController) ?
                  Theme.of(context).cardColor :
                  Theme.of(context).cardColor,
                  radius: Dimensions.paddingSizeSmall,
                )
              ]),
            );
          });
        }),
      ),
    );
  }
  void showToolTips(){
    WidgetsBinding.instance.addPostFrameCallback((_){
      Future.delayed(const Duration(seconds: 1)).then((_){
        int ridingCount = HomeScreenHelper.getRideCount();
        int parcelCount = Get.find<ParcelController>().parcelListModel?.totalSize ?? 0;
        if(ridingCount > 0 && _isShowRideIcon){
          rideShareToolTip.showTooltip();
          Get.find<ConfigController>().hideToolTips();
          Future.delayed(const Duration(seconds: 5)).then((_){
            rideShareToolTip.hideTooltip();
          });
        }

        if(parcelCount > 0 && _isShowRideIcon){
          parcelDeliveryToolTip.showTooltip();
          Get.find<ConfigController>().hideToolTips();
          Future.delayed(const Duration(seconds: 5)).then((_){
            parcelDeliveryToolTip.hideTooltip();
          });
        }

      });
    });
  }
}

bool _isProceedButtonActive(LocationController locationController){
  if(
      locationController.fromAddress == null || locationController.fromAddress!.address == null ||
      locationController.fromAddress!.address!.isEmpty || locationController.pickupLocationController.text.isEmpty ||
      locationController.toAddress == null || locationController.toAddress!.address == null ||
      locationController.toAddress!.address!.isEmpty || locationController.destinationLocationController.text.isEmpty
  ){
    return true;
  }else{
    return false;
  }
}

