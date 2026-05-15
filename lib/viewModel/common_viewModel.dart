import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:trade_activity/data/local/hardcode_data.dart';
import 'package:trade_activity/data/remote/network/api_end_points.dart';
import 'package:trade_activity/data/remote/response/api_response.dart';
import 'package:trade_activity/data/remote/response/status.dart';
import 'package:trade_activity/model/create_activity_request_model.dart';
import 'package:trade_activity/model/popup_response.dart';

import '../data/local/db/db_client.dart';
import '../data/remote/repository/api_repository.dart';
import '../utils/app_utils.dart';

class CommonViewModel extends ChangeNotifier {
  final ApiRepository apiRepository;
  final DbClient dbClient;

  CommonViewModel({required this.apiRepository, required this.dbClient});

  refreshWidget() => notifyListeners();

  Map<String, dynamic>? _itemMapList;
  Map<String, dynamic>? get itemMapList => _itemMapList;

  set setItemMapList(Map<String, dynamic>? mapList) => _itemMapList = mapList;

  CreateActivityRequestModel? _createActReqModel;
  CreateActivityRequestModel? get createActReqModel => _createActReqModel;

  setActReqModel(CreateActivityRequestModel? model) =>
      _createActReqModel = model;

  List<Map<String, dynamic>> _selectedZones = [];
  List<Map<String, dynamic>> get selectedZones => _selectedZones;

  void setSelectedZones(List<Map<String, dynamic>> zones) {
    _selectedZones = zones;
    notifyListeners();
  }

  refreshCommonViewModel() => notifyListeners();

  List<PopupDataList>? _activityDefaultZonePopup;
  List<PopupDataList>? get activityDefaultZonePopup =>
      _activityDefaultZonePopup;

  List<PopupDataList>? _activityDefaultStatePopup;
  List<PopupDataList>? get activityDefaultStatePopup =>
      _activityDefaultStatePopup;

  // PopupDataList? _activityDefaultTypePopup;
  // PopupDataList? get activityDefaultTypePopup => _activityDefaultTypePopup;

  List<PopupDataList>? _activityZonePopup;
  List<PopupDataList>? get activityZonePopup => _activityZonePopup;
  Future<void> setActivityZonePopup(
    List<PopupDataList> list, {
    bool needRefresh = true,
    bool syncStates = true,
  }) async {
    _activityZonePopup = List<PopupDataList>.from(list);

    // Sync states: Remove states for zones that are no longer selected
    _activityStatePopup ??= [];
    final selectedZoneIds =
        _activityZonePopup?.map((e) => e.dropDownId).toSet() ?? {};
    _activityStatePopup!.removeWhere(
      (s) => !selectedZoneIds.contains(s.parentId),
    );

    // Sync states: Add default (first) state for newly added zones if none selected
    if (_activityZonePopup != null && _activityDefaultStatePopup != null) {
      for (var zone in _activityZonePopup!) {
        final hasStateSelected = _activityStatePopup!.any(
          (s) => s.parentId == zone.dropDownId,
        );
        if (!hasStateSelected) {
          try {
            final firstState = _activityDefaultStatePopup!.firstWhere(
              (s) => s.parentId == zone.dropDownId,
            );
            _activityStatePopup!.add(firstState);
          } catch (_) {
            // No states found for this zone in default list
          }
        }
      }
    }

    if (syncStates) {
      await callStatePopupData();
    }

    if (needRefresh) notifyListeners();
  }

  List<PopupDataList>? _activityStatePopup;
  List<PopupDataList>? get activityStatePopup => _activityStatePopup;
  setActivityStatePopup(List<PopupDataList> list, {bool needRefresh = true}) {
    _activityStatePopup = List<PopupDataList>.from(list);
    if (needRefresh) notifyListeners();
  }

  List<Map<String, dynamic>> get selectedStateData {
    if (_activityZonePopup == null || _activityStatePopup == null) return [];
    return _activityZonePopup!
        .map((zone) {
          final statesInZone = _activityStatePopup!
              .where((s) => s.parentId == zone.dropDownId)
              .map((s) => s.dropDownId)
              .toList();
          return {
            "zoneId": zone.dropDownId,
            "zone": zone.dropDownValue,
            "stateList": statesInZone,
          };
        })
        .where((element) => (element["stateList"] as List).isNotEmpty)
        .toList();
  }

