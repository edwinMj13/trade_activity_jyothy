import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:trade_activity/components/data_table_widget.dart';
import 'package:trade_activity/components/popup_functionality_widget.dart';
import 'package:trade_activity/components/simple_dropdown_widget.dart';
import 'package:trade_activity/data/local/hardcode_data.dart';
import 'package:trade_activity/data/remote/response/api_response.dart';
import 'package:trade_activity/model/create_activity_request_model.dart';
import 'package:trade_activity/model/get_all_activity_response_model.dart';
import 'package:trade_activity/res/app_colors.dart';
import 'package:trade_activity/res/app_dimensions.dart';
import 'package:trade_activity/utils/app_utils.dart';
import 'package:trade_activity/utils/multiple_selection_utils.dart';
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
  bool get isEdit => widget.editData?['type'] == "edit";
  ActivityFormModel activityClass = ActivityFormModel();

  @override
  void initState() {
    // TODO: implement initState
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
    debugPrint("itemMapList - $itemMapList");
  }

  setValues(CommonViewModel viewModel) async {
    final homeViewModel = context.read<HomeViewModel>();
    final actId = widget.editData?["activityId"];
    await homeViewModel.callAddActData(activityId: actId);
    final currentActivity =
        homeViewModel.activityResponse.data?.dataList?.first;
    // final dataList = widget.editData?['map'] as DataList;
    print("currentActivity -- ${currentActivity}");
    print(
      "currentActivity?.selectedZones??[] -- ${currentActivity?.selectedZones ?? []}",
    );
    activityClass = ActivityFormModel(
      zone: mapZones(currentActivity?.selectedZones ?? []),
      state: mapStates(currentActivity?.selectedZones ?? []),
      city: currentActivity?.activityDetails?.cityId ?? "",
      activityType: AppUtils.getSelectedDropDown(
        isEdit: isEdit,
        list: viewModel.activityTypePopupResponse.data?.dataList ?? [],
        editValue: currentActivity?.activityDetails?.activityType ?? "",
      ),
      tentativeBudget: currentActivity?.activityDetails?.budget ?? 0,
      attachmentPath: currentActivity?.activityDetails?.attachmentPath ?? "",
    );
    debugPrint("activityClass - $activityClass");
    viewModel.setActivityTypePopup(
      activityClass.activityType,
      needRefresh: false,
    );

    viewModel.setActivityZonePopup(
      activityClass.zone ?? [],
      needRefresh: false,
    );

    viewModel.setActivityStatePopup(
      activityClass.state ?? [],
      needRefresh: false,
    );

    viewModel.setActivityCity(activityClass.city, needRefresh: false);

    viewModel.setActivityBudget(
      activityClass.tentativeBudget?.toString(),
      needRefresh: true,
    );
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

   getData() async {
    final viewModel = context.read<CommonViewModel>();
    // viewModel.initialMapSetup();
    await viewModel.callZonePopupData().whenComplete(() async {
      // await viewModel.callStatePopupData().whenComplete(() async {
      await viewModel.callTypePopupData().whenComplete(() async {
        await viewModel.callItemDescriptionPopupData().whenComplete(() async {
          // await viewModel.callItemCodePopupData().whenComplete(() async {
          await viewModel.callItemDepoPopupData().whenComplete(() {
            if (isEdit) setValues(viewModel);
          });
        });
        // });
      });
      // });
    });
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(10),
          child: Consumer<CommonViewModel>(
            builder: (context, viewModel, _) {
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
                  AppUtils.verticalSpacer(AppDimensions.smallMargin),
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
                                  viewModel.activityTypePopup?.dropDownValue ??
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
                          print("REmarksQ -- $itemMapList");

                          checkOnUpdate(itemMapList[0], 0, viewModel);
                          viewModel.setItemMapList = {
                            "zone": viewModel.activityZonePopup
                                ?.map((e) => e.dropDownValue)
                                .join(","),
                            "state": viewModel.activityStatePopup
                                ?.map((e) => e.dropDownValue)
                                .join(","),
                            "city": viewModel.activityCityString,
                            "type": viewModel.activityTypePopup?.dropDownValue,
                            "budget": viewModel.activityBudgetString,
                            "itemMapList": itemMapList,
                          };
                          // });
                        }
                      }
                      print("Type: $type");
                      print("Empty List Map: ${TableUtils.emptyListMap(type)}");
                      print("Column Defs: ${TableUtils().columnDefs(type)}");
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
                        child: !AppDimensions.isWebSize(context)
                            ? AddActivityItemListWidget(
                                key: ValueKey(type),
                                activityType: type,
                                list: itemMapList,
                                onAddTap: () => setState(
                                  () => itemMapList.add(
                                    TableUtils.emptyListMap(type),
                                  ),
                                ),
                                removeItem: (index) =>
                                    setState(() => itemMapList.removeAt(index)),
                                onItemPopup1Tap: (index) =>
                                    itemDescriptionPopupClick(
                                      context,
                                      size,
                                      index,
                                      viewModel,
                                    ),
                                onItemPopup2Tap: (index) {
                                  itemDescriptionPopupClick(
                                    context,
                                    size,
                                    index,
                                    viewModel,
                                  );
                                },
                                onItemPopup3Tap: (index) =>
                                    itemLocationPopupClick(
                                      context,
                                      size,
                                      index,
                                      viewModel,
                                    ),
                                columnDefs: colDefs,
                                updateAfterPopup: (map, index) =>
                                    updateCallValueToMap(index, map, viewModel),
                              )
                            : DataTableWidget(
                                key: ValueKey(type),
                                orderItemModels: itemMapList,
                                removeItem: (index) =>
                                    setState(() => itemMapList.removeAt(index)),
                                editItem: (index) {},
                                onItemPopup1Tap: (index) =>
                                    itemDescriptionPopupClick(
                                      context,
                                      size,
                                      index,
                                      viewModel,
                                    ),
                                onItemPopup2Tap: (index) =>
                                    itemDescriptionPopupClick(
                                      context,
                                      size,
                                      index,
                                      viewModel,
                                    ),
                                onItemPopup3Tap: (index) =>
                                    itemLocationPopupClick(
                                      context,
                                      size,
                                      index,
                                      viewModel,
                                    ),
                                updateAfterPopup: (map, index) {
                                  updateCallValueToMap(index, map, viewModel);
                                },
                                columnDefs: colDefs,
                                tableFrom: "AddActivity",
                                onAddTap: () => setState(
                                  () => itemMapList.add(
                                    TableUtils.emptyListMap(type),
                                  ),
                                ),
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
      bottomNavigationBar: BottomActionButton(
        buttonTitle: isEdit ? "Update" : "Request For Creation",
        callBack: () => submitValues(),
      ),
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
        print(response.status);
        print("ACT Type -- ${response.data?.dataList}");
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
            // Container(
            //   constraints: BoxConstraints(minHeight: 35, maxHeight: 60),
            //   decoration: BoxDecoration(
            //      border: AppUtils.buildOutlinedBorder(context)
            //   ),
            // ),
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
              print(val);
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
        // return SimpleDropdownWidget(
        //   list: actTypeList ?? [],
        //   //response.$1.data?.data ?? [],
        //   label: 'Activity Type',
        //   selectedValue: viewModel.activityTypePopup?.dropDownValue ?? "Select",
        //   onSelected: (val) {
        //     print(val);
        //     final viewModel = context.read<CommonViewModel>();
        //     final selectedModel = viewModel.activityTypePopupResponse.data?.dataList
        //         ?.singleWhere((element) => element.dropDownId == val);
        //     viewModel.setActivityTypePopup(selectedModel);
        //   },
        // );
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
    AppUtils.bottomSheetModel(context, size, (value) {
      // print("Selected Depo - $value");
      itemMapList[index][AddActivityTableFields.colL5] =
          value.dropDownValue ?? "";
      itemMapList[index][AddActivityTableFields.depoId] = value.dropDownId ?? 0;
      updateCallValueToMap(index, itemMapList[index], viewModel);
      Navigator.pop(context);
    }, depoList ?? []);
    // updateCallValueToMap(
    //   index,
    //   itemMapList[index],
    //   viewModel,
    // );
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
        print("vvalue -- $value");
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

  Widget budgetWidgetMethod(BuildContext context) {
    return Consumer<CommonViewModel>(
      builder: (context, viewModel, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                      print("text -- $text");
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
                          viewModel.setPlatformFile(file);
                          print("F-Var ${file.name}");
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
            if (viewModel.platformFile != null &&
                viewModel.platformFile?.name != "U-C")
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  spacing: 6,
                  children: [
                    Icon(
                      Icons.insert_drive_file_outlined,
                      size: 14,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    Expanded(
                      child: Text(
                        viewModel.platformFile!.name,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    InkWell(
                      onTap: () => viewModel.clearFile(),
                      child: Icon(
                        Icons.close,
                        size: 14,
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  void updateCallValueToMap(
    int index,
    Map<String, dynamic> map,
    CommonViewModel viewModel,
  ) {
    setState(() {
      itemMapList[index] = map;
      print("REmarksQ -- $itemMapList");

      checkOnUpdate(map, index, viewModel);
      viewModel.setItemMapList = {
        "zone": viewModel.activityZonePopup
            ?.map((e) => e.dropDownValue)
            .join(","),
        "state": viewModel.selectedStateData,
        "city": viewModel.activityCityString,
        "type": viewModel.activityTypePopup?.dropDownValue,
        "budget": viewModel.activityBudgetString,
        "attachment": "",
        "itemMapList": itemMapList,
      };
      viewModel.setActReqModel = CreateActivityRequestModel(
        activityDetails: ActivityDetails(
          zoneIds: viewModel.activityZonePopup
              ?.map((e) => e.dropDownId ?? 0.0)
              .toList(),
          stateIds: viewModel.activityStatePopup
              ?.map((e) => (e.dropDownId ?? 0.0))
              .toList(),
          activityType: viewModel.activityTypePopup?.dropDownValue ?? "",
          attachmentPath: viewModel.platformFile?.name ?? "",
          budget: double.parse(
            viewModel.activityBudgetString?.replaceAll(",", "") ?? "0",
          ),
          city: viewModel.activityCityString ?? "",
        ),
        itemList: List.generate(itemMapList.length, (index) {
          print(
            "ChecksetActReqModel ${itemMapList[index][AddActivityTableFields.itemId]}",
          );
          return ItemList(
            itemCodeId: itemMapList[index][AddActivityTableFields.itemId] ?? 0,
            itemDescription: itemMapList[index][AddActivityTableFields.col2]
                ?.toString(),
            quantity:
                int.tryParse(
                  itemMapList[index][AddActivityTableFields.colQ3].toString(),
                ) ??
                0,
            uom: itemMapList[index][AddActivityTableFields.colU4]?.toString(),
            depoIds: [itemMapList[index][AddActivityTableFields.depoId] ?? 0],
            field1: "",
          );
        }),
      );
    });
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
        print(response.status);
        print("ACT Type -- ${response.data?.dataList}");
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
        print(response.status);
        print("ACT Type -- ${response.data?.dataList}");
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

    // Validate dropdowns & text fields
    if (TableUtils.isNullOrEmpty(
          viewModel.activityZonePopup?.map((e) => e.dropDownValue).join(","),
        ) ||
        viewModel.selectedStateData.isEmpty ||
        TableUtils.isNullOrEmpty(viewModel.activityCityString) ||
        TableUtils.isNullOrEmpty(viewModel.activityTypePopup?.dropDownValue) ||
        TableUtils.isNullOrEmpty(viewModel.activityBudgetString) ||
        TableUtils.hasError(itemMapList)) {
      print("❌ Validation failed: Some fields are empty");
      print(
        'Zone: ${viewModel.activityZonePopup?.map((e) => e.dropDownValue).join(",")}',
      );
      print('State: ${viewModel.selectedStateData}');
      print('City: ${viewModel.activityCityString}');
      print('Type: ${viewModel.activityTypePopup?.dropDownValue}');
      print('Budget: ${viewModel.activityBudgetString}');
      print('ItemMapList: $itemMapList');
      AppUtils.showSnackbar("Please fill all required fields", context);

      return; // stop submit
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
    await viewModel.callAddActData().whenComplete(() {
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
