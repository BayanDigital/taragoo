import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/features/auth/screens/otp_log_in_screen.dart';
import 'package:ride_sharing_user_app/features/auth/screens/forgot_password_screen.dart';
import 'package:ride_sharing_user_app/helper/display_helper.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/images.dart';
import 'package:ride_sharing_user_app/util/styles.dart';
import 'package:ride_sharing_user_app/features/auth/controllers/auth_controller.dart';
import 'package:ride_sharing_user_app/features/auth/screens/sign_up_screen.dart';
import 'package:ride_sharing_user_app/features/splash/controllers/config_controller.dart';
import 'package:ride_sharing_user_app/common_widgets/button_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/custom_text_field.dart';
import 'package:url_launcher/url_launcher.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  TextEditingController passwordController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  FocusNode phoneNode = FocusNode();
  FocusNode passwordNode = FocusNode();



  @override
  void initState() {
    super.initState();

    if(Get.find<AuthController>().getUserNumber(false).isNotEmpty) {
      phoneController.text =  Get.find<AuthController>().getUserNumber(false);
    }
    passwordController.text = Get.find<AuthController>().getUserPassword(false);

    if(passwordController.text.isNotEmpty) {
      Get.find<AuthController>().setRememberMe();
    }

    Get.find<AuthController>().countryDialCode = '+966';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(child: Scaffold(
      body: GetBuilder<AuthController>(builder: (authController) {
        return Center(child: SingleChildScrollView(child: Padding(
          padding: const EdgeInsets.only(top:Dimensions.topSpace,left: Dimensions.paddingSizeLarge,right: Dimensions.paddingSizeLarge),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Column(children: [


              Center(
                child: Text('${'welcome_to'.tr} ',textAlign: TextAlign.center,
                  style: textBold.copyWith(color: Theme.of(context).primaryColor,fontSize: Dimensions.fontSizeOverLarge,fontWeight: FontWeight.w800),
                ),
              ),
            ]),
            const SizedBox(height: Dimensions.paddingSizeSmall),

            Center(
              child: Text(
                'log_in_message'.tr,textAlign: TextAlign.center,
                style: textMedium.copyWith(color: Theme.of(context).hintColor,fontSize: Dimensions.fontSizeLarge),
                maxLines: 2,
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),

            CustomTextField(
              isCodePicker: true,
              hintText: 'phone'.tr,
              inputType: TextInputType.phone,
              borderRadius: 10,
              countryDialCode:   authController.countryDialCode,
              prefixHeight: 70,
              controller: phoneController,
              focusNode: phoneNode,
              nextFocus: passwordNode,
              inputAction: TextInputAction.next,
              onCountryChanged: (CountryCode countryCode) {
                authController.countryDialCode = countryCode.dialCode!;
                authController.setCountryCode(countryCode.dialCode!);
                FocusScope.of(context).requestFocus(phoneNode);
              },
              autoFocus: phoneController.text.isEmpty,
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            CustomTextField(

              borderRadius: 10,
              hintText: 'enter_password'.tr,
              inputType: TextInputType.text,
              prefixIcon: Images.lock,
              prefixHeight: 70,
              inputAction: TextInputAction.done,
              isPassword: true,
              controller: passwordController,
              focusNode: passwordNode,
            ),

            Row(children: [
              Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                child: InkWell(
                  onTap: () => authController.toggleRememberMe(),
                  child: Row(children: [
                    SizedBox(width: 20.0, child: Checkbox(
                      checkColor: Theme.of(context).primaryColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      activeColor: Theme.of(context).primaryColor.withValues(alpha:.125),
                      value: authController.isActiveRememberMe,
                      onChanged: (bool? isChecked) => authController.toggleRememberMe(),
                    )),
                    const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                    Text(
                      'remember'.tr,
                      style: textRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
                    ),
                  ]),
                ),
              ),

              const Spacer(),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Get.to(() => const ForgotPasswordScreen());
                  },
                  child: Text('forgot_password?'.tr, style: textRegular.copyWith(
                    fontSize: Dimensions.fontSizeDefault, color: Color(0XFF9C9A9A),fontWeight: FontWeight.w900
                  )),
                ),
              ),
            ]),

            authController.isLoading ?
            Center(child: SpinKitCircle(color: Theme.of(context).primaryColor, size: 40.0)) :
            ButtonWidget(
              buttonText: 'log_in'.tr,
              radius: 10,

              onPressed: () {
                String phone = phoneController.text.trim();
                String password = passwordController.text.trim();

                if(phone.isEmpty){
                  showCustomSnackBar('phone_number_is_required'.tr);
                  FocusScope.of(context).requestFocus(phoneNode);
                }else if(!GetUtils.isPhoneNumber(authController.countryDialCode + phone)) {
                  showCustomSnackBar('phone_number_is_not_valid'.tr);
                  FocusScope.of(context).requestFocus(phoneNode);
                }else if(password.isEmpty) {
                  showCustomSnackBar('password_is_required'.tr);
                  FocusScope.of(context).requestFocus(passwordNode);
                }else if(password.length < 8) {
                  showCustomSnackBar('minimum_password_length_is_8'.tr);
                }else {
                  authController.login(authController.countryDialCode, phone, password);
                }
              },
            ),

            Row(children: [
              const Expanded(child: Divider(thickness: .125)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall,vertical: 8),
                child: Text('or'.tr ,style: textRegular.copyWith(color: Theme.of(context).hintColor),),
              ),
              const Expanded(child: Divider(thickness: .125,)),
            ]),

            ButtonWidget(
              showBorder: true,
              borderWidth: 1,
              transparent: true,
              buttonText: 'otp_login'.tr,
              onPressed: () => Get.to(() => const OtpLoginScreen(fromSignIn: true)),
              radius: 10,
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            if(!(Get.find<ConfigController>().config?.externalSystem ?? false))...[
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
                      decoration: TextDecoration.underline,
                      color: Theme.of(context).primaryColor,
                      fontSize: Dimensions.fontSizeDefault,
                    )),
                  )
                ],
              ),
              SizedBox(height: MediaQuery.of(context).size.height*0.1),
            ],

          ]),
        )));
      }),
      bottomNavigationBar: GetBuilder<AuthController>(builder: (authController){
        return ((Get.find<ConfigController>().config?.externalSystem ?? false) && authController.showNavigationBar) ?
        Container(
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          decoration: BoxDecoration(
              color: Theme.of(Get.context!).textTheme.titleMedium!.color!
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                child: Icon(Icons.info,size: 20,color: Theme.of(context).cardColor),
              ),

              const SizedBox(width: Dimensions.paddingSizeSmall),

              Expanded(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('this_is_not_an_independent_app'.tr,style: textRegular.copyWith(color: Theme.of(context).cardColor)),
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                  RichText(text: TextSpan(
                      text: 'this_app_is_connected_with_6ammart'.tr,
                      style: textRegular.copyWith(color: Theme.of(context).cardColor.withValues(alpha:0.7),fontSize: Dimensions.fontSizeExtraSmall),
                      children: [
                        TextSpan(
                            text: ' ${'click_here_to_sigh_up'.tr}',
                            style: textRegular.copyWith(color: Theme.of(context).colorScheme.surfaceContainer,fontSize: Dimensions.fontSizeExtraSmall,decoration: TextDecoration.underline),
                            recognizer: TapGestureRecognizer()..onTap = () async{
                              navigateToMart('sixammart://open?country_code=&phone=signUp&password=}');
                            }
                        ),
                        TextSpan(
                            text: '  ${'or'.tr}  ',
                            style: textRegular.copyWith(color: Theme.of(context).cardColor,fontSize: Dimensions.fontSizeExtraSmall)
                        ),
                        TextSpan(
                            text: 'download_mart'.tr,
                            style: textRegular.copyWith(color: Theme.of(context).colorScheme.surfaceContainer,fontSize: Dimensions.fontSizeExtraSmall,decoration: TextDecoration.underline),
                            recognizer: TapGestureRecognizer()..onTap = () async{
                              if(GetPlatform.isAndroid && Get.find<ConfigController>().config?.martPlayStoreUrl != null){
                                navigateToMart(Get.find<ConfigController>().config!.martPlayStoreUrl!);
                              }else if(GetPlatform.isIOS && Get.find<ConfigController>().config?.martAppStoreUrl != null){
                                navigateToMart(Get.find<ConfigController>().config!.martAppStoreUrl!);
                              }else{
                                showCustomSnackBar('contact_with_support'.tr);
                              }
                            }
                        )
                      ]
                  ))
                ])),

                InkWell(
                  onTap: ()=> authController.toggleNavigationBar(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
                    child: Icon(Icons.clear,color: Theme.of(context).cardColor),
                  ),
                )
              ])),
            ]),
          ]),
        ) :
        const SizedBox();
      }),
    ));
  }

  void navigateToMart(String url) async{
    if(GetPlatform.isAndroid){
      try{
        await launchUrl(Uri.parse(url));
      }catch(exception){
        navigateToStores(url);
      }
    }else if(GetPlatform.isIOS){
      if(await launchUrl(Uri.parse(url))){}else{
        navigateToStores(url);
      }
    }
  }
  void navigateToStores(String url) async{
    if(GetPlatform.isAndroid && Get.find<ConfigController>().config?.martPlayStoreUrl != null){
      await launchUrl(Uri.parse(Get.find<ConfigController>().config!.martPlayStoreUrl!));
    }else if(GetPlatform.isIOS && Get.find<ConfigController>().config?.martAppStoreUrl != null){
      await launchUrl(Uri.parse(Get.find<ConfigController>().config!.martAppStoreUrl!));
    }else{
      showCustomSnackBar('contact_with_support'.tr);
    }
  }
}
