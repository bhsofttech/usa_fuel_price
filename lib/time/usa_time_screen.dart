import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/controller/google_ads_controller.dart';
import 'package:usa_gas_price/controller/time_controller.dart'
    show TimeController;
import 'package:usa_gas_price/time/favorite_screen.dart';
import 'package:usa_gas_price/widgets/time_card.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

class USATimeScreen extends StatefulWidget {
  const USATimeScreen({super.key});

  @override
  State<USATimeScreen> createState() => _USATimeScreenState();
}

class _USATimeScreenState extends State<USATimeScreen> {
  final TimeController controller = Get.put(TimeController());
  final ScrollController _scrollController = ScrollController();
  final Color primaryBlue = AppColors.brick;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchTime();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.ink,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'USA',
          style: AppTextStyles.display(
            color: Colors.white,
            fontSize: 18.0,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.appBarAction),
            onPressed: () => controller.fetchTime(),
            tooltip: 'Refresh Time',
          ),
          IconButton(
            icon: const Icon(Icons.favorite_rounded, color: AppColors.appBarAction),
            onPressed: () => Get.to(() => const FavoritesPage(),
                transition: Transition.cupertino),
            tooltip: 'Favorites',
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Obx(() {
        if (controller.showLoading.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.brick,
                ),
                const SizedBox(height: 12),
                FadeIn(
                  child: Text("Syncing...",
                      style: AppTextStyles.body(
                        color: AppColors.textMuted,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      )),
                )
              ],
            ),
          );
        }

        return GetBuilder<TimeController>(
          builder: (ctrl) {
            if (ctrl.usaTimeInfo.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.access_time_filled_rounded,
                        size: 56, color: AppColors.textMuted.withValues(alpha: 0.5)),
                    const SizedBox(height: 12),
                    Text("No Time Data Available",
                        style: AppTextStyles.display(
                          fontSize: 18,
                          color: AppColors.ink,
                          fontWeight: FontWeight.w600,
                        )),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: () => ctrl.fetchTime(),
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text("Retry"),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.brick,
                        textStyle: AppTextStyles.body(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  ],
                ),
              );
            }

            return ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.zero,
              itemCount: ctrl.usaTimeInfo.length,
              itemBuilder: (context, index) {
                final item = ctrl.usaTimeInfo[index];
                final isFav = ctrl.favorites.any((e) =>
                    e.city.trim().toLowerCase() == item.city.trim().toLowerCase());

                return TimeCard(
                  item: item,
                  isFav: isFav,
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
        );
      }),
    );
  }
}
