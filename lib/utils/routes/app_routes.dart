import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:trade_activity/viewModel/login_viewModel.dart';
import 'package:trade_activity/view/login_page/send_otp_page.dart';
import 'package:trade_activity/view/login_page/verify_otp_page.dart';
import 'package:trade_activity/view/add_activity_page/add_activity_page.dart';
import 'package:trade_activity/view/home_page/home_page.dart';
import 'package:trade_activity/view/my_activities_page/my_activities_page.dart';
import 'package:trade_activity/view/profile_page/profile_page.dart';
import 'package:trade_activity/view/splash_page/splash_page.dart';

import '../../model/get_all_activity_response_model.dart';
import '../../view/main_nav_page/main_nav_page.dart';
import '../../view/pending_activities_page/pending_activities_page.dart';
import '../../view/pending_activities_page/merged_activity_page.dart';
import '../../components/activity_details_page.dart';

class AppRoutes {
  static String splashRoute = '/';
  static String sendOtpRoute = '/login';
  static String verifyOtpRoute = '/verify';
  static String homeRoute = '/home';
  static String profileRoute = '/profile';
  static String addActivityRoute = '/add_activity';
  static String myActivitiesRoute = '/my_activities';
  static String pendingActivitiesRoute = '/pending_activities';
  static String activityDetailsRoute = '/activity_details';
  static String mergedActivityRoute = '/merged_activity';

  static final goRouter = GoRouter(
    initialLocation: splashRoute,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final isLoggedIn = context.read<LoginViewModel>().isLoggedIn;
      final isAuthRoute =
          location == AppRoutes.sendOtpRoute ||
          location == AppRoutes.verifyOtpRoute;

      if (!isLoggedIn) {
        if (location != AppRoutes.splashRoute && !isAuthRoute) {
          return AppRoutes.sendOtpRoute;
        }
      } else {
        if (isAuthRoute || location == AppRoutes.splashRoute) {
          return AppRoutes.homeRoute;
        }
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splashRoute,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.sendOtpRoute,
        builder: (context, state) => const SendOtpPage(),
      ),
      GoRoute(
        path: AppRoutes.verifyOtpRoute,
        builder: (context, state) => const VerifyOtpPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainNavPage(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.homeRoute,
            builder: (context, state) => HomePage(),
          ),
          GoRoute(
            path: AppRoutes.profileRoute,
            builder: (context, state) => const ProfilePage(),
          ),

          // GoRoute(
          //   path: AppRoutes.circularRoute,
          //   builder: (context, state) {
          //     final String? type =
          //     (state.extra as Map<String, dynamic>?)?['type'] as String?;
          //     return CircularScreen(type: type);
          //   },
          // ),
          // GoRoute(
          //   path: AppRoutes.targetRoute,
          //   builder: (context, state) {
          //     final String? type =
          //         (state.extra as Map<String, dynamic>?)?['type'] as String?;
          //     return TargetScreen(type: type);
          //   },
          // ),
          // GoRoute(
          //   path: AppRoutes.targetupload,
          //   builder: (context, state) {
          //     return const TargetUploadScreen(
          //       type: "Upload",
          //     );
          //   },
          // ),
          // GoRoute(
          //   path: AppRoutes.targetEditscreen,
          //   builder: (context, state) {
          //     final fileId = state.extra as int?;
          //     return TargetUploadEditScreen(fileId: fileId);
          //   },
          // ),
          // GoRoute(
          //   path: AppRoutes.channelScreen,
          //   builder: (context, state) {
          //     final String? type =
          //     (state.extra as Map<String, dynamic>?)?['type'] as String?;
          //     return ChannelProgramScreen(type: type);
          //   },
          // ),
          // // GoRoute(
          // //   path: AppRoutes.channelUpload,
          // //   builder: (context, state) {
          // //     return const ChannelProgramUpload(
          // //       type: "Upload",
          // //     );
          // //   },
          // // ),
          // GoRoute(
          //   path: AppRoutes.channelEditscreen,
          //   builder: (context, state) {
          //     final map = state.extra as Map<String,dynamic>;
          //     final fileId = map["groupId"];
          //     final fileName = map["fileName"];
          //     return ChannelProgramEditScreen(fileId: fileId,fileName:fileName,);
          //   },
          // ),
          // GoRoute(
          //   path: AppRoutes.callRoute,
          //   builder: (context, state) {
          //     return const CallsPage();
          //   },
          // ),
          //
          // GoRoute(
          //     path: AppRoutes.analyticsRoute,
          //     builder: (context, state) => const AnalyticsScreen()),
          // GoRoute(
          //     path: AppRoutes.notificationRoute,
          //     builder: (context, state) => const NotificationScreen()),
          // GoRoute(
          //     path: AppRoutes.settingsRoute,
          //     builder: (context, state) => const SettingsScreen()),
          // GoRoute(
          //     path: AppRoutes.tradeMarketingRoute,
          //     builder: (context, state) => const TradeMarketingScreen()),
          // GoRoute(
          //     path: AppRoutes.ordervsfullfilmentRoute,
          //     builder: (context, state) => const OrderVsFullFilmentScreen()),
          // GoRoute(
          //     path: AppRoutes.outletsRoute,
          //     builder: (context, state) =>
          //         OutletsScreen(page: state.uri.queryParameters['page'] ?? '')),
          // GoRoute(
          //     path: AppRoutes.beatListRoute,
          //     builder: (context, state) => BeatListScreen(
          //         beat: state.uri.queryParameters['beat'] ?? '')),
          // GoRoute(
          //     path: AppRoutes.primarySalesRoute,
          //     builder: (context, state) => const PrimarySalesScreen()),
        ],
      ),
      GoRoute(
        path: AppRoutes.addActivityRoute,
        builder: (context, state) {
          return AddActivityScreen(
            editData: state.extra as Map<String, dynamic>?,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.myActivitiesRoute,
        builder: (context, state) {
          print("myActivitiesRoute - ${state.extra}");
          return MyActivitiesPage(
            activityListModel: state.extra as GetAllActivityResponseModel,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.pendingActivitiesRoute,
        builder: (context, state) {
          return PendingActivitiesPage(
            activityListModel: state.extra as GetAllActivityResponseModel,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.activityDetailsRoute,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return ActivityDetailsPage(
            activityDet: extra['activityDet'],
            color: extra['color'],
            status: extra['status'],
            onApprove: extra['onApprove'],
            onReject: extra['onReject'],
            onMerge: extra['onMerge'],
          );
        },
      ),
      GoRoute(
        path: AppRoutes.mergedActivityRoute,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return MergedActivityPage(
            mergeId: extra['mergeId'],
            targetActivity: extra['targetActivity'],
            mergedActivities: extra['mergedActivities'],
          );
        },
      ),
    ],
  );
}
