import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/controller/trip_controller.dart';
import 'package:usa_gas_price/model/trip_model.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

/// Comprehensive Searchable US City Selection Modal
/// Covers 29,738 US cities across all 50 states and territories.
class CitySearchDialog extends StatefulWidget {
  final String title;
  final CityLocation? disabledCity; // City that cannot be chosen (e.g. same as from/to)

  const CitySearchDialog({
    super.key,
    required this.title,
    this.disabledCity,
  });

  static Future<CityLocation?> show({
    required BuildContext context,
    required String title,
    CityLocation? disabledCity,
  }) {
    return showModalBottomSheet<CityLocation>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CitySearchDialog(
        title: title,
        disabledCity: disabledCity,
      ),
    );
  }

  @override
  State<CitySearchDialog> createState() => _CitySearchDialogState();
}

class _CitySearchDialogState extends State<CitySearchDialog> {
  final TextEditingController _searchController = TextEditingController();
  final TripController _tripController = Get.isRegistered<TripController>()
      ? Get.find<TripController>()
      : Get.put(TripController());
  Timer? _debounceTimer;
  String? _selectedState;

  @override
  void initState() {
    super.initState();
    // Load states and initial list covering all US cities
    _tripController.loadStates();
    _tripController.searchCities(
      '',
      stateFilter: _selectedState,
      limit: 50,
      offset: 0,
      disabledCity: widget.disabledCity,
      append: false,
    );
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 60), () {
      if (mounted) {
        _tripController.searchCities(
          query,
          stateFilter: _selectedState,
          limit: 50,
          offset: 0,
          disabledCity: widget.disabledCity,
          append: false,
        );
      }
    });
  }

  void _loadMoreCities() {
    final currentLength = _tripController.citySearchResults.length;
    _tripController.searchCities(
      _searchController.text,
      stateFilter: _selectedState,
      limit: 50,
      offset: currentLength,
      disabledCity: widget.disabledCity,
      append: true,
    );
  }

  void _onSelectState(String? stateName) {
    setState(() {
      _selectedState = stateName;
    });
    _tripController.searchCities(
      _searchController.text,
      stateFilter: _selectedState,
      limit: 50,
      offset: 0,
      disabledCity: widget.disabledCity,
      append: false,
    );
  }

  Widget _buildStateFilterBar() {
    return Obx(() {
      final states = _tripController.availableStates;
      return Container(
        height: 38,
        margin: const EdgeInsets.only(top: 2, bottom: 8),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: states.length + 1,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final isAll = index == 0;
            final stateName = isAll ? 'All States (29,738)' : states[index - 1];
            final isSelected = isAll
                ? (_selectedState == null || _selectedState!.isEmpty)
                : _selectedState == states[index - 1];

            return FilterChip(
              label: Text(
                stateName,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : AppColors.ink,
                ),
              ),
              selected: isSelected,
              selectedColor: AppColors.brick,
              backgroundColor: AppColors.card,
              checkmarkColor: Colors.white,
              showCheckmark: false,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(
                  color: isSelected ? AppColors.brick : AppColors.line,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              onSelected: (_) {
                _onSelectState(isAll ? null : states[index - 1]);
              },
            );
          },
        ),
      );
    });
  }

  Widget _buildResultCountHeader() {
    return Obx(() {
      final total = _tripController.totalCityMatches.value;
      final currentCount = _tripController.citySearchResults.length;
      final stateLabel = (_selectedState != null && _selectedState!.isNotEmpty)
          ? 'in $_selectedState'
          : 'across all 50 US States';

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                _searchController.text.isNotEmpty
                    ? 'Found $total matching cities $stateLabel'
                    : 'Covering $total cities $stateLabel',
                style: AppTextStyles.caption(
                  fontSize: 11.5,
                  color: AppColors.textMuted,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (currentCount > 0 && currentCount < total)
              Text(
                'Showing $currentCount of $total',
                style: AppTextStyles.caption(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brick,
                ),
              ),
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.cream,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Drag handle
              Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: AppTextStyles.display(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        Text(
                          '29,738 US Cities • All 50 States (Offline)',
                          style: AppTextStyles.caption(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: AppColors.ink),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),

              // Search Input Field
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: TextField(
                  controller: _searchController,
                  autofocus: false,
                  keyboardType: TextInputType.text,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.search,
                  style: AppTextStyles.body(fontSize: 15),
                  decoration: InputDecoration(
                    hintText: 'Search any US city or state (e.g., Dallas, Seattle, Miami)...',
                    hintStyle: AppTextStyles.hint(fontSize: 13),
                    prefixIcon:
                        const Icon(Icons.search_rounded, color: AppColors.brick),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              _tripController.searchCities(
                                '',
                                stateFilter: _selectedState,
                                limit: 50,
                                offset: 0,
                                disabledCity: widget.disabledCity,
                                append: false,
                              );
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.card,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.line),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: AppColors.brick, width: 1.5),
                    ),
                  ),
                  onChanged: (val) {
                    setState(() {});
                    _onSearchChanged(val);
                  },
                ),
              ),

              // State Filter Chips
              _buildStateFilterBar(),

              // Result Count / Status Subtitle
              _buildResultCountHeader(),

              const SizedBox(height: 4),

              // Results List with Infinite Scroll
              Expanded(
                child: Obx(() {
                  if (_tripController.isSearchingCities.value) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SpinKitFadingCircle(
                              color: AppColors.brick, size: 38.0),
                          SizedBox(height: 12),
                          Text(
                            'Searching 29,738 US cities...',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (_tripController.citySearchError.isNotEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.cloud_off_rounded,
                                size: 44, color: AppColors.brick),
                            const SizedBox(height: 12),
                            Text(
                              _tripController.citySearchError.value,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.body(
                                  color: AppColors.ink, fontSize: 14),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton(
                              onPressed: () => _tripController.searchCities(
                                _searchController.text,
                                stateFilter: _selectedState,
                                limit: 50,
                                offset: 0,
                                disabledCity: widget.disabledCity,
                                append: false,
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.ink,
                              ),
                              child: const Text('Retry Search',
                                  style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (_tripController.citySearchResults.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.search_off_rounded,
                                size: 48, color: AppColors.textMuted),
                            const SizedBox(height: 12),
                            Text(
                              'No US cities found matching "${_searchController.text}"',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.body(
                                  fontSize: 14, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Try searching by city name, state name, or 2-letter code (e.g., "Austin", "Texas", "TX")',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.caption(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return NotificationListener<ScrollNotification>(
                    onNotification: (scrollInfo) {
                      if (scrollInfo.metrics.pixels >=
                              scrollInfo.metrics.maxScrollExtent - 250 &&
                          !_tripController.isLoadingMoreCities.value &&
                          !_tripController.isSearchingCities.value &&
                          _tripController.citySearchResults.length <
                              _tripController.totalCityMatches.value) {
                        _loadMoreCities();
                      }
                      return false;
                    },
                    child: ListView.separated(
                      controller: scrollController,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      itemCount: _tripController.citySearchResults.length +
                          (_tripController.isLoadingMoreCities.value ? 1 : 0),
                      separatorBuilder: (_, __) => const Divider(
                        height: 1,
                        color: AppColors.line,
                      ),
                      itemBuilder: (context, index) {
                        if (index >= _tripController.citySearchResults.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            child: Center(
                              child: SpinKitFadingCircle(
                                  color: AppColors.brick, size: 24.0),
                            ),
                          );
                        }

                        final city = _tripController.citySearchResults[index];
                        final isDisabled = widget.disabledCity != null &&
                            (city == widget.disabledCity ||
                                (city.name.toLowerCase() ==
                                        widget.disabledCity!.name.toLowerCase() &&
                                    city.state.toLowerCase() ==
                                        widget.disabledCity!.state
                                            .toLowerCase()));

                        return ListTile(
                          enabled: !isDisabled,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isDisabled
                                  ? AppColors.line.withValues(alpha: 0.3)
                                  : AppColors.card,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.line),
                            ),
                            child: Icon(
                              Icons.place_rounded,
                              size: 20,
                              color: isDisabled
                                  ? AppColors.textMuted
                                  : AppColors.brick,
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  city.name,
                                  style: AppTextStyles.body(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    color: isDisabled
                                        ? AppColors.textMuted
                                        : AppColors.ink,
                                  ),
                                ),
                              ),
                              if (city.stateCode.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.cream,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: AppColors.line),
                                  ),
                                  child: Text(
                                    city.stateCode,
                                    style: AppTextStyles.eyebrow(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brick,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          subtitle: isDisabled
                              ? const Text(
                                  'Cannot be chosen as both start and destination',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.brick,
                                    fontWeight: FontWeight.w600,
                                  ),
                                )
                              : Text(
                                  city.state, // SHOW ONLY USA STATE NAME
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.caption(
                                    fontSize: 12.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                          onTap: isDisabled
                              ? null
                              : () {
                                  Navigator.of(context).pop(city);
                                },
                        );
                      },
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }
}
