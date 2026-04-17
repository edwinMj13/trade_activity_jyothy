import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:provider/provider.dart';
import 'package:trade_activity/utils/multiple_selection_utils.dart';
import 'package:trade_activity/utils/table_utils.dart';
import 'package:trade_activity/viewModel/add_activity_viewModel.dart';
import '../../res/app_colors.dart';
import '../../res/app_dimensions.dart';
import '../utils/app_utils.dart';
import 'custom_line_widget.dart';

class MultipleSelectionWidget extends StatefulWidget {
  MultipleSelectionWidget({
    super.key,
    this.list,
    this.selectedList,
    required this.callApi,
    required this.refreshWidget,
    required this.dismissSheet,
    required this.showMessage,
    required this.minHeight,
    required this.maxHeight,
    this.title="Filters",
    required this.darkColor,
    required this.lightColor,
    // this.onExport,
    // this.onRefresh,
  });

  List<Map<String,dynamic>>? list;
  List<Map<String,dynamic>>? selectedList;
  final double minHeight;
  final double maxHeight;
  final Function(List<Map<String,dynamic>>) callApi;
  final VoidCallback refreshWidget;
  final VoidCallback showMessage;
  final VoidCallback dismissSheet;
  final String title;
  final Color darkColor;
  final Color lightColor;
  // final VoidCallback? onExport;
  // final VoidCallback? onRefresh;

  @override
  State<MultipleSelectionWidget> createState() => _MultipleSelectionWidgetState();
}

