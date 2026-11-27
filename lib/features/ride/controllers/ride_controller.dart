
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';
import 'package:ride_sharing_user_app/data/api_checker.dart';
import 'package:ride_sharing_user_app/features/map/screens/map_screen.dart';
import 'package:ride_sharing_user_app/features/parcel/domain/models/parcel_estimated_fare_model.dart';
import 'package:ride_sharing_user_app/features/payment/screens/payment_screen.dart';
import 'package:ride_sharing_user_app/features/refund_request/controllers/refund_request_controller.dart';
import 'package:ride_sharing_user_app/features/ride/domain/models/bidding_model.dart';
import 'package:ride_sharing_user_app/features/ride/domain/models/estimated_fare_model.dart';
import 'package:ride_sharing_user_app/features/ride/domain/models/final_fare_model.dart';
import 'package:ride_sharing_user_app/features/ride/domain/models/nearest_driver_model.dart';
import 'package:ride_sharing_user_app/features/ride/domain/models/remaining_distance_model.dart';
import 'package:ride_sharing_user_app/features/ride/domain/models/trip_details_model.dart';
import 'package:ride_sharing_user_app/features/ride/domain/services/ride_service_interface.dart';
import 'package:ride_sharing_user_app/features/safety_setup/controllers/safety_alert_controller.dart';
import 'package:ride_sharing_user_app/features/trip/controllers/trip_controller.dart';
import 'package:ride_sharing_user_app/helper/display_helper.dart';
import 'package:ride_sharing_user_app/helper/pusher_helper.dart';
import 'package:ride_sharing_user_app/util/app_constants.dart';
import 'package:ride_sharing_user_app/features/auth/controllers/auth_controller.dart';
import 'package:ride_sharing_user_app/features/home/controllers/category_controller.dart';
import 'package:ride_sharing_user_app/features/address/domain/models/address_model.dart';
import 'package:ride_sharing_user_app/features/location/controllers/location_controller.dart';
import 'package:ride_sharing_user_app/features/location/view/access_location_screen.dart';
import 'package:ride_sharing_user_app/features/map/controllers/map_controller.dart';
import 'package:ride_sharing_user_app/features/parcel/controllers/parcel_controller.dart';
import 'package:ride_sharing_user_app/features/payment/controllers/payment_controller.dart';

import '../../home/screens/home_screen.dart';
import '../../set_destination/screens/set_destination_screen.dart';

enum RideState {
  initial,
  riseFare,
  findingRider,
  acceptingRider,
  afterAcceptRider,
  otpSent,
  ongoingRide,
  completeRide
}

enum RideType {
  fast,
  shared,
  rideRequest,
}

class RideController extends GetxController implements GetxService {
  final RideServiceInterface rideServiceInterface;

  RideController({required this.rideServiceInterface});

  RideState currentRideState = RideState.initial;
  RideType selectedCategory = RideType.fast;
  TripDetails? tripDetails;
  TripDetails? rideDetails;
  double currentFarePrice = 0;
  int rideCategoryIndex = 0;
  bool isLoading = false;
  String estimatedDistance = '0';
  String estimatedDuration = '0';
  double estimatedFare = 0;
  double actualFare = 0;
  List<FareModel> fareList = [];
  ParcelEstimatedFare? parcelEstimatedFare;
  String parcelFare = '0';
  String encodedPolyLine = '';
  bool loading = false;
  bool isEstimate = false;
  bool isSubmit = false;
  List<Nearest> nearestDriverList = [];
  FinalFare? finalFare;
  List<Bidding> biddingList = [];
  List<RemainingDistanceModel> remainingDistanceModel = [];
  bool isCouponApplicable = false;
  double discountFare = 0;
  double discountAmount = 0;
  List<String>? _thumbnailPaths;
  List<String>? get thumbnailPaths => _thumbnailPaths;
  JustTheController justTheController = JustTheController();

  TripDetails? get currentTripDetails => tripDetails;

  TextEditingController inputFarePriceController =
  TextEditingController(text: '0.00');
  TextEditingController noteController = TextEditingController();

  void initData() {
    currentRideState = RideState.initial;
    tripDetails = null;
    isLoading = false;
    loading = false;
    encodedPolyLine = '';
  }

  void updateRideCurrentState(RideState newState) {
    currentRideState = newState;
    update();
  }

  void updateSelectedRideType(RideType newType) {
    selectedCategory = newType;
    update();
  }

