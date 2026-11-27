
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/common_widgets/image_widget.dart';
import 'package:ride_sharing_user_app/features/home/controllers/category_controller.dart';
import 'package:ride_sharing_user_app/features/ride/controllers/ride_controller.dart';
import 'package:ride_sharing_user_app/features/splash/controllers/config_controller.dart';

class RideCategoryScreen extends StatefulWidget {
  const RideCategoryScreen({super.key});

  @override
  State<RideCategoryScreen> createState() => _RideCategoryScreenState();
}

class _RideCategoryScreenState extends State<RideCategoryScreen> {
  final Set<String> favoriteCategories = {};

  final Color primaryColor = const Color(0xFF4935C9);
  final Color backgroundColor = const Color(0xFFF0EDFF);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final categoryController = Get.find<CategoryController>();
      final rideController = Get.find<RideController>();

      if (categoryController.categoryList != null &&
          categoryController.categoryList!.isNotEmpty) {
        if (rideController.rideCategoryIndex < 0 ||
            rideController.rideCategoryIndex >=
                categoryController.categoryList!.length) {
          rideController.setRideCategoryIndex(0);
        }
      }
    });
  }

  void toggleFavorite(String id) {
    setState(() {
      if (favoriteCategories.contains(id)) {
        favoriteCategories.remove(id);
      } else {
        favoriteCategories.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 15,
              ),
              child: Row(
                children: [
                  Container(
                    width: 55,
                    height: 55,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: IconButton(
                      onPressed: () => Get.back(),
                      icon: Icon(
                        Icons.arrow_forward_ios,
                        color: primaryColor,
                        size: 21,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'اختر نوع السيارة',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF21136C),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 55),
                ],
              ),
            ),

            Expanded(
              child: GetBuilder<CategoryController>(
                builder: (categoryController) {
                  final categories = categoryController.categoryList;

                  if (categories == null) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: primaryColor,
                      ),
                    );
                  }

                  if (categories.isEmpty) {
                    return const Center(
                      child: Text('لا توجد سيارات متاحة'),
                    );
                  }

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        child: Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${categories.length} سيارة',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              'السيارات المتاحة للرحلة',
                              style: TextStyle(
                                color: primaryColor,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: GetBuilder<RideController>(
                          builder: (rideController) {
                            return ListView.builder(
                              padding: const EdgeInsets.fromLTRB(
                                15,
                                0,
                                15,
                                20,
                              ),
                              itemCount: categories.length,
                              itemBuilder: (context, index) {
                                final category = categories[index];

                                final String categoryId =
                                    category.id ?? index.toString();

                                final bool isSelected =
                                    rideController.rideCategoryIndex ==
                                        index;

                                final bool isFavorite =
                                favoriteCategories.contains(categoryId);

                                final String imageUrl =
                                    '${Get.find<ConfigController>().config?.imageBaseUrl?.vehicleCategory}/${category.image}';

                                return Container(
                                  margin: const EdgeInsets.only(
                                    bottom: 20,
                                  ),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isSelected
                                          ? primaryColor
                                          : Colors.transparent,
                                      width: 1.3,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          InkWell(
                                            onTap: () =>
                                                toggleFavorite(categoryId),
                                            borderRadius:
                                            BorderRadius.circular(30),
                                            child: Container(
                                              width: 40,
                                              height: 40,
                                              decoration: const BoxDecoration(
                                                color: Color(0xFFFFEEEE),
                                                shape: BoxShape.circle,
                                              ),
                                              child: Icon(
                                                isFavorite
                                                    ? Icons.favorite
                                                    : Icons.favorite_border,
                                                color: Colors.red,
                                                size: 22,
                                              ),
                                            ),
                                          ),

                                          Expanded(
                                            flex: 5,
                                            child: SizedBox(
                                              height: 115,
                                              child: category.image != null &&
                                                  category.image!.isNotEmpty
                                                  ? ImageWidget(
                                                image: imageUrl,
                                                height: 110,
                                                width: 150,
                                              )
                                                  : Icon(
                                                Icons.directions_car,
                                                size: 65,
                                                color: primaryColor,
                                              ),
                                            ),
                                          ),

                                          Expanded(
                                            flex: 5,
                                            child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                              children: [
                                                Text(
                                                  category.name ?? 'سيارة',
                                                  textAlign: TextAlign.right,
                                                  style: TextStyle(
                                                    color: primaryColor,
                                                    fontSize: 16,
                                                    fontWeight:
                                                    FontWeight.bold,
                                                  ),
                                                ),

                                                const SizedBox(height: 10),

                                                const Text(
                                                  'اختر هذه الفئة لرحلتك',
                                                  textAlign: TextAlign.right,
                                                  style: TextStyle(
                                                    color: Colors.grey,
                                                    fontSize: 12,
                                                  ),
                                                ),

                                                const SizedBox(height: 8),

                                                if (category.fare != null &&
                                                    category.fare!.isNotEmpty)
                                                  Text(
                                                    'السعر الأساسي: ${category.fare!.first.baseFare ?? 0}',
                                                    textAlign: TextAlign.right,
                                                    style: const TextStyle(
                                                      color: Colors.grey,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 10),

                                      SizedBox(
                                        width: double.infinity,
                                        height: 48,
                                        child: OutlinedButton(
                                          onPressed: () {
                                            rideController
                                                .setRideCategoryIndex(index);

                                            Get.back();
                                          },
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: primaryColor,
                                            side: BorderSide(
                                              color: primaryColor,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                              BorderRadius.circular(13),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment.center,
                                            children: [
                                              if (isSelected) ...[
                                                const Icon(
                                                  Icons.check_circle,
                                                  size: 18,
                                                ),
                                                const SizedBox(width: 7),
                                              ],
                                              Text(
                                                isSelected
                                                    ? 'تم اختيار السيارة'
                                                    : 'اختيار السيارة',
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
