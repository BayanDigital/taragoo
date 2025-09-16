import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/features/auth/domain/enums/refund_status_enum.dart';
import 'package:ride_sharing_user_app/features/map/screens/map_screen.dart';
import 'package:ride_sharing_user_app/features/parcel/controllers/parcel_controller.dart';
import 'package:ride_sharing_user_app/features/payment/screens/payment_screen.dart';
import 'package:ride_sharing_user_app/features/ride/controllers/ride_controller.dart';
import 'package:ride_sharing_user_app/features/ride/domain/models/trip_details_model.dart';
import 'package:ride_sharing_user_app/features/trip/screens/trip_details_screen.dart';
import 'package:ride_sharing_user_app/helper/date_converter.dart';
import 'package:ride_sharing_user_app/helper/price_converter.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/images.dart';
import 'package:ride_sharing_user_app/util/styles.dart';
import 'package:ride_sharing_user_app/features/splash/controllers/config_controller.dart';
import 'package:ride_sharing_user_app/common_widgets/image_widget.dart';

class TripItemView extends StatefulWidget {
  final TripDetails tripDetails;
  const TripItemView({super.key, required this.tripDetails});

  @override
  State<TripItemView> createState() => _TripItemViewState();
}

class _TripItemViewState extends State<TripItemView> {


