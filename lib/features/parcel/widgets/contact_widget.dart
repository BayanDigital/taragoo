import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/localization/localization_controller.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/images.dart';
import 'package:ride_sharing_user_app/features/message/controllers/message_controller.dart';
import 'package:ride_sharing_user_app/features/ride/controllers/ride_controller.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactWidget extends StatelessWidget {
  final String driverId;
   const ContactWidget({super.key, required this.driverId});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RideController>(
      builder: (rideController) {
        return  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [

          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  spreadRadius: 2,
                  offset: const Offset(0, 4),
                ),
              ],
            ),

            child: Center(
              child: InkWell(onTap: () => Get.find<MessageController>().createChannel(driverId,  Get.find<RideController>().tripDetails?.id),
                  child: Padding(padding: Get.find<LocalizationController>().isLtr? const EdgeInsets.all(7) :
                  const EdgeInsets.all(7),
                    child: SizedBox(width: Dimensions.iconSizeMedium, child: Image.asset(Images.customerMessage,color: Theme.of(context).primaryColor,)))),
            ),
          ),
        SizedBox(width: 20,),
        Container(
        decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(child:
          InkWell(onTap: () async  =>  await _launchUrl("tel:${Get.find<RideController>().tripDetails!.driver!.phone}"),
            child: Padding(padding: Get.find<LocalizationController>().isLtr? const EdgeInsets.all(7) :
                const EdgeInsets.all(7),
              child: SizedBox(width: Dimensions.iconSizeMedium, child: Image.asset(Images.customerCall,color: Theme.of(context).primaryColor,)))),
        ))
        ],);
      }
    );
  }

  Future<void> _launchUrl(String url) async {
    if (!await launchUrl(Uri.parse(url))) {
      throw 'Could not launch $url';
    }
  }
}
