
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/features/wallet/widget/point_to_wallet_money_widget.dart';
import 'package:ride_sharing_user_app/helper/display_helper.dart';
import 'package:ride_sharing_user_app/helper/price_converter.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/images.dart';
import 'package:ride_sharing_user_app/features/profile/controllers/profile_controller.dart';
import 'package:ride_sharing_user_app/features/splash/controllers/config_controller.dart';
import 'package:ride_sharing_user_app/features/wallet/controllers/wallet_controller.dart';

class WalletMoneyAmountWidget extends StatelessWidget {
  final bool walletMoney;

  const WalletMoneyAmountWidget({
    super.key,
    this.walletMoney = false,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WalletController>(
      builder: (walletController) {
        return GetBuilder<ProfileController>(
          initState: (context) {
            Get.find<ProfileController>().getProfileInfo();
          },
          builder: (profileController) {
            final balance = profileController
                .profileModel?.data?.wallet?.walletBalance ??
                0;

            return InkWell(
              onTap: () {
                if (!walletMoney) {
                  if (Get.find<ConfigController>()
                      .config?.conversionStatus ??
                      false) {
                    showDialog(
                      barrierDismissible: false,
                      context: context,
                      builder: (_) =>
                      const PointToWalletMoneyWidget(),
                    );
                  } else {
                    showCustomSnackBar(
                      'point_conversion_is_currently_unavailable'.tr,
                    );
                  }
                }
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 130,
                width: double.infinity,
                margin: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF211080),
                      Color(0xFF4023A5),
                      Color(0xFF38209B),
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      left: -5,
                      bottom: -8,
                      child: Image.asset(
                        walletMoney
                            ? Images.walletMoney
                            : Images.loyaltyPoint,
                        height: 125,
                        width: 180,
                        fit: BoxFit.contain,
                      ),
                    ),

                    Positioned(
                      right: 18,
                      top: 0,
                      bottom: 0,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            walletMoney
                                ? 'الرصيد الحالي'
                                : 'your_points'.tr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            walletMoney
                                ? PriceConverter.convertPrice(balance)
                                : (profileController.profileModel?.data
                                ?.loyaltyPoints ??
                                '0')
                                .toString(),
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          if (!walletMoney) ...[
                            const SizedBox(height: 5),
                            const Text(
                              'تحويل النقاط إلى رصيد',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