  String get selectedRideTypeValue {
    switch (selectedCategory) {
      case RideType.fast:
        return 'fast';
      case RideType.shared:
        return 'shared';
      case RideType.rideRequest:
        return 'ride_request';
    }
  }

  Future<void> setBidingAmount(String balance) async {
    if (balance.isNotEmpty) {
      actualFare = double.parse(balance);
      parcelFare = balance;
    }
    update();
  }

  String categoryName = '';
  String selectedCategoryId = '';
  FareModel? selectedType;

  void setRideCategoryIndex(int newIndex) {
    final categoryController = Get.find<CategoryController>();
    final categories = categoryController.categoryList;

    if (categories == null ||
        newIndex < 0 ||
        newIndex >= categories.length) {
      debugPrint('Invalid category index: $newIndex');
      return;
    }

    if (fareList.isEmpty) {
      debugPrint('Fare list is empty');
      return;
    }

    rideCategoryIndex = newIndex;
    categoryName = categories[newIndex].id ?? '';

    selectedType = null;

    for (final fare in fareList) {
      if (fare.vehicleCategoryId == categoryName) {
        selectedType = fare;
        break;
      }
    }

    if (selectedType == null) {
      debugPrint('No fare found for category: $categoryName');
      update();
      return;
    }

    estimatedDistance = selectedType!.estimatedDistance ?? '0';
    estimatedDuration = selectedType!.estimatedDuration ?? '0';

    selectedCategoryId = selectedType!.vehicleCategoryId ?? '';

    estimatedFare = (selectedType!.extraFareFee ?? 0) > 0
        ? selectedType!.extraEstimatedFare ?? 0
        : selectedType!.estimatedFare ?? 0;

    currentFarePrice = estimatedFare;
    actualFare = estimatedFare;

    isCouponApplicable = selectedType!.couponApplicable ?? false;

    discountFare = (selectedType!.extraFareFee ?? 0) > 0
        ? selectedType!.extraDiscountFare ?? 0
        : selectedType!.discountFare ?? 0;

    discountAmount = (selectedType!.extraFareFee ?? 0) > 0
        ? selectedType!.extraDiscountAmount ?? 0
        : selectedType!.discountAmount ?? 0;

    update();
  }

  void resetControllerValue({bool resetRideType = true}) {
    currentRideState = RideState.initial;

    if (resetRideType) {
      selectedCategory = RideType.fast;
    }

    rideCategoryIndex = 0;
    update();
  }

  void clearRideDetails() {
    tripDetails = null;
    rideDetails = null;
    update();
  }

  @override
  onInit() {
    if (tripDetails != null &&
        Get.find<AuthController>().getUserToken() != '') {
      startLocationRecord();
    } else {
      stopLocationRecord();
    }
    super.onInit();
  }

