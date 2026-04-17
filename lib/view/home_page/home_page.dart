import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:trade_activity/data/local/hardcode_data.dart';
import 'package:trade_activity/model/get_all_activity_response_model.dart';
import 'package:trade_activity/res/app_dimensions.dart';
import 'package:trade_activity/utils/app_utils.dart';
import 'package:trade_activity/utils/routes/app_routes.dart';
import 'package:trade_activity/utils/table_utils.dart';
import 'package:trade_activity/view/home_page/widgets/created_activities.dart';
import 'package:trade_activity/components/custom_home_widget.dart';
import 'package:trade_activity/view/my_activities_page/my_activities_page.dart';
import 'package:trade_activity/viewModel/common_viewModel.dart';
import 'package:trade_activity/viewModel/home_viewmodel.dart';

import '../../data/remote/response/status.dart';
import '../../res/app_colors.dart';

import '../../viewModel/nav_viewModel.dart';
import '../../viewModel/theme_viewModel.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final bannerImageList = [
    "https://images.pexels.com/photos/3183197/pexels-photo-3183197.jpeg",
    "https://images.pexels.com/photos/3184339/pexels-photo-3184339.jpeg",
    "https://images.pexels.com/photos/1181675/pexels-photo-1181675.jpeg",
    "https://images.pexels.com/photos/3182763/pexels-photo-3182763.jpeg",
  ];
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeViewModel>().callAddActData();
    });
  }

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
    final location = GoRouterState.of(context).uri.toString();
    final viewModel = context.read<NavViewModel>();
    if (location.contains(AppRoutes.homeRoute)) {
      viewModel.changeIndex(AppUtils.homeIndex, needRefresh: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Home", style: Theme.of(context).textTheme.titleLarge),
        centerTitle: false,
        actions: kIsWeb
            ? [
                Card(
                  color: AppColors.primary,
                  child: Shimmer.fromColors(
                    baseColor: Colors.white,
                    highlightColor: AppColors.secondary,
                    child: InkWell(
                      onTap: () => context.push(AppRoutes.addActivityRoute),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.add, color: Colors.white),
                            SizedBox(width: 6),
                            Text(
                              "Add Activity",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ]
            : null,
      ),
      body: SafeArea(
        child: RefreshIndicator.adaptive(
          onRefresh: () async {
            await context.read<HomeViewModel>().callAddActData();
          },
          child: Padding(
            padding: EdgeInsets.all(kIsWeb ? 20.0 : 10),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Consumer<HomeViewModel>(
                builder: (context, homeVM, _) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 10,
                    children: [
                      bannerWidget(context),
                      // CreatedActivities(activityList: myActivities),
                      if (homeVM.activityResponse.status == Status.loading)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20.0),
                            child: CupertinoActivityIndicator(),
                          ),
                        )
                      else if (homeVM.activityResponse.status == Status.error)
                        Center(
                          child: Text(
                            homeVM.activityResponse.message ?? "Error",
                          ),
                        )
                      else if (homeVM.activityResponse.status ==
                          Status.completed)
                        AppDimensions.isWebSize(context)
                            ? Row(
                                spacing: 20,
                                children: getContents(
                                  homeVM.activityResponse.data,
                                ).map((e) => Expanded(child: e)).toList(),
                              )
                            : Column(
                                children: getContents(
                                  homeVM.activityResponse.data,
                                ),
                              ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Stack bannerWidget(BuildContext context) {
    return Stack(
      children: [
        CarouselSlider.builder(
          itemCount: bannerImageList.length,
          itemBuilder: (context, index, realIndex) {
            final image = bannerImageList[index];

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 0),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      /// ✅ Image (no distortion)
                      Positioned.fill(
                        child: Image.network(image, fit: BoxFit.cover),
                      ),

                      /// ✅ Gradient overlay
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.center,
                              colors: [
                                Colors.black.withOpacity(0.6),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),

                      /// ✅ Optional Text (future ready)
                      Positioned(
                        left: 16,
                        bottom: 16,
                        child: Text(
                          "Banner ${index + 1}",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },

          options: CarouselOptions(
            height: AppDimensions.isWebSize(context) ? 260 : 180,

            viewportFraction: AppDimensions.isWebSize(context) ? 1 : 1,

            enlargeCenterPage: true,
            enlargeFactor: 0.2,
            autoPlay: true,
            autoPlayInterval: Duration(seconds: 3),

            onPageChanged: (index, reason) {
              setState(() => currentIndex = index);
            },
          ),
        ),
        Positioned(
          bottom: 8,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(bannerImageList.length, (index) {
              final isActive = index == currentIndex;

              return AnimatedContainer(
                duration: Duration(milliseconds: 300),
                margin: EdgeInsets.symmetric(horizontal: 4),
                height: 8,
                width: isActive ? 20 : 8,
                decoration: BoxDecoration(
                  color: isActive
                      ? Theme.of(context).primaryColor
                      : Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  List<Widget> getContents(GetAllActivityResponseModel? data) {
    if (data == null) return [];
    return [
      CustomHomeWidget(
        activityList: data,
        title: "My Activities",
        navigateTo: () =>
            context.push(AppRoutes.myActivitiesRoute, extra: data),
      ),
      // CustomHomeWidget(
      //   activityList: data,
      //   title: "Needs Approval",
      //   navigateTo: () =>
      //       context.push(AppRoutes.pendingActivitiesRoute, extra: data),
      // ),
    ];
  }

  Row getChild(BuildContext context, String title, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: Colors.grey),
          maxLines: 2,
        ),
        Expanded(
          child: Text(
            "$value ",
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ),
      ],
    );
  }

  Row getChildFromList(BuildContext context, String title, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: Colors.grey),
          maxLines: 2,
        ),
        Expanded(
          child: Text(
            "$value ",
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ),
      ],
    );
  }
}
