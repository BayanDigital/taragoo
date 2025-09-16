import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/styles.dart';

class ContactWithWidget extends StatelessWidget {
  final String title;
  final String subTitle;
  final String message;
  final String data;
  const ContactWithWidget({super.key, required this.title, required this.subTitle, required this.message, required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Get.width * 0.1),
      child: Column(children: [
        Text(
          title.tr,
          style: textSemiBold.copyWith(
            fontSize: Dimensions.fontSizeLarge,
            color: Theme.of(context).hintColor,
            fontWeight: FontWeight.bold
          ),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
          child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Text(subTitle.tr, style: textRegular.copyWith(
                color:Color(0xFF5D5A5A),
                fontSize: Dimensions.fontSizeSmall
            )),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),

            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const SizedBox(width: Dimensions.paddingSizeExtraSmall),

              Text(data,style: textMedium.copyWith(color: Theme.of(context).primaryColor, fontSize:Dimensions.fontSizeDefault,fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),

            Text(
              message.tr,style: textRegular.copyWith(
                color: Theme.of(context).hintColor,
                fontWeight: FontWeight.bold,
                fontSize: Dimensions.fontSizeSmall),
              textAlign: TextAlign.center,
            ),

          ]),
        ),

      ]),
    );
  }
}
