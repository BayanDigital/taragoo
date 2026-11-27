import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/images.dart';
import 'package:ride_sharing_user_app/util/styles.dart';
import 'package:ride_sharing_user_app/features/location/controllers/location_controller.dart';
import 'package:ride_sharing_user_app/features/parcel/controllers/parcel_controller.dart';
import 'package:ride_sharing_user_app/features/ride/controllers/ride_controller.dart';
import 'package:ride_sharing_user_app/common_widgets/divider_widget.dart';

class RouteWidget extends StatefulWidget {
  final String totalDistance;
  final String fromAddress;
  final String toAddress;
  final String extraOneAddress;
  final String extraTwoAddress;
  final String entrance;
  final bool fromParcelOngoing;
  const RouteWidget({super.key, required this.totalDistance,
    required this.fromAddress, required this.toAddress,
    required this.extraOneAddress, required this.extraTwoAddress,
    required this.entrance, this.fromParcelOngoing = false});

  @override
  State<RouteWidget> createState() => _RouteWidgetState();
}

class _RouteWidgetState extends State<RouteWidget> {
  String totalDistance = '0', estDistance = '0', removeComma= '0';
  @override
  Widget build(BuildContext context) {
    if(widget.totalDistance.contains("km")){
      removeComma = widget.totalDistance.replaceAll("km", '');
      totalDistance = removeComma.replaceAll(",", '');
    }
    estDistance = double.parse(totalDistance).toStringAsFixed(2);

    return GetBuilder<ParcelController>(builder: (parcelController) {
      return GetBuilder<LocationController>(builder: (locationController) {
        return Column(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
              child: Column(children:  [
                SizedBox(
                  width: Dimensions.iconSizeMedium,
                  child: Image.asset(Images.currentLocation, color:Theme.of(context).primaryColor),
                ),

                SizedBox(height:65 , width: 10, child: CustomDivider(
                  height: 2,dashWidth: 1, axis: Axis.vertical,color: Theme.of(context).primaryColor,
                )),

                SizedBox(
                  width: Dimensions.iconSizeMedium,
                  child: Image.asset(Images.activityDirection, color:Theme.of(context).primaryColor),
                ),
              ]),
            ),

            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(height: 40 , child: Text(
                widget.fromAddress,
                style: textRegular.copyWith(color:Theme.of(context).primaryColor),
                overflow: TextOverflow.ellipsis,maxLines: 2,
              )),
              const SizedBox(height: Dimensions.paddingSizeSmall),

              Text('to'.tr,style: textRegular.copyWith( color:Theme.of(context).primaryColor)),

              SizedBox(height: widget.extraOneAddress.isNotEmpty ? Dimensions.paddingSizeSmall : 0),

              widget.extraOneAddress.isNotEmpty ?
              Padding(
                padding: const EdgeInsets.only(left: Dimensions.paddingSizeSmall),
                child: Text(
                  widget.extraOneAddress,
                  style: textRegular.copyWith(
                      color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha:0.7),
                      fontSize: 14,
                    fontWeight: FontWeight.w900
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ) :
              const SizedBox(),

              widget.extraOneAddress.isNotEmpty && widget.extraTwoAddress.isNotEmpty ?
              Padding(
                padding: const EdgeInsets.only(left: Dimensions.paddingSizeExtraSmall),
                child: SizedBox(height:20 , width: 10, child: CustomDivider(
                  height: 2,dashWidth: 1,axis: Axis.vertical,
                  color: Get.isDarkMode ? Theme.of(context).primaryColor : Colors.black,
                )),
              ) :
              const SizedBox(),

              widget.extraTwoAddress.isNotEmpty ?
              Padding(
                padding: const EdgeInsets.only(left: Dimensions.paddingSizeSmall),
                child: Text(
                  widget.extraTwoAddress,
                  style: textRegular.copyWith( color:Theme.of(context).primaryColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w900),
                  overflow: TextOverflow.ellipsis,
                ),
              ) :
              const SizedBox(),
              const SizedBox(height: Dimensions.paddingSizeSmall),

              Text(
                  widget.toAddress,overflow: TextOverflow.ellipsis,maxLines: 2,
                style: textRegular.copyWith(color:Theme.of(context).primaryColor),
              ),

              if(widget.entrance.isNotEmpty)
                Divider(color: Theme.of(context).primaryColor),

              if(widget.entrance.isNotEmpty)
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  SizedBox(height: 25, child: Image.asset(Images.curvedArrow,color:Theme.of(context).primaryColor)),
                  const SizedBox(width: Dimensions.paddingSizeSmall),

                  Container(
                    transform: Matrix4.translationValues(0, 10, 0),
                    child: Text(widget.entrance, style: textRegular.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                        color: Theme.of(context).primaryColor
                    )),
                  ),
                ]),
            ])),
          ]),
          const SizedBox(height: Dimensions.paddingSizeDefault),

          if(!widget.fromParcelOngoing)
            GetBuilder<RideController>(builder: (rideController) {
              return Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Row(children: [
                    SizedBox(
                      width: Dimensions.iconSizeMedium,
                      child: Image.asset(Images.distanceCalculated, color: Theme.of(context).primaryColor),
                    ),
                    const SizedBox(width: Dimensions.paddingSizeSmall),

                    Text("total_distance".tr, style: textRegular.copyWith(
                        color:Theme.of(context).primaryColor,
                    )),
                  ]),
                  const SizedBox(width: Dimensions.paddingSizeSmall),

                  Text(
                    widget.totalDistance.contains('km') ?
                    widget.totalDistance :
                    '${double.parse(widget.totalDistance).toStringAsFixed(2)} km',
                    style: textRegular.copyWith(color:Theme.of(context).primaryColor),
                  ),
                ]),
              );
            }),
        ]);
      });
    });
  }
}