  String? _activityCityString;
  String? get activityCityString => _activityCityString;
  setActivityCity(String? val, {bool needRefresh = true}) {
    _activityCityString = val;
    if (needRefresh) notifyListeners();
  }

  String? _activityBudgetString;
  String? get activityBudgetString => _activityBudgetString;
  setActivityBudget(String? val, {bool needRefresh = true}) {
    _activityBudgetString = val;
    if (needRefresh) notifyListeners();
  }

  PopupDataList? _activityTypePopup;
  PopupDataList? get activityTypePopup => _activityTypePopup;
  setActivityTypePopup(PopupDataList? model, {bool needRefresh = true}) {
    _activityTypePopup = model;
    if (needRefresh) notifyListeners();
  }

  List<PopupDataList>? _activityDepoPopup;
  List<PopupDataList>? get activityDepoPopup => _activityDepoPopup;
  setActivityDepoPopup(List<PopupDataList> list, {bool needRefresh = true}) {
    _activityDepoPopup = List<PopupDataList>.from(list);
    if (needRefresh) notifyListeners();
  }

  ApiResponse<PopupResponse> activityZonePopupResponse = ApiResponse.none();

  setActivityZonePopupResponse(
    ApiResponse<PopupResponse> response, {
    bool needRefresh = true,
  }) {
    _activityDefaultZonePopup = response.data?.dataList;
    activityZonePopupResponse = response;
    if (needRefresh) notifyListeners();
  }

  Future<void> callZonePopupData({bool forceRefresh = false}) async {
    // setActivityZonePopupResponse(ApiResponse.completed(zonesDummyResponse));
    // if (!forceRefresh && _activityDefaultZonePopup != null) return;

    if (activityZonePopupResponse.status != Status.completed) {
      setActivityZonePopupResponse(ApiResponse.loading());
    }
    try {
      final response = await apiRepository.fetchPopupData(
        endpoint: ApiEndPoints.popupEndPoint,
        popupTag: "zones",
        stateIds: "",
        zoneIds: "",
      );
      if (response.result == 1) {
        _activityDefaultZonePopup = response.dataList;
        // Only select all if none are already selected (e.g. in Add mode)
        if (_activityZonePopup == null || _activityZonePopup!.isEmpty) {
          await setActivityZonePopup(
            response.dataList ?? [],
            needRefresh: false,
          );
        } else {
          // If we already have zones (Edit mode), just fetch the states for them
          await callStatePopupData();
        }
        setActivityZonePopupResponse(ApiResponse.completed(response));
      } else {
        setActivityZonePopupResponse(ApiResponse.error(response.remarks));
      }
    } catch (e) {
      setActivityZonePopupResponse(ApiResponse.error(e.toString()));
    }
  }

  ApiResponse<PopupResponse> activityStatePopupResponse = ApiResponse.none();

  setActivityStatePopupResponse(
    ApiResponse<PopupResponse> response, {
    bool needRefresh = true,
  }) {
    _activityDefaultStatePopup = response.data?.dataList;

    activityStatePopupResponse = response;
    if (needRefresh) notifyListeners();
  }

  Future<void> callStatePopupData({bool forceRefresh = false}) async {
    // setActivityStatePopupResponse(ApiResponse.completed(statesDummyResponse));
    // if (!forceRefresh && _activityDefaultStatePopup != null) return;

    if (activityStatePopupResponse.status != Status.completed) {
      setActivityStatePopupResponse(ApiResponse.loading());
    }
    try {
      final response = await apiRepository.fetchPopupData(
        endpoint: ApiEndPoints.popupEndPoint,
        popupTag: "states",
        stateIds: passPopupIndexToApi(activityStatePopup),
        zoneIds: passPopupIndexToApi(activityZonePopup),
      );
      if (response.result == 1) {
        _activityDefaultStatePopup = response.dataList;
        // Only select all if none are currently selected
        if (_activityStatePopup == null || _activityStatePopup!.isEmpty) {
          setActivityStatePopup(response.dataList ?? [], needRefresh: false);
        }
        setActivityStatePopupResponse(ApiResponse.completed(response));
      } else {
        setActivityStatePopupResponse(ApiResponse.error(response.remarks));
      }
    } catch (e) {
      setActivityStatePopupResponse(ApiResponse.error(e.toString()));
    }
  }

