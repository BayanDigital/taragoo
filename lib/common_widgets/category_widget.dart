import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/common_widgets/image_widget.dart';
import 'package:ride_sharing_user_app/features/home/domain/models/categoty_model.dart';
import 'package:ride_sharing_user_app/features/ride/controllers/ride_controller.dart';
import 'package:ride_sharing_user_app/features/set_destination/screens/set_destination_screen.dart';
import 'package:ride_sharing_user_app/features/splash/controllers/config_controller.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/styles.dart';

class CategoryWidget extends StatelessWidget {
  final Category category;
  final bool? isSelected;
  final bool fromSelect;
  final int index;
  final Function (void)? onTap;
  const CategoryWidget({
    super.key, required this.category, this.isSelected,
    this.fromSelect = false, required this.index,this.onTap
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Get.find<RideController>().setRideCategoryIndex(index);
        if(!fromSelect) {
          Get.to(() => const SetDestinationScreenn());
        }
      },
      child: SizedBox(child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Container(height: isSelected != null ? 90 : 80, width: isSelected != null ? 90 : 80,
          decoration: BoxDecoration(
shape: BoxShape.circle,            color:  (isSelected != null && isSelected!) ?Theme.of(context).hintColor.withValues(alpha:0.1)
                : Theme.of(context).cardColor,
          ),
          padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
          margin: const EdgeInsets.only(right: Dimensions.paddingSizeSmall,top: 10),
          child: Column(children: [
             ClipRRect(
                borderRadius: BorderRadius.circular(Dimensions.searchBarSize),
                child: category.id == '0' ?
                Image.asset(category.image??'',width: 60,height: 20,) :
                ImageWidget(
                  image: '${Get.find<ConfigController>().config?.imageBaseUrl?.vehicleCategory}/${category.image}',
                  height: 50,

                ),
              ),
           Center(
                child: Text(
                  category.name??'',
                  style: textSemiBold.copyWith(
                    color:      (isSelected != null && isSelected!) ?Colors.white
                      : Theme.of(context).primaryColor,
                    fontSize: Dimensions.fontSizeExtraSmall,
                  ), maxLines: 1, overflow: TextOverflow.ellipsis,
                ),

            ),

          ]),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),


      ])),
    );
  }
}