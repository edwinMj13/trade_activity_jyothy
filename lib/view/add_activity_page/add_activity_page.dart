import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:trade_activity/components/data_table_widget.dart';
import 'package:trade_activity/components/popup_functionality_widget.dart';
import 'package:trade_activity/components/simple_dropdown_widget.dart';
import 'package:trade_activity/data/local/hardcode_data.dart';
import 'package:trade_activity/data/remote/network/api_end_points.dart';
import 'package:trade_activity/data/remote/response/api_response.dart';
import 'package:trade_activity/model/create_activity_request_model.dart';
import 'package:trade_activity/model/get_all_activity_response_model.dart';
import 'package:trade_activity/res/app_colors.dart';
import 'package:trade_activity/res/app_dimensions.dart';
import 'package:trade_activity/res/constants.dart';
import 'package:trade_activity/utils/app_utils.dart';
import 'package:trade_activity/utils/multiple_selection_utils.dart';
import 'package:trade_activity/utils/widget_extensions.dart';
import 'package:trade_activity/viewModel/add_activity_viewModel.dart';
import 'package:trade_activity/viewModel/common_viewModel.dart';
import 'package:trade_activity/viewModel/home_viewmodel.dart';

import '../../components/add_activity_item_list_widget.dart';
import '../../components/custom_textform_field_widget.dart';
import '../../data/local/hardcode_data.dart';
import '../../data/remote/response/status.dart';
import '../../model/activity_model.dart';
import '../../model/popup_response.dart';
import '../../model/sales_popup_response.dart';
import '../../utils/table_utils.dart';

class AddActivityScreen extends StatefulWidget {
  const AddActivityScreen({super.key, this.editData});

  final Map<String, dynamic>? editData;

  @override
  State<AddActivityScreen> createState() => _AddActivityScreenState();
}

class _AddActivityScreenState extends State<AddActivityScreen> {
  final cityController = TextEditingController();
  final itemBudgetController = TextEditingController();
  late List<Map<String, dynamic>> itemMapList;
  String previousType = "";
  bool isLoading = false;

  bool get isEdit => widget.editData?['type'] == "edit";
  ActivityFormModel activityClass = ActivityFormModel();
  bool isActivityValid = true;

  @override
  void initState() {
    isLoading = widget.editData?['type'] == "edit";
    _initializeData();
    super.initState();
  }

