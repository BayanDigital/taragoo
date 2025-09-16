import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../features/set_destination/screens/set_destination_screen.dart';

class CustomPopScopeWidget extends StatelessWidget {
  final Widget child;
  const CustomPopScopeWidget({super.key,required this.child});
  @override
  Widget build(BuildContext context) {
    return PopScope(
        canPop: Navigator.canPop(context),
        onPopInvokedWithResult: (res,data){
          if(!res){
            Get.offAll(()=> const SetDestinationScreenn());
          }
        },
        child: child
    );
  }
}