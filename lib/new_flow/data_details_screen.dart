import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/controller/update_controller.dart';
import 'package:usa_gas_price/model/data_info.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

class DataDetailsScreen extends StatefulWidget {
  final String endPoint;
  final String title;
  const DataDetailsScreen(
      {super.key, required this.endPoint, required this.title});

  @override
  State<DataDetailsScreen> createState() => _DataDetailsScreenState();
}

class _DataDetailsScreenState extends State<DataDetailsScreen> {
  final UpdateController _updateController = Get.find();

  final ScrollController _horizontalScrollController = ScrollController();
  final ScrollController _verticalScrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  bool _isSearchActive = false;
  String _searchQuery = "";
  bool _canScrollRight = true;
  bool _canScrollLeft = false;

  final double _colFirstWidth = 148.0;
  final double _colOtherWidth = 115.0;
  final double _rowHeight = 46.0;
  final double _headerHeight = 48.0;

  @override
  void initState() {
    super.initState();
    _horizontalScrollController.addListener(_onHorizontalScroll);
    _searchController.addListener(_onSearchChanged);

    // Initial load
    _fetchData();
    _logScreen();
  }

  void _logScreen() {
    try {
      FirebaseAnalytics.instance.logScreenView(screenName: widget.title);
    } catch (_) {
      // Firebase may not be initialized in test or offline environment
    }
  }

