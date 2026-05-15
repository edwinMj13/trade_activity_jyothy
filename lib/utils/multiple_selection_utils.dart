import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trade_activity/utils/widget_extensions.dart';
import 'package:trade_activity/viewModel/common_viewModel.dart';
import '../components/custom_line_widget.dart';
import '../components/multiple_selection_widget.dart';
import '../components/popup_functionality_widget.dart';
import '../model/popup_response.dart';
import '../res/app_colors.dart';
import '../res/app_dimensions.dart';
import '../res/constants.dart';
import 'app_utils.dart';
import '../components/tab_multiple_selection_widget.dart';

class MultipleSelectionUtils {
  static Widget multipleSelectionPopup(
    BuildContext context,
    Size size,
    CommonViewModel viewModel,
    Color topColor,
    Color bottomColor,
    PopupTags tag,
    //     {
    //   VoidCallback? onExport,
    //   VoidCallback? onRefresh,
    // }
  ) {
    final maxWidth = AppDimensions.isTabletSize(context)
        ? size.width * 0.2 / 2
        : size.width * 0.2;
    final minWidth = size.width * 0.01;
    final kTheme = Theme.of(context);
    return InkWell(
      onTap: () async {
        multipleSheet(
          minHeight: size.height * 0.2,
          maxHeight: size.height * 0.4,
          showMessage: () =>
              AppUtils.showSnackbar("Please select atleast one item", context),
          callApi: (selectedList) {
            clickSelectPopup(
              convertMapToChannelList(selectedList),
              tag,
              viewModel,
            );
            print("Selected List - $selectedList");
          },
          dismissSheet: () => Navigator.of(context).pop(),
          refreshWidget: () => viewModel.refreshWidget(),
          list: buildPopupMapSelectAll(
            tag,
            getDefaultPopupListList(tag, viewModel),
          ),
          //TradeUtils.buildBrandMap(TradeUtils.getALlList(tag,viewModel)),
          selectedList: buildPopupMapSelectAll(
            // TradeUtils.getSelectedChannelList(tag, viewModel),
            tag,
            getSelectedPopupList(tag, viewModel),
          ),
          darkColor: kTheme.primaryColor,
          //primSecColors()[0],
          lightColor: kTheme.primaryColor.withAlpha(
            100,
          ), //primSecColors()[0].withAlpha(100),
          // onExport: onExport,
          // onRefresh: onRefresh,
        ).showAsModalBottomSheetTypeSelect(context);
      },
      child: Consumer<CommonViewModel>(
        builder: (context, viewModel, _) {
          return PopupFunctionalityWidget(
            selectedItem: getSelectedString(viewModel, tag)
                .toString()
                .replaceAll("[", "")
                .replaceAll("]", "")
                .replaceAll(" ", ""),
            topColor: topColor,
            bottomColor: bottomColor,
            isMarqueed: true,
          );
        },
      ),
    );
  }

  static Consumer<CommonViewModel> multipleSheet({
    required double minHeight,
    required double maxHeight,
    required Function() showMessage,
    required Null Function(dynamic selectedList) callApi,
    required void Function() dismissSheet,
    required Function() refreshWidget,
    required List<Map<String, dynamic>> list,
    required List<Map<String, dynamic>> selectedList,
    required ui.Color darkColor,
    required ui.Color lightColor,
  }) {
    return Consumer<CommonViewModel>(
      builder: (context, viewModel, _) {
        return SingleChildScrollView(
          child: MultipleSelectionWidget(
            minHeight: minHeight,
            maxHeight: maxHeight,
            showMessage: () => showMessage(),
            callApi: (selectedList) => callApi(selectedList),
            dismissSheet: () => Navigator.of(context).pop(),
            refreshWidget: () => viewModel.refreshWidget(),
            list: list,
            //TradeUtils.buildBrandMap(TradeUtils.getALlList(tag,viewModel)),
            selectedList: selectedList,
            darkColor: darkColor,
            //primSecColors()[0],
            lightColor: lightColor, //primSecColors()[0].withAlpha(100),
            // onExport: onExport,
            // onRefresh: onRefresh,
          ),
        );
      },
    );
  }

