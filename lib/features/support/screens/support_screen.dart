import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/features/support/controllers/help_support_controller.dart';
import 'package:ride_sharing_user_app/features/support/widgets/contact_us_view.dart';

import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/features/splash/controllers/config_controller.dart';
import 'package:ride_sharing_user_app/common_widgets/app_bar_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/body_widget.dart';

import '../../drawer/drawer.dart';
import '../../home/screens/home_screen.dart';
import '../../set_destination/screens/set_destination_screen.dart';

class HelpAndSupportScreen extends StatefulWidget {
  const HelpAndSupportScreen({super.key});

  @override
  State<HelpAndSupportScreen> createState() => _HelpAndSupportScreenState();
}

class _HelpAndSupportScreenState extends State<HelpAndSupportScreen> {
  late TabController tabController;
  late int currentPage;
  String data = '';

  @override
  void initState() {
    Get.find<HelpSupportController>().updateCurrentTabIndex(0);
    super.initState();
    data = '${Get.find<ConfigController>().config!.termsAndConditions?.shortDescription ?? ''}'
        '\n${Get.find<ConfigController>().config!.termsAndConditions?.longDescription ?? ''}';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (res,val){
            if(Get.find<HelpSupportController>().currentTabIndex == 1){
              Get.find<HelpSupportController>().updateCurrentTabIndex(0,isUpdate: true);
            }else{
              if(!res){
                if(Navigator.canPop(context)){
                  Get.back();
                }else{
                  Get.offAll(()=> const SetDestinationScreenn());
                }
              }
            }
          },
        child: Scaffold(
            drawer:AppDrawer(),
            resizeToAvoidBottomInset: false,
          body:GetBuilder<HelpSupportController>(builder: (supportController){
            return Stack(children: [
              BodyWidget(
                  appBar: AppBarWidget(
                      title: 'do_you_need_help'.tr,centerTitle: true,showBackButton: false,

                  ),
                  body: Column(children: [
                    const SizedBox(height: Dimensions.paddingSizeSignUp),

                    Expanded(
                     child:   const ContactUsView()

                    ),
                  ]),
              ),


            ]);
          })
        ),
      ),
    );
  }
}
