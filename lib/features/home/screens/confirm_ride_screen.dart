
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ride_sharing_user_app/common_widgets/button_widget.dart';
import 'package:ride_sharing_user_app/features/auth/controllers/auth_controller.dart';
import 'package:ride_sharing_user_app/features/location/controllers/location_controller.dart';
import 'package:ride_sharing_user_app/features/map/controllers/map_controller.dart';
import 'package:ride_sharing_user_app/features/map/screens/map_screen.dart';
import 'package:ride_sharing_user_app/features/payment/controllers/payment_controller.dart';
import 'package:ride_sharing_user_app/features/profile/controllers/profile_controller.dart';
import 'package:ride_sharing_user_app/features/ride/controllers/ride_controller.dart';

class ConfirmRideScreen extends StatefulWidget {
  const ConfirmRideScreen({super.key});

  @override
  State<ConfirmRideScreen> createState() => _ConfirmRideScreenState();
}

class _ConfirmRideScreenState extends State<ConfirmRideScreen> {
  bool _showDetails = false;
  bool _isSubmitting = false;

  static const Color _purple = Color(0xFF4935C9);
  static const Color _darkPurple = Color(0xFF211078);
  static const Color _pageColor = Color(0xFFF0EDFF);

  @override
  void initState() {
    super.initState();

    final rideController = Get.find<RideController>();
    final paymentController = Get.find<PaymentController>();
    final profile = Get.find<ProfileController>().profileModel;

    if (paymentController.paymentType == 'wallet' &&
        profile?.data?.wallet?.walletBalance != null &&
        (rideController.discountAmount.toDouble() > 0
            ? rideController.discountFare
            : rideController.estimatedFare) >
            profile!.data!.wallet!.walletBalance!) {
      paymentController.setPaymentType(0);
    }
  }

  String _getSelectedRideName(RideController controller) {
    switch (controller.selectedCategory) {
      case RideType.fast:
        return 'طلب رحلة سريعة';
      case RideType.shared:
        return 'طلب رحلة تشاركية';
      case RideType.rideRequest:
        return 'طلب رحلة';
    }
  }

