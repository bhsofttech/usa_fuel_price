import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/controller/google_ads_controller.dart';
import 'package:usa_gas_price/time/favorite_screen.dart';
import 'package:usa_gas_price/widgets/time_card.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

import '../controller/time_controller.dart';

class WorldClockScreen extends StatefulWidget {
  const WorldClockScreen({super.key});

  @override
  State<WorldClockScreen> createState() => _WorldClockScreenState();
}

class _WorldClockScreenState extends State<WorldClockScreen> {
  final TimeController controller = Get.put(TimeController());
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> continents = const [
    {'name': 'All'},
    {'name': 'USA'},
    {'name': 'Europe'},
    {'name': 'Asia'},
    {'name': 'North America'},
    {'name': 'South America'},
    {'name': 'Africa'},
    {'name': 'Australia'},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: continents.length,
      child: Scaffold(
        backgroundColor: AppColors.cream,
        appBar: AppBar(
          backgroundColor: AppColors.ink,
          elevation: 0,
          centerTitle: true,
          title: Text(
            'World Clock',
            style: AppTextStyles.display(
              color: Colors.white,
              fontSize: 18.0,
              fontWeight: FontWeight.w600,
            ),
          ),
          iconTheme: const IconThemeData(color: Colors.white),
          actions: [
            IconButton(
              icon: const Icon(Icons.favorite_rounded,
                  color: AppColors.appBarAction),
              onPressed: () => Get.to(() => const FavoritesPage(),
                  transition: Transition.cupertino),
              tooltip: 'Favorites',
            ),
            const SizedBox(width: 12),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Search Bar
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.line.withValues(alpha: 0.8),
                      width: 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.ink.withValues(alpha: 0.04),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => controller.onSearchChanged(val),
                    style: AppTextStyles.body(
                      color: AppColors.ink,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search city, state, or country...',
                      hintStyle: AppTextStyles.body(
                        color: AppColors.textMuted.withValues(alpha: 0.8),
                        fontSize: 14.0,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.iconMuted,
                        size: 22,
                      ),
                      suffixIcon: GetBuilder<TimeController>(
                        builder: (ctrl) {
                          if (ctrl.isSearching) {
                            return IconButton(
                              icon: const Icon(Icons.clear_rounded,
                                  color: AppColors.iconMuted, size: 20),
                              onPressed: () {
                                _searchController.clear();
                                ctrl.clearSearch();
                              },
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                      border: InputBorder.none,
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 13),
                    ),
                  ),
                ),
              ),

              // Dynamic Body: Search Results or Region Tabs
              Expanded(
                child: GetBuilder<TimeController>(
                  builder: (ctrl) {
                    if (ctrl.isSearching) {
                      return _buildSearchResults(ctrl);
                    }

                    return Column(
                      children: [
                        TabBar(
                          isScrollable: true,
                          tabAlignment: TabAlignment.start,
                          indicatorColor: AppColors.brick,
                          labelColor: AppColors.brick,
                          unselectedLabelColor: AppColors.textMuted,
                          dividerColor: Colors.transparent,
                          labelStyle: AppTextStyles.display(
                            color: AppColors.brick,
                            fontSize: 15.0,
                            fontWeight: FontWeight.w600,
                          ),
                          unselectedLabelStyle: AppTextStyles.body(
                            color: AppColors.textMuted,
                            fontSize: 14.0,
                            fontWeight: FontWeight.w500,
                          ),
                          tabs: continents
                              .map((e) => Tab(text: e['name']))
                              .toList(),
                        ),
                        const SizedBox(height: 4),
                        Expanded(
                          child: TabBarView(
                            children: continents
                                .map((e) => ContinentTimeList(
                                      regionName: e['name']!,
                                    ))
                                .toList(),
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
      ),
    );
  }

  Widget _buildSearchResults(TimeController ctrl) {
    if (ctrl.searchResults.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 56,
                color: AppColors.textMuted.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 12),
              Text(
                "No Cities Found",
                style: AppTextStyles.display(
                  color: AppColors.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "No results matching \"${ctrl.searchQuery}\". Try checking the spelling or search by country/state.",
                textAlign: TextAlign.center,
                style: AppTextStyles.body(
                  color: AppColors.textMuted,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
          child: Text(
            "Found ${ctrl.searchResults.length} cities matching \"${ctrl.searchQuery}\"",
            style: AppTextStyles.eyebrow(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: ctrl.searchResults.length,
            itemBuilder: (context, index) {
              final item = ctrl.searchResults[index];
              final isFav =
                  ctrl.favorites.any((e) => e.city.toLowerCase() == item.city.toLowerCase());
              return TimeCard(
                item: item,
                isFav: isFav,
                onFavTap: () async {
                  Get.find<GoogleAdsController>().navigateWithAd(
                    onAction: () async {
                      await ctrl.saveFavorites(info: item);
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class ContinentTimeList extends StatefulWidget {
  final String regionName;

  const ContinentTimeList({
    super.key,
    required this.regionName,
  });

  @override
  State<ContinentTimeList> createState() => _ContinentTimeListState();
}

class _ContinentTimeListState extends State<ContinentTimeList>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    final TimeController controller = Get.find();
    if (controller.continentData[widget.regionName] == null ||
        controller.continentData[widget.regionName]!.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.fetchContinentTime(widget.regionName);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return GetBuilder<TimeController>(
      builder: (controller) {
        bool isLoading = controller.continentLoading[widget.regionName] == true;
        var data = controller.continentData[widget.regionName] ?? [];

        if (isLoading) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.brick,
                ),
                const SizedBox(height: 16),
                FadeIn(
                  child: Text(
                    "Loading ${widget.regionName}...",
                    style: AppTextStyles.body(
                      color: AppColors.textMuted,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        if (data.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.public_off,
                  size: 64,
                  color: AppColors.textMuted.withValues(alpha: 0.4),
                ),
                const SizedBox(height: 16),
                Text(
                  "No data for ${widget.regionName}",
                  style: AppTextStyles.display(
                    fontSize: 16,
                    color: AppColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () =>
                      controller.fetchContinentTime(widget.regionName),
                  child: Text(
                    "Retry",
                    style: AppTextStyles.body(
                      color: AppColors.brick,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              ],
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.zero,
          itemCount: data.length,
          itemBuilder: (context, index) {
            final item = data[index];
            final isFav = controller.favorites.any((e) => e.city.toLowerCase() == item.city.toLowerCase());
            return TimeCard(
              item: item,
              isFav: isFav,
              onFavTap: () async {
                Get.find<GoogleAdsController>().navigateWithAd(
                  onAction: () async {
                    await controller.saveFavorites(info: item);
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}