  static Widget multipleSelectionTabPopup(
    BuildContext context,
    Size size,
    CommonViewModel viewModel,
    Color topColor,
    Color bottomColor,
    PopupTags tag, {
    VoidCallback? onExport,
    VoidCallback? onRefresh,
  }) {
    return InkWell(
      onTap: () {
        if (viewModel.activityZonePopup == null ||
            viewModel.activityZonePopup!.isEmpty) {
          AppUtils.showSnackbar(
            "Please select at least one zone first",
            context,
          );
          return;
        }

        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: TabMultipleSelectionWidget(
            parentList: viewModel.activityZonePopup!,
            childList: viewModel.activityDefaultStatePopup ?? [],
            initialSelectedList: viewModel.activityStatePopup ?? [],
            onApply: (selectedList) {
              viewModel.setActivityStatePopup(selectedList);
            },
            darkColor: topColor,
            lightColor: topColor.withAlpha(50),
            minHeight: size.height * 0.2,
            maxHeight: size.height * 0.4,
            // onExport: onExport,
            // onRefresh: onRefresh,
          ),
        ).showAsModalBottomSheetTypeSelect(context);
      },
      child: SizedBox(
        height: 35,
        child: Consumer<CommonViewModel>(
          builder: (context, viewModel, _) {
            return PopupFunctionalityWidget(
              selectedItem: getSelectedString(viewModel, tag)
                  .toString()
                  .replaceAll("[", "")
                  .replaceAll("]", "")
                  .replaceAll(" ", ""),
              topColor: topColor,
              bottomColor: bottomColor,
              isMarqueed: true,
            );
          },
        ),
      ),
    );
  }

  static bool doesTextOverflow(String text, double maxWidth, TextStyle style) {
    print("doesTextOverflow  - $maxWidth");
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: ui.TextDirection.ltr,
    )..layout(maxWidth: maxWidth);

    return textPainter.didExceedMaxLines;
  }

  static clickSelectPopup(
    List<PopupDataList> list,
    PopupTags tag,
    CommonViewModel viewModel,
  ) async {
    switch (tag) {
      case PopupTags.zone:
        return await viewModel.setActivityZonePopup(list, needRefresh: true);
      //   .whenComplete(() async  {
      // await viewModel.callPrimaryApis();
      // });
      case PopupTags.state:
        return await viewModel.setActivityStatePopup(list, needRefresh: true);
      //     .whenComplete(() async  {
      //   await viewModel.callSecondaryApis();
      // });
      // case PopupTags.depo:
      //   return await viewModel
      //       .setTvsChannel(list)
      //       .whenComplete(() async => await viewModel.targetVSpeedPopupData());
      // case PopupTags.btlPosm:
      //   return await viewModel
      //       .setBtlPosmChannel(list)
      //       .whenComplete(() async => await viewModel.btlPosmSalePopupData());
      // case PopupTags.cpc:
      //   return await viewModel.setCpcChannel(list).whenComplete(
      //           () async => await viewModel.channelProgramContribPopupData());
      // case PopupTags.ovn:
      //   return await viewModel.setCpcChannel(list).whenComplete(
      //           () async => await viewModel.channelProgramContribPopupData());
      default:
        return "";
    }
  }

  static List<PopupDataList> convertMapToChannelList(
    List<Map<String, dynamic>> mapList,
  ) {
    return mapList
        .map(
          (elem) => PopupDataList(
            dropDownId: elem["id"],
            dropDownValue: elem["name"],
            field1: "",
          ),
        )
        .toList();
  }

  static List<Map<String, dynamic>> buildPopupMapSelectAll(
    // List<PopupDataList>? list,
    PopupTags tag,
    List<PopupDataList>? list,
  ) {
    List<PopupDataList>? sourceList;

    switch (tag) {
      case PopupTags.zone:
        sourceList =
            list; //viewModel.primDefFilChannelList; // or primDefFilChannelList
        break;

      case PopupTags.state:
        sourceList =
            list; //viewModel.secDefFilChannelList; // or secDefFilChannelList
        break;

      case PopupTags.brands:
        sourceList = list; // echo has no channel → empty
        break;

      case PopupTags.depo:
        sourceList = list;//viewModel.tvsDefFilChannelList; // or tvsDefFilChannelList
        break;

      // case PopupTags.btlPosm:
      //   sourceList = list;//viewModel.btlDefFilChannelList; // or btlDefFilChannelList
      //   break;
      //
      // case PopupTags.ovn:
      //   sourceList = list;//viewModel.ovnDefFilChannelList; // or cpcDefFilChannelList
      //   break;
      // case PopupTags.cwp:
      //   sourceList = list;//viewModel.ovnDefFilChannelList; // or cpcDefFilChannelList
      //   break;
      //
      // case PopupTags.cpc:
      //   sourceList = list;//viewModel.ovnDefFilChannelList; // or cpcDefFilChannelList
      //   break;
      //
      default:
        break;
    }

    return List.generate(sourceList?.length ?? 0, (index) {
      return {
        "id": sourceList?[index].dropDownId,
        "name": sourceList?[index].dropDownValue,
        "isSelected": true,
      };
    });
  }

  static List<PopupDataList>? getDefaultPopupListList(
    PopupTags tag,
    CommonViewModel viewModel,
  ) {
    switch (tag) {
      case PopupTags.zone:
        return viewModel.activityDefaultZonePopup;
      // return viewModel.primDefFilChannelList;
      case PopupTags.state:
        return viewModel.activityDefaultStatePopup;
      // return viewModel.secDefFilChannelList;
      // case PopupTags.depo:
      //   return viewModel.tvsDefFilChannelList;
      // case PopupTags.btlPosm:
      //   return viewModel.btlDefFilChannelList;
      // case PopupTags.cpc:
      //   return viewModel.cpcDefFilChannelList;
      // case PopupTags.ovn:
      //   return viewModel.ovnDefFilChannelList;
      // case PopupTags.cwp:
      //   return viewModel.cwpDefFilChannelList;
      default:
        return [];
    }
  }

  static List<PopupDataList>? getSelectedPopupList(
    PopupTags tag,
    CommonViewModel viewModel,
  ) {
    switch (tag) {
      case PopupTags.zone:
        return viewModel.activityZonePopup;
      case PopupTags.state:
        return viewModel.activityStatePopup;
      // case PopupTags.depo:
      //   return viewModel.tvsSelectedChannel;
      // case PopupTags.btlPosm:
      //   return viewModel.btlPosmSelectedChannel;
      // case PopupTags.cpc:
      //   return viewModel.cpcSelectedChannel;
      // case PopupTags.ovn:
      //   return viewModel.cpcSelectedChannel;
      // case PopupTags.cwp:
      //   return viewModel.cwpSelectedChannel;
      default:
        return [];
    }
  }

  static String getSelectedString(CommonViewModel viewModel, PopupTags tag) {
    switch (tag) {
      case PopupTags.zone:
        return showWithVerDash(viewModel.activityZonePopup);
      case PopupTags.state:
        if (viewModel.activityZonePopup == null ||
            viewModel.activityStatePopup == null ||
            viewModel.activityZonePopup!.isEmpty ||
            viewModel.activityStatePopup!.isEmpty)
          return "";

        List<String> groups = [];
        for (var zone in viewModel.activityZonePopup!) {
          var states = viewModel.activityStatePopup!
              .where((s) => s.parentId == zone.dropDownId)
              .map((s) => s.dropDownValue)
              .toList();
          if (states.isNotEmpty) {
            groups.add(
              "${zone.dropDownValue}$kSpace:$kSpace ${states.join(",$kSpace")}",
            );
          }
        }
        return groups.join(" $kSpace|$kSpace ");
      default:
        return "";
    }
  }

  static String showWithVerDash(
    List<PopupDataList>? list, {
    String separator = "|",
  }) {
    if (list == null || list.isEmpty) return "";
    return list.map((e) => e.dropDownValue).join(" $kSpace$separator$kSpace  ");
  }

  static Column bottomButtonActionSection(
    ThemeData kTheme,
    BuildContext context, {
    required VoidCallback cancelCallback,
    required VoidCallback applyCallback,
    required Color darkColor,
    required Color lightColor,
  }) {
    return Column(
      children: [
        CustomLineWidget(),
        AppUtils.verticalSpacer(AppDimensions.isWebSize(context) ? 20 : 10),
        Row(
          spacing: 10,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            AppUtils.horizontalSpacer(10),
            Expanded(
              child: InkWell(
                onTap: () => cancelCallback(),
                child: Container(
                  width: AppDimensions.isWebSize(context) ? 100 : 70,
                  padding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(width: 0.5, color: darkColor),
                  ),
                  child: Center(
                    child: Text(
                      "Cancel",
                      style: kTheme.textTheme.labelMedium?.copyWith(
                        color: darkColor,
                        fontSize: AppDimensions.isWebSize(context)
                            ? AppDimensions.defaultText
                            : AppDimensions.smallText,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: InkWell(
                onTap: () async => applyCallback(),
                child: Container(
                  width: AppDimensions.isWebSize(context) ? 100 : 70,
                  padding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: darkColor,
                    border: Border.all(
                      width: 0.5,
                      color: kTheme.primaryColor.withAlpha(100),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      "Apply",
                      style: kTheme.textTheme.labelMedium?.copyWith(
                        color: AppColors.white,
                        fontSize: AppDimensions.isWebSize(context)
                            ? AppDimensions.defaultText
                            : AppDimensions.smallText,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            AppUtils.horizontalSpacer(10),
          ],
        ),
        AppUtils.verticalSpacer(AppDimensions.isWebSize(context) ? 20 : 10),
      ],
    );
  }

  static List<Color> primSecColors() => Colors.accents;
}

enum PopupTags { zone, state, depo, brands }