  String passPopupIndexToApi(List<PopupDataList>? list) {
    return list
            ?.map((element) => element.dropDownId.toString())
            .toList()
            .join(",")
            .toString() ??
        "";
  }

  ApiResponse<PopupResponse> activityTypePopupResponse = ApiResponse.loading();

  setActivityTypePopupResponse(
    ApiResponse<PopupResponse> response, {
    bool needRefresh = true,
  }) {
    activityTypePopupResponse = response;
    // _activityDefaultTypePopup = activityTypePopupResponse.data?.dataList?.first;
    if (needRefresh) notifyListeners();
  }

  Future<void> callTypePopupData() async {
    // _activityDefaultTypePopup = HardcodeData.activityTyeDummyList.first;
    setActivityTypePopupResponse(ApiResponse.loading());
    try {
      final response = await apiRepository.fetchPopupData(
        endpoint: ApiEndPoints.popupEndPoint,
        popupTag: "activityTypes",
        stateIds: "",
        zoneIds: "",
      );
      if (response.result == 1) {
        // _activityDefaultTypePopup = response.dataList;
        setActivityTypePopup(response.dataList?.first);
        setActivityTypePopupResponse(ApiResponse.completed(response));
      } else {
        setActivityTypePopupResponse(ApiResponse.error(response.remarks));
      }
    } catch (e) {
      setActivityTypePopupResponse(ApiResponse.error(e.toString()));
    }
  }

  // Item Materials
  ApiResponse<PopupResponse> itemDescriptionPopupResponse =
      ApiResponse.loading();

  setItemDescriptionPopupResponse(
    ApiResponse<PopupResponse> response, {
    bool needRefresh = true,
  }) {
    itemDescriptionPopupResponse = response;
    if (needRefresh) notifyListeners();
  }

  Future<void> callItemDescriptionPopupData() async {
    // setItemDescriptionPopupResponse(ApiResponse.completed(itemDescriptionDummyResponse));
    setItemDescriptionPopupResponse(ApiResponse.loading());
    try {
      final response = await apiRepository.fetchPopupData(
        endpoint: ApiEndPoints.popupEndPoint,
        popupTag: "itemcode",
        stateIds: "",
        zoneIds: "",
      );
      if (response.result == 1) {
        // _activityDefaultTypePopup = response.dataList;
        // setActivityTypePopup(response.dataList?.first);
        setItemDescriptionPopupResponse(ApiResponse.completed(response));
      } else {
        setItemDescriptionPopupResponse(ApiResponse.error(response.remarks));
      }
    } catch (e) {
      setItemDescriptionPopupResponse(ApiResponse.error(e.toString()));
    }
  }

  List<PopupDataList>? _activityDefaultDepoPopup;
  List<PopupDataList>? get activityDefaultDepoPopup =>
      _activityDefaultDepoPopup;

  ApiResponse<PopupResponse> itemDepoPopupResponse = ApiResponse.loading();

  setItemDepoPopupResponse(
    ApiResponse<PopupResponse> response, {
    bool needRefresh = true,
  }) {
    itemDepoPopupResponse = response;
    if (needRefresh) notifyListeners();
  }

  Future<void> callItemDepoPopupData() async {
    setItemDepoPopupResponse(ApiResponse.loading());
    try {
      final response = await apiRepository.fetchPopupData(
        endpoint: ApiEndPoints.popupEndPoint,
        popupTag: "depos",
        stateIds: passPopupIndexToApi(activityStatePopup),
        zoneIds: "",
      );
      if (response.result == 1) {
        _activityDefaultDepoPopup = response.dataList;
        // setActivityBrandsPopup(response.dataList ?? [],needRefresh: false);
        setItemDepoPopupResponse(ApiResponse.completed(response));
      } else {
        setItemDepoPopupResponse(ApiResponse.error(response.remarks));
      }
    } catch (e) {
      setItemDepoPopupResponse(ApiResponse.error(e.toString()));
    }
  }

