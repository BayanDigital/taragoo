import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';

import 'package:ride_sharing_user_app/helper/display_helper.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/images.dart';
import 'package:ride_sharing_user_app/features/auth/controllers/auth_controller.dart';
import 'package:ride_sharing_user_app/common_widgets/app_bar_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/body_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/button_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/custom_text_field.dart';


class ResetPasswordScreen extends StatefulWidget {
  final bool fromChangePassword;
  final String phoneNumber;
  const ResetPasswordScreen({super.key,  this.fromChangePassword = false, required this.phoneNumber});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final TextEditingController oldPasswordController = TextEditingController();

  final FocusNode passwordFocusNode = FocusNode();
  final FocusNode confirmPasswordFocusNode = FocusNode();
  final FocusNode oldPasswordFocus = FocusNode();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        body:  Container(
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
          ), child:BodyWidget(appBar: AppBarWidget(title: '',
          showBackButton: true, centerTitle: true,

        ),
          body: SingleChildScrollView(
            child: GetBuilder<AuthController>(builder: (authController){
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.center,mainAxisAlignment: MainAxisAlignment.center, children: [
                    const SizedBox(height: Dimensions.iconSizeOnline),

                    Image.asset("assets/image/reset.png"),
                    CustomTextField(
                      borderRadius: 10,
                      hintText: 'enter_new_password'.tr,
                      inputType: TextInputType.text,
                      prefixIcon: Icons.lock_outline_sharp,
                      isPassword: true,
                      controller: passwordController,
                      focusNode: passwordFocusNode,
                      nextFocus: confirmPasswordFocusNode,
                      inputAction: TextInputAction.next,
                    ),
                    SizedBox(height: 30,),
                    CustomTextField(
                      borderRadius: 10,
                      hintText: 'confirm_password'.tr,
                      inputType: TextInputType.text,
                      prefixIcon: Icons.lock_outline_sharp,
                      controller: confirmPasswordController,
                      focusNode: confirmPasswordFocusNode,
                      inputAction: TextInputAction.done,
                      isPassword: true,
                    ),
                    const SizedBox(height: Dimensions.paddingSizeDefault * 3),

                    authController.isLoading ? Center(child: SpinKitCircle(color: Theme.of(context).primaryColor, size: 40.0,)) : ButtonWidget(

                      buttonText: widget.fromChangePassword? 'update'.tr : 'save'.tr,

                      onPressed: () {
                        String oldPassword = oldPasswordController.text;
                        String password = passwordController.text;
                        String confirmPassword = confirmPasswordController.text;

                        if(password.isEmpty) {
                          showCustomSnackBar('password_is_required'.tr);
                        }else if(password.length < 6) {
                          showCustomSnackBar('minimum_password_length_is_8'.tr);
                        }else if(confirmPassword.isEmpty) {
                          showCustomSnackBar('confirm_password_is_required'.tr);
                        }else if(password != confirmPassword) {
                          showCustomSnackBar('password_is_mismatch'.tr);
                        }else if(oldPassword.isEmpty && widget.fromChangePassword) {
                          showCustomSnackBar('previous_password_is_required'.tr);
                        }else {
                          if(widget.fromChangePassword) {
                            authController.changePassword(oldPassword, password);
                          }else{
                            authController.resetPassword(widget.phoneNumber, password);
                          }
                        }
                      },
                      radius: 10,
                    )
                             ] )
                ),
              );
            }),
          ),

        ),
      ),
    ));
  }
}