  void _initializeData() {
    final viewModel = context.read<CommonViewModel>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getData();
    });

    // print("LIST- ${widget.editData?["map"]["itemListDetails"]}");

    itemMapList = [
      TableUtils.emptyListMap(viewModel.activityTypePopup?.dropDownValue ?? ""),
    ];

    /// 🔥 Order matters here
    debugPrint("EDIT DATA - ${widget.editData}");
    // debugPrint("itemMapList - $itemMapList");
  }

  setValues(CommonViewModel viewModel) async {
    final homeViewModel = context.read<HomeViewModel>();
    final actId = widget.editData?["activityId"];
    await homeViewModel.callAddActData(activityId: actId);
    if (homeViewModel.activityResponse.message == "Activity not found") {
      setState(() {
        isActivityValid = false;
      });
      return;
    }
    final currentActivity =
        homeViewModel.activityResponse.data?.dataList?.first;
    // final dataList = widget.editData?['map'] as DataList;
    print("currentActivity -- ${currentActivity}");
    print(
      "currentActivity?.selectedZones??[] -- ${currentActivity?.selectedZones ?? []}",
    );
    print(
      "currentActivity Converted -- ${mapZones(currentActivity?.selectedZones ?? [])}",
    );
    activityClass = ActivityFormModel(
      zone: mapZones(currentActivity?.selectedZones ?? []),
      state: mapStates(currentActivity?.selectedZones ?? []),
      city: currentActivity?.activityDetails?.cityId.toString() ?? "",
      activityType: AppUtils.getSelectedDropDown(
        isEdit: isEdit,
        list: viewModel.activityTypePopupResponse.data?.dataList ?? [],
        editValue: currentActivity?.activityDetails?.activityType ?? "",
      ),
      tentativeBudget: currentActivity?.activityDetails?.budget ?? 0,
      attachmentPath: currentActivity?.activityDetails?.attachmentPath ?? "",
    );
    debugPrint("activityClass - ${activityClass}");

    await viewModel.setActivityZonePopup(
      activityClass.zone ?? [],
      syncStates: false, // 👈 Avoid fetching all states for these zones
      needRefresh: false,
    );

    viewModel.setActivityStatePopup(
      activityClass.state ?? [],
      needRefresh: false,
    );

    viewModel.setActivityTypePopup(
      activityClass.activityType,
      needRefresh: false,
    );

    viewModel.setActivityCity(activityClass.city, needRefresh: false);

    // Map items from currentActivity
    final type = activityClass.activityType?.dropDownValue ?? "";
    itemMapList = (currentActivity?.itemList ?? []).map((item) {
      final map = TableUtils.emptyListMap(type);
      map[AddActivityTableFields.col1] = item.itemCode ?? "";
      map[AddActivityTableFields.col2] = item.itemDescription ?? "";
      map[AddActivityTableFields.colQ3] = item.quantity?.toString() ?? "0";
      map[AddActivityTableFields.colU4] = item.uom ?? "";
      map[AddActivityTableFields.colL5] = _getDepoNames(
        item.depoIds ?? [],
        viewModel,
      );
      map[AddActivityTableFields.colBr6] = _getBrandNames(
        item.brands ?? [],
        viewModel,
      );
      map[AddActivityTableFields.colSp7] = item.specificationText ?? "";
      map[AddActivityTableFields.speciAttachment] =
          item.specificationAttachments ?? [];
      map[AddActivityTableFields.colAW8] = item.artworkNeeded == true
          ? "Yes"
          : "No";
      map[AddActivityTableFields.multipleArtworkNeeded] =
          item.multipleArtworkNeeded == true ? "Yes" : "No";
      map[AddActivityTableFields.itemId] = item.itemCodeId ?? 0;
      map[AddActivityTableFields.depoId] = item.depoIds ?? [];
      map[AddActivityTableFields.brandIds] = item.brands ?? [];
      return map;
    }).toList();

    if (itemMapList.isEmpty) {
      itemMapList = [TableUtils.emptyListMap(type)];
    }

    await viewModel
        .callStatePopupData(); // 🔥 Fetch available states for the selected zones

    viewModel.setActivityBudget(
      activityClass.tentativeBudget?.toString(),
      needRefresh: true, // 🔥 Trigger UI refresh
    );
  }

  String _getDepoNames(List<num> ids, CommonViewModel viewModel) {
    if (ids.isEmpty) return "";
    return (viewModel.activityDefaultDepoPopup ?? [])
        .where((e) => ids.contains(e.dropDownId))
        .map((e) => e.dropDownValue)
        .join("$kSpace|$kSpace");
  }

  String _getBrandNames(List<num> ids, CommonViewModel viewModel) {
    if (ids.isEmpty) return "";
    return (viewModel.activityDefaultBrandsPopup ?? [])
        .where((e) => ids.contains(e.dropDownId))
        .map((e) => e.dropDownValue)
        .join("$kSpace|$kSpace");
  }

  List<PopupDataList> mapZones(List<SelectedZones> zones) {
    return zones.map<PopupDataList>((zone) {
      return PopupDataList(
        dropDownId: zone.zoneId?.toInt(),
        dropDownValue: zone.zoneName,
      );
    }).toList();
  }

  List<PopupDataList> mapStates(List<SelectedZones> zones) {
    return zones.expand<PopupDataList>((zone) {
      final states = zone.states;

      return states!.map<PopupDataList>((state) {
        return PopupDataList(
          dropDownId: state.stateId?.toInt(),
          dropDownValue: state.stateName,
          parentId: zone.zoneId?.toInt(), // 👈 important for filtering later
        );
      });
    }).toList();
  }

  Future<void> getData({bool forceRefresh = false}) async {
    final viewModel = context.read<CommonViewModel>();
    setState(() => isActivityValid = true);
    // viewModel.initialMapSetup();

    if (forceRefresh ||
        viewModel.activityZonePopupResponse.status != Status.completed) {
      await viewModel.callZonePopupData();
    }
    if (forceRefresh ||
        viewModel.activityTypePopupResponse.status != Status.completed) {
      await viewModel.callTypePopupData();
    }
    if (forceRefresh ||
        viewModel.itemDescriptionPopupResponse.status != Status.completed) {
      await viewModel.callItemDescriptionPopupData();
    }
    if (forceRefresh ||
        viewModel.itemDepoPopupResponse.status != Status.completed) {
      await viewModel.callItemDepoPopupData();
    }
    if (forceRefresh ||
        viewModel.activityBrandsPopupResponse.status != Status.completed) {
      await viewModel.callBrandsPopupData();
    }

    if (isEdit) {
      setState(() => isLoading = true);
      await setValues(viewModel);
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      // backgroundColor: const Color(0xffF5F6F8),
      appBar: AppBar(
        automaticallyImplyLeading: true,
        title: Text("Add Activity"),
      ),
      body: SafeArea(
        child: RefreshIndicator.adaptive(
          onRefresh: () async => getData(forceRefresh: true),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(10),
            child: Consumer<CommonViewModel>(
              builder: (context, viewModel, _) {
                if (isEdit && isLoading) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 100.0),
                      child: CircularProgressIndicator.adaptive(),
                    ),
                  );
                }
                if (!isActivityValid) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 50.0),
                      child: Text(
                        "activity is not valid",
                        style: Theme.of(
                          context,
                        ).textTheme.titleMedium?.copyWith(color: Colors.red),
                      ),
                    ),
                  );
                }
                final actTypeList =
                    viewModel.activityTypePopupResponse.data?.dataList;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppDimensions.defaultMargin,
                  children: [
                    getTopRow(
                      firstLabel: 'Zone',
                      secondLabel: 'State',
                      thirdLabel: 'City',
                      size: size,
                      context: context,
                      viewModel: viewModel,
                    ),
                    activityTypeWidget(context),
                    budgetWidgetMethod(context),
                    // AppUtils.verticalSpacer(AppDimensions.smallMargin),
                    // Text("Items Details"),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          spacing: 5,
                          children: [
                            Icon(
                              Icons.fact_check_outlined,
                              size: 20,
                              color: Theme.of(context).primaryColor,
                            ),
                            Text("Items Details"),
                          ],
                        ),

                        Row(
                          spacing: 10,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // InkWell(
                            //   onTap: (){},
                            //   child: Icon(
                            //     CupertinoIcons.minus,
                            //     size: 20,
                            //     color: Theme.of(context).primaryColor,
                            //   ),
                            // ),
                            InkWell(
                              onTap: () => setState(
                                () => itemMapList.add(
                                  TableUtils.emptyListMap(
                                    viewModel
                                            .activityTypePopup
                                            ?.dropDownValue ??
                                        "",
                                  ),
                                ),
                              ),
                              customBorder: CircleBorder(),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Icon(
                                  Icons.add,
                                  size: 20,
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Selector<CommonViewModel, String>(
                      selector: (context, vM) =>
                          vM.activityTypePopup?.dropDownValue ?? "",
                      builder: (context, type, _) {
                        if (!isEdit) {
                          if (previousType != type) {
                            previousType = type;

                            // Reset list for new type
                            // setState(() {
                            itemMapList = [TableUtils.emptyListMap(type)];
                            // itemMapList[index] = map;
                            // print("REmarksQ -- $itemMapList");

                            checkOnUpdate(itemMapList[0], 0, viewModel);
                            viewModel.setItemMapList = {
                              "zone": viewModel.activityZonePopup
                                  ?.map((e) => e.dropDownValue)
                                  .join(","),
                              "state": viewModel.activityStatePopup
                                  ?.map((e) => e.dropDownValue)
                                  .join(","),
                              "city": viewModel.activityCityString,
                              "type":
                                  viewModel.activityTypePopup?.dropDownValue,
                              "budget": viewModel.activityBudgetString,
                              "attachment": viewModel.activityBudgetString,
                              "itemMapList": itemMapList,
                            };
                            // });
                          }
                        }
                        // print("Type: $type");
                        // print("Empty List Map: ${TableUtils.emptyListMap(type)}",);
                        // print("Column Defs: ${TableUtils().columnDefs(type)}");
                        final colDefs = TableUtils().columnDefs(type);
                        // return ListView.builder(
                        //   itemCount: itemMapList.length,
                        //   key: ValueKey(type),
                        //   shrinkWrap: true,
                        //   physics: const NeverScrollableScrollPhysics(),
                        //   itemBuilder: (context, index) {
                        //     final item = itemMapList[index];
                        return AnimatedSwitcher(
                          duration: Duration(milliseconds: 200),
                          switchInCurve: Curves.easeInOut,
                          child: getTableOrCard(
                            context,
                            type,
                            size,
                            viewModel,
                            colDefs,
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomActionButton(
        buttonTitle: isEdit ? "Update" : "Request For Creation",
        callBack: () => submitValues(),
      ),
    );
  }

  Widget getTableOrCard(
    BuildContext context,
    String type,
    Size size,
    CommonViewModel viewModel,
    List<Map<String, dynamic>> colDefs,
  ) {
    return !AppDimensions.isWebSize(context)
        ? AddActivityItemListWidget(
            key: ValueKey(type),
            activityType: type,
            list: itemMapList,
            onAddTap: () =>
                setState(() => itemMapList.add(TableUtils.emptyListMap(type))),
            removeItem: (index) => setState(() => itemMapList.removeAt(index)),
            onItemPopup1Tap: (index) =>
                itemDescriptionPopupClick(context, size, index, viewModel),
            onItemPopup2Tap: (index) =>
                itemDescriptionPopupClick(context, size, index, viewModel),
            onItemPopup3Tap: (index) =>
                itemLocationPopupClick(context, size, index, viewModel),
            onBrandsTap: (index) =>
                itemBrandsPopupClick(context, size, index, viewModel),
            onSpecificationTap: (index) =>
                itemSpecificationPopupClick(context, size, index, viewModel),
            onArtWorkTap: (index) =>
                itemArtWorkPopupClick(context, size, index, viewModel),
            columnDefs: colDefs,
            updateAfterPopup: (map, index) =>
                updateCallValueToMap(index, map, viewModel),
          )
        : DataTableWidget(
            key: ValueKey(type),
            orderItemModels: itemMapList,
            activityType: type,
            removeItem: (index) => setState(() => itemMapList.removeAt(index)),
            editItem: (index) {},
            onItemPopup1Tap: (index) =>
                itemDescriptionPopupClick(context, size, index, viewModel),
            onItemPopup2Tap: (index) =>
                itemDescriptionPopupClick(context, size, index, viewModel),
            onItemPopup3Tap: (index) =>
                itemLocationPopupClick(context, size, index, viewModel),
            onBrandsTap: (index) =>
                itemBrandsPopupClick(context, size, index, viewModel),
            onSpecificationTap: (index) =>
                itemSpecificationPopupClick(context, size, index, viewModel),
            onArtWorkTap: (index) =>
                itemArtWorkPopupClick(context, size, index, viewModel),
            updateAfterPopup: (map, index) =>
                updateCallValueToMap(index, map, viewModel),
            columnDefs: colDefs,
            tableFrom: "AddActivity",
            onAddTap: () =>
                setState(() => itemMapList.add(TableUtils.emptyListMap(type))),
          );
  }

  Widget activityTypeWidget(
    // List<PopupDataList>? actTypeList,
    // CommonViewModel viewModel,
    BuildContext context,
  ) {
    return Selector<CommonViewModel, ApiResponse<PopupResponse>>(
      selector: (cont, vm) => vm.activityTypePopupResponse,
      builder: (context, response, _) {
        final viewModel = context.read<CommonViewModel>();
        // print(response.status);
        print("ACT Type -- ${response.status}");
        return switch (response.status) {
          Status.loading => Center(
            child: Skeletonizer(
              enabled: true,
              child: SimpleDropdownWidget(
                list: actTypeDummyResponse.dataList ?? [],
                //response.$1.data?.data ?? [],
                label: 'Activity Type',
                selectedValue:
                    actTypeDummyResponse.dataList?.first.dropDownValue ??
                    "Select",
                onSelected: (val) {},
              ),
            ),
          ),
          Status.error => Center(child: Text("Something went wrong")),
          Status.none => SizedBox.shrink(),
          _ => SimpleDropdownWidget(
            list: response.data?.dataList ?? [],
            //response.$1.data?.data ?? [],
            label: 'Activity Type',
            selectedValue:
                viewModel.activityTypePopup?.dropDownValue ?? "Select",
            onSelected: (val) {
              // print(val);
              final viewModel = context.read<CommonViewModel>();
              final selectedModel = viewModel
                  .activityTypePopupResponse
                  .data
                  ?.dataList
                  ?.singleWhere((element) => element.dropDownId == val);
              viewModel.setActivityTypePopup(selectedModel);
            },
          ),
        };
      },
    );
  }

  void itemLocationPopupClick(
    BuildContext context,
    Size size,
    int index,
    CommonViewModel viewModel,
  ) {
    final depoList = viewModel.itemDepoPopupResponse.data?.dataList;
    final kTheme = Theme.of(context);

    final selectedDepoIds =
        itemMapList[index][AddActivityTableFields.depoId] as List<dynamic>? ??
        [];
    final selectedDepos = (viewModel.activityDefaultDepoPopup ?? [])
        .where((e) => selectedDepoIds.contains(e.dropDownId))
        .toList();

    MultipleSelectionUtils.multipleSheet(
      minHeight: size.height * 0.2,
      maxHeight: size.height * 0.4,
      showMessage: () =>
          AppUtils.showSnackbar("Please select atleast one item", context),
      callApi: (selectedList) {
        itemMapList[index][AddActivityTableFields.colL5] =
            MultipleSelectionUtils.convertMapToChannelList(selectedList)
                .map((element) => element.dropDownValue ?? '')
                .join("$kSpace|$kSpace");
        itemMapList[index][AddActivityTableFields.depoId] =
            MultipleSelectionUtils.convertMapToChannelList(
              selectedList,
            ).map((element) => element.dropDownId).toList();
        updateCallValueToMap(index, itemMapList[index], viewModel);
        // viewModel.setActivityDepoPopup(
        //   MultipleSelectionUtils.convertMapToChannelList(selectedList),
        // );
        // print("Selected List - $selectedList");
      },
      dismissSheet: () => Navigator.of(context).pop(),
      refreshWidget: () => viewModel.refreshWidget(),
      list: MultipleSelectionUtils.buildPopupMapSelectAll(
        PopupTags.depo,
        viewModel.activityDefaultDepoPopup,
      ),
      //TradeUtils.buildBrandMap(TradeUtils.getALlList(tag,viewModel)),
      selectedList: MultipleSelectionUtils.buildPopupMapSelectAll(
        PopupTags.depo,
        selectedDepos,
      ),
      darkColor: kTheme.primaryColor,
      //primSecColors()[0],
      lightColor: kTheme.primaryColor.withAlpha(
        100,
      ), //primSecColors()[0].withAlpha(100),
      // onExport: onExport,
      // onRefresh: onRefresh,
    ).showAsModalBottomSheetTypeSelect(context);

    // AppUtils.bottomSheetModel(context, size, (value) {
    //   // print("Selected Depo - $value");
    //   itemMapList[index][AddActivityTableFields.colL5] =
    //       value.dropDownValue ?? "";
    //   itemMapList[index][AddActivityTableFields.depoId] = value.dropDownId ?? 0;
    //   updateCallValueToMap(index, itemMapList[index], viewModel);
    //   Navigator.pop(context);
    // }, depoList ?? []);
  }

  void itemBrandsPopupClick(
    BuildContext context,
    Size size,
    int index,
    CommonViewModel viewModel,
  ) {
    // final depoList = viewModel.activityBrandsPopupResponse.data?.dataList;
    final kTheme = Theme.of(context);

    final selectedBrandIds =
        itemMapList[index][AddActivityTableFields.brandIds] as List<dynamic>? ??
        [];
    final selectedBrands = (viewModel.activityDefaultBrandsPopup ?? [])
        .where((e) => selectedBrandIds.contains(e.dropDownId))
        .toList();

    MultipleSelectionUtils.multipleSheet(
      minHeight: size.height * 0.2,
      maxHeight: size.height * 0.4,
      showMessage: () =>
          AppUtils.showSnackbar("Please select atleast one item", context),
      callApi: (selectedList) {
        itemMapList[index][AddActivityTableFields.colBr6] =
            MultipleSelectionUtils.convertMapToChannelList(selectedList)
                .map((element) => element.dropDownValue ?? '')
                .join("$kSpace|$kSpace");
        itemMapList[index][AddActivityTableFields.brandIds] =
            MultipleSelectionUtils.convertMapToChannelList(
              selectedList,
            ).map((element) => element.dropDownId ?? 0).toList();
        updateCallValueToMap(index, itemMapList[index], viewModel);
        // viewModel.setActivityBrandsPopup(
        //   MultipleSelectionUtils.convertMapToChannelList(selectedList),
        // );
        // print("Selected List - $selectedList");
      },
      dismissSheet: () => Navigator.of(context).pop(),
      refreshWidget: () => viewModel.refreshWidget(),
      list: MultipleSelectionUtils.buildPopupMapSelectAll(
        PopupTags.brands,
        viewModel.activityDefaultBrandsPopup,
      ),
      //TradeUtils.buildBrandMap(TradeUtils.getALlList(tag,viewModel)),
      selectedList: MultipleSelectionUtils.buildPopupMapSelectAll(
        PopupTags.brands,
        selectedBrands,
      ),
      darkColor: kTheme.primaryColor,
      //primSecColors()[0],
      lightColor: kTheme.primaryColor.withAlpha(
        100,
      ), //primSecColors()[0].withAlpha(100),
      // onExport: onExport,
      // onRefresh: onRefresh,
    ).showAsModalBottomSheetTypeSelect(context);

    // AppUtils.bottomSheetModel(context, size, (value) {
    //   // print("Selected Depo - $value");
    //   itemMapList[index][AddActivityTableFields.colBr6] =
    //       value.dropDownValue ?? "";
    //   itemMapList[index][AddActivityTableFields.brandIds] = value.dropDownId ?? 0;
    //   updateCallValueToMap(index, itemMapList[index], viewModel);
    //   Navigator.pop(context);
    // }, depoList ?? []);
  }

  void itemDescriptionPopupClick(
    BuildContext context,
    Size size,
    int index,
    CommonViewModel viewModel,
  ) {
    final itemDesList = viewModel.itemDescriptionPopupResponse.data?.dataList;
    // final itemCodeList = viewModel.itemCodePopupResponse.data?.dataList;
    // print("DesList-$itemDesList");
    AppUtils.bottomSheetModel(
      context,
      size,
      (value) {
        // print("vvalue -- $value");
        itemMapList[index][AddActivityTableFields.col1] = value.dropDownValue
            ?.split("|")[0];
        itemMapList[index][AddActivityTableFields.col2] = value.dropDownValue
            ?.split("|")[1];
        itemMapList[index][AddActivityTableFields.colU4] = value.field1 ?? "";
        itemMapList[index][AddActivityTableFields.itemId] =
            value.dropDownId ?? "";
        updateCallValueToMap(index, itemMapList[index], viewModel);
        Navigator.pop(context);
      },
      List.generate(
        itemDesList?.length ?? 0,
        (index) => PopupDataList(
          dropDownValue:
              "${itemDesList?[index].dropDownValue} | ${itemDesList?[index].description}",
          // result: 1,
          dropDownId: itemDesList?[index].dropDownId,
          field1: itemDesList?[index].field1,
        ),
      ),
    );
  }

  void itemSpecificationPopupClick(
    BuildContext context,
    Size size,
    int index,
    CommonViewModel viewModel,
  ) {
    final kTheme = Theme.of(context);
    final specificationController = TextEditingController(
      text: itemMapList[index][AddActivityTableFields.colSp7]?.toString() ?? "",
    );
    List<PlatformFile>? attachedFiles = List.from(
      itemMapList[index][AddActivityTableFields.speciAttachment] ?? [],
    );
    // print("itemSpecificationPopupClick");
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              contentPadding: const EdgeInsets.all(20),
              // title: const Text("Specification"),
              content: SizedBox(
                width: size.width * 0.8,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTextFormFieldWidget(
                      label: "Enter Specification",
                      controller: specificationController,
                      keyboardType: TextInputType.text,
                      controllerListener: (text) {},
                    ),
                    const SizedBox(height: 15),
                    TextButton.icon(
                      onPressed: () async {
                        final files = await AppUtils.pickFile();
                        if (AppUtils.checkListTrueFalse(files)) {
                          attachedFiles.clear();
                          setStateDialog(() {
                            attachedFiles.addAll(files);
                          });
                        }
                      },
                      style: TextButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          side: BorderSide(
                            width: 0.5,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      icon: const Icon(Icons.attach_file),
                      label: Text(
                        "Attach Files",
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                    const SizedBox(height: 10),
                    buildAttachmentsWrap(context, attachedFiles, (index) {
                      setStateDialog(() {
                        attachedFiles.removeAt(index);
                      });
                    }, true),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("Cancel"),
                ),
                TextButton(
                  onPressed: () async {
                    // print("attachedFiles$attachedFiles");
                    itemMapList[index][AddActivityTableFields.colSp7] =
                        specificationController.text;
                    itemMapList[index][AddActivityTableFields.speciAttachment] =
                        attachedFiles;
                    updateCallValueToMap(index, itemMapList[index], viewModel);
                    Navigator.pop(ctx);
                  },
                  child: const Text("Ok"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void itemArtWorkPopupClick(
    BuildContext context,
    Size size,
    int index,
    CommonViewModel viewModel,
  ) {
    String isNeeded = itemMapList[index][AddActivityTableFields.colAW8] ?? "No";
    String isMultipleNeeded =
        itemMapList[index][AddActivityTableFields.multipleArtworkNeeded] ??
        "No";
    final kTheme = Theme.of(context);
    final Color primaryColor = kTheme.primaryColor;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              // title: Row(
              //   children: [
              //     Container(
              //       padding: const EdgeInsets.all(8),
              //       decoration: BoxDecoration(
              //         color: primaryColor.withOpacity(0.1),
              //         shape: BoxShape.circle,
              //       ),
              //       child: Icon(Icons.auto_awesome_motion_rounded, color: primaryColor, size: 24),
              //     ),
              //     const SizedBox(width: 12),
              //     const Text("Art Work Settings"),
              //   ],
              // ),
              content: SizedBox(
                // width: size.width * 0.85,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Question 1
                    _buildSegmentedRow(
                      context: context,
                      label: "Artwork needed?",
                      value: isNeeded,
                      kTheme: kTheme,
                      onSelectionChanged: (newValue) {
                        setStateDialog(() {
                          isNeeded = newValue;
                          if (isNeeded == "No") isMultipleNeeded = "No";
                        });
                      },
                    ),

                    // Animated reveal for Question 2
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 300),
                      opacity: isNeeded == "Yes" ? 1.0 : 0.0,
                      child: Visibility(
                        visible: isNeeded == "Yes",
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Divider(height: 1),
                            ),
                            _buildSegmentedRow(
                              context: context,
                              label: "Multiple Artworks needed for each Brand?",
                              value: isMultipleNeeded,
                              kTheme: kTheme,
                              onSelectionChanged: (newValue) {
                                setStateDialog(
                                  () => isMultipleNeeded = newValue,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actionsAlignment: MainAxisAlignment.spaceBetween,
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    "Cancel",
                    style: kTheme.textTheme.bodyMedium?.copyWith(
                      color: kTheme.colorScheme.outline,
                    ),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    // padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    itemMapList[index][AddActivityTableFields.colAW8] =
                        isNeeded;
                    itemMapList[index][AddActivityTableFields
                            .multipleArtworkNeeded] =
                        isMultipleNeeded;
                    updateCallValueToMap(index, itemMapList[index], viewModel);
                    Navigator.pop(ctx);
                  },
                  child: Text(
                    "Save Changes",
                    style: kTheme.textTheme.bodyMedium?.copyWith(
                      color: kTheme.colorScheme.surface,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Reusable Segmented Control Row
  Widget _buildSegmentedRow({
    required BuildContext context,
    required String label,
    required String value,
    required ThemeData kTheme,
    required Function(String) onSelectionChanged,
  }) {
    final size = MediaQuery.of(context).size;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        // mainAxisSize: MainAxisSize.max,
        children: [
          Text(label, style: kTheme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          SizedBox(
            // width: size.width*0.4,
            // height: size.height*0.04,
            child: SegmentedButton<String>(
              segments: [
                buttonSegment(kTheme, value: "Yes", icon: Icons.check_rounded),
                buttonSegment(kTheme, value: "No", icon: Icons.close_rounded),
              ],
              selected: {value},
              onSelectionChanged: (newSelection) {
                onSelectionChanged(newSelection.first);
              },
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: Theme.of(
                  context,
                ).primaryColor.withOpacity(0.15),
                selectedForegroundColor: Theme.of(context).primaryColor,
                visualDensity: VisualDensity.comfortable,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  ButtonSegment<String> buttonSegment(
    ThemeData kTheme, {
    required String value,
    required IconData icon,
  }) => ButtonSegment(
    value: value,
    label: Text(value, style: kTheme.textTheme.bodyMedium),
    icon: Icon(icon, size: 15),
  );

  // void itemArtWorkPopupClick(
  //     BuildContext context,
  //     Size size,
  //     int index,
  //     CommonViewModel viewModel,
  //     ) {
  //   // Overall requirement flag
  //   bool isNeeded = itemMapList[index][AddActivityTableFields.colAW8] == "Yes";
  //
  //   /* Data Structure: List<Map<String, dynamic>>
  //    Example: [{ "brand": "BrandA", "isArtNeeded": true, "isMultiple": false }]
  // */
  //   List<Map<String, dynamic>> brandConfigs = List<Map<String, dynamic>>.from(
  //     itemMapList[index][AddActivityTableFields.artWorkBrands] ?? [],
  //   );
  //
  //   final Color primaryColor = Theme.of(context).primaryColor;
  //
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (ctx) {
  //       return StatefulBuilder(
  //         builder: (context, setStateDialog) {
  //           return AlertDialog(
  //             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  //             title: const Text("Art Work Configuration",
  //                 style: TextStyle(fontWeight: FontWeight.bold)),
  //             content: SizedBox(
  //               width: size.width * 0.9,
  //               height: size.height * 0.6,
  //               child: Column(
  //                 children: [
  //                   // Global Toggle
  //                   SwitchListTile.adaptive(
  //                     title: const Text("Overall Art Work Required",
  //                         style: TextStyle(fontSize: 16)),
  //                     value: isNeeded,
  //                     activeColor: primaryColor,
  //                     onChanged: (val) {
  //                       setStateDialog(() {
  //                         isNeeded = val;
  //                         if (!val) brandConfigs.clear();
  //                       });
  //                     },
  //                   ),
  //                   if (isNeeded) ...[
  //                     const Divider(),
  //                     Expanded(
  //                       child: ListView.builder(
  //                         itemCount: viewModel.activityDefaultBrandsPopup?.length ?? 0,
  //                         itemBuilder: (context, i) {
  //                           final brandName = viewModel.activityDefaultBrandsPopup![i].dropDownValue ?? "";
  //                           if (brandName.isEmpty) return const SizedBox();
  //
  //                           // Find existing config or create a default one
  //                           int configIndex = brandConfigs.indexWhere((element) => element['brand'] == brandName);
  //                           bool brandSelected = configIndex != -1;
  //                           bool isMultiple = brandSelected ? (brandConfigs[configIndex]['isMultiple'] ?? false) : false;
  //
  //                           return Card(
  //                             elevation: 0,
  //                             color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
  //                             margin: const EdgeInsets.symmetric(vertical: 4),
  //                             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  //                             child: Padding(
  //                               padding: const EdgeInsets.all(8.0),
  //                               child: Column(
  //                                 crossAxisAlignment: CrossAxisAlignment.start,
  //                                 children: [
  //                                   CheckboxListTile(
  //                                     title: Text(brandName, style: const TextStyle(fontWeight: FontWeight.bold)),
  //                                     value: brandSelected,
  //                                     activeColor: primaryColor,
  //                                     controlAffinity: ListTileControlAffinity.leading,
  //                                     onChanged: (val) {
  //                                       setStateDialog(() {
  //                                         if (val == true) {
  //                                           brandConfigs.add({"brand": brandName, "isMultiple": false});
  //                                         } else {
  //                                           brandConfigs.removeWhere((e) => e['brand'] == brandName);
  //                                         }
  //                                       });
  //                                     },
  //                                   ),
  //                                   if (brandSelected)
  //                                     Padding(
  //                                       padding: const EdgeInsets.only(left: 48.0),
  //                                       child: Row(
  //                                         children: [
  //                                           const Text("Multiple Artworks?"),
  //                                           const Spacer(),
  //                                           Switch.adaptive(
  //                                             value: isMultiple,
  //                                             activeColor: primaryColor,
  //                                             onChanged: (val) {
  //                                               setStateDialog(() {
  //                                                 brandConfigs[configIndex]['isMultiple'] = val;
  //                                               });
  //                                             },
  //                                           ),
  //                                         ],
  //                                       ),
  //                                     ),
  //                                 ],
  //                               ),
  //                             ),
  //                           );
  //                         },
  //                       ),
  //                     ),
  //                   ],
  //                 ],
  //               ),
  //             ),
  //             actions: [
  //               TextButton(
  //                 onPressed: () => Navigator.pop(ctx),
  //                 child: const Text("Cancel"),
  //               ),
  //               ElevatedButton(
  //                 style: ElevatedButton.styleFrom(
  //                   backgroundColor: primaryColor,
  //                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  //                 ),
  //                 onPressed: () {
  //                   itemMapList[index][AddActivityTableFields.colAW8] = isNeeded ? "Yes" : "No";
  //                   itemMapList[index][AddActivityTableFields.artWorkBrands] = brandConfigs;
  //                   updateCallValueToMap(index, itemMapList[index], viewModel);
  //                   Navigator.pop(ctx);
  //                 },
  //                 child: const Text("Save", style: TextStyle(color: Colors.white)),
  //               ),
  //             ],
  //           );
  //         },
  //       );
  //     },
  //   );
  // }

  Widget buildAttachmentsWrap(
    BuildContext context,
    List<dynamic> files,
    Function(int) onRemove,
    bool isSmallLayout,
  ) {
    if (!AppUtils.checkListTrueFalse(files)) return const SizedBox();

    final size = MediaQuery.of(context).size;
    final heightMob = 50.0;
    final heightWeb = 50.0;
    final kTheme = Theme.of(context);
    final textStyle = isSmallLayout
        ? kTheme.textTheme.displaySmall
        : kTheme.textTheme.bodySmall;
    // final sizeStyle = isSmallLayout? kTheme.textTheme.displaySmall: kTheme.textTheme.bodySmall;
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        spacing: isSmallLayout ? 3 : 5,
        runSpacing: isSmallLayout ? 3 : 5,
        children: List.generate(files.length, (index) {
          final file = files[index];
          return SizedBox(
            width: size.width * 0.3,
            child: Card(
              margin: EdgeInsets.zero,
              child: Container(
                height: AppDimensions.isWebSize(context)
                    ? heightWeb - 10
                    : heightMob - 10,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  color: kTheme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  spacing: isSmallLayout ? 3 : 5,
                  children: [
                    AppUtils.getFileIcon(file?.name),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            file?.name ?? "",
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                            style: textStyle?.copyWith(fontSize: 8),
                          ),
                          Text(
                            "${file?.size ?? ""} KB",
                            style: textStyle?.copyWith(
                              color: kTheme.colorScheme.inverseSurface
                                  .withAlpha(100),
                              fontSize: 8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => onRemove(index),
                      child: const Icon(
                        Icons.close,
                        color: Colors.red,
                        size: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget budgetWidgetMethod(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final heightMob = 70.0;
    final heightWeb = 60.0;
    return Consumer<CommonViewModel>(
      builder: (context, viewModel, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 5,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 5,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: CustomTextFormFieldWidget(
                    label: "Tentative Budget",
                    keyboardType: TextInputType.number,
                    controllerListener: (text) {
                      // print("text -- $text");
                      viewModel.setActivityBudget(text, needRefresh: false);
                    },
                    controller: isEdit
                        ? (itemBudgetController
                            ..text = activityClass.tentativeBudget.toString())
                        : itemBudgetController,
                  ),
                ),
                Column(
                  children: [
                    Text(""),
                    SizedBox(
                      height: 35,
                      child: TextButton.icon(
                        onPressed: () async {
                          final file = await AppUtils.pickFile();
                          viewModel.setBudgetPlatformFile(file);
                          // print("F-Var ${file}");
                        },
                        style: TextButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            side: BorderSide(
                              width: 0.5,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        icon: const Icon(Icons.attach_file),
                        label: Text(
                          "Attach",
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            buildAttachmentsWrap(
              context,
              viewModel.budgetPlatformFile ?? [],
              (index) => viewModel.removePlatformFile(index),
              false,
            ),
          ],
        );
      },
    );
  }

  Future<void> updateCallValueToMap(
    int index,
    Map<String, dynamic> map,
    CommonViewModel viewModel,
  ) async {
    /// 1. Prepare attachments FIRST (async outside setState)

    /// 2. Update local list
    itemMapList[index] = map;

    /// 3. Build request model
    final model = await _buildRequestModel(viewModel);

    /// 4. Update UI (ONLY UI things here)
    setState(() {
      checkOnUpdate(map, index, viewModel);
    });

    /// 5. Update ViewModel (outside setState is fine)
    viewModel.setItemMapList = _prepareMap(viewModel);
    viewModel.setActReqModel(model);

    /// Debug logs
    // print("attachments -- $attachments");
    // print("itemMapList -- $itemMapList");
  }

  Future<CreateActivityRequestModel> _buildRequestModel(
    CommonViewModel viewModel,
    // List<Map<String, dynamic>> attachments,
  ) async {
    List<ItemList> items = [];
    // print("ATTACHh -- $attachments");
    for (var item in itemMapList) {
      List<PlatformFile>? itemAttachments;
      if (item[AddActivityTableFields.speciAttachment] != null &&
          item[AddActivityTableFields.speciAttachment] is List) {
        try {
          itemAttachments = List<PlatformFile>.from(
            item[AddActivityTableFields.speciAttachment],
          );
        } catch (e) {
          itemAttachments = null;
        }
      }

      final preparedItemAttachments = await AppUtils.prepareAttachments(
        itemAttachments,
      );
      final type = viewModel.activityTypePopup?.dropDownValue ?? "";
      final isService = type.toLowerCase() == "service";

      items.add(
        ItemList(
          itemCodeId: isService ? 0 : item[AddActivityTableFields.itemId] ?? 0,
          itemDescription: item[AddActivityTableFields.col2]?.toString(),
          quantity:
              int.tryParse(item[AddActivityTableFields.colQ3].toString()) ?? 0,
          uom: isService ? "" : item[AddActivityTableFields.colU4]?.toString(),
          depoIds: isService
              ? []
              : (item[AddActivityTableFields.depoId] as List<dynamic>? ?? [])
                    .map((e) => e is num ? e : num.tryParse(e.toString()) ?? 0)
                    .toList(),
          brands:
              (item[AddActivityTableFields.brandIds] as List<dynamic>? ?? [])
                  .map((e) => e is num ? e : num.tryParse(e.toString()) ?? 0)
                  .toList(),
          specificationText: item[AddActivityTableFields.colSp7] ?? "",
          specificationAttachments: preparedItemAttachments
              .map((e) => e["base64"])
              .toList(),
          artworkNeeded: isService
              ? false
              : item[AddActivityTableFields.colAW8] == "Yes",
          multipleArtworkNeeded: isService
              ? false
              : item[AddActivityTableFields.multipleArtworkNeeded] == "Yes",
        ),
      );
    }

    return CreateActivityRequestModel(
      activityDetails: ActivityDetails(
        zoneIds: viewModel.activityZonePopup
            ?.map((e) => e.dropDownId ?? 0.0)
            .toList(),
        stateIds: viewModel.activityStatePopup
            ?.map((e) => e.dropDownId ?? 0.0)
            .toList(),
        activityType: viewModel.activityTypePopup?.dropDownValue ?? "",
        attachmentPath: [""],
        // attachments
        //     .map((e) => (e["fileName"] ?? "").toString())
        //     .toList(),
        budget: double.parse(
          viewModel.activityBudgetString?.replaceAll(",", "") ?? "0",
        ),
        city: viewModel.activityCityString ?? "",
      ),
      itemList: items,
    );
  }

  Map<String, dynamic> _prepareMap(CommonViewModel viewModel) {
    return {
      "zone": viewModel.activityZonePopup?.map((e) => e.dropDownId).join(","),

      "state": viewModel.selectedStateData
          .map((e) => e["stateList"])
          .join(",")
          .replaceAll("[", "")
          .replaceAll("]", ""),

      "city": viewModel.activityCityString,
      "type": viewModel.activityTypePopup?.dropDownValue,
      "budget": viewModel.activityBudgetString,
      "attachment": "", //viewModel.savedAttachment?.map((elem)=>elem[""]),
      "itemMapList": itemMapList,
    };
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  Widget _textField(String label, String hint) {
    return TextFormField(
      initialValue: hint,
      decoration: _inputDecoration(label),
    );
  }

  void checkOnUpdate(
    Map<String, dynamic> map,
    int index,
    CommonViewModel viewModel,
  ) {
    final errorText = TableUtils.validateWholeRow(
      map: map,
      columnDefs: TableUtils().columnDefs(
        viewModel.activityTypePopup?.dropDownValue ?? "",
      ),
    );
    itemMapList[index][AddActivityTableFields.errors] = errorText;
  }

  getTopRow({
    required String firstLabel,
    required String secondLabel,
    required String thirdLabel,
    required Size size,
    required BuildContext context,
    required CommonViewModel viewModel,
  }) {
    return Row(
      spacing: 5,
      children: [
        Expanded(child: zoneSelectorMethod(context, size, viewModel)),

        Expanded(child: stateSelectorMethod(context, size, viewModel)),

        Expanded(
          child: CustomTextFormFieldWidget(
            label: thirdLabel,
            // controller: cityController..text = activityClass.city??"",
            controller: isEdit
                ? (cityController..text = activityClass.city.toString())
                : cityController,
            keyboardType: TextInputType.text,
            controllerListener: (text) {
              final viewModel = context.read<CommonViewModel>();
              viewModel.setActivityCity(text, needRefresh: false);
            },
          ),
        ),
      ],
    );
  }

  Widget stateSelectorMethod(
    BuildContext context,
    Size size,
    CommonViewModel viewModel,
  ) {
    return Selector<CommonViewModel, ApiResponse<PopupResponse>>(
      selector: (context, vM) => vM.activityStatePopupResponse,
      builder: (context, response, _) {
        final viewModel = context.read<CommonViewModel>();
        print("stateSelectorMethod -- ${response.status}");
        // print("ACT Type -- ${response.data?.dataList}");
        return switch (response.status) {
          Status.loading => Center(
            child: Skeletonizer(
              enabled: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Select State"),
                  Row(
                    children: [
                      Expanded(
                        child: PopupFunctionalityWidget(
                          selectedItem: "     ",
                          topColor: AppColors.primary,
                          bottomColor: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Status.error => Center(child: Text("Something went wrong")),
          Status.none => SizedBox.shrink(),
          _ => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Select State"),
              MultipleSelectionUtils.multipleSelectionTabPopup(
                context,
                size,
                viewModel,
                Theme.of(context).primaryColor,
                Theme.of(context).primaryColor,
                PopupTags.state,
                // onRefresh: () =>
                //     viewModel.callStatePopupData(forceRefresh: true),
                // onExport: () =>
                //     AppUtils.showSnackbar("State data exported", context),
              ),
            ],
          ),
        };
      },
    );
  }

  Widget zoneSelectorMethod(
    BuildContext context,
    Size size,
    CommonViewModel viewModel,
  ) {
    return Selector<CommonViewModel, ApiResponse<PopupResponse>>(
      selector: (context, vM) => vM.activityZonePopupResponse,
      builder: (context, response, _) {
        final viewModel = context.read<CommonViewModel>();
        // print(response.status);
        print("Zone Selector -- ${response.status}");
        print("Zone Selector MSG -- ${response.message}");
        return switch (response.status) {
          Status.loading => Center(
            child: Skeletonizer(
              enabled: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Select Zone"),
                  Row(
                    children: [
                      Expanded(
                        child: PopupFunctionalityWidget(
                          selectedItem: "",
                          topColor: AppColors.primary,
                          bottomColor: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Status.error => Center(child: Text("Something went wrong")),
          Status.none => SizedBox.shrink(),
          _ => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Select Zone"),
              MultipleSelectionUtils.multipleSelectionPopup(
                context,
                size,
                viewModel,
                Theme.of(context).primaryColor,
                Theme.of(context).colorScheme.secondary,
                PopupTags.zone,
                // onRefresh: () => viewModel.callZonePopupData(forceRefresh: true),
                // onExport: () => AppUtils.showSnackbar("Zone data exported", context),
              ),
            ],
          ),
        };
      },
    );
  }

  Future<void> submitValues() async {
    final viewModel = context.read<CommonViewModel>();
    final attachments = await AppUtils.prepareAttachments(
      viewModel.budgetPlatformFile,
    );
    final activity = viewModel.createActReqModel;

    viewModel.setActReqModel(
      CreateActivityRequestModel(
        activityId: isEdit ? (widget.editData?["activityId"] as num? ?? 0) : 0,
        itemList: activity?.itemList,
        activityDetails: ActivityDetails(
          activityId: activity?.activityDetails?.activityId ?? 0,
          city: activity?.activityDetails?.city,
          budget: activity?.activityDetails?.budget,
          attachmentPath: attachments
              .map((element) => element["base64"]?.substring(0, 10) ?? "")
              .toList(),
          activityType: activity?.activityDetails?.activityType,
          stateIds: activity?.activityDetails?.stateIds,
          zoneIds: activity?.activityDetails?.zoneIds,
        ),
      ),
      // activity.activityDetails.attachmentPath=
    );
    final error = ActivityValidator.validate(
      viewModel.createActReqModel,
      itemMapList,
    );

    if (error != null) {
      AppUtils.showSnackbar(error, context);
      print("❌ Validation Failed: $error");

      print(viewModel.createActReqModel);
      print(itemMapList);

      return;
    }

    if (itemMapList.isEmpty) {
      AppUtils.showSnackbar("Please add at least one item", context);
      return;
    }

    // Validate table rows
    itemMapList.map((model) {
      final errorText = TableUtils.validateWholeRow(
        map: model,
        columnDefs: TableUtils().columnDefs(
          viewModel.activityTypePopup?.dropDownValue ?? "",
        ),
      );
      return model[AddActivityTableFields.errors] = errorText;
    }).toList();

    final endpoint = isEdit
        ? ApiEndPoints.updateActivityEndPoint
        : ApiEndPoints.addActivityEndPoint;

    await viewModel.callAddActData(endpoint: endpoint).whenComplete(() {
      if (mounted) {
        AppUtils.showSnackbar(viewModel.addActResponse.message ?? "", context);
      }
    });
  }
}

class BottomActionButton extends StatelessWidget {
  BottomActionButton({
    super.key,
    required this.callBack,
    required this.buttonTitle,
  });

  final VoidCallback callBack;
  final String buttonTitle;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        height: size.height * 0.06,
        width: 50, //size.width*0.1,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).primaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () => callBack(),
          child: Text(
            buttonTitle,
            style: TextStyle(fontSize: 16, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

// List<String> itemCodeList = ["47847498", "17847498", "67847498", "77847498"];
// List<String> itemDescriptionList = [
//   "Exo Dishwash T-shirt South Hindi",
//   "Pril Dishwash Banner South Marathi",
//   "Ujala T-shirt South Malayalam",
//   "Henko T-shirt Hindi",
// ];
//
// List<String> combinedList = List.generate(
//   itemCodeList.length,
//       (index) => "${itemCodeList[index]} | ${itemDescriptionList[index]}",
// );
// List<String> itemLocationList = ["Anderi", "Angamaly", "Royapetta", "Kodanad"];

// import 'package:flutter/material.dart';

// class ItemCardUI extends StatefulWidget {
//   const ItemCardUI({super.key});
//
//   @override
//   State<ItemCardUI> createState() => _ItemCardUIState();
// }

// class _ItemCardUIState extends State<ItemCardUI> {
//
//
//   @override
//   Widget build(BuildContext context) {
//     return ListView.builder(
//       padding: const EdgeInsets.all(16),
//       itemCount: items.length,
//       itemBuilder: (context, index) {
//         return _buildItemCard(index);
//       },
//     );
//   }
//
//
// }

class ActivityValidator {
  static String? validate(
    CreateActivityRequestModel? activity,
    List<Map<String, dynamic>> itemMapList,
  ) {
    if (activity == null) return "Activity data missing";

    final details = activity.activityDetails;

    if (details == null) return "Activity details missing";

    if (!_hasData(details.zoneIds)) {
      return "Please select Zone";
    }

    if (!_hasData(details.stateIds)) {
      return "Please select State";
    }

    if (_isEmpty(details.city)) {
      return "Please enter City";
    }

    if (_isEmpty(details.activityType)) {
      return "Please select Activity Type";
    }

    if (details.budget == null || details.budget == 0) {
      return "Please enter Budget";
    }

    if (!_hasData(details.attachmentPath)) {
      return "Please attach Budget file";
    }

    if (itemMapList.isEmpty) {
      return "Please add at least one item";
    }

    if (TableUtils.hasError(itemMapList)) {
      return "Please fix item errors";
    }

    return null; // ✅ Everything valid
  }

  static bool _hasData(List? list) => list != null && list.isNotEmpty;

  static bool _isEmpty(String? value) => value == null || value.trim().isEmpty;
}
