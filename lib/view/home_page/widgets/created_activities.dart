// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:provider/provider.dart';
//
// // import '../../../data/local/hardcode_data.dart';
// import '../../../model/my_activities_response_model.dart';
// import '../../../res/app_dimensions.dart';
// import '../../../utils/routes/app_routes.dart';
// import '../../../viewModel/theme_viewModel.dart';
//
// class CreatedActivities extends StatelessWidget {
//   CreatedActivities({super.key, required this.activityList});
//
//   final MyActivitiesResponseModel activityList;
//
//   @override
//   Widget build(BuildContext context) {
//     final size = MediaQuery.of(context).size;
//     return Container(
//       decoration: BoxDecoration(
//         // color: Theme.of(context).colorScheme.surface,
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         // spacing: 5,
//         children: [
//           /// Header
//           Padding(
//             padding: const EdgeInsets.all(5.0),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   "My Activities",
//                   style: Theme.of(context).textTheme.bodyLarge,
//                 ),
//                 TextButton.icon(
//                   onPressed: () => context.push(
//                     AppRoutes.myActivitiesRoute,
//                     extra: activityList,
//                   ),
//                   style: TextButton.styleFrom(iconAlignment: IconAlignment.end),
//                   icon: Icon(Icons.arrow_forward_rounded, size: 15),
//                   label: Text(
//                     "View All",
//                     style: Theme.of(
//                       context,
//                     ).textTheme.bodyMedium?.copyWith(
//                           color: Theme.of(context).colorScheme.primary,
//                         ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//
//           /// Horizontal Cards
//           AppDimensions.isWebSize(context)
//               ? SingleChildScrollView(
//                   scrollDirection: Axis.horizontal,
//                   child: Row(
//                     children: List.generate(
//                       activityList.getTotalMyActivities > 3
//                           ? 3
//                           : activityList.getTotalMyActivities,
//                       (index) {
//                         final activityDet = activityList.myActivityList?[index];
//                         return SizedBox(
//                           width: size.width * 0.25,
//                           child: myActivitiesMethod(
//                             index,
//                             context,
//                             activityDet,
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                 )
//               : Column(
//                   children: List.generate(
//                     activityList.getTotalMyActivities > 3
//                         ? 4
//                         : activityList.getTotalMyActivities,
//                     (index) {
//                       final activityDet = activityList.myActivityList?[index];
//                       return myActivitiesMethod(index, context, activityDet);
//                     },
//                   ),
//                 ),
//         ],
//       ),
//     );
//   }
//
//   Widget myActivitiesMethod(
//     int index,
//     BuildContext context,
//     MyActivityList? activityDet,
//   ) {
//     final themeVM = Provider.of<ThemeViewModel>(context);
//     final color = themeVM.isDark
//         ? Theme.of(context).colorScheme.secondary
//         : Theme.of(context).colorScheme.secondary;
//     return index > 2
//         ? Padding(
//             padding: const EdgeInsets.all(5),
//             child: SizedBox(
//               width: double.infinity,
//               // height: 45,
//               child: OutlinedButton(
//                 onPressed: () {
//                   context.push(
//                     AppRoutes.myActivitiesRoute,
//                     extra: activityList,
//                   );
//                 },
//                 style: OutlinedButton.styleFrom(
//                   side: BorderSide(color: color),
//                   backgroundColor: color.withAlpha(30),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Text(
//                       'Explore All Activities',
//                       style: Theme.of(context).textTheme.labelMedium?.copyWith(
//                         color: color,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     SizedBox(width: 8),
//                     Icon(Icons.arrow_forward, size: 18, color: color),
//                   ],
//                 ),
//               ),
//             ),
//           )
//         : Container(
//             // height: 80,
//             padding: const EdgeInsets.all(10),
//             margin: EdgeInsets.only(left: 10, right: 10, bottom: 5),
//             decoration: BoxDecoration(
//               color: Theme.of(context).colorScheme.secondary.withAlpha(20),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               spacing: 5,
//               children: [
//                 /// Activity Type
//                 Row(
//                   children: [
//                     const Icon(Icons.category_rounded, size: 15),
//                     const SizedBox(width: 6),
//                     Expanded(
//                       child: Text(
//                         activityDet?.type ?? "",
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: Theme.of(context).textTheme.labelSmall,
//                       ),
//                     ),
//                   ],
//                 ),
//
//                 /// Description
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Icon(Icons.description, size: 15),
//                     const SizedBox(width: 6),
//                     Expanded(
//                       child: Text(
//                         activityDet?.budget ?? "",
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                         style: Theme.of(context).textTheme.labelSmall,
//                       ),
//                     ),
//                   ],
//                 ),
//
//                 /// Location
//                 Row(
//                   children: [
//                     const Icon(CupertinoIcons.location_solid, size: 15),
//                     const SizedBox(width: 6),
//                     Expanded(
//                       child: Text(
//                         "${activityDet?.state ?? ""} | ${activityDet?.state ?? ""}",
//                         overflow: TextOverflow.ellipsis,
//                         style: Theme.of(context).textTheme.labelSmall,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           );
//   }
// }