  Future<Response> getEstimatedFare(bool parcel) async {
    loading = true;
    isEstimate = true;
    update();
    parcelEstimatedFare = null;

    LocationController locController = Get.find<LocationController>();
    ParcelController parcelController = Get.find<ParcelController>();

    Address fromPosition = parcel
        ? locController.parcelSenderAddress!
        : locController.fromAddress!;

    Address toPosition = parcel
        ? locController.parcelReceiverAddress!
        : locController.toAddress!;

    // التحقق من نقطة الركوب الثانية للرحلة المشتركة
    final Address? secondPickup =
    !parcel && selectedCategory == RideType.shared
        ? locController.secondPickupAddress
        : null;

    if (!parcel &&
        selectedCategory == RideType.shared &&
        (secondPickup == null ||
            secondPickup.latitude == null ||
            secondPickup.longitude == null ||
            secondPickup.address == null ||
            secondPickup.address!.trim().isEmpty)) {
      loading = false;
      isEstimate = false;
      update();

      showCustomSnackBar(
        'من فضلك حددي نقطة الركوب الثانية',
        isError: true,
      );

      throw Exception('Second pickup location is missing');
    }

    Response? response = await rideServiceInterface.getEstimatedFare(
      pickupLatLng: LatLng(
        fromPosition.latitude!,
        fromPosition.longitude!,
      ),
      destinationLatLng: LatLng(
        toPosition.latitude!,
        toPosition.longitude!,
      ),
      currentLatLng: LatLng(
        locController.initialPosition.latitude,
        locController.initialPosition.longitude,
      ),
      type: parcel ? 'parcel' : selectedRideTypeValue,
      pickupAddress: parcel
          ? parcelController.senderAddressController.text
          : locController.fromAddress!.address.toString(),
      destinationAddress: parcel
          ? parcelController.receiverAddressController.text
          : locController.toAddress!.address!,
      extraOne: locController.extraOneRoute,
      extraTwo: locController.extraTwoRoute,
      extraOneLatLng: locController.extraRouteAddress != null
          ? LatLng(
        locController.extraRouteAddress!.latitude!,
        locController.extraRouteAddress!.longitude!,
      )
          : null,
      extraTwoLatLng: locController.extraRouteTwoAddress != null
          ? LatLng(
        locController.extraRouteTwoAddress!.latitude!,
        locController.extraRouteTwoAddress!.longitude!,
      )
          : null,

      // بيانات نقطة الركوب الثانية
      secondPickupLatLng: secondPickup != null
          ? LatLng(
        secondPickup.latitude!,
        secondPickup.longitude!,
      )
          : null,
      secondPickupAddress: secondPickup?.address,

      parcelWeight: Get.find<ParcelController>().parcelWeightController.text,
      parcelCategoryId: parcel
          ? parcelController
          .parcelCategoryList![parcelController.selectedParcelCategory].id
          : '',
    );

    if (response!.statusCode == 200) {
      loading = false;
      isEstimate = false;

      if (parcel) {
        parcelEstimatedFare = ParcelEstimatedFare.fromJson(response.body);

        encodedPolyLine =
        ParcelEstimatedFare.fromJson(response.body).data!.encodedPolyline!;

        parcelFare = ParcelEstimatedFare.fromJson(response.body)
            .data!
            .estimatedFare!
            .toString();
      } else {
        fareList = [];
        fareList.addAll(
          EstimatedFareModel.fromJson(response.body).data!,
        );

        setRideCategoryIndex(
          rideCategoryIndex != 0 ? rideCategoryIndex : 0,
        );

        if (fareList[rideCategoryIndex].polyline == null) {
          showCustomSnackBar('road_not_found'.tr, isError: true);
        }

        encodedPolyLine = fareList[rideCategoryIndex].polyline!;
      }
    } else {
      loading = false;
      isEstimate = false;

      ApiChecker.checkApi(response);

      if (response.statusCode == 403 && !parcel) {
        getCurrentRideStatus(navigateToMap: false);
      }
    }

    update();
    return response;
  }

