import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/util/styles.dart';

class ProfileMenuItem extends StatelessWidget {
  final String title;
  final String icon;
  final Function()? onTap;
  final bool divider;
  final Color ? color;
  const ProfileMenuItem({super.key, required this.title, required this.icon, this.onTap,this.divider = true,this.color,});

  @override
  Widget build(BuildContext context) {
    return Column(children: [

      SizedBox( child: ListTile(

        leading: Image.asset(icon,width: 20,height: 20,fit: BoxFit.cover,color:color ?? Theme.of(context).hintColor),
        title: Text(title.tr, style: textMedium.copyWith(color: color ?? Theme.of(context).hintColor)),
        onTap: onTap,
      )),

      divider ? Divider(color: color ??Theme.of(context).hintColor,thickness: 0.8) : const SizedBox(),

    ]);
  }
}