  ApiResponse<PopupResponse> addActResponse = ApiResponse.loading();

  setAddActPopupResponse(
    ApiResponse<PopupResponse> response, {
    bool needRefresh = true,
  }) {
    addActResponse = response;
    if (needRefresh) notifyListeners();
  }

  Future<void> callAddActData({String? endpoint}) async {
    // setAddActPopupResponse(ApiResponse.completed(itemDepoDummyResponse));
    setAddActPopupResponse(ApiResponse.loading());
    try {
      final response = await apiRepository.createActivity(
        endpoint: endpoint ?? ApiEndPoints.addActivityEndPoint,
        map: createActReqModel?.toJson(),
      );
      if (response.result == 1) {
        // _activityDefaultTypePopup = response.dataList;
        setAddActPopupResponse(ApiResponse.completed(response));
      } else {
        setAddActPopupResponse(ApiResponse.error(response.remarks));
      }
    } catch (e) {
      setAddActPopupResponse(ApiResponse.error(e.toString()));
    }
  }

  List<PopupDataList>? _activityBrandsPopup;
  List<PopupDataList>? get activityBrandsPopup => _activityBrandsPopup;

  List<PopupDataList>? _activityDefaultBrandsPopup;
  List<PopupDataList>? get activityDefaultBrandsPopup =>
      _activityDefaultBrandsPopup;

  setActivityBrandsPopup(List<PopupDataList> list, {bool needRefresh = true}) {
    _activityBrandsPopup = List<PopupDataList>.from(list);
    if (needRefresh) notifyListeners();
  }

  ApiResponse<PopupResponse> activityBrandsPopupResponse =
      ApiResponse.loading();

  setActivityBrandsPopupResponse(
    ApiResponse<PopupResponse> response, {
    bool needRefresh = true,
  }) {
    // _activityDefaultStatePopup = response.data?.dataList;

    activityBrandsPopupResponse = response;
    if (needRefresh) notifyListeners();
  }

  Future<void> callBrandsPopupData({bool forceRefresh = false}) async {
    // setActivityBrandsPopupResponse(ApiResponse.completed(statesDummyResponse));
    // if (!forceRefresh && _activityDefaultStatePopup != null) return;

    setActivityBrandsPopupResponse(ApiResponse.loading());
    try {
      final response = await apiRepository.fetchPopupData(
        endpoint: ApiEndPoints.popupEndPoint,
        popupTag: "brands",
        stateIds: "",
        zoneIds: "",
      );
      if (response.result == 1) {
        _activityDefaultBrandsPopup = response.dataList;
        // setActivityBrandsPopup(response.dataList ?? [],needRefresh: false);
        setActivityBrandsPopupResponse(ApiResponse.completed(response));
      } else {
        setActivityBrandsPopupResponse(ApiResponse.error(response.remarks));
      }
    } catch (e) {
      setActivityBrandsPopupResponse(ApiResponse.error(e.toString()));
    }
  }

  List<PlatformFile>? _budgetPlatformFile;

  List<PlatformFile>? get budgetPlatformFile => _budgetPlatformFile;

  List<Map<String, String>>? _savedAttachment;
  List<Map<String, String>>? get savedAttachment => _savedAttachment;

  setSavedAttachment() async {
    _savedAttachment = await AppUtils.prepareAttachments(_budgetPlatformFile);
  }

  void setBudgetPlatformFile(List<PlatformFile>? file) {
    file?.removeWhere((element) => element.name == "U-C");
    _budgetPlatformFile = file;
    setSavedAttachment();
    notifyListeners();
  }

  void removePlatformFile(int index) {
    _budgetPlatformFile?.removeAt(index);
    notifyListeners();
  }
}
