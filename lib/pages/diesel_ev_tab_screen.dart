import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/pages/desial_price.dart';
import 'package:usa_gas_price/pages/ev_price.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';
import 'package:usa_gas_price/time/time_setup_screen.dart';

class DieselEvTabScreen extends StatefulWidget {
  final int initialIndex;

  const DieselEvTabScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<DieselEvTabScreen> createState() => _DieselEvTabScreenState();
}

class _DieselEvTabScreenState extends State<DieselEvTabScreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialIndex,
      child: Scaffold(
        backgroundColor: AppColors.cream,
        appBar: AppBar(
          leadingWidth: 50,
          backgroundColor: AppColors.ink,
          elevation: 0,
          centerTitle: true,
          title: Text(
            "USA Diesel & EV Prices",
            style: AppTextStyles.display(
              color: Colors.white,
              fontSize: 18.0,
              fontWeight: FontWeight.w600,
            ),
          ),
          iconTheme: const IconThemeData(color: Colors.white),
          actions: [
            IconButton(
              icon: const Icon(
                Icons.access_time_outlined,
                color: AppColors.goldTint,
              ),
              onPressed: () {
                Get.to(() => const TimeSetupScreen());
              },
            ).paddingOnly(bottom: 5),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(52),
            child: Container(
              margin: const EdgeInsets.only(left: 6, right: 6, bottom: 8),
              padding: const EdgeInsets.all(3),
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.inkSoft.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(
                  color: AppColors.line.withValues(alpha: 0.25),
                  width: 1.0,
                ),
              ),
              child: TabBar(
                indicator: BoxDecoration(
                  color: AppColors.brick,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.brick.withValues(alpha: 0.35),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: AppColors.navUnselected,
                labelStyle: AppTextStyles.eyebrow(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
                unselectedLabelStyle: AppTextStyles.eyebrow(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                ),
                tabs: const [
                  Tab(
                    iconMargin: EdgeInsets.zero,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.oil_barrel_rounded, size: 17),
                        SizedBox(width: 8),
                        Text("Diesel"),
                      ],
                    ),
                  ),
                  Tab(
                    iconMargin: EdgeInsets.zero,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.electric_bolt_rounded, size: 17),
                        SizedBox(width: 8),
                        Text("EV Charging"),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: const TabBarView(
          physics: NeverScrollableScrollPhysics(),
          children: [
            DesialPrice(showAppBar: false),
            EvPrice(showAppBar: false),
          ],
        ),
      ),
    );
  }
}
