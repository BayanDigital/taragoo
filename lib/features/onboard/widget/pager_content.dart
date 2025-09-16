import 'package:flutter/material.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/util/styles.dart';

class PagerContent extends StatelessWidget {
  const PagerContent({
    super.key,
    required this.image,
    required this.text,
    required this.subtext,
    required this.index,
  });

  final String image;
  final String text;
  final String subtext;
  final int index;

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;

    return Center(
      child: SizedBox(
        height: screenHeight * 0.55,
        child: Stack(
          alignment: Alignment.center,
          children: [

            Align(
              alignment: Alignment.topCenter,
              child: Image.asset(
                image,
                fit: BoxFit.cover,
              ),
            ),

            Positioned(
              top: screenHeight * 0.45 ,
              left: 20,
              right: 20,
              child: Column(
                children: [
                  Text(
                    text,
                    textAlign: TextAlign.center,
                    style: textMedium.copyWith(
                      color: const Color(0xFF2ECC71),
                      fontSize: Dimensions.fontSizeLarge,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    subtext,
                    textAlign: TextAlign.center,
                    softWrap: true,
                    overflow: TextOverflow.visible,
                    style: textMedium.copyWith(
                      color: const Color(0xFF4D4D4D),
                      fontSize: Dimensions.fontSizeSmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
