import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/features/parcel/widgets/contact_widget.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/styles.dart';
import 'package:ride_sharing_user_app/features/ride/controllers/ride_controller.dart';
import 'package:ride_sharing_user_app/features/splash/controllers/config_controller.dart';
import 'package:ride_sharing_user_app/common_widgets/image_widget.dart';

class ActivityScreenRiderDetails extends StatelessWidget {
  const ActivityScreenRiderDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RideController>(builder: (rideController) {
      String ratting = rideController.tripDetails?.driverAvgRating != null ?
      double.parse(rideController.tripDetails!.driverAvgRating!).toStringAsFixed(1) : "0";

      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal:Dimensions.paddingSizeSmall),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [

            ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: ImageWidget(height: 50, width: 50,
                image: rideController.tripDetails?.driver != null ? '${Get.find<ConfigController>().config!.imageBaseUrl!.profileImageDriver}'
                    '/${rideController.tripDetails!.driver!.profileImage}' : '',
              ),
            ),
            const SizedBox(width: Dimensions.paddingSizeSmall),

            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              rideController.tripDetails?.driver != null ?
              SizedBox(width: 100,
                child: Text(
                  '${rideController.tripDetails!.driver!.firstName!} ${rideController.tripDetails!.driver!.lastName!}',
                  style: textMedium.copyWith(fontSize: 16,color: Colors.white,fontWeight: FontWeight.w800),
                  overflow: TextOverflow.ellipsis,
                ),
              ) :
              const SizedBox(),
              const SizedBox(height: 10),
              Text.rich(overflow: TextOverflow.ellipsis, TextSpan(
                style: textRegular.copyWith(fontSize: Dimensions.fontSizeLarge,
                    color: Colors.white),
                children:  [
                  TextSpan(
                  text:  rideController.tripDetails!.vehicle != null ? rideController.tripDetails!.vehicle!.model!.name! : '',
                    style: textMedium.copyWith(fontSize: Dimensions.fontSizeDefault,color: Colors.white,fontWeight: FontWeight.w800),
                   // overflow: TextOverflow.ellipsis,
                  ),
                  WidgetSpan(child: SizedBox(width: 10,)),
                  TextSpan(
                    text: rideController.tripDetails!.vehicle!.licencePlateNumber,
                    style: textRegular.copyWith(fontSize: Dimensions.fontSizeDefault,fontWeight: FontWeight.w800),
                  ),
                ],
              )),
              const SizedBox(height: 10),

              Text.rich(TextSpan(
                style: textRegular.copyWith(
                  fontSize: Dimensions.fontSizeLarge,
                  color: Theme.of(context).textTheme.bodyMedium!.color!.withValues(alpha:0.8,),
                ),
                children:  [
                  WidgetSpan(
                    child: Icon(Icons.star,color: Theme.of(context).colorScheme.primaryContainer,size: 15),
                    alignment: PlaceholderAlignment.middle,
                  ),

                  TextSpan(text: ratting, style: textRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: Colors.white)),
                ],
              )),
              const SizedBox(height: 10),


            ]),
           Spacer(),
                ContactWidget(driverId: rideController.tripDetails?.driver?.id ?? '0'),
        /*    Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              ),
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeThree),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Dimensions.radiusOverLarge),
                child: ImageWidget(height: 50, width: 50,
                  image:rideController.tripDetails!.vehicle != null ?
                  '${Get.find<ConfigController>().config!.imageBaseUrl!.vehicleModel!}/${rideController.tripDetails!.vehicle!.model!.image!}' : '',
                ),
              ),
            ),*/


          ]),
        ),


        Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            child: rideController.tripDetails?.vehicle != null ?
            Row(children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              ]),

              const Spacer(),


            ]) :
            const SizedBox(),
        ),
      ]);
    });
  }
}
