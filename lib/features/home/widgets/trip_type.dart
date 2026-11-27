
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/features/ride/controllers/ride_controller.dart';
import '../../set_destination/screens/set_destination_screen.dart';

class TripTypesWidget extends StatelessWidget {
  const TripTypesWidget({super.key});

  final List<Map<String, dynamic>> trips = const [
    {
      'title': 'رحلة سريعة',
      'subtitle': 'استجابة سريعة لحالات الطوارئ',
      'tag': 'خدمة فورية',
      'type': RideType.fast,
      'icon': Icons.timer,
      'color': Color(0xFFE82B78),
      'iconColor': Color(0xFFE82B78),
    },
    {
      'title': 'رحلة تشاركية',
      'subtitle': 'وفر مع الآخرين',
      'tag': 'الأوفر',
      'type': RideType.shared,
      'icon': Icons.people,
      'color': Color(0xFF4930B9),
      'iconColor': Color(0xFF8270D5),
    },
    {
      'title': 'رحله اعتياديه',
      'subtitle': 'الراحة اليومية',
      'tag': 'الأكثر استخداماً',
      'type': RideType.rideRequest,
      'icon': Icons.directions_car,
      'color': Color(0xFF6954D0),
      'iconColor': Color(0xFF30218F),
    },
  ];

  void selectTrip(RideType type) {
    Get.find<RideController>().updateSelectedRideType(type);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RideController>(
      builder: (rideController) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                SizedBox(width: 7),
                Text(
                  'اختر نوع رحلتك',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3823A3),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 13),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: SizedBox(
                height: 164,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: trips.length,
                  separatorBuilder: (_, __) =>
                  const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final trip = trips[index];

                    final isSelected =
                        rideController.selectedCategory == trip['type'];

                    return GestureDetector(
                      onTap: () {
                        selectTrip(trip['type'] as RideType);

                        if (Get.currentRoute.contains('SetDestination')) {
                          return;
                        }

                        Get.to(() => const SetDestinationScreenn());
                      },
                      child: Container(
                        width: 130,
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(17),
                          border: isSelected
                              ? Border.all(
                            color: const Color(0xFF4930B9),
                            width: 1.5,
                          )
                              : null,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.09),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment.centerRight,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: trip['color'],
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  trip['tag'],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              trip['icon'],
                              size: 54,
                              color: trip['iconColor'],
                            ),
                            const SizedBox(height: 9),
                            Text(
                              trip['title'],
                              style: const TextStyle(
                                color: Color(0xFF3823A3),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              trip['subtitle'],
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 8,
                              ),
                            ),
                            const Spacer(),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
