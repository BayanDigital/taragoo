import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/features/auth/controllers/auth_controller.dart';
import 'package:ride_sharing_user_app/features/auth/screens/sign_up_screen.dart';

import 'package:ride_sharing_user_app/helper/display_helper.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/styles.dart';
import 'package:ride_sharing_user_app/features/auth/screens/verification_screen.dart';
import 'package:ride_sharing_user_app/features/splash/controllers/config_controller.dart';
import 'package:ride_sharing_user_app/common_widgets/button_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/custom_text_field.dart';

import '../../../util/images.dart';

class OtpLoginScreen extends StatefulWidget {
  final bool fromSignIn;
  const OtpLoginScreen({super.key, this.fromSignIn = false});

  @override
  State<OtpLoginScreen> createState() => _OtpLoginScreenState();
}

class _OtpLoginScreenState extends State<OtpLoginScreen> {
  TextEditingController phoneController = TextEditingController();
  FocusNode phoneNode = FocusNode();

  @override
  void initState() {
    super.initState();

    Get.find<AuthController>().countryDialCode = '+966';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(

        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFFFFFF),
                Color(0xFFFFFFFF),
                Color(0xFFECE9FF),
              ],
            ),
          ), child: GetBuilder<AuthController>(builder: (authController){
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.only(left: Dimensions.paddingSize,right: Dimensions.paddingSize,top: 50),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Image.asset(
                      Images.logo,
                      width: 160,
                    ),
                  ),
                  Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
                    ]),


                  CustomTextField(
                    isCodePicker: true,
                    hintText: 'phone'.tr,
                    borderRadius: 28,
                    inputType: TextInputType.number,
                    countryDialCode: authController.countryDialCode,
                    prefixHeight: 70,
                    controller: phoneController,
                    focusNode: phoneNode,
                    inputAction: TextInputAction.done,
                    onCountryChanged: (CountryCode countryCode){
                      authController.countryDialCode = countryCode.dialCode!;
                      authController.setCountryCode(countryCode.dialCode!);
                    },
                    autoFocus: phoneController.text.isEmpty,
                  ),
                  const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                  authController.isOtpSending ?
                  Center(child: SpinKitCircle(color: Theme.of(context).primaryColor, size: 40.0)) :
                  ButtonWidget(
                    buttonText: 'send_otp'.tr,

                    onPressed: () {
                      String phone = phoneController.text.trim();

                      if(phone.isEmpty) {
                        showCustomSnackBar('enter_your_phone_number'.tr);
                        FocusScope.of(context).requestFocus(phoneNode);
                      }else if(!GetUtils.isPhoneNumber(authController.countryDialCode + phone)) {
                        showCustomSnackBar('phone_number_is_not_valid'.tr);
                      }else {
                       if(Get.find<ConfigController>().config?.isFirebaseOtpVerification ?? false){
                         authController.firebaseOtpSend(authController.countryDialCode + phone);
                       }else if(Get.find<ConfigController>().config?.isSmsGateway ?? false){
                         authController.sendOtp(authController.countryDialCode + phone).then((value) {
                           if(value.statusCode == 200) {
                             Get.to(() =>  VerificationScreen(
                               number: authController.countryDialCode + phone,
                               fromOtpLogin: widget.fromSignIn,
                             ));
                           }
                         });
                       }else{
                         showCustomSnackBar('sms_gateway_not_integrate'.tr);
                       }
                      }
                    },
                    radius: 28,
                  ),

                  Row(children: [
                      const Expanded(child: Divider(thickness: .125)),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall,vertical: 8),
                        child: Text('or'.tr ,style: textRegular.copyWith(color: Theme.of(context).hintColor)),
                      ),

                      const Expanded(child: Divider(thickness: .125)),
                    ]),

                  ButtonWidget(
                    showBorder: true,
                    borderWidth: 1,
                    transparent: true,
                    buttonText: 'log_in'.tr,
                    onPressed: () => Get.back(),
                    radius: 28,
                  ),
                  const SizedBox(height: Dimensions.paddingSizeDefault),

                  if(!(Get.find<ConfigController>().config?.externalSystem ?? false))
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('${'do_not_have_an_account'.tr} ',
                          style: textMedium.copyWith(
                            fontSize: Dimensions.fontSizeDefault,
                            color: Theme.of(context).hintColor,
                          ),
                        ),

                        TextButton(
                          onPressed: () {
                            Get.to(() => const SignUpScreen());
                          },
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(50,30),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,

                          ),
                          child: Text('sign_up'.tr, style: textMedium.copyWith(
                            color: Theme.of(context).primaryColor,
                            fontSize: Dimensions.fontSizeDefault,
                          )),
                        )
                      ],
                    ),

                  SizedBox(height: MediaQuery.of(context).size.height*0.1),

                ],
              ),
            ),
          );
        }),
      ),)
    );
  }
}
