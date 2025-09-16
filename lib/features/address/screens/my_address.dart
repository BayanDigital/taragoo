import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/common_widgets/confirmation_dialog_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/no_data_widget.dart';
import 'package:ride_sharing_user_app/features/address/screens/add_new_address.dart';
import 'package:ride_sharing_user_app/features/address/controllers/address_controller.dart';
import 'package:ride_sharing_user_app/features/drawer/drawer.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/images.dart';
import 'package:ride_sharing_user_app/util/styles.dart';
import 'package:ride_sharing_user_app/features/address/domain/models/address_model.dart';

import '../../../common_widgets/app_bar_widget.dart';

class MyAddressScreen extends StatefulWidget {
  const MyAddressScreen({super.key});

  @override
  State<MyAddressScreen> createState() => _MyAddressScreenState();
}

class _MyAddressScreenState extends State<MyAddressScreen> {

  @override
  void initState() {
    super.initState();
    Get.find<AddressController>().getAddressList(1);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        drawer: AppDrawer(),
        appBar: AppBarWidget(title: 'saveAddress'.tr, showBackButton: false,),


          body: Container(height: Get.height,
              width: Dimensions.webMaxWidth,
              decoration:  BoxDecoration(borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(25), topLeft: Radius.circular(25)),
                  color: Theme.of(context).cardColor),
            child: GetBuilder<AddressController>(builder: (addressController) {
              return addressController.addressList != null ? addressController.addressList!.isNotEmpty ? Column(
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height*0.78,
                    child: ListView.builder(
                      itemCount: addressController.addressList!.length,
                      shrinkWrap: true,
                      addRepaintBoundaries: false,
                      addAutomaticKeepAlives: false,
                      padding: EdgeInsets.zero,
                      itemBuilder: (context, index) => AddressCard(address: addressController.addressList![index]),
                    ),
                  ),
                ],
              ) : const NoDataWidget(title: 'no_address_found',) : Center(child: SpinKitCircle(color: Theme.of(context).primaryColor, size: 40.0,));
            }),
          ),

        floatingActionButton: Align(
          alignment: Alignment.bottomCenter,
          child: FloatingActionButton.extended(
            backgroundColor: Theme.of(context).primaryColor,
                onPressed: () {
          Get.to(() => const AddNewAddress());
                },
                label: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 50.0),
                  child: Text(
                            "AddNewAddress".tr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                  ),
                ),
              ),
        ),


    ),
    );
  }
}

class AddressCard extends StatelessWidget {
  final Address address;
  const AddressCard({super.key, required this.address});

  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeDefault, Dimensions.paddingSizeSmall, Dimensions.paddingSizeDefault, 0),
      child: Container(decoration: BoxDecoration(color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall),
          border: Border.all(color: Theme.of(context).primaryColor.withValues(alpha:.25))),
        child: Padding(padding: const EdgeInsets.symmetric(vertical:Dimensions.paddingSizeDefault, horizontal: Dimensions.paddingSizeDefault),
          child:
          Row
            (
              children: [
             Container(
               margin: EdgeInsets.only(bottom: 40),
               child: Image.asset(
                             Images.address,color:Theme.of(context).primaryColor,width: 20,

               ),
             ),

            Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(address.addressLabel!.tr,
                  style: textBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: Theme.of(context).primaryColor)),
                Text(address.address!),
              ]),
            )),

            Container(
              margin: EdgeInsets.only(bottom: 40),
              child: InkWell(
                onTap: ()=> Get.to(() =>  AddNewAddress(address: address)),
                child: SizedBox(width: Dimensions.iconSizeMedium,
                  child: Image.asset(Images.editIcon,color: Colors.black54,)),
              ),
            ),
            const SizedBox(width: Dimensions.paddingSizeDefault),

            Container(
              margin: EdgeInsets.only(bottom: 40),

              child: InkWell(onTap: () {
                Get.dialog(ConfirmationDialogWidget(
                  icon: Images.completeIcon,
                  description: 'are_you_sure'.tr,
                  onYesPressed: () {
                    Get.find<AddressController>().deleteAddress(address.id.toString());
                  },
                ), barrierDismissible: false);

              },
                child: SizedBox(width: Dimensions.iconSizeLarge, child: Image.asset(Images.delete))),
            ),

          ]),
        ),
      ),
    );
  }
}