  Future<Response> submitRideRequest(
      String note,
      bool parcel, {
        String categoryId = '',
      }) async {
    initCountingTimeStates();

    isSubmit = true;
    update();

    try {
      LocationController locController = Get.find<LocationController>();

      if (!parcel) {
        if (locController.fromAddress == null ||
            locController.toAddress == null) {
          isSubmit = false;
          update();

          showCustomSnackBar(
            'من فضلك حدد مكان الانطلاق والوصول',
            isError: true,
          );

          throw Exception('Pickup or destination address is missing');
        }

        // التحقق من نقطة الركوب الثانية للرحلة المشتركة
        if (selectedCategory == RideType.shared &&
            locController.secondPickupAddress == null) {
          isSubmit = false;
          update();

          showCustomSnackBar(
            'من فضلك حددي نقطة الركوب الثانية',
            isError: true,
          );

          throw Exception('Second pickup address is missing');
        }

        if (selectedCategoryId.isEmpty ||
            fareList.isEmpty ||
            rideCategoryIndex >= fareList.length ||
            selectedType == null) {
          isSubmit = false;
          update();

          showCustomSnackBar(
            'من فضلك اختر فئة الرحلة واحسب السعر مرة أخرى',
            isError: true,
          );

          throw Exception('Ride category or fare is missing');
        }
      } else {
        if (locController.parcelSenderAddress == null ||
            locController.parcelReceiverAddress == null ||
            parcelEstimatedFare?.data == null) {
          isSubmit = false;
          update();

          showCustomSnackBar(
            'بيانات الشحنة أو السعر غير مكتملة',
            isError: true,
          );

          throw Exception('Parcel data is missing');
        }
      }

      Address pickUpPosition = parcel
          ? locController.parcelSenderAddress!
          : tripDetails == null
          ? locController.fromAddress!
          : Address();

      Address destinationPosition = parcel
          ? locController.parcelReceiverAddress!
          : tripDetails == null
          ? locController.toAddress!
          : Address();

      final paymentController = Get.find<PaymentController>();
      final parcelController = Get.find<ParcelController>();

      if (paymentController.paymentTypeList.isEmpty ||
          paymentController.paymentTypeIndex < 0 ||
          paymentController.paymentTypeIndex >=
              paymentController.paymentTypeList.length) {
        isSubmit = false;
        update();

        showCustomSnackBar(
          'من فضلك اختر طريقة الدفع',
          isError: true,
        );

        throw Exception('Payment method is missing');
      }

      final String pickupAddress = parcel
          ? parcelController.senderAddressController.text
          : tripDetails == null
          ? locController.fromAddress!.address.toString()
          : tripDetails!.pickupAddress!;

      final String destinationAddress = parcel
          ? parcelController.receiverAddressController.text
          : tripDetails == null
          ? locController.toAddress!.address.toString()
          : tripDetails!.destinationAddress!;

      // تجهيز بيانات نقطة الركوب الثانية
      final String secondPickupAddress =
      !parcel && selectedCategory == RideType.shared
          ? locController.secondPickupAddress!.address.toString()
          : '';

      final String secondPickupLat =
      !parcel && selectedCategory == RideType.shared
          ? locController.secondPickupAddress!.latitude.toString()
          : '';

      final String secondPickupLng =
      !parcel && selectedCategory == RideType.shared
          ? locController.secondPickupAddress!.longitude.toString()
          : '';

      final String fare = parcel ? parcelFare : estimatedFare.toString();

      final String distance = parcel
          ? parcelEstimatedFare!.data!.estimatedDistance!.toString()
          : estimatedDistance;

      final String duration = parcel
          ? parcelEstimatedFare!.data!.estimatedDuration!.replaceFirst('min', '')
          : estimatedDuration;

      debugPrint('========== SUBMIT RIDE ==========');
      debugPrint('Ride Type: ${parcel ? 'parcel' : selectedRideTypeValue}');
      debugPrint('Category ID: ${parcel ? categoryId : selectedCategoryId}');
      debugPrint(
          'Pickup: ${pickUpPosition.latitude}, ${pickUpPosition.longitude}');
      debugPrint(
          'Destination: ${destinationPosition.latitude}, ${destinationPosition.longitude}');
      debugPrint('Pickup Address: $pickupAddress');
      debugPrint('Second Pickup Address: $secondPickupAddress');
      debugPrint('Second Pickup Lat: $secondPickupLat');
      debugPrint('Second Pickup Lng: $secondPickupLng');
      debugPrint('Destination Address: $destinationAddress');
      debugPrint('Fare: $fare');
      debugPrint('Distance: $distance');
      debugPrint('Duration: $duration');

      Response response = await rideServiceInterface.submitRideRequest(
        pickupLat: pickUpPosition.latitude.toString(),
        pickupLng: pickUpPosition.longitude.toString(),
        destinationLat: destinationPosition.latitude.toString(),
        destinationLng: destinationPosition.longitude.toString(),
        customerCurrentLat: locController.initialPosition.latitude.toString(),
        customerCurrentLng: locController.initialPosition.longitude.toString(),
        type: parcel ? 'parcel' : selectedRideTypeValue,
        pickupAddress: pickupAddress,
        destinationAddress: destinationAddress,

        // بيانات نقطة الركوب الثانية
        secondPickupLat: secondPickupLat,
        secondPickupLng: secondPickupLng,
        secondPickupAddress: secondPickupAddress,

        vehicleCategoryId: parcel ? categoryId : selectedCategoryId,
        estimatedDistance: distance,
        estimatedTime: duration,
        estimatedFare: fare,
        actualFare: parcel
            ? parcelFare
            : estimatedFare != actualFare
            ? actualFare.toString()
            : estimatedFare.toString(),
        bid: parcel ? false : estimatedFare != actualFare,
        note: note,
        paymentMethod: paymentController.paymentTypeList[
        paymentController.paymentTypeIndex],
        encodedPolyline: parcel
            ? encodedPolyLine
            : fareList.isNotEmpty
            ? fareList[rideCategoryIndex].polyline ?? ''
            : '',
        middleAddress: [
          locController.extraRouteAddress?.address ?? '',
          locController.extraRouteTwoAddress?.address ?? '',
        ],
        entrance: locController.entranceController.text,
        extraOne: locController.extraOneRoute,
        extraTwo: locController.extraTwoRoute,
        extraLatOne: locController.extraRouteAddress != null
            ? locController.extraRouteAddress!.latitude.toString()
            : '',
        extraLngOne: locController.extraRouteAddress != null
            ? locController.extraRouteAddress!.longitude.toString()
            : '',
        extraLatTwo: locController.extraRouteTwoAddress != null
            ? locController.extraRouteTwoAddress!.latitude.toString()
            : '',
        extraLngTwo: locController.extraRouteTwoAddress != null
            ? locController.extraRouteTwoAddress!.longitude.toString()
            : '',
        areaId: parcel
            ? ''
            : fareList.isNotEmpty
            ? fareList[rideCategoryIndex].areaId ?? ''
            : '',
        senderName: parcelController.senderNameController.text,
        senderPhone: parcelController.getSenderContactNumber,
        senderAddress: parcelController.senderAddressController.text,
        receiverName: parcelController.receiverNameController.text,
        receiverPhone: parcelController.getReceiverContactNumber,
        receiverAddress: parcelController.receiverAddressController.text,
        parcelCategoryId: parcel
            ? parcelController
            .parcelCategoryList![parcelController.selectedParcelCategory].id
            : '',
        payer: parcelController.payReceiver ? 'receiver' : 'sender',
        weight: parcelController.parcelWeightController.text,
        tripRequestId: parcel ? null : tripDetails?.id,
        returnFee: parcel ? parcelEstimatedFare?.data?.returnFee : 0,
        cancellationFee:
        parcel ? parcelEstimatedFare?.data?.cancellationFee : 0,
        extraEstimatedFare: parcel
            ? parcelEstimatedFare?.data?.extraEstimatedFare ?? 0
            : selectedType?.extraEstimatedFare ?? 0,
        extraDiscountFare: parcel
            ? parcelEstimatedFare?.data?.extraDiscountFare ?? 0
            : selectedType?.extraDiscountFare ?? 0,
        extraDiscountAmount: parcel
            ? parcelEstimatedFare?.data?.extraDiscountAmount ?? 0
            : selectedType?.extraDiscountAmount ?? 0,
        extraReturnFee: parcel
            ? parcelEstimatedFare?.data?.extraReturnFee ?? 0
            : selectedType?.extraReturnFee ?? 0,
        extraCancellationFee: parcel
            ? parcelEstimatedFare?.data?.extraCancellationFee ?? 0
            : selectedType?.extraCancellationFee ?? 0,
        extraFareAmount: parcel
            ? parcelEstimatedFare?.data?.extraFareAmount ?? 0
            : selectedType?.extraFareAmount ?? 0,
        extraFareFee: parcel
            ? parcelEstimatedFare?.data?.extraFareFee ?? 0
            : selectedType?.extraFareFee ?? 0,
        zoneId: parcel
            ? parcelEstimatedFare?.data?.zoneId ?? ''
            : selectedType?.zoneId,
      );

      debugPrint('SUBMIT STATUS: ${response.statusCode}');
      debugPrint('SUBMIT RESPONSE: ${response.body}');

      if (response.statusCode == 200 && response.body['data'] != null) {
        biddingList = [];

        tripDetails = TripDetailsModel.fromJson(response.body).data!;
        tripDetails!.id = response.body['data']['id'];

        encodedPolyLine = tripDetails!.encodedPolyline ?? '';

        Get.find<ParcelController>().receiverNameController.clear();
        Get.find<ParcelController>().receiverContactController.clear();
        Get.find<ParcelController>().receiverAddressController.clear();
        Get.find<ParcelController>().onChangeReceiverCountryCode(null);
        Get.find<ParcelController>().onChangeSenderCountryCode(null);
        Get.find<ParcelController>().parcelWeightController.clear();

        PusherHelper().pusherDriverStatus(response.body['data']['id']);

        noteController.clear();
      } else {
        ApiChecker.checkApi(response);

        if (response.statusCode == 403) {
          getCurrentRideStatus(navigateToMap: false);
        }
      }

      isSubmit = false;
      actualFare = 0;
      isLoading = false;
      update();

      return response;
    } catch (e, stackTrace) {
      isSubmit = false;
      isLoading = false;
      update();

      debugPrint('SUBMIT RIDE ERROR: $e');
      debugPrint('$stackTrace');

      rethrow;
    }
  }