class _MultipleSelectionWidgetState extends State<MultipleSelectionWidget> {
  List<Map<String,dynamic>> tempReportList = [];
  List<Map<String,dynamic>>? tempReportCheckList=[];
// final dymmyList = [
//   {
//     "id":1,
//     "name":"Ujala",
//     "isSelected":true,
//   },
//   {
//     "id":2,
//     "name":"Maxo",
//     "isSelected":true,
//   },
//   {
//     "id":3,
//     "name":"Ankel",
//     "isSelected":true,
//   },
//   {
//     "id":4,
//     "name":"Setup",
//     "isSelected":true,
//   }
// ];
  @override
  void initState() {
    // TODO: implement initState
    // tempReportList.addAll(dymmyList);
    // tempReportCheckList?.addAll(dymmyList);
    tempReportList.addAll(widget.list?? []);
    tempReportCheckList?.addAll(widget.selectedList??[]);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final kTheme = Theme.of(context);
    return Consumer<AddActivityViewModel>(
      builder: (context, viewModel, _) {
        print("tempReportList -- ${tempReportList.length}");
        print("tempReportCheckList -- ${tempReportCheckList?.length}");
        // printMsg(
        //   viewModel.reportSegmentPopupResponse.status != Status.completed,
        //   tag: "Reposrt Skelton Status",
        // );
        // printMsg(
        //   viewModel.reportSegmentPopupResponse.status,
        //   tag: "Segment Status",
        // );
        return ClipRRect(
          borderRadius: BorderRadius.circular(
            AppDimensions.isWebSize(context) ? 20 : 10,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppDimensions.isWebSize(context) ? 20 : 10,
            children: [
              AppUtils.verticalSpacer(
                AppDimensions.isWebSize(context) ? 5 : 1,
              ),
              Center(
                child: Container(
                  height: 5,
                  width: 50,
                  decoration: BoxDecoration(
                    color: kTheme.colorScheme.inverseSurface.withAlpha(100),
                    borderRadius: BorderRadius.circular(5)
                  ),
                ),
              ),
              AppUtils.verticalSpacer(
                 AppDimensions.isWebSize(context) ? 20 : 10,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.title,
                        style: kTheme.textTheme.titleLarge?.copyWith(
                          color: widget.darkColor,
                          fontSize: AppDimensions.isWebSize(context)
                              ? AppDimensions.veryVeryBigText
                              : AppDimensions.mediumText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    // if (widget.onRefresh != null)
                    //   _headerAction(
                    //     icon: Icons.refresh_rounded,
                    //     onTap: widget.onRefresh!,
                    //     context: context,
                    //   ),
                    // if (widget.onRefresh != null && widget.onExport != null)
                    //   AppUtils.horizontalSpacer(10),
                    // if (widget.onExport != null)
                    //   _headerAction(
                    //     icon: Icons.download_rounded,
                    //     onTap: widget.onExport!,
                    //     context: context,
                    //   ),
                  ],
                ),
              ),
              // AppUtils.verticalSpacer(
              //    AppDimensions.isWebSize(context) ? 20 : 10,
              // ),
              const CustomLineWidget(),
              // AppUtils.verticalSpacer(
              //    AppDimensions.isWebSize(context) ? 20 : 10,
              // ),
              Container(
                constraints: BoxConstraints(
                  minHeight: widget.minHeight,
                  maxHeight: widget.maxHeight,
                ),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: contentFilterSection( context,kTheme),
                ),
              ),
              MultipleSelectionUtils.bottomButtonActionSection(
                kTheme,
                context,
                applyCallback: () async {
                  if (AppUtils.checkListTrueFalse(tempReportCheckList)) {
                    widget.dismissSheet();
                    widget.callApi(tempReportCheckList!);
                  } else {
                    widget.showMessage();
                  }
                },
                darkColor: widget.darkColor,
                lightColor: widget.lightColor,
                cancelCallback: () =>widget.dismissSheet(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget contentFilterSection(
      BuildContext context,
      ThemeData kTheme,
      ) {
    // printMsg(tempReportCheckList,tag: "tempReportCheckList");
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal:AppDimensions.isWebSize(context) ? 20 : 10.0),
          child: selectAllSection( tempReportList, context,kTheme),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal:AppDimensions.isWebSize(context) ? 20 : 10.0,vertical:AppDimensions.isWebSize(context) ? 10 : 5.0),
          child: SingleChildScrollView(
            child: Column(
              spacing: 5,
              children: [
                AppUtils.verticalSpacer( 5),
                ...List.generate(widget.list?.length ?? 0, (index) {
                  printMsg(index,tag: "INDEXXXXX");
                  final status = getIfChannelItemSelected(
                      tempReportList[index],
                      tempReportCheckList!);
                  printMsg(status,tag: "status - Filters");

                  return InkWell(
                    onTap: () {
                      tempSelectItem(status, tempReportList[index]);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color:
                        status
                            ? widget.lightColor
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.isWebSize(context) ? 10 : 5,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: 25.0,
                          top: AppDimensions.isWebSize(context) ? 15 : 5,
                          bottom: AppDimensions.isWebSize(context) ? 15 : 5,
                        ),
                        child: Row(
                          children: [
                            Transform.scale(
                              scale: AppDimensions.isWebSize(context) ? 1.1 : 0.8,
                              child: SizedBox(
                                height: 25,
                                width: 25,
                                child: Checkbox(
                                  value: status,
                                  activeColor: widget.darkColor,
                                  checkColor: kTheme.colorScheme.surface,
                                  onChanged: (val) {
                                    tempSelectItem(status, tempReportList[index]);
                                  },
                                ),
                              ),
                            ),
                            AppUtils.horizontalSpacer( 10),
                            Expanded(
                              child: Text(
                                 tempReportList[index]["name"] ?? "",
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: kTheme.textTheme.labelMedium?.copyWith(
                                  color: widget.darkColor,
                                  fontSize:
                                  AppDimensions.isWebSize(context)
                                      ? AppDimensions.bigText
                                      : AppDimensions.smallText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                AppUtils.verticalSpacer( 10),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void tempSelectItem(bool status, Map<String,dynamic> selectedItem) {
    printMsg(tempReportCheckList,tag: "before Status");
    if(status){
      tempReportCheckList?.removeWhere((element) {
        printMsg("${element["id"]} == ${selectedItem["id"]}",tag: "element.iD removeWhere");
        return element["id"] == selectedItem["id"];
      });
    }else{
      tempReportCheckList?.add(selectedItem);
    }
    printMsg(tempReportCheckList?.length,tag: "after Remove Status tempReportCheckList");
    widget.refreshWidget();
  }

  InkWell selectAllSection(
      List<Map<String,dynamic>>? list,
      BuildContext context,
      ThemeData kTheme,
      ) {
    return InkWell(
      onTap: () async {
        selectAllRemoveMethod();
      },
      child: Row(
        children: [
          Transform.scale(
            scale: AppDimensions.isWebSize(context) ? 1.3 : 1,
            child: SizedBox(
              height: 25,
              width: 25,
              child: Checkbox(
                value: tempReportCheckList?.length==tempReportList.length,
                activeColor: widget.darkColor,
                checkColor: kTheme.colorScheme.surface,
                onChanged: (val) async {
                  selectAllRemoveMethod();
                },
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          AppUtils.horizontalSpacer( 10),

          Expanded(
            child: Text(
               "Select All",
             style: kTheme.textTheme.labelMedium?.copyWith(
               fontSize:
               AppDimensions.isWebSize(context)
                   ? AppDimensions.bigText
                   : AppDimensions.smallText,
               fontWeight: FontWeight.w700,
             ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

//   Future<void> callAPI(
//     TradeMarketingViewmodel viewModel,
//     bool status,
//     BuildContext context,
//   )async {
// viewModel.clearAllReportChannelLists();
//     for(var item in tempReportCheckList!){
//       printMsg(item.channelName,tag: "callAPI  length");
//
//       viewModel.setReportChannelIndex(item);
//       }
//   }

  // showAtleastSnackbar(BuildContext context) {
  //   TradeUtils.showSnackbar("Please select atleast one item", context);
  // }

  selectAllRemoveMethod() async {
    if(tempReportCheckList?.length==tempReportList.length){
      tempReportCheckList?.clear();
    }else{
      tempReportCheckList?.clear();
      tempReportCheckList?.addAll(widget.list??[]);
    }
    widget.refreshWidget();
  }

  bool getIfChannelItemSelected(
      Map<String,dynamic>? tempCheckItem,
      List<Map<String,dynamic>> tempReportList,
      ) {
    if (AppUtils.checkListTrueFalse(tempReportList)) {
      return tempReportList.any(
            (element) => element["id"] == tempCheckItem?["id"],
      );
    } else {
      return false;
    }
  }

  Widget _headerAction({
    required IconData icon,
    required VoidCallback onTap,
    required BuildContext context,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: widget.lightColor.withAlpha(50),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 20,
          color: widget.darkColor,
        ),
      ),
    );
  }


}
