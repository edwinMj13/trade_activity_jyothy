import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:trade_activity/utils/app_utils.dart';
import 'package:trade_activity/viewModel/nav_viewModel.dart';

import '../../components/custom_line_widget.dart';
import '../../res/app_images.dart';
import '../../utils/routes/app_routes.dart';

class MainNavPage extends StatefulWidget {
  const MainNavPage({super.key, required this.child});

  final Widget? child;

  @override
  State<MainNavPage> createState() => _MainNavPageState();
}

class _MainNavPageState extends State<MainNavPage> {
  List<Map<String, dynamic>> tabDetails = AppUtils.tabDetails();
  bool isDrawerOpen = true;

  void _onItemTapped(int index) {
    context.read<NavViewModel>().changeIndex(index);

    final route = tabDetails[index]['path'];
    context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      floatingActionButton: kIsWeb ? null : buildFloatingActionButton(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: kIsWeb
          ? null
          : BottomAppBar(
              shape: const CircularNotchedRectangle(),
              notchMargin: 8,
              padding: EdgeInsets.zero,

              clipBehavior: Clip.none,
              child: buildSelectorMobile(size),
            ),
      body: Row(
        children: [
          if (kIsWeb) buildTabsWeb(size),
          Expanded(child: widget.child ?? const SizedBox()),
        ],
      ),
    );
  }

