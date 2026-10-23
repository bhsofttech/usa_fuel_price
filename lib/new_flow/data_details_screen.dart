import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/controller/update_controller.dart';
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
  FirebaseAnalytics analytics = FirebaseAnalytics.instance;

  final Color primaryBlue = AppColors.brick;
  final Color backgroundGray = AppColors.cream;
  final Color cardWhite = AppColors.card;
  final Color textPrimary = AppColors.ink;
  final Color textSecondary = AppColors.textMuted;

  @override
  void initState() {
    super.initState();
    callApi();
    analytics.logScreenView(screenName: widget.title);
  }

  Future<void> callApi() async {
    await _updateController.getData(widget.endPoint);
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
          widget.title,
          style: AppTextStyles.display(
            color: Colors.white,
            fontSize: 18.0,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white, size: 20),
          onPressed: () => Get.back(),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: Obx(
          () {
            return _updateController.showDataLoading.value
                ? Center(child: CircularProgressIndicator(color: primaryBlue))
                : Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6.0, vertical: 12.0),
                    child: Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: cardWhite,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 15,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Sticky First Column (Fixed)
                            Column(
                              children: [
                                for (int i = 0;
                                    i < _updateController.getdata.length;
                                    i++)
                                  _buildDataContainer(
                                    i: i,
                                    title: _updateController.getdata[i].one,
                                    isFirstColumn: true,
                                    isHeader: i == 0,
                                  ),
                              ],
                            ),
                            // Scrollable Remaining Columns
                            Expanded(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                child: Row(
                                  children: [
                                    _buildColumn([
                                      for (var d in _updateController.getdata)
                                        d.two
                                    ]),
                                    _buildColumn([
                                      for (var d in _updateController.getdata)
                                        d.three
                                    ]),
                                    _buildColumn([
                                      for (var d in _updateController.getdata)
                                        d.four
                                    ]),
                                    _buildColumn([
                                      for (var d in _updateController.getdata)
                                        d.five
                                    ]),
                                    _buildColumn([
                                      for (var d in _updateController.getdata)
                                        d.six
                                    ]),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
          },
        ),
      ),
    );
  }

  Widget _buildColumn(List<String> data) {
    return Column(
      children: [
        for (int i = 0; i < data.length; i++)
          _buildDataContainer(
            i: i,
            title: data[i],
            isHeader: i == 0,
          ),
      ],
    );
  }

  Widget _buildDataContainer({
    required int i,
    required String title,
    bool isFirstColumn = false,
    bool isHeader = false,
  }) {
    final bool isEven = i % 2 == 0;

    return Container(
      height: 52, // Guaranteed uniform height for alignment
      width: isFirstColumn ? 140 : 110, // Consistent column widths
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: isHeader
            ? AppColors.brick.withOpacity(0.08)
            : isEven
                ? Colors.transparent
                : AppColors.cream.withOpacity(0.5),
        border: const Border(
          bottom: BorderSide(
            color: AppColors.line,
            width: 0.5,
          ),
          right: BorderSide(
            color: AppColors.line,
            width: 0.5,
          ),
        ),
      ),
      child: Text(
        title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: isHeader
            ? AppTextStyles.eyebrow(
                color: AppColors.brick,
                fontSize: 12.0,
                fontWeight: FontWeight.bold,
              )
            : AppTextStyles.tabularPrice(
                fontSize: 12.5,
                fontWeight: isFirstColumn ? FontWeight.w600 : FontWeight.w400,
                color: AppColors.ink,
              ),
      ),
    );
  }
}