  void clearExtraRoute() {
    Get.find<LocationController>().extraOneRoute = false;
    Get.find<LocationController>().extraTwoRoute = false;
    Get.find<LocationController>().extraRouteAddress = null;
    Get.find<LocationController>().extraRouteTwoAddress = null;
  }

  Future<Response> getRideDetails(String tripId, {bool isUpdate = true}) async {
    isLoading = true;
    tripDetails = null;
    _thumbnailPaths = null;

    if (isUpdate) {
      update();
    }

    Response response = await rideServiceInterface.getRideDetails(tripId);

    if (response.statusCode == 200) {
      Get.find<MapController>().notifyMapController();

      tripDetails = TripDetailsModel.fromJson(response.body).data!;
      estimatedDistance = tripDetails!.estimatedDistance!.toString();
      isLoading = false;

      encodedPolyLine = tripDetails!.encodedPolyline!;

      List<Attachments> attachments =
          tripDetails?.parcelRefund?.attachments ?? [];

      _thumbnailPaths = List.filled(attachments.length, '');

      if (tripDetails?.parcelRefund?.attachments != null) {
        Future.forEach(
            tripDetails!.parcelRefund!.attachments!, (element) async {
          if (element.file!.contains('.mp4')) {
            String? path = await Get.find<RefundRequestController>()
                .generateThumbnail(element.file!);

            _thumbnailPaths?[
            tripDetails!.parcelRefund!.attachments!.indexOf(element)] =
                path ?? '';

            update();
          }
        });
      }
    }

    update();
    return response;
  }