  @override
  void initState() {

    super.initState();
  }


  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
        onTap: (){
          if(widget.tripDetails.currentStatus == 'accepted' ||
              widget.tripDetails.currentStatus == 'ongoing'||
              widget.tripDetails.currentStatus == 'pending'){
            if(widget.tripDetails.type == 'parcel'){
              Get.find<RideController>().getRideDetails(widget.tripDetails.id!).then((value) {
                if(widget.tripDetails.currentStatus == 'accepted'){
                  Get.find<ParcelController>().updateParcelState(ParcelDeliveryState.otpSent);
                  Get.to(()=> const MapScreen(fromScreen: MapScreenType.parcel));

                }else if (widget.tripDetails.currentStatus == 'ongoing'){
                  Get.find<ParcelController>().updateParcelState(ParcelDeliveryState.parcelOngoing);
                  if(value.body['data']['parcel_information']['payer'] == 'sender' &&
                      value.body['data']['payment_status'] == 'unpaid'){
                    Get.off(()=>const PaymentScreen(fromParcel: true));

                  }else{
                    Get.to(()=> const MapScreen(fromScreen: MapScreenType.parcel));

                  }
                }else{
                  Get.find<ParcelController>().updateParcelState(ParcelDeliveryState.findingRider);
                  Get.to(()=> const MapScreen(fromScreen: MapScreenType.parcel));

                }
              });

            }else{
              Get.find<RideController>().getRideDetails(widget.tripDetails.id!);
              if(widget.tripDetails.currentStatus == 'accepted'){
                Get.find<RideController>().updateRideCurrentState(RideState.acceptingRider);
              }else if (widget.tripDetails.currentStatus == 'ongoing'){
                Get.find<RideController>().updateRideCurrentState(RideState.ongoingRide);
              }else{
                Get.find<RideController>().updateRideCurrentState(RideState.findingRider);
              }
              Get.to(()=> const MapScreen(fromScreen: MapScreenType.ride));
            }
          }else{
            if(widget.tripDetails.currentStatus == 'completed' && widget.tripDetails.paymentStatus == 'unpaid'){
              Get.find<RideController>().getFinalFare(widget.tripDetails.id!).then((value){
                Get.to(()=> PaymentScreen(fromParcel: widget.tripDetails.type == 'parcel' ? true : false));
              });

            }else{
              Get.to(()=> TripDetailsScreen(tripId: widget.tripDetails.id!));
            }
          }
        },
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraLarge,vertical: Dimensions.paddingSizeSmall),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start,mainAxisAlignment: MainAxisAlignment.start, children: [
              Column(mainAxisAlignment: MainAxisAlignment.start,crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  DateConverter.isoStringToTripHistoryFormat(widget.tripDetails.createdAt!),
                  style: textRegular.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: Theme.of(context).hintColor ,
                  ),
                ),
                const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                Padding(
                  padding: const EdgeInsets.only(left: 40.0),
                  child: Row(
                    children: [
                      Text(
                        ("Status:".tr),
                        style: textRegular.copyWith(
                          fontWeight: FontWeight.normal,
                          fontSize: 14,
                          color: Colors.black ,
                        ),
                      ),
                      Text(

                        (widget.tripDetails.currentStatus!),
                        style: textRegular.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color:widget.tripDetails.currentStatus == 'cancelled' ?
                          Theme.of(context).colorScheme.error:
                          widget.tripDetails.currentStatus == 'completed' ?
                          Theme.of(context).colorScheme.surfaceTint :
                          widget.tripDetails.currentStatus == 'returning' ?
                          Theme.of(context).colorScheme.surfaceContainer :
                          widget.tripDetails.currentStatus == 'returned' ?
                          Theme.of(context).colorScheme.surfaceTint :
                          Theme.of(context).colorScheme.tertiaryContainer ,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                Padding(
                  padding: const EdgeInsets.only(left: 40.0),
                  child: Text (

                    '${'trip_id'.tr}: ${widget.tripDetails.refId}',
                    textAlign: TextAlign.start,
                    style: textRegular.copyWith(
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                      color: Theme.of(context).hintColor ,
                    ),
                  ),
                ),


              ]),
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
              Text("from".tr,style:textRegular.copyWith(
                fontWeight: FontWeight.w400,
                fontSize: 14,
                color: Theme.of(context).primaryColor ,
              ),
              ),
              Row(spacing: Dimensions.paddingSizeSmall, children: [
                if(widget.tripDetails.type != 'parcel')
                  Image.asset(
                    'assets/image/mage_location-fill(1).png',
                    color: Theme.of(context).primaryColor,height: 14,width: 14,
                  ),

                Expanded(
                  child: Text( widget.tripDetails.type == 'parcel' ?
                  widget.tripDetails.parcelInformation?.parcelCategoryName ?? '' :
                  widget.tripDetails.pickupAddress ?? '',
                    style: textRegular.copyWith(
                      color: Get.isDarkMode ?
                      Theme.of(context).primaryColor:
                      Theme.of(context).primaryColor,
                    ),
                  ),
                ),

              ]),
              Text("to".tr,style:textRegular.copyWith(
                fontWeight: FontWeight.w400,
                fontSize: 14,
                color: Theme.of(context).primaryColor ,
              ),
              ),
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
              Row(spacing: Dimensions.paddingSizeSmall, children: [
                if(widget.tripDetails.type != 'parcel')
                  Image.asset(
                    Images.activityDirection,
                    color: Theme.of(context).primaryColor,height: 14,width: 14,
                  ),

                Expanded(
                  child: Text( widget.tripDetails.type == 'parcel' ?
                  widget.tripDetails.parcelInformation?.parcelCategoryName ?? '' :
                  widget.tripDetails.destinationAddress ?? '',
                    style: textRegular.copyWith(
                      color: Get.isDarkMode ?
                      Theme.of(context).primaryColor:
                      Theme.of(context).primaryColor,
                    ),
                  ),
                ),

              ]),
              /*
                      SizedBox(width: Get.width*0.6, child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            widget.tripDetails.estimatedFare!= null ?
            Text(PriceConverter.convertPrice(
              (
                  widget.tripDetails.currentStatus == 'cancelled' || widget.tripDetails.currentStatus == 'completed' ||
                  (widget.tripDetails.parcelInformation?.payer == 'sender' && widget.tripDetails.currentStatus == 'ongoing') ||
                  widget.tripDetails.currentStatus == 'returning' || widget.tripDetails.currentStatus == 'returned'
              ) ?
                widget.tripDetails.paidFare! :
              ( widget.tripDetails.discountActualFare! > 0 ? widget.tripDetails.discountActualFare! : widget.tripDetails.actualFare!),
            ),
              style: textRobotoBold.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ) :
            const SizedBox(),

            if((widget.tripDetails.parcelRefund?.status == RefundStatus.pending || widget.tripDetails.parcelRefund?.status == RefundStatus.approved))
              Image.asset(Images.tripDetailsRefundIcon,height: 16,width: 16),

            if(widget.tripDetails.customerSafetyAlert != null)
              Image.asset(Images.safelyShieldIcon1,height: 16,width: 16)

                      ]))
                 ,


                ,*/
            ])
        )
    );
  }

}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}