  @override
  void dispose() {
    _horizontalScrollController.removeListener(_onHorizontalScroll);
    _horizontalScrollController.dispose();
    _verticalScrollController.dispose();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    _updateController.showDataLoading.value = true;
    _updateController.getdata.clear();
    await _updateController.getData(widget.endPoint);
    _scheduleScrollCheck();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.trim();
    });
    _scheduleScrollCheck();
  }

  void _onHorizontalScroll() {
    if (!_horizontalScrollController.hasClients) return;
    final maxScroll = _horizontalScrollController.position.maxScrollExtent;
    final currentScroll = _horizontalScrollController.position.pixels;
    final canRight = currentScroll < (maxScroll - 8);
    final canLeft = currentScroll > 8;

    if (canRight != _canScrollRight || canLeft != _canScrollLeft) {
      setState(() {
        _canScrollRight = canRight;
        _canScrollLeft = canLeft;
      });
    }
  }

  void _scheduleScrollCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_horizontalScrollController.hasClients) {
        final maxScroll = _horizontalScrollController.position.maxScrollExtent;
        final currentScroll = _horizontalScrollController.position.pixels;
        final canRight = maxScroll > 8 && currentScroll < (maxScroll - 8);
        final canLeft = currentScroll > 8;
        if (canRight != _canScrollRight || canLeft != _canScrollLeft) {
          setState(() {
            _canScrollRight = canRight;
            _canScrollLeft = canLeft;
          });
        }
      }
    });
  }

  void _scrollHorizontally({required bool forward}) {
    if (!_horizontalScrollController.hasClients) return;
    final current = _horizontalScrollController.offset;
    final max = _horizontalScrollController.position.maxScrollExtent;
    const step = 140.0;
    final target = forward
        ? (current + step).clamp(0.0, max)
        : (current - step).clamp(0.0, max);

    _horizontalScrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  List<int> _getActiveColumns(List<DataInfo> data) {
    if (data.isEmpty) return [];
    final List<int> active = [];
    if (data.any((d) => d.two.trim().isNotEmpty)) active.add(2);
    if (data.any((d) => d.three.trim().isNotEmpty)) active.add(3);
    if (data.any((d) => d.four.trim().isNotEmpty)) active.add(4);
    if (data.any((d) => d.five.trim().isNotEmpty)) active.add(5);
    if (data.any((d) => d.six.trim().isNotEmpty)) active.add(6);
    return active;
  }

  String _getValue(DataInfo item, int colIndex) {
    switch (colIndex) {
      case 1:
        return item.one;
      case 2:
        return item.two;
      case 3:
        return item.three;
      case 4:
        return item.four;
      case 5:
        return item.five;
      case 6:
        return item.six;
      default:
        return "";
    }
  }

  bool _isNegative(String val) {
    final trimmed = val.trim();
    if (!trimmed.startsWith('-')) return false;
    final numStr = trimmed.substring(1).trim().replaceAll('%', '');
    return double.tryParse(numStr) != null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Obx(() {
          if (_updateController.showDataLoading.value) {
            return _buildLoadingState();
          }

          if (_updateController.getdata.isEmpty) {
            return _buildErrorOrEmptyState();
          }

          final allRows = _updateController.getdata;
          final headerRow = allRows.first;
          final rawDataRows = allRows.length > 1 ? allRows.sublist(1) : <DataInfo>[];

          // Filter by search query
          final filteredRows = _searchQuery.isEmpty
              ? rawDataRows
              : rawDataRows.where((row) {
                  final q = _searchQuery.toLowerCase();
                  return row.one.toLowerCase().contains(q) ||
                      row.two.toLowerCase().contains(q) ||
                      row.three.toLowerCase().contains(q) ||
                      row.four.toLowerCase().contains(q);
                }).toList();

          final displayList = [headerRow, ...filteredRows];
          final activeCols = _getActiveColumns(displayList);

          return RefreshIndicator(
            color: AppColors.brick,
            backgroundColor: AppColors.card,
            onRefresh: _fetchData,
            child: Column(
              children: [
                // Search bar if open
                if (_isSearchActive) _buildSearchBar(),

                // Scroll affordance indicator & record stats bar
                _buildScrollHintBar(
                  totalRecords: rawDataRows.length,
                  filteredCount: filteredRows.length,
                  hasColumnsToScroll: activeCols.length > 2,
                ),

                // Main Table Container
                Expanded(
                  child: filteredRows.isEmpty && _searchQuery.isNotEmpty
                      ? _buildNoSearchResults()
                      : Padding(
                          padding: const EdgeInsets.fromLTRB(10, 4, 10, 12),
                          child: _buildTableCard(
                            displayList: displayList,
                            activeCols: activeCols,
                          ),
                        ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.ink,
      elevation: 0,
      centerTitle: true,
      title: Text(
        widget.title,
        style: AppTextStyles.display(
          color: Colors.white,
          fontSize: 17.0,
          fontWeight: FontWeight.w600,
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded,
            color: Colors.white, size: 20),
        onPressed: () => Get.back(),
      ),
      actions: [
        IconButton(
          tooltip: _isSearchActive ? "Close search" : "Search country",
          icon: Icon(
            _isSearchActive ? Icons.close_rounded : Icons.search_rounded,
            color: Colors.white,
            size: 22,
          ),
          onPressed: () {
            setState(() {
              _isSearchActive = !_isSearchActive;
              if (!_isSearchActive) {
                _searchController.clear();
                _searchQuery = "";
              }
            });
          },
        ),
        IconButton(
          tooltip: "Refresh data",
          icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 22),
          onPressed: _fetchData,
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: AppColors.inkSoft.withOpacity(0.08),
      child: TextField(
        controller: _searchController,
        autofocus: true,
        style: AppTextStyles.body(color: AppColors.ink, fontSize: 14),
        decoration: InputDecoration(
          hintText: "Search by country name...",
          hintStyle: AppTextStyles.body(color: AppColors.textMuted, fontSize: 13),
          prefixIcon: const Icon(Icons.search_rounded,
              color: AppColors.brick, size: 20),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  onPressed: () => _searchController.clear(),
                )
              : null,
          filled: true,
          fillColor: AppColors.card,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.line.withOpacity(0.8)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.line.withOpacity(0.8)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.brick, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildScrollHintBar({
    required int totalRecords,
    required int filteredCount,
    required bool hasColumnsToScroll,
  }) {
    final countLabel = _searchQuery.isNotEmpty
        ? "$filteredCount of $totalRecords results"
        : "$totalRecords records";

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line.withOpacity(0.6), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Total items count badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.ink.withOpacity(0.07),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.public_rounded,
                    size: 14, color: AppColors.inkSoft),
                const SizedBox(width: 5),
                Text(
                  countLabel,
                  style: AppTextStyles.caption(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w600,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Prominent Scroll Horizontally indicator button
          if (hasColumnsToScroll)
            Flexible(
              child: InkWell(
                onTap: () => _scrollHorizontally(forward: _canScrollRight),
                borderRadius: BorderRadius.circular(20),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4.5),
                  decoration: BoxDecoration(
                    color: _canScrollRight
                        ? AppColors.brick.withOpacity(0.12)
                        : AppColors.ink.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _canScrollRight
                          ? AppColors.brick.withOpacity(0.35)
                          : AppColors.line,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _canScrollRight
                            ? Icons.swap_horiz_rounded
                            : Icons.check_circle_outline_rounded,
                        size: 15,
                        color: _canScrollRight
                            ? AppColors.brick
                            : AppColors.positiveGreen,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          _canScrollRight
                              ? "Swipe for more"
                              : "All columns",
                          style: AppTextStyles.caption(
                            color: _canScrollRight
                                ? AppColors.brick
                                : AppColors.inkSoft,
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (_canScrollRight) ...[
                        const SizedBox(width: 3),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 13,
                          color: AppColors.brick,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTableCard({
    required List<DataInfo> displayList,
    required List<int> activeCols,
  }) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line.withOpacity(0.7), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Scrollable table area wrapped in Scrollbar
          Scrollbar(
            controller: _horizontalScrollController,
            thumbVisibility: true,
            trackVisibility: true,
            thickness: 4.0,
            radius: const Radius.circular(8),
            child: SingleChildScrollView(
              controller: _verticalScrollController,
              physics: const BouncingScrollPhysics(),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sticky First Column (Fixed Country)
                  Container(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.07),
                          blurRadius: 6,
                          offset: const Offset(3, 0),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        for (int i = 0; i < displayList.length; i++)
                          _buildCell(
                            i: i,
                            text: displayList[i].one,
                            isFirstColumn: true,
                            isHeader: i == 0,
                          ),
                      ],
                    ),
                  ),

                  // Scrollable Remaining Columns
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _horizontalScrollController,
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: [
                          for (final colIndex in activeCols)
                            _buildColumn(
                              displayList: displayList,
                              colIndex: colIndex,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Right edge soft gradient fade to indicate more columns
          if (_canScrollRight)
            Positioned(
              top: 0,
              bottom: 0,
              right: 0,
              child: IgnorePointer(
                child: Container(
                  width: 26,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        AppColors.card.withOpacity(0.0),
                        AppColors.card.withOpacity(0.9),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // Floating Scroll Action Cue Icon Button (top right corner of the table)
          if (activeCols.length > 2)
            Positioned(
              top: 6,
              right: 8,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _scrollHorizontally(forward: _canScrollRight),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4.5),
                    decoration: BoxDecoration(
                      color: AppColors.ink.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _canScrollRight
                              ? Icons.arrow_forward_rounded
                              : Icons.arrow_back_rounded,
                          color: AppColors.goldTint,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _canScrollRight ? "More" : "Start",
                          style: AppTextStyles.caption(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildColumn({
    required List<DataInfo> displayList,
    required int colIndex,
  }) {
    return Column(
      children: [
        for (int i = 0; i < displayList.length; i++)
          _buildCell(
            i: i,
            text: _getValue(displayList[i], colIndex),
            isFirstColumn: false,
            isHeader: i == 0,
          ),
      ],
    );
  }

  Widget _buildCell({
    required int i,
    required String text,
    required bool isFirstColumn,
    required bool isHeader,
  }) {
    final width = isFirstColumn ? _colFirstWidth : _colOtherWidth;
    final height = isHeader ? _headerHeight : _rowHeight;

    // Header styling
    if (isHeader) {
      return Container(
        width: width,
        height: height,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.ink,
          border: Border(
            bottom: const BorderSide(
              color: AppColors.gold,
              width: 1.5,
            ),
            right: BorderSide(
              color: isFirstColumn
                  ? AppColors.inkSoft
                  : Colors.white.withOpacity(0.12),
              width: isFirstColumn ? 1.5 : 0.5,
            ),
          ),
        ),
        child: Row(
          children: [
            if (isFirstColumn) ...[
              const Icon(Icons.public_rounded,
                  size: 14, color: AppColors.goldTint),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: Text(
                text,
                style: AppTextStyles.body(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (!isFirstColumn)
              Icon(
                Icons.unfold_more_rounded,
                size: 13,
                color: Colors.white.withOpacity(0.4),
              ),
          ],
        ),
      );
    }

    // Normal data row styling
    final isNegativeVal = !isFirstColumn && _isNegative(text);
    final isZebra = i % 2 == 1;

    final cellBg = isZebra
        ? AppColors.cream.withOpacity(0.45)
        : AppColors.card;

    final cellTextColor = isFirstColumn
        ? AppColors.ink
        : isNegativeVal
            ? AppColors.negativeRed
            : AppColors.inkSoft;

    return Container(
      width: width,
      height: height,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: cellBg,
        border: Border(
          bottom: BorderSide(
            color: AppColors.line.withOpacity(0.35),
            width: 0.5,
          ),
          right: BorderSide(
            color: isFirstColumn
                ? AppColors.line.withOpacity(0.8)
                : AppColors.line.withOpacity(0.25),
            width: isFirstColumn ? 1.5 : 0.5,
          ),
        ),
      ),
      child: isNegativeVal
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.arrow_drop_down_rounded,
                  color: AppColors.negativeRed,
                  size: 16,
                ),
                Flexible(
                  child: Text(
                    text,
                    style: AppTextStyles.body(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: cellTextColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            )
          : Text(
              text,
              style: AppTextStyles.body(
                fontSize: 12.5,
                fontWeight: isFirstColumn ? FontWeight.w600 : FontWeight.w500,
                color: cellTextColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 38,
            height: 38,
            child: CircularProgressIndicator(
              strokeWidth: 3.0,
              color: AppColors.brick,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "Loading ${widget.title}...",
            style: AppTextStyles.body(
              color: AppColors.ink,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Fetching the latest economic data",
            style: AppTextStyles.caption(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorOrEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.brick.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 40,
                color: AppColors.brick,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "No data available",
              style: AppTextStyles.display(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Could not retrieve economic table data from the server. Check your connection and try again.",
              textAlign: TextAlign.center,
              style: AppTextStyles.body(
                fontSize: 13,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _fetchData,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brick,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(
                "Try Again",
                style: AppTextStyles.body(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoSearchResults() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded,
                size: 48, color: AppColors.textMuted.withOpacity(0.5)),
            const SizedBox(height: 12),
            Text(
              "No countries match '$_searchQuery'",
              textAlign: TextAlign.center,
              style: AppTextStyles.body(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                _searchController.clear();
              },
              child: Text(
                "Clear search",
                style: AppTextStyles.body(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brick,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