  bool runningTrip = false;

  Future<Response> getCurrentRideStatus({
    bool fromRefresh = false,
    bool navigateToMap = true,
  }) async {
    runningTrip = true;

    Response response = await rideServiceInterface.currentRideStatus();

    if (response.statusCode == 200 && response.body['data'] != null) {
      runningTrip = false;

      tripDetails = TripDetailsModel.fromJson(response.body).data!;
      estimatedDistance = tripDetails!.estimatedDistance!.toString();

      String currentRideStatus = tripDetails!.currentStatus!;
      encodedPolyLine = tripDetails!.encodedPolyline ?? '';

      if (currentRideStatus == AppConstants.accepted ||
          currentRideStatus == AppConstants.ongoing) {
        updateRideCurrentState(
          currentRideStatus == AppConstants.accepted
              ? RideState.acceptingRider
              : RideState.ongoingRide,
        );

        startLocationRecord();
        Get.find<MapController>().notifyMapController();

        if (navigateToMap) {
          Get.to(() => const MapScreen(fromScreen: MapScreenType.splash));
        }
      } else if (currentRideStatus == AppConstants.pending) {
        Get.find<RideController>()
            .updateRideCurrentState(RideState.findingRider);

        Get.find<RideController>().getBiddingList(tripDetails!.id!, 1);
        Get.find<MapController>().notifyMapController();

        if (navigateToMap) {
          Get.to(() => const MapScreen(fromScreen: MapScreenType.splash));
        }
      } else if (currentRideStatus == AppConstants.completed ||
          currentRideStatus == AppConstants.cancelled) {
        getFinalFare(tripDetails!.id!);
        Get.off(() => const PaymentScreen());
      } else {
        if (Get.find<LocationController>().getUserAddress() != null) {
          if (!fromRefresh) {
            Get.offAll(() => const SetDestinationScreenn());
          }
        } else {
          Get.offAll(() => const AccessLocationScreen());
        }
      }
    } else {
      runningTrip = false;
      tripDetails = null;
      rideDetails = null;

      if (Get.find<LocationController>().getUserAddress() != null) {
        if (!fromRefresh) {
          Get.offAll(() => const SetDestinationScreenn());
        }
      } else {
        Get.to(() => const AccessLocationScreen());
      }
    }

    update();
    return response;
  }

  Future<Response> getCurrentRide({
    bool fromRefresh = false,
    bool navigateToMap = true,
  }) async {
    Response response = await rideServiceInterface.currentRideStatus();

    if (response.statusCode == 200 && response.body['data'] != null) {
      rideDetails = TripDetailsModel.fromJson(response.body).data!;
      estimatedDistance = rideDetails!.estimatedDistance!.toString();
      encodedPolyLine = rideDetails!.encodedPolyline ?? '';
    } else if (response.statusCode == 403) {
      rideDetails = null;
    }

    update();
    return response;
  }

