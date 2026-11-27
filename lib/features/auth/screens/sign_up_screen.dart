import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:ride_sharing_user_app/features/auth/widgets/test_field_title.dart';
import 'package:ride_sharing_user_app/helper/display_helper.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/images.dart';
import 'package:ride_sharing_user_app/util/styles.dart';
import 'package:ride_sharing_user_app/features/auth/controllers/auth_controller.dart';
import 'package:ride_sharing_user_app/features/auth/domain/models/sign_up_body.dart';
import 'package:ride_sharing_user_app/features/splash/controllers/config_controller.dart';
import 'package:ride_sharing_user_app/common_widgets/button_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/custom_text_field.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {

  TextEditingController fNameController = TextEditingController();
  TextEditingController lNameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  TextEditingController referralCodeController = TextEditingController();

  FocusNode fNameNode = FocusNode();
  FocusNode lNameNode = FocusNode();
  FocusNode phoneNode = FocusNode();
  FocusNode confirmPasswordNode = FocusNode();
  FocusNode passwordNode = FocusNode();
  FocusNode referralNode = FocusNode();


  @override
  void initState() {
    super.initState();
    Get.find<AuthController>().countryDialCode = '+966';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(child: Scaffold(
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
        ), child:
      GetBuilder<AuthController>(builder: (authController){
        return Padding(
          padding: const EdgeInsets.only(left: Dimensions.paddingSize,right: Dimensions.paddingSize,bottom: 150),
          child: Center(child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        Images.logo,
                        width: 160,
                      ),
                      Spacer(),
              Material(
                color: Colors.white,
                elevation: 10,
                borderRadius:  BorderRadius.circular(10),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: InkWell(onTap:(){
                      Navigator.pop(context);
                    },child: Icon(Icons.arrow_forward_ios_outlined)),
                  ),
                ),
              )
                    ],
                  ),

                  Center(child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [


                  ])),





                  Padding(
                    padding: const EdgeInsets.only(bottom: 30.0,),
                    child: CustomTextField(
                      borderRadius: 28,
                      capitalization: TextCapitalization.words,
                      hintText: 'first_name'.tr,
                      inputType: TextInputType.name,
                      controller: fNameController,
                      focusNode: fNameNode,
                      nextFocus: lNameNode,
                      inputAction: TextInputAction.next,
                      prefixHeight: 70,
                      autoFocus: fNameController.text.isEmpty,
                    ),
                  ),

                  const SizedBox(width: 30),

                  CustomTextField(
                    borderRadius: 28,

                    capitalization: TextCapitalization.words,
                    hintText: 'last_name'.tr,
                    inputType: TextInputType.name,
                    controller: lNameController,
                    focusNode: lNameNode,
                    nextFocus: phoneNode,
                    inputAction: TextInputAction.next,
                    prefixHeight: 70,
                  ),

                  const SizedBox(height: Dimensions.paddingSizeLarge),

                  CustomTextField(
                    borderRadius: 28,
                    isCodePicker: true,
                    // prefixIcon: countryDialCode,
                    hintText: 'phone'.tr,
                    inputType: TextInputType.number,
                    countryDialCode: authController.countryDialCode,
                    controller: phoneController,
                    focusNode: phoneNode,
                    nextFocus: passwordNode,
                    inputAction: TextInputAction.next,
                    onCountryChanged: (CountryCode countryCode){
                      authController.countryDialCode = countryCode.dialCode!;
                      authController.setCountryCode(countryCode.dialCode!);
                      FocusScope.of(context).requestFocus(phoneNode);
                    },
                  ),
                  const SizedBox(height: Dimensions.paddingSizeLarge),

                  CustomTextField(
                    borderRadius: 28,
                    hintText: 'enter_password'.tr,
                    inputType: TextInputType.text,
                    isPassword: true,
                    controller: passwordController,
                    focusNode: passwordNode,
                    nextFocus: confirmPasswordNode,
                    inputAction: TextInputAction.next,
                    prefixHeight: 70,
                  ),
                  const SizedBox(height: Dimensions.paddingSizeLarge),


                  CustomTextField(
                    borderRadius: 28,
                    hintText: 'enter_confirm_password'.tr,
                    inputType: TextInputType.text,
                    controller: confirmPasswordController,
                    focusNode: confirmPasswordNode,
                    nextFocus: referralNode,
                    inputAction: TextInputAction.next,
                    prefixHeight: 70,
                    isPassword: true,
                  ),

                  if(Get.find<ConfigController>().config?.referralEarningStatus ?? false)...[
                    TextFieldTitle(title: 'refer_code'.tr),

                    CustomTextField(
                      borderRadius: 28,
                      hintText: 'refer_code'.tr,
                      inputType: TextInputType.text,
                      controller: referralCodeController,
                      focusNode: referralNode,
                      inputAction: TextInputAction.done,
                      prefixHeight: 70,
                    ),
                  ],

                  const SizedBox(height: Dimensions.paddingSizeDefault * 3),

                  authController.isLoading ?
                  Center(child: SpinKitCircle(color: Theme.of(context).primaryColor, size: 40.0)) :
                  ButtonWidget(
                    buttonText: 'submit'.tr,
                    radius: 28,
                    onPressed: () {
                      String fName = fNameController.text.trim();
                      String lName = lNameController.text.trim();
                      String phone = phoneController.text.trim();
                      String password = passwordController.text.trim();
                      String confirmPassword = confirmPasswordController.text.trim();

                      if(fName.isEmpty) {
                        showCustomSnackBar('first_name_is_required'.tr);
                        FocusScope.of(context).requestFocus(fNameNode);
                      }else if(lName.isEmpty) {
                        showCustomSnackBar('last_name_is_required'.tr);
                        FocusScope.of(context).requestFocus(lNameNode);
                      }else if(phone.isEmpty) {
                        showCustomSnackBar('phone_is_required'.tr);
                        FocusScope.of(context).requestFocus(phoneNode);
                      }else if(!PhoneNumber.parse(authController.countryDialCode + phone).isValid(type: PhoneNumberType.mobile)) {
                        showCustomSnackBar('phone_number_is_not_valid'.tr);
                        FocusScope.of(context).requestFocus(phoneNode);
                      }else if(password.isEmpty) {
                        showCustomSnackBar('password_is_required'.tr);
                        FocusScope.of(context).requestFocus(passwordNode);
                      }else if(password.length < 8) {
                        showCustomSnackBar('minimum_password_length_is_8'.tr);
                        FocusScope.of(context).requestFocus(passwordNode);
                      }else if(confirmPassword.isEmpty) {
                        showCustomSnackBar('confirm_password_is_required'.tr);
                        FocusScope.of(context).requestFocus(confirmPasswordNode);
                      }else if(password != confirmPassword) {
                        showCustomSnackBar('password_is_mismatch'.tr);
                        FocusScope.of(context).requestFocus(confirmPasswordNode);
                      } else{
                        authController.register(SignUpBody(
                          fName: fName,
                          lName: lName,
                          phone: authController.countryDialCode + phone,
                          password: password,
                          confirmPassword: confirmPassword,
                          referralCode: referralCodeController.text.trim()
                        ));
                      }
                    },
                  ),
                  const SizedBox(height: Dimensions.paddingSizeDefault),

                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(
                        '${'already_have_an_account?'.tr} ',
                          style: textRegular.copyWith(fontSize: Dimensions.fontSizeDefault,
                              color: Theme.of(context).hintColor,
                          ),
                      ),

                      TextButton(
                          onPressed: () =>  Get.back(),
                          style: TextButton.styleFrom(
                              padding: EdgeInsets.zero, minimumSize: const Size(50,30),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text('log_in'.tr, style: textRegular.copyWith(
                            fontSize: Dimensions.fontSizeDefault,
                              decoration: TextDecoration.underline, color: Theme.of(context).primaryColor,
                          )),
                      ),
                  ]),
                  const SizedBox(height: Dimensions.paddingSizeDefault),
                ],
              ),
            )),
        );
      }),
    )));
  }
}
