
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:marquee/marquee.dart';
import 'package:trade_activity/utils/multiple_selection_utils.dart';

import '../../res/app_dimensions.dart';
import '../../utils/app_utils.dart';

class PopupFunctionalityWidgetNoMarquee extends StatelessWidget {
  const PopupFunctionalityWidgetNoMarquee({
    super.key,
    required this.buttonKey,
    required this.selectedItem,
    required this.topColor,
    required this.bottomColor,
  });

  final GlobalKey? buttonKey;
  final Color topColor;
  final Color bottomColor;
  final String selectedItem;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(0.5),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          gradient:  LinearGradient(
            colors: [
              topColor,
              bottomColor
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter
          ),
      ),
      child: Container(
        padding: EdgeInsets.all(5),
        // padding: EdgeInsets.all(0.1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          color: Theme.of(context).colorScheme.surface,
        ),
        child: Row(
          // key: buttonKey,
          mainAxisAlignment: MainAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(selectedItem),
            AppUtils.horizontalSpacer( 10),
            //icon.substring(icon.length - 1, 3) == svg
            const Icon(CupertinoIcons.chevron_down,size: 15,),
            // SvgPicture.asset(AppImagesAsset.arrowDownIcon)
            //    : CustomIconAssetImageWidget(icon: AppImagesAsset.dayBlackIcon),
          ],
        ),
      ),
    );
  }
}


class PopupFunctionalityWidget extends StatelessWidget {
  const PopupFunctionalityWidget({
    super.key,
    required this.selectedItem,
    required this.topColor,
    required this.bottomColor,
    this.isMarqueed = false,
  });

  final Color topColor;
  final Color bottomColor;
  final String selectedItem;
  final bool isMarqueed;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return
      // Container(
      // padding: const EdgeInsets.all(0.5),
      // decoration: BoxDecoration(
      //   borderRadius: BorderRadius.circular(5),
      //   // gradient: LinearGradient(
      //   //     colors: [topColor, bottomColor],
      //   //     begin: Alignment.topCenter,
      //   //     end: Alignment.bottomCenter),
      // ),
      // child:
      Container(
        height: 35,
        padding: const EdgeInsets.all(5),
        // padding: EdgeInsets.all(0.1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          border: Border.all(
            color: Theme.of(context).colorScheme.primary,
            width: 0.5,
          )
        ),
        child: Tooltip(
          message: selectedItem,
          triggerMode: TooltipTriggerMode.longPress,
          showDuration: const Duration(milliseconds: 300),
          enableFeedback: true,
          constraints: BoxConstraints(
            minWidth: size.width * 0.3,
            maxWidth: size.width * 0.5,
          ),
          child: Row(
            // key: buttonKey,
            mainAxisAlignment: MainAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              isMarqueed
                  ? Flexible(
                child: textLabel(context),
              )
                  : text(),
              AppUtils.horizontalSpacer( 3),
              //icon.substring(icon.length - 1, 3) == svg
              const Icon(
                CupertinoIcons.chevron_down,
                size: 15,
              ),
              // SvgPicture.asset(AppImagesAsset.arrowDownIcon)
              //    : CustomIconAssetImageWidget(icon: AppImagesAsset.dayBlackIcon),
            ],
          ),
        ),
      );
    // );
  }

  Widget textLabel(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          height: 15,
          child: Align(
            alignment: Alignment.centerLeft,
            child: MultipleSelectionUtils.doesTextOverflow(
              selectedItem,
              constraints.maxWidth,
              testStyle(context),
            )
                ? Marquee(
              text: selectedItem,
              style: testStyle(context),
              blankSpace: 20,
              velocity: 25,
              textDirection: TextDirection.ltr,
              scrollAxis: Axis.horizontal,
              crossAxisAlignment: CrossAxisAlignment.center,
              accelerationCurve: Curves.easeInOut,
              decelerationDuration: const Duration(milliseconds: 100),
              showFadingOnlyWhenScrolling: true,
              fadingEdgeStartFraction: 0.08,
              fadingEdgeEndFraction: 0.08,
              decelerationCurve: Curves.easeInOut,
            )
                : text(),
          ),
        );
      },
    );
  }

  testStyle(context) =>  Theme.of(context).textTheme.bodyMedium;
  // TextStyle(
  //   fontSize: AppDimensions.smallSize,
  //   // Responsive.isTablet(context)
  //   //     ? AppDimensions.defaultSize
  //   //     : AppDimensions.smallSize,
  //   overflow: TextOverflow.ellipsis,
  //   // color: Colors.black54,
  // );

  Widget text() {
    return SizedBox(
      height: 15,
      child: Text(selectedItem),
    );
  }
}