  Future<void> _submitRide() async {
    if (_isSubmitting) return;

    setState(() => _isSubmitting = true);

    final rideController = Get.find<RideController>();
    final locationController = Get.find<LocationController>();

    try {
      final response = await rideController.submitRideRequest(
        rideController.noteController.text,
        false,
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        Get.find<AuthController>().saveFindingRideCreatedTime();
        rideController.updateRideCurrentState(RideState.findingRider);

        final mapController = Get.find<MapController>();
        mapController.initializeData();
        mapController.setOwnCurrentLocation(
          LatLng(
            locationController.fromAddress?.latitude ?? 0,
            locationController.fromAddress?.longitude ?? 0,
          ),
        );
        mapController.notifyMapController();

        Get.off(
              () => const MapScreen(
            fromScreen: MapScreenType.ride,
            isShowCurrentPosition: false,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  String _paymentTitle(String? paymentType) {
    if (paymentType == 'wallet') return 'المحفظة';
    if (paymentType == 'cash') return 'نقداً';
    if (paymentType == 'digital') return 'الدفع الإلكتروني';

    return 'نقداً';
  }

  IconData _paymentIcon(String? paymentType) {
    if (paymentType == 'wallet') {
      return Icons.account_balance_wallet_outlined;
    }

    if (paymentType == 'digital') {
      return Icons.credit_card;
    }

    return Icons.money;
  }

  void _showPaymentOptions() {
    final paymentController = Get.find<PaymentController>();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return GetBuilder<PaymentController>(
          builder: (controller) {
            return Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 45,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'اختار طريقة الدفع',
                      style: TextStyle(
                        color: _darkPurple,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _paymentOption(
                    title: 'نقداً',
                    subtitle: 'الدفع نقداً بعد انتهاء الرحلة',
                    icon: Icons.money,
                    value: 'cash',
                    index: 0,
                    selected: controller.paymentTypeIndex,
                    onTap: () {
                      paymentController.setPaymentType(0);
                      Navigator.pop(sheetContext);
                    },
                  ),
                  const SizedBox(height: 12),
                  _paymentOption(
                    title: 'الدفع الإلكتروني',
                    subtitle: 'الدفع باستخدام وسائل الدفع الإلكترونية',
                    icon: Icons.credit_card,
                    value: 'digital',
                    index: 1,
                    selected: controller.paymentTypeIndex,
                    onTap: () {
                      paymentController.setPaymentType(1);
                      Navigator.pop(sheetContext);
                    },
                  ),
                  const SizedBox(height: 12),
                  _paymentOption(
                    title: 'المحفظة',
                    subtitle: 'الدفع من رصيد المحفظة',
                    icon: Icons.account_balance_wallet_outlined,
                    value: 'wallet',
                    index: 2,
                    selected: controller.paymentTypeIndex,
                    onTap: () {
                      paymentController.setPaymentType(2);
                      Navigator.pop(sheetContext);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _paymentOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required String value,
    required int index,
    required int selected,
    required VoidCallback onTap,
  }) {
    final isSelected = selected == index;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isSelected
              ? _purple.withValues(alpha: 0.07)
              : const Color(0xFFF8F7FC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? _purple : const Color(0xFFEAE7F3),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: _purple,
              size: 27,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: _darkPurple,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: isSelected ? _purple : Colors.grey,
              size: 23,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RideController>(builder: (rideController) {
      return GetBuilder<LocationController>(builder: (locationController) {
        final from = locationController.fromAddress?.address ??
            locationController.pickupLocationController.text;

        final to = locationController.toAddress?.address ??
            locationController.destinationLocationController.text;

        final fare = rideController.discountAmount.toDouble() > 0
            ? rideController.discountFare
            : rideController.estimatedFare;

        return Directionality(
          textDirection: TextDirection.ltr,
          child: Scaffold(
            backgroundColor: _pageColor,
            body: SafeArea(
              child: Column(
                children: [
                  _buildHeader(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                      child: Column(
                        children: [
                          _buildRouteCard(from, to, rideController),
                          const SizedBox(height: 20),
                          _buildFareCard(rideController, fare),
                          const SizedBox(height: 20),
                          _buildPaymentCard(),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                    child: SizedBox(
                      width: double.infinity,
                      height: 64,
                      child: _isSubmitting
                          ? const Center(
                        child: SpinKitCircle(
                          color: _purple,
                          size: 38,
                        ),
                      )
                          : ButtonWidget(
                        buttonText:
                        _getSelectedRideName(rideController),
                        onPressed: _submitRide,
                        backgroundColor: _purple,
                        textColor: Colors.white,
                        radius: 28,
                        margin: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      });
    });
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 76,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Text(
            'تأكيد الرحلة',
            style: TextStyle(
              color: _darkPurple,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteCard(
      String from,
      String to,
      RideController rideController,
      ) {
    final locationController = Get.find<LocationController>();

    final secondPickup = locationController.secondPickupAddress?.address ??
        locationController.secondPickupLocationController.text;

    final isShared = rideController.selectedCategory == RideType.shared;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: _darkPurple.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          _routeRow(
            title: 'موقعي الحالي',
            address: from,
            icon: Icons.my_location,
            iconColor: _purple,
          ),

          if (isShared) ...[
            const Padding(
              padding: EdgeInsets.only(right: 10, left: 44),
              child: Divider(height: 22, color: Color(0xFFD8D5E5)),
            ),
            _routeRow(
              title: 'نقطة الالتقاء الثانية',
              address: secondPickup,
              icon: Icons.location_on_outlined,
              iconColor: Colors.orange,
            ),
          ],

          const Padding(
            padding: EdgeInsets.only(right: 10, left: 44),
            child: Divider(height: 22, color: Color(0xFFD8D5E5)),
          ),

          _routeRow(
            title: 'الوجهة',
            address: to,
            icon: Icons.location_on_outlined,
            iconColor: Colors.red,
          ),

          const Padding(
            padding: EdgeInsets.only(right: 44, left: 10),
            child: Divider(height: 22, color: Color(0xFFD8D5E5)),
          ),

          Row(
            children: [
              Material(
                color: const Color(0xFFF8F6FF),
                borderRadius: BorderRadius.circular(15),
                child: InkWell(
                  borderRadius: BorderRadius.circular(15),
                  onTap: () => setState(
                        () => _showDetails = !_showDetails,
                  ),
                  child: const SizedBox(
                    width: 48,
                    height: 48,
                    child: Icon(Icons.add, color: _purple, size: 25),
                  ),
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => setState(
                      () => _showDetails = !_showDetails,
                ),
                icon: Icon(
                  _showDetails
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: _purple,
                ),
                label: const Text(
                  'تفاصيل الرحلة',
                  style: TextStyle(
                    color: _purple,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          if (_showDetails) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'المسافة: ${rideController.fareList.isEmpty ? '—' : rideController.fareList[rideController.rideCategoryIndex].estimatedDistance ?? '—'}',
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: rideController.noteController,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                hintText: 'إضافة ملاحظة للسائق',
                filled: true,
                fillColor: const Color(0xFFF8F7FC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _routeRow({
    required String title,
    required String address,
    required IconData icon,
    required Color iconColor,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                title,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  color: _darkPurple,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                address.isEmpty ? 'لم يتم تحديد الموقع' : address,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  color: _purple,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Icon(icon, color: iconColor, size: 21),
      ],
    );
  }

  Widget _buildFareCard(RideController rideController, dynamic fare) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: _darkPurple.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$fare',
                        style: const TextStyle(
                          color: _purple,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const TextSpan(
                        text: ' ر.س',
                        style: TextStyle(
                          color: _purple,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: 5),
                const Text(
                  'شامل الضريبة',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'التكلفة التقديرية',
                style: TextStyle(
                  color: _purple,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'قد تختلف حسب الرحلة',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard() {
    return GetBuilder<PaymentController>(
      builder: (paymentController) {
        return InkWell(
          onTap: _showPaymentOptions,
          borderRadius: BorderRadius.circular(23),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 25,
              vertical: 27,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(23),
              boxShadow: [
                BoxShadow(
                  color: _darkPurple.withValues(alpha: 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  _paymentIcon(paymentController.paymentType),
                  color: _purple,
                  size: 34,
                ),
                const SizedBox(width: 9),
                Text(
                  _paymentTitle(paymentController.paymentType),
                  style: const TextStyle(
                    color: _purple,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                const Text(
                  'طريقة الدفع',
                  style: TextStyle(
                    color: _purple,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.keyboard_arrow_down,
                  color: _purple,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
