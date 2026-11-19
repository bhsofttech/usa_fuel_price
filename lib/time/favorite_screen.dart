import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/widgets/time_card.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

import '../controller/google_ads_controller.dart';
import '../controller/time_controller.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final TimeController controller = Get.isRegistered<TimeController>()
        ? Get.find<TimeController>()
        : Get.put(TimeController());
    WidgetsBinding.instance
        .addPostFrameCallback((_) => controller.loadFavorites());

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.ink,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Favorites',
          style: AppTextStyles.display(
            color: Colors.white,
            fontSize: 18.0,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: GetBuilder<TimeController>(
          builder: (ctrl) {
            if (ctrl.favorites.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.favorite_outline_rounded,
                          size: 56, color: AppColors.textMuted.withValues(alpha: 0.5)),
                      const SizedBox(height: 12),
                      Text("No Favorites Yet",
                          style: AppTextStyles.display(
                            color: AppColors.ink,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          )),
                      const SizedBox(height: 6),
                      Text("Tap the heart icon on any world clock to save it here for quick access.",
                          textAlign: TextAlign.center,
                          style: AppTextStyles.body(
                            color: AppColors.textMuted,
                            fontSize: 14,
                          )),
                    ],
                  ),
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.only(top: 12),
              itemCount: ctrl.favorites.length,
              itemBuilder: (context, index) {
                final item = ctrl.favorites[index];
                return TimeCard(
                  item: item,
                  isFav: true, // Always fav in fav page
                  onFavTap: () async {
                    Get.find<GoogleAdsController>().navigateWithAd(
                        onAction: () async {
                      await ctrl.saveFavorites(info: item);
                    });
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
