import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:trade_activity/data/remote/response/api_response.dart';

import '../../components/custom_home_widget.dart';
import '../../data/remote/response/status.dart';
import '../../model/get_all_activity_response_model.dart';
import '../../res/app_colors.dart';
import '../../res/app_dimensions.dart';
import '../../utils/app_utils.dart';
import '../../utils/routes/app_routes.dart';
import '../../viewModel/home_viewmodel.dart';
import '../../viewModel/nav_viewModel.dart';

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
    final kTheme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Home",
          style: kTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        elevation: 0,
        actions: [
          if (kIsWeb)
            _buildAddActivityButton(context)
          else
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.notifications_none_rounded),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator.adaptive(
          onRefresh: () async {
            await context.read<HomeViewModel>().callAddActData();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppDimensions.isWebSize(context)
                    ? size.width * 0.1
                    : 16,
                vertical: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Welcome Header
                  // _buildWelcomeHeader(context),
                  // const SizedBox(height: 20),

                  /// Banner Section
                  _HomeBannerSlider(images: bannerImageList),
                  const SizedBox(height: 24),

                  /// Main Content
                  Selector<
                    HomeViewModel,
                    ApiResponse<GetAllActivityResponseModel>
                  >(
                    selector: (context, vm) => vm.activityResponse,
                    builder: (context, response, _) {
                      return _buildMainContent(context, response);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader(BuildContext context) {
    final kTheme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Welcome back,",
          style: kTheme.textTheme.bodyMedium?.copyWith(
            color: kTheme.colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
        Text(
          "Guest User", // Replace with real name if available
          style: kTheme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: kTheme.colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildAddActivityButton(BuildContext context) {
    return Card(
      color: AppColors.primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Shimmer.fromColors(
        baseColor: Colors.white,
        highlightColor: AppColors.secondary,
        child: InkWell(
          onTap: () => context.push(AppRoutes.addActivityRoute),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.add, color: Colors.white, size: 20),
                SizedBox(width: 6),
                Text(
                  "Add Activity",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent(
    BuildContext context,
    ApiResponse<GetAllActivityResponseModel> response,
  ) {
    print("Status -- ${response.status}");
    print("response.data -- ${response.data}");
    return switch (response.status) {
      Status.loading => const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 50),
          child: CupertinoActivityIndicator(),
        ),
      ),
      Status.error => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 50),
          child: Text(
            response.message ?? "Failed to load data",
            style:Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ),
      Status.completed => _buildActivityList(context, response.data),
      _ => const SizedBox.shrink(),
    };
  }

  Widget _buildActivityList(
    BuildContext context,
    GetAllActivityResponseModel? data,
  ) {
    if (data == null) return const SizedBox.shrink();

    final widgets = getContents(data);

    if (AppDimensions.isWebSize(context)) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: widgets.map((e) => Expanded(child: e)).toList(),
      );
    }

    return Column(children: widgets);
  }

  List<Widget> getContents(GetAllActivityResponseModel? data) {
    if (data == null) return [];
    return [
      CustomHomeWidget(
        activityList: data,
        title: "My Activities",
        navigateTo: () => context.push(
          AppRoutes.myActivitiesRoute,
          extra: data.copyWith(title: "My Activities"),
        ),
      ),
      CustomHomeWidget(
        activityList: data,
        title: "Pending for approval",
        navigateTo: () => context.push(
          AppRoutes.pendingActivitiesRoute,
          extra: data.copyWith(title: "Pending for approval"),
        ),
      ),
    ];
  }
}

class _HomeBannerSlider extends StatefulWidget {
  final List<String> images;
  const _HomeBannerSlider({required this.images});

  @override
  State<_HomeBannerSlider> createState() => _HomeBannerSliderState();
}

class _HomeBannerSliderState extends State<_HomeBannerSlider> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final kTheme = Theme.of(context);
    final isWeb = AppDimensions.isWebSize(context);

    return Stack(
      children: [
        CarouselSlider.builder(
          itemCount: widget.images.length,
          itemBuilder: (context, index, realIndex) {
            return _buildBannerItem(widget.images[index], index);
          },
          options: CarouselOptions(
            height: isWeb ? 260 : 180,
            viewportFraction: 1,
            enlargeCenterPage: true,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
            onPageChanged: (index, reason) {
              setState(() => currentIndex = index);
            },
          ),
        ),
        Positioned(
          bottom: 12,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.images.length, (index) {
              final isActive = index == currentIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 6,
                width: isActive ? 18 : 6,
                decoration: BoxDecoration(
                  color: isActive
                      ? kTheme.primaryColor
                      : Colors.white.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildBannerItem(String image, int index) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.network(
                image,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Shimmer.fromColors(
                    baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100,
                    child: Container(color: Colors.white),
                  );
                },
              ),
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 20,
              bottom: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Discover New Trends",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Limited time offers on top items",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