  Future<Response> remainingDistance(
      String requestID, {
        bool mapBound = false,
      }) async {
    isLoading = true;

    Response response =
    await rideServiceInterface.remainDistance(requestID);

    if (response.statusCode == 200) {
      Get.find<MapController>().getDriverToPickupOrDestinationPolyline(
        response.body[0]["encoded_polyline"],
        mapBound: mapBound,
      );

      remainingDistanceModel = [];

      for (var distance in response.body) {
        remainingDistanceModel.add(
          RemainingDistanceModel.fromJson(distance),
        );
      }

      if (Get.find<MapController>().isInside &&
          tripDetails != null &&
          currentRideState == RideState.acceptingRider) {
        currentRideState = RideState.otpSent;
      }

      if (Get.find<MapController>().isInside &&
          Get.find<ParcelController>().currentParcelState ==
              ParcelDeliveryState.acceptRider) {
        Get.find<ParcelController>()
            .updateParcelState(ParcelDeliveryState.otpSent);
      }

      isLoading = false;
    } else {
      isLoading = false;
      ApiChecker.checkApi(response);
    }

    update();
    return response;
  }

  Future<Response> getBiddingList(String tripId, int offset) async {
    isLoading = true;

    Response response =
    await rideServiceInterface.biddingList(tripId, offset);

    if (response.statusCode == 200) {
      biddingList = [];
      biddingList.addAll(BiddingModel.fromJson(response.body).data!);
      isLoading = false;
    } else {
      isLoading = false;
      ApiChecker.checkApi(response);
    }

    update();
    return response;
  }

  Future<Response> ignoreBidding(String bidId, String tripId) async {
    isLoading = true;
    update();

    Response response = await rideServiceInterface.ignoreBidding(bidId);

    if (response.statusCode == 200) {
      getBiddingList(tripId, 1).then((value) {
        if (biddingList.isEmpty) {
          Get.back();
        }
      });

      isLoading = false;
    } else {
      getBiddingList(tripId, 1).then((value) {
        if (biddingList.isEmpty) {
          Get.back();

          Future.delayed(const Duration(milliseconds: 300)).then((value) {
            ApiChecker.checkApi(response);
          });
        }
      });

      isLoading = false;
    }

    update();
    return response;
  }

  Future<Response> getNearestDriverList(String lat, String lng) async {
    Response response =
    await rideServiceInterface.nearestDriverList(lat, lng);

    if (response.statusCode == 200) {
      nearestDriverList = [];
      nearestDriverList.addAll(
        NearestDriverModel.fromJson(response.body).data!,
      );

      Get.find<MapController>().searchDeliveryMen();
    } else {
      ApiChecker.checkApi(response);
    }

    update();
    return response;
  }

  Timer? _timer;