  Selector<NavViewModel, int> buildSelectorMobile(Size size) {
    return Selector<NavViewModel, int>(
      selector: (context, vm) => vm.index,
      builder: (context, selectedIndex, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: tabLButtonList(selectedIndex, activeColor, inactiveColor, size, false),
        );
      },
    );
  }

  Selector<NavViewModel, int> buildTabsWeb(Size size) {
    final bool isSmallWeb = size.width < 1100;
    final bool isCollapsed = !isDrawerOpen || isSmallWeb;
    final sideBarWidth = size.width * 0.15;
    return Selector<NavViewModel, int>(
      selector: (context, vm) => vm.index,
      builder: (context, selectedIndex, _) {
        print("selectedIndex -- $selectedIndex");
        return Card(
          margin: const EdgeInsets.all(10),
          elevation: 5,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInCubic,
            width: isCollapsed ? 80 : sideBarWidth,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        headerWebWidget(context, size),
                        CustomLineWidget(),
                        AppUtils.verticalSpacer(15),

                        /// side tabs
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          spacing: 10,
                          children: tabLButtonList(
                            selectedIndex,
                            activeColor,
                            inactiveColor,
                            size,
                            isCollapsed,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                /// arrow
                buildOpenCloseDrawerWidget(isSmallWeb),
              ],
            ),
          ),
        );
      },
    );
  }

  Padding headerWebWidget(BuildContext context, Size size) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 10,
        children: [
          /// app icon
          SvgPicture.asset(
            AppImages.appSplashIcon,
            theme: SvgTheme(currentColor: Theme.of(context).primaryColor),
            height: size.height * 0.04,
          ),
          if (isDrawerOpen && size.width >= 1100)
            Expanded(
              child: Text(
                "Trade Activity",
                overflow: TextOverflow.ellipsis,
                softWrap: true,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).primaryColor,
                  fontSize: size.width * 0.012,
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> tabLButtonList(
    int selectedIndex,
    Color activeColor,
    Color inactiveColor,
    Size size,
    bool isCollapsed,
  ) {
    return List.generate(tabDetails.length, (index) {
      return kIsWeb
          ? webTabClickItem(
              icon: tabDetails[index]["icon"] as IconData,
              label: tabDetails[index]["title"],
              isSelected: selectedIndex == tabDetails[index]["index"],
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              onTap: () => _onItemTapped(tabDetails[index]["index"]),
              size: size,
              isCollapsed: isCollapsed,
            )
          : _BottomItem(
              icon: tabDetails[index]["icon"] as IconData,
              label: tabDetails[index]["title"],
              isSelected: selectedIndex == tabDetails[index]["index"],
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              onTap: () => _onItemTapped(tabDetails[index]["index"]),
            );
    });
  }

  FloatingActionButton buildFloatingActionButton(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => context.push(AppRoutes.addActivityRoute),
      elevation: 5,
      shape: const CircleBorder(),
      child: const Icon(Icons.add, color: Colors.white),
    );
  }

  Widget webTabClickItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required Color activeColor,
    required Color inactiveColor,
    required VoidCallback onTap,
    required Size size,
    required bool isCollapsed,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Container(
          decoration: BoxDecoration(
            color: isSelected ? activeColor.withAlpha(50) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                mainAxisAlignment:
                    isCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
                spacing: 10,
                children: [
                  Icon(
                    icon,
                    color: isSelected ? activeColor : inactiveColor,
                    size: size.height * 0.03,
                  ),
                  if (!isCollapsed)
                    Flexible(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isSelected ? activeColor : inactiveColor,
                            ),
                      ),
                    ),

                ],
              ),
            ),
          )),
    );
  }

  Padding buildOpenCloseDrawerWidget(bool isSmallWeb) {
    if (isSmallWeb) return const Padding(padding: EdgeInsets.all(8.0), child: SizedBox(height: 48)); // Keep spacing consistent

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: !isDrawerOpen ? MainAxisAlignment.center : MainAxisAlignment.end,
        children: [
          IconButton(
            onPressed: () {
              setState(() => isDrawerOpen = !isDrawerOpen);
            },
            icon: isDrawerOpen
                ? const Icon(Icons.arrow_back_outlined)
                : const Icon(Icons.arrow_forward_outlined),
          ),
        ],
      ),
    );
  }

  // webTabClickItem({
  //   required IconData icon,
  //   required String label,
  //   required bool isSelected,
  //   required Color activeColor,
  //   required Color inactiveColor,
  //   required VoidCallback onTap,
  //   required Size size,
  // }) {
  //   final double checkWidth = size.width * 0.14;
  //   return LayoutBuilder(
  //     builder: (context, constraints) {
  //       print("constraints.maxWidth -- ${constraints.maxWidth}");
  //       print("checkWidth -- $checkWidth");
  //       // isDrawerOpen = constraints.maxWidth>checkWidth?true:false;
  //       print("isDrawerOpen -- $isDrawerOpen");
  //       return Padding(
  //         padding: const EdgeInsets.symmetric(horizontal: 10),
  //         child: InkWell(
  //           borderRadius: BorderRadius.circular(10),
  //           onTap: onTap,
  //           child: Container(
  //             padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
  //             decoration: BoxDecoration(
  //               color: isSelected
  //                   ? activeColor.withAlpha(50)
  //                   : Colors.transparent,
  //               borderRadius: BorderRadius.circular(10),
  //             ),
  //             child: Row(
  //               mainAxisAlignment: isDrawerOpen
  //                   ? MainAxisAlignment.start
  //                   : MainAxisAlignment.center,
  //               spacing: 10,
  //               children: [
  //                 Icon(
  //                   icon,
  //                   color: isSelected ? activeColor : inactiveColor,
  //                   size: size.height * 0.03,
  //                 ),
  //                 if (AppDimensions.isWeb(context) &&
  //                     isDrawerOpen &&
  //                     constraints.maxWidth > checkWidth)
  //                   Flexible(
  //                     child: Text(
  //                       label,
  //                       overflow: TextOverflow.ellipsis,
  //                       softWrap: true,
  //                       style: Theme.of(context).textTheme.displayMedium
  //                           ?.copyWith(
  //                             fontWeight: FontWeight.w600,
  //                             color: isSelected ? activeColor : inactiveColor,
  //                           ),
  //                     ),
  //                   ),
  //               ],
  //             ),
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  Color get inactiveColor =>
      Theme.of(context).colorScheme.inverseSurface.withAlpha(150);

  Color get activeColor => Theme.of(context).colorScheme.primary;
}

class _BottomItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final Color activeColor;
  final Color inactiveColor;
  final VoidCallback onTap;

  const _BottomItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.activeColor,
    required this.inactiveColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withAlpha(50) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isSelected ? activeColor : inactiveColor),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isSelected ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