class RouteWidget2 extends StatefulWidget {
  final String totalDistance;
  final String fromAddress;
  final String toAddress;
  final String extraOneAddress;
  final String extraTwoAddress;
  final String entrance;
  final bool fromParcelOngoing;
  const RouteWidget2({super.key, required this.totalDistance,
    required this.fromAddress, required this.toAddress,
    required this.extraOneAddress, required this.extraTwoAddress,
    required this.entrance, this.fromParcelOngoing = false});

  @override
  State<RouteWidget2> createState() => _RouteWidget2State();
}

class _RouteWidget2State extends State<RouteWidget2> {
  String totalDistance = '0', estDistance = '0', removeComma= '0';
  @override
  Widget build(BuildContext context) {
    if(widget.totalDistance.contains("km")){
      removeComma = widget.totalDistance.replaceAll("km", '');
      totalDistance = removeComma.replaceAll(",", '');
    }
    estDistance = double.parse(totalDistance).toStringAsFixed(2);

    return GetBuilder<ParcelController>(builder: (parcelController) {
      return GetBuilder<LocationController>(builder: (locationController) {
        return Column(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
              child: Column(children:  [
                SizedBox(
                  width: Dimensions.iconSizeMedium,
                  child: Image.asset(Images.currentLocation,color:Colors.black),
                ),

                SizedBox(height:65 , width: 10, child: CustomDivider(
                  height: 2,dashWidth: 1, axis: Axis.vertical, color:Colors.black,
                )),

                SizedBox(
                  width: Dimensions.iconSizeMedium,
                  child: Image.asset(Images.activityDirection, color:Colors.black),
                ),
              ]),
            ),

            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(height: 40 , child: Text(
                widget.fromAddress,
                style: textRegular.copyWith(color:Colors.black),
                overflow: TextOverflow.ellipsis,maxLines: 2,
              )),
              const SizedBox(height: Dimensions.paddingSizeSmall),

              Text('to'.tr,style: textRegular.copyWith( color:Colors.black)),

              SizedBox(height: widget.extraOneAddress.isNotEmpty ? Dimensions.paddingSizeSmall : 0),

              widget.extraOneAddress.isNotEmpty ?
              Padding(
                padding: const EdgeInsets.only(left: Dimensions.paddingSizeSmall),
                child: Text(
                  widget.extraOneAddress,
                  style: textRegular.copyWith(
                      color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha:0.7),
                      fontSize: 14,
                      fontWeight: FontWeight.w900
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ) :
              const SizedBox(),

              widget.extraOneAddress.isNotEmpty && widget.extraTwoAddress.isNotEmpty ?
              Padding(
                padding: const EdgeInsets.only(left: Dimensions.paddingSizeExtraSmall),
                child: SizedBox(height:20 , width: 10, child: CustomDivider(
                  height: 2,dashWidth: 1,axis: Axis.vertical,
                  color: Get.isDarkMode ? Theme.of(context).primaryColor : Colors.black,
                )),
              ) :
              const SizedBox(),

              widget.extraTwoAddress.isNotEmpty ?
              Padding(
                padding: const EdgeInsets.only(left: Dimensions.paddingSizeSmall),
                child: Text(
                  widget.extraTwoAddress,
                  style: textRegular.copyWith( color:Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.w900),
                  overflow: TextOverflow.ellipsis,
                ),
              ) :
              const SizedBox(),
              const SizedBox(height: Dimensions.paddingSizeSmall),

              Text(
                widget.toAddress,overflow: TextOverflow.ellipsis,maxLines: 2,
                style: textRegular.copyWith(color:Colors.black),
              ),

              if(widget.entrance.isNotEmpty)
                Divider(color: Theme.of(context).primaryColor),

              if(widget.entrance.isNotEmpty)
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  SizedBox(height: 25, child: Image.asset(Images.curvedArrow, color:Colors.black)),
                  const SizedBox(width: Dimensions.paddingSizeSmall),

                  Container(
                    transform: Matrix4.translationValues(0, 10, 0),
                    child: Text(widget.entrance, style: textRegular.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                        color:Colors.black
                    )),
                  ),
                ]),
            ])),
          ]),
          const SizedBox(height: Dimensions.paddingSizeDefault),

          if(!widget.fromParcelOngoing)
            GetBuilder<RideController>(builder: (rideController) {
              return Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Row(children: [
                    SizedBox(
                      width: Dimensions.iconSizeMedium,
                      child: Image.asset(Images.distanceCalculated, color:Colors.black),
                    ),
                    const SizedBox(width: Dimensions.paddingSizeSmall),

                    Text("total_distance".tr, style: textRegular.copyWith(
                        color:Colors.black
                    )),
                  ]),
                  const SizedBox(width: Dimensions.paddingSizeSmall),

                  Text(
                    widget.totalDistance.contains('km') ?
                    widget.totalDistance :
                    '${double.parse(widget.totalDistance).toStringAsFixed(2)} km',
                    style: textRegular.copyWith(color:Colors.black),
                  ),
                ]),
              );
            }),
        ]);
      });
    });
  }
}