  void startLocationRecord() {
    if (Get.find<RideController>().tripDetails != null &&
        Get.find<AuthController>().getUserToken() != '') {
      Get.find<RideController>().remainingDistance(
        Get.find<RideController>().tripDetails!.id!,
        mapBound: true,
      );
    } else {
      stopLocationRecord();
    }

    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (Get.find<RideController>().tripDetails != null &&
          Get.find<AuthController>().getUserToken() != '' &&
          (Get.find<RideController>().tripDetails?.currentStatus == 'accepted' ||
              Get.find<RideController>().tripDetails?.currentStatus ==
                  'ongoing')) {
        Get.find<RideController>().remainingDistance(
          Get.find<RideController>().tripDetails!.id!,
        );
      } else {
        _timer?.cancel();
      }
    });
  }

  void stopLocationRecord() {
    _timer?.cancel();
  }

  Future<Response> tripAcceptOrRejected(
      String tripId,
      String type,
      String driverId,
      ) async {
    isLoading = true;
    update();

    Response response = await rideServiceInterface.tripAcceptOrReject(
      tripId,
      type,
      driverId,
    );

    if (response.statusCode == 200) {
      biddingList = [];

      showCustomSnackBar('trip_is_accepted'.tr, isError: false);
      Get.back();

      getRideDetails(tripId).then((value) {
        if (value.statusCode == 200) {
          remainingDistance(tripDetails!.id!, mapBound: true);
          updateRideCurrentState(RideState.otpSent);
          Get.find<MapController>().notifyMapController();

          Get.offAll(
                () => const MapScreen(fromScreen: MapScreenType.ride),
          );
        }
      });

      isLoading = false;
    } else {
      getBiddingList(tripId, 1).then((value) {
        if (biddingList.isEmpty) {
          Get.back();

          Future.delayed(const Duration(milliseconds: 300)).then((value) {
            ApiChecker.checkApi(response);
          });
        }
      });

      isLoading = false;
    }

    update();
    return response;
  }

  void clearBiddingList() {
    biddingList = [];
    update();
  }

  Future<Response> tripStatusUpdate(
      String tripId,
      String status,
      String message,
      String cancellationCause, {
        bool afterAccept = false,
      }) async {
    isLoading = true;
    update();

    Response response = await rideServiceInterface.tripStatusUpdate(
      tripId,
      status,
      cancellationCause,
    );

    if (response.statusCode == 200) {
      Get.find<TripController>().othersCancellationController.clear();
      Get.find<SafetyAlertController>().cancelDriverNeedSafetyStream();

      if (status == "cancelled" && !afterAccept) {
        tripDetails = null;
      }

      showCustomSnackBar(message.tr, isError: false);
      isLoading = false;
    } else {
      isLoading = false;
      ApiChecker.checkApi(response);
    }

    update();
    return response;
  }

  Future<Response> getFinalFare(String tripId) async {
    isLoading = true;
    update();

    Response response = await rideServiceInterface.getFinalFare(tripId);

    if (response.statusCode == 200) {
      if (response.body['data'] != null) {
        finalFare = FinalFareModel.fromJson(response.body).data!;
      }
    } else {
      ApiChecker.checkApi(response);
    }

    isLoading = false;
    update();
    return response;
  }

  String driverLat = '0';
  String driverLng = '0';

  Future<void> detDriverLocation(String tripId) async {
    Response response =
    await rideServiceInterface.arrivalPickupPoint(tripId);

    if (response.statusCode == 200) {
      driverLat = response.body['data']['latitude'];
      driverLng = response.body['data']['longitude'];
    }

    update();
  }

  double? firstCount = 0;
  double? secondCount = 0;
  double? thirdCount = 0;
  int stateCount = 0;
  Timer? _findingStateAnimation;

  void countingTimeStates() async {
    _findingStateAnimation?.cancel();

    if (stateCount == 0) {
      await Future.delayed(const Duration(seconds: 1)).then((value) {
        firstCount = null;
        secondCount = 0;
        thirdCount = 0;
        update();
      });

      _findingStateAnimation =
          Timer.periodic(const Duration(minutes: 1), (time) {
            firstCount = 1;
            stateCount = 1;
            countingTimeStates();
          });
    }

    if (stateCount == 1) {
      await Future.delayed(const Duration(milliseconds: 100)).then((value) {
        firstCount = 1;
        secondCount = null;
        thirdCount = 0;
        update();
      });

      _findingStateAnimation =
          Timer.periodic(const Duration(minutes: 1), (time) {
            secondCount = 1;
            stateCount = 2;
            countingTimeStates();
          });
    }

    if (stateCount == 2) {
      await Future.delayed(const Duration(milliseconds: 100)).then((value) {
        firstCount = 1;
        secondCount = 1;
        thirdCount = null;
        update();
      });

      _findingStateAnimation =
          Timer.periodic(const Duration(minutes: 3), (time) {
            thirdCount = 1;
            stateCount = 3;
            update();
            _findingStateAnimation?.cancel();
          });
    }

    if (stateCount == 3) {
      update();
    }
  }

  void initCountingTimeStates({bool isRestart = false}) {
    if (isRestart) {
      if (stateCount == 3) {
        firstCount = 0;
        secondCount = 0;
        thirdCount = 0;
        stateCount = 0;
      }

      countingTimeStates();
    } else {
      firstCount = 0;
      secondCount = 0;
      thirdCount = 0;
      stateCount = 0;
    }
  }

  void resumeCountingTimeState(int duration) {
    if (duration < 60) {
      secondCount = 0;
      thirdCount = 0;
      stateCount = 0;
    } else if (duration > 60 && duration < 120) {
      firstCount = 1;
      thirdCount = 0;
      stateCount = 1;
    } else if (duration > 120 && duration < 300) {
      firstCount = 1;
      secondCount = 1;
      stateCount = 2;
    } else {
      firstCount = 1;
      secondCount = 1;
      thirdCount = 1;
      stateCount = 3;
    }

    countingTimeStates();
  }

  Future<Response> parcelReturned(String tripId) async {
    isLoading = true;
    update();

    Response response =
    await rideServiceInterface.parcelReceived(tripId);

    if (response.statusCode == 200) {
      getRideDetails(tripId);
      Get.find<ParcelController>().getOngoingParcelList();
    } else {
      ApiChecker.checkApi(response);
    }

    isLoading = false;
    update();
    return response;
  }

  void showSafetyAlertTooltip() {
    justTheController.showTooltip();
  }
}

class ThumbnailPathModel {
  final String? path;

  ThumbnailPathModel(this.path);
}
