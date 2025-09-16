import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../common_widgets/confirmation_dialog_widget.dart';
import '../../common_widgets/image_widget.dart';
import '../../util/app_constants.dart';
import '../../util/dimensions.dart';
import '../../util/images.dart';
import '../../util/styles.dart';
import '../address/screens/my_address.dart';
import '../auth/controllers/auth_controller.dart';
import '../message/screens/message_list.dart';
import '../my_level/screens/my_level_screen.dart';
import '../my_offer/screens/my_offer_screen.dart';
import '../notification/screens/notification_screen.dart';
import '../profile/controllers/profile_controller.dart';
import '../profile/screens/edit_profile_screen.dart';
import '../profile/widgets/profile_item.dart';
import '../refer_and_earn/screens/refer_and_earn_screen.dart';
import '../safety_setup/screens/safety_setup_screen.dart';
import '../set_destination/screens/set_destination_screen.dart';
import '../settings/domain/html_enum_types.dart';
import '../settings/screens/policy_screen.dart';
import '../settings/screens/setting_screen.dart';
import '../splash/controllers/config_controller.dart';
import '../support/screens/support_screen.dart';
import '../trip/screens/trip_screen.dart';
import '../wallet/screens/wallet_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
      child:GetBuilder<ProfileController>(builder: (profileController) {
        return ListView(
          padding: EdgeInsets.zero,
          children: [

            Stack(clipBehavior: Clip.none, children: [
              Container(height: 175, width: Get.width,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(
                    Dimensions.radiusExtraLarge),

                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 80.0,right: 20,left: 20),
                  child: Column(                            crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Padding(padding: const EdgeInsets.symmetric(
                            horizontal:0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(50),
                              child: ImageWidget(height: 70,
                                width: 70,
                                image: profileController.profileModel?.data
                                    ?.profileImage != null ?
                                '${Get
                                    .find<ConfigController>()
                                    .config!
                                    .imageBaseUrl!
                                    .profileImage}/'
                                    '${profileController.profileModel?.data
                                    ?.profileImage ?? ''}' :
                                '',
                                placeholder: Images.personPlaceholder,
                                fit: BoxFit.cover,
                              ),
                            ),




                          ]),
                        ),
                  /*
                        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildColumnItem('total_ride',
                                '${profileController.profileModel?.data
                                    ?.totalRideCount ?? 0}',
                                context,
                              ),

                              Container(width: 1, height: 40, color: Theme
                                  .of(context)
                                  .primaryColor),

                              _buildColumnItem('total_point',
                                '${profileController.profileModel?.data
                                    ?.loyaltyPoints ?? 0}',
                                context,
                              ),
                            ]),
                        */
                      ]),
                ),
              ),

              Positioned(
                bottom: 20,
                  child: Align(alignment: Alignment.topRight, child: InkWell(
                    onTap: () => Get.to(() => const EditProfileScreen()),
                    child: Padding(
                      padding: const EdgeInsets.all(
                          Dimensions.paddingSizeDefault),
                      child: SizedBox(
                          width: 18, child: Image.asset(Images.editIcon,color: Theme.of(context).primaryColor,)),
                    ),
                  )))

            ]),
            Padding(
              padding: const EdgeInsets.only(right: 18.0,left: 18),
              child: SizedBox(width: Get.width * 0.5,
                child: Text(profileController.customerName(),
                  style: textBold.copyWith(
                      fontSize: Dimensions.fontSizeExtraLarge,
                      color: Theme
                          .of(context)
                          .primaryColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            ProfileMenuItem(title: 'homes', icon: Images.home,
              onTap: () => Get.to(() => const SetDestinationScreenn()),
            ),
            ProfileMenuItem(
              title: 'notifications', icon: Images.notification,
              onTap: () => Get.to(() => const NotificationScreen()),
            ),
            ProfileMenuItem(title: 'profile', icon: Images.profile,
              onTap: () => Get.to(() => const EditProfileScreen()),
            ),

            ProfileMenuItem(title: 'saveAddress', icon: Images.locationIcon,
              onTap: () => Get.to(() => const MyAddressScreen()),
            ),

            ProfileMenuItem(title: 'message', icon: Images.profileMessage,
              onTap: () => Get.to(() => const MessageListScreen()),
            ),

            ProfileMenuItem(title: 'my_wallet', icon: Images.profileMyWallet,
              onTap: () => Get.to(() => const WalletScreen()),
            ),

            ProfileMenuItem(title: 'my_offer', icon: Images.paymentAndVoucher,
              onTap: () => Get.to(() => MyOfferScreen()),
            ),

            ProfileMenuItem(title: 'my_trips', icon: Images.tripIcon,
              onTap: () => Get.to(() => const TripScreen(fromProfile: true)),
            ),

            ProfileMenuItem(title: 'safety', icon: Images.safe,
              onTap: () => Get.to(() => const SafetySetupScreen()),
            ),

            if((Get
                .find<ConfigController>()
                .config
                ?.referralEarningStatus ?? false) ||
                ((Get
                    .find<ProfileController>()
                    .profileModel
                    ?.data
                    ?.wallet
                    ?.referralEarn ?? 0) > 0))
              ProfileMenuItem(
                title: 'refer_and_earn', icon: Images.referralIcon1,
                onTap: () => Get.to(() => const ReferAndEarnScreen()),
              ),

            if(Get
                .find<ConfigController>()
                .config
                ?.levelStatus ?? false)
              ProfileMenuItem(title: 'my_level', icon: Images.myLevelIcon,
                onTap: () => Get.to(() => const MyLevelScreen()),
              ),

            ProfileMenuItem(
              title: 'help_support', icon: Images.profileHelpSupport,
              onTap: () => Get.to(() => const HelpAndSupportScreen()),
            ),

            ProfileMenuItem(title: 'settings', icon: Images.profileSetting,
              onTap: () => Get.to(() => const SettingScreen()),
            ),

            ProfileMenuItem(
              title: 'privacy_policy', icon: Images.privacyPolicyIcon,
              onTap: () =>
                  Get.to(() =>
                      PolicyScreen(htmlType: HtmlType.privacyPolicy,
                        image: Get
                            .find<ConfigController>()
                            .config
                            ?.privacyPolicy
                            ?.image ?? '',
                      )),
            ),

            ProfileMenuItem(
              title: 'refund_policy', icon: Images.money,
              onTap: () =>
                  Get.to(() =>
                      PolicyScreen(htmlType: HtmlType.refundPolicy,
                        image: Get
                            .find<ConfigController>()
                            .config
                            ?.refundPolicy
                            ?.image ?? '',
                      )),
            ),

            ProfileMenuItem(
              title: 'terms_and_condition', icon: Images.termsAndCondition,
              onTap: () =>
                  Get.to(() =>
                      PolicyScreen(htmlType: HtmlType.termsAndConditions,
                        image: Get
                            .find<ConfigController>()
                            .config
                            ?.termsAndConditions
                            ?.image ?? '',
                      )),
            ),

            ProfileMenuItem(title: 'legal', icon: Images.privacyPolicy,
              onTap: () =>
                  Get.to(() =>
                      PolicyScreen(htmlType: HtmlType.legal,
                        image: Get
                            .find<ConfigController>()
                            .config
                            ?.legal
                            ?.image ?? '',
                      )),
            ),

            ProfileMenuItem(title: 'logout', icon: Images.profileLogout,
              color: Colors.red,
              onTap: () {
                showDialog(context: context, builder: (_) {
                  return GetBuilder<AuthController>(builder: (authController) {
                    return ConfirmationDialogWidget(
                      icon: Images.profileLogout,
                      isLoading: authController.isLoading,
                      description: 'do_you_want_to_log_out_this_account'.tr,
                      onYesPressed: () {
                        Get.find<AuthController>().logOut();
                      },
                    );
                  });
                });
              },
            ),

            ProfileMenuItem(title: 'permanently_delete_account'.tr,
              color: Colors.red,
              icon: Images.deleteAccountIcon,
              divider: false,
              onTap: () {
                showDialog(context: context, builder: (_) {
                  return GetBuilder<AuthController>(builder: (authController) {
                    return ConfirmationDialogWidget2(
                      icon: Images.profileLogout,
                      isLogOut: true,
                      isLoading: authController.isLoading,
                      description: 'are_you_sure_permanent_delete_smg'.tr,
                      onYesPressed: () {
                        Get.find<AuthController>().permanentlyDelete();
                      },
                    );
                  });
                });
              },
            ),
          ],
        );
      })
        );

  }
          Column _buildColumnItem(String title,String value,BuildContext context) {
    return Column(children: [
    Text(value,style: textBold.copyWith(color: Theme.of(context).primaryColor,
    fontSize: Dimensions.fontSizeExtraLarge,
    )),

    const SizedBox(height: Dimensions.paddingSizeExtraSmall),
    Text(title.tr,style: textMedium.copyWith(fontSize: Dimensions.fontSizeSmall,color: Theme.of(context).textTheme.bodyMedium!.color!.withValues(alpha:0.8))),
    ]);
    }
}
