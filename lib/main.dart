import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:trade_activity/data/local/db/data_box_key.dart';
import 'package:trade_activity/res/app_theme.dart';
import 'package:trade_activity/utils/routes/app_routes.dart';
import 'package:trade_activity/viewModel/add_activity_viewModel.dart';
import 'package:trade_activity/viewModel/common_viewModel.dart';
import 'package:trade_activity/viewModel/custom_list_add_item_widget_provider.dart';
import 'package:trade_activity/viewModel/home_viewmodel.dart';
import 'package:trade_activity/viewModel/nav_viewModel.dart';
import 'package:trade_activity/viewModel/pending_activities_viewmodel.dart';
import 'package:trade_activity/viewModel/profile_view_model.dart';
import 'package:trade_activity/viewModel/theme_viewModel.dart';

import 'package:trade_activity/viewModel/login_viewModel.dart';
import 'package:trade_activity/data/local/db/hive_init.dart';
import 'package:trade_activity/data/local/db/db_client.dart';
import 'package:trade_activity/data/local/db/data_boxes.dart';
import 'package:trade_activity/data/remote/repository/api_repository.dart';
import 'package:flutter/foundation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await hiveInit();

  _configureSystemUI();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final dbClient = DbClient();

  final apiRepository = ApiRepository(dbClient: dbClient);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CommonViewModel(
          apiRepository: apiRepository,
          dbClient: dbClient,
        )),
        ChangeNotifierProvider(
          create: (_) => AddActivityViewModel(
            apiRepository: apiRepository,
            dbClient: dbClient,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => CustomListAddItemWidgetProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => LoginViewModel(apiRepository, dbClient),
        ),
        ChangeNotifierProvider(create: (_) => NavViewModel()),
        ChangeNotifierProvider(create: (_) => ThemeViewModel()),
        ChangeNotifierProvider(create: (_) => HomeViewModel(apiRepository: apiRepository)),
        ChangeNotifierProvider(create: (_) => PendingActivitiesViewModel(apiRepository)),
        ChangeNotifierProvider(create: (_) => ProfileViewModel(dbClient: dbClient)),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final themeViewModel = Provider.of<ThemeViewModel>(context);
    return
    // MultiProvider(
    // providers: [
    //   ChangeNotifierProvider(create: (_) => CommonViewModel()),
    //   ChangeNotifierProvider(create: (_) => CustomListAddItemWidgetProvider()),
    //   ChangeNotifierProvider(create: (_) => NavViewModel()),
    //   ChangeNotifierProvider(create: (_) => ThemeViewModel()),
    // ],
    // child:
    MaterialApp.router(
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        final MediaQueryData data = MediaQuery.of(context);
        final textScaler = data.textScaler.clamp(
          minScaleFactor: 1.0,
          maxScaleFactor: 1.0,
        );
        return MediaQuery(
          data: data.copyWith(textScaler: textScaler),
          child: ResponsiveBreakpoints.builder(
            child: child ?? const SizedBox(),
            breakpoints: [
              const Breakpoint(start: 0, end: 450, name: MOBILE),
              const Breakpoint(start: 451, end: 800, name: TABLET),
              const Breakpoint(start: 801, end: 1920, name: DESKTOP),
              const Breakpoint(start: 1921, end: double.infinity, name: '4K'),
            ],
          ),
        );
      },
      title: 'Trade Activity',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeViewModel.themeMode,
      routerConfig: AppRoutes.goRouter,
      // darkTheme: AppTheme.darkTheme,
      // theme: AppTheme.lightTheme,
    );
    // );
  }
}

Future<void> _configureSystemUI() async {
  if (kIsWeb) return;

  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
  );

  if (Platform.isAndroid) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  }
}

/*

// tentative budget common
*by default rs sign.
* attatchment pdf,word,mail,image

// instead of itemprice we need UOM


// if service based
//   * no description is needed
//   * description needed in table then quantity then item price not mandatory
//   *
//  if item


// ITEM
// item code
// item description
// quantity
// uam
// delivery location
//
// Service
// description
// quantity
// uam

filter in myactivities




///
UOM
1st select digit then select unit of measurement like kg,nos...
item will be selected automatically, service uom will be selected mannually
sample products area

comma seperated in tentative budget
item description should be auto selected as item code is selected

//


 */
