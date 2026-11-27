
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/common_widgets/app_bar_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/body_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/paginated_list_widget.dart';
import 'package:ride_sharing_user_app/features/coupon/controllers/coupon_controller.dart';
import 'package:ride_sharing_user_app/features/coupon/widget/offer_coupon_card_widget.dart';
import 'package:ride_sharing_user_app/features/drawer/drawer.dart';
import 'package:ride_sharing_user_app/features/my_offer/widgets/no_coupon_widget.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';

import '../../set_destination/screens/set_destination_screen.dart';

class MyOfferScreen extends StatefulWidget {
  final bool fromDashboard;

  const MyOfferScreen({
    super.key,
    this.fromDashboard = false,
  });

  @override
  State<MyOfferScreen> createState() => _MyOfferScreenState();
}

class _MyOfferScreenState extends State<MyOfferScreen> {
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    if (Get.find<CouponController>().couponModel == null) {
      Get.find<CouponController>().getCouponList(1, isUpdate: false);
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (res, val) {
          _onPopScopePress(res);
        },
        child: Scaffold(
          drawer: AppDrawer(),
          body: BodyWidget(
            appBar: AppBarWidget(
              title: 'coupons'.tr,
              showBackButton: false,
            ),
            body: GetBuilder<CouponController>(
              builder: (couponController) {
                final couponData = couponController.couponModel?.data;

                if (couponController.couponModel == null) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (couponData == null || couponData.isEmpty) {
                  return NoCouponWidget(
                    title: 'no_coupon_available'.tr,
                    description: 'sorry_there_is_no_coupon'.tr,
                  );
                }

                return SingleChildScrollView(
                  controller: scrollController,
                  child: PaginatedListWidget(
                    scrollController: scrollController,
                    onPaginate: (int? offset) async {
                      if (offset != null) {
                        await couponController.getCouponList(offset);
                      }
                    },
                    totalSize: couponController.couponModel?.totalSize,
                    offset: int.tryParse(
                      couponController.couponModel!.offset.toString(),
                    ) ??
                        1,
                    itemView: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(
                        top: Dimensions.paddingSizeDefault,
                        bottom: Dimensions.paddingSizeDefault,
                      ),
                      itemCount: couponData.length,
                      itemBuilder: (context, index) {
                        return OfferCouponCardWidget(
                          fromCouponScree: true,
                          coupon: couponData[index],
                          index: index,
                        );
                      },
                      separatorBuilder: (context, index) {
                        return const SizedBox(
                          height: Dimensions.paddingSizeDefault,
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _onPopScopePress(bool res) {
    if (widget.fromDashboard) {
      if (!res) Get.back();
    } else {
      if (!res) {
        if (Navigator.canPop(context)) {
          Get.back();
        } else {
          Get.offAll(() => const SetDestinationScreenn());
        }
      }
    }
  }
}
