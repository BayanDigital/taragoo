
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
        appBar: AppBarWidget(
          title: 'saveAddress'.tr,
          showBackButton: true,
        ),
        body: Container(
          height: Get.height,
          width: Dimensions.webMaxWidth,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(25),
              topLeft: Radius.circular(25),
            ),
            color: Theme.of(context).scaffoldBackgroundColor,
          ),
          child: GetBuilder<AddressController>(
            builder: (addressController) {
              return addressController.addressList != null
                  ? addressController.addressList!.isNotEmpty
                  ? Column(
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.78,
                    child: ListView.builder(
                      itemCount: addressController.addressList!.length,
                      shrinkWrap: true,
                      addRepaintBoundaries: false,
                      addAutomaticKeepAlives: false,
                      padding: EdgeInsets.zero,
                      itemBuilder: (context, index) => AddressCard(
                        address: addressController.addressList![index],
                      ),
                    ),
                  ),
                ],
              )
                  : const NoDataWidget(title: 'no_address_found')
                  : Center(
                child: SpinKitCircle(
                  color: Theme.of(context).primaryColor,
                  size: 40.0,
                ),
              );
            },
          ),
        ),
        floatingActionButton: Align(
          alignment: Alignment.bottomCenter,
          child: FloatingActionButton.extended(
            backgroundColor: Theme.of(context).cardColor,
            onPressed: () {
              Get.to(() => const AddNewAddress());
            },
            label: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 70.0),
              child: Row(
                children: [
                  Icon(
                    Icons.add,
                    color: Theme.of(context).primaryColor,
                  ),
                  Text(
                    "AddNewAddress".tr,
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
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

  IconData _getAddressIcon(String? label) {
    switch (label?.trim().toLowerCase()) {
      case 'home':
      case 'منزل':
      case 'المنزل':
        return Icons.home_outlined;

      case 'work':
      case 'office':
      case 'مكتب':
      case 'العمل':
        return Icons.work_outline;

      default:
        return Icons.location_on_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Dimensions.paddingSizeDefault,
        Dimensions.paddingSizeSmall,
        Dimensions.paddingSizeDefault,
        0,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(
            Dimensions.paddingSizeSmall,
          ),
          border: Border.all(
            color: Theme.of(context).primaryColor.withValues(alpha: .25),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: Dimensions.paddingSizeDefault,
            horizontal: Dimensions.paddingSizeDefault,
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color:  Theme.of(context).scaffoldBackgroundColor
                ),
                child: Icon(
                  _getAddressIcon(address.addressLabel),
                  color: Theme.of(context).primaryColor,
                  size: 30,
                ),
              ),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeDefault,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        address.addressLabel!.tr,
                        style: textBold.copyWith(
                          fontSize: Dimensions.fontSizeLarge,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                      Text(address.address!),
                    ],
                  ),
                ),
              ),

              PopupMenuButton<String>(
                icon: Icon(
                  Icons.more_vert,
                  color: Theme.of(context).primaryColor,
                  size: 26,
                ),
                color: Theme.of(context).cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onSelected: (value) {
                  if (value == 'edit') {
                    Get.to(() => AddNewAddress(address: address));
                  } else if (value == 'delete') {
                    Get.dialog(
                      ConfirmationDialogWidget(
                        icon: Images.completeIcon,
                        description: 'are_you_sure'.tr,
                        onYesPressed: () {
                          Get.find<AddressController>()
                              .deleteAddress(address.id.toString());
                        },
                      ),
                      barrierDismissible: false,
                    );
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem<String>(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(
                          Icons.edit,
                          color: Theme.of(context).primaryColor,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text('Edit'.tr),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: const Row(
                      children: [
                        Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Delete',
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
