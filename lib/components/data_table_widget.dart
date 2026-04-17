import 'package:collection/collection.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import 'package:trade_activity/res/app_colors.dart';
import 'package:trade_activity/utils/app_utils.dart';
import 'package:syncfusion_flutter_core/theme.dart';

import 'dart:math';

import '../utils/table_utils.dart';

class DataTableWidget extends StatefulWidget {
  DataTableWidget({
    super.key,
    // required this.tableRows,
    required this.orderItemModels,
    required this.removeItem,
    required this.editItem,
    required this.onItemPopup1Tap,
    required this.onItemPopup2Tap,
    required this.onItemPopup3Tap,
    required this.updateAfterPopup,
    required this.columnDefs,
    required this.tableFrom,
    required this.onAddTap,
    // required this.mapList,
    this.isEDIT = false,
  });

  // final List<CreateCentralOrderItemModel> tableRows = [];
  List<Map<String, dynamic>> orderItemModels;
  Function(int) removeItem;
  Function(int) editItem;
  Function(int) onItemPopup1Tap;
  Function(int) onItemPopup2Tap;
  Function(int) onItemPopup3Tap;
  Function onAddTap;
  Function(Map<String, dynamic>, int) updateAfterPopup;
  final List<Map<String, dynamic>> columnDefs;
  bool isEDIT;
  String tableFrom;

  // final List<List<Map<String, dynamic>>> mapList;

  @override
  State<DataTableWidget> createState() => _DataTableWidgetState();
}

class _DataTableWidgetState extends State<DataTableWidget> {
  late EmployeeDataSource employeeDataSource;
  DataGridController dataGridController = DataGridController();

  @override
  void initState() {
    super.initState();
    print("INITSTATE");
    // WidgetsBinding.instance.addPostFrameCallback((_){
    // print("MAPPPList - ${widget.orderItemModels}");
    employeeDataSource = EmployeeDataSource(
      lists: widget.orderItemModels,
      // mapList: widget.mapList,
      context: context,
      tableFrom: widget.tableFrom,
      columnDefs: widget.columnDefs,
      isEDIT: widget.isEDIT,
      editItem: (index) => widget.editItem(index),
      removeItem: (index) => widget.removeItem(index),
      onItemPopup1Tap: (index) => widget.onItemPopup1Tap(index),
      onItemPopup2Tap: (index) => widget.onItemPopup2Tap(index),
      onItemPopup3Tap: (index) => widget.onItemPopup3Tap(index),
      onAddTap: () => widget.onAddTap(),
      // onDateTimeSelected: (date, index) => widget.onMonthTap(date, index),
      updateAfterPopup: (map, index) => widget.updateAfterPopup(map, index),
    );
    // dataGridController.
    // });
  }

  // @override
  // void didChangeDependencies() {
  //   super.didChangeDependencies();
  //   print("MAPLIST ${widget.mapList}");
  // }

  @override
  void didUpdateWidget(covariant DataTableWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // print("didUpdateWidget ${widget.orderItemModels}");
    // print("columnDefs ${widget.columnDefs}");
    print("isEDIT ${widget.isEDIT}");
    employeeDataSource.updateData(widget.orderItemModels);
  }

  @override
  Widget build(BuildContext context) {
    return SfDataGridTheme(
      data: SfDataGridThemeData(
        selectionColor: Colors.transparent,
        currentCellStyle: DataGridCurrentCellStyle(
          borderColor: AppUtils.currentThemeColor(context),
          borderWidth: 1,
        ),
      ),
      child: SfDataGrid(
        source: employeeDataSource,
        allowEditing: true,
        editingGestureType: EditingGestureType.tap,
        selectionMode: SelectionMode.single,
        navigationMode: GridNavigationMode.cell,
        headerGridLinesVisibility: GridLinesVisibility.both,
        // selectionManager: _customSelectionManager,
        columns: gridColumns(),
        // frozenColumnsCount: 1,
        footerFrozenColumnsCount: 1,
        // horizontalScrollPhysics: const BouncingScrollPhysics(),
        // columnWidthMode: ColumnWidthMode.fill,
        gridLinesVisibility: GridLinesVisibility.both,
        onQueryRowHeight: (details) {
          // Header row
          // if (details.rowIndex == 0) {
          //   return 50;
          // }

          final intrinsicHeight =
              details.getIntrinsicRowHeight(details.rowIndex) / 1.8;
          print("intrinsicHeight  - $intrinsicHeight");
          // Minimum height to avoid jitter
          return intrinsicHeight < 40 ? 40 : intrinsicHeight;
        },
      ),
    );
  }

  List<GridColumn> gridColumns() => widget.columnDefs.map((col) {
    return GridColumn(
      columnName: col['name'] ?? "",
      // minimumWidth: 35,
      // maximumWidth: 200,
      columnWidthMode: ColumnWidthMode.fitByColumnName,
      label: Container(
        padding: EdgeInsets.symmetric(horizontal: 1),
        // decoration: BoxDecoration(color: Theme.of(context).colorScheme.inversePrimary),
        child: Center(
          child: Text(
            col['label'] ?? "",
            textAlign: TextAlign.center,
            maxLines: 2,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.primary),
          ),
        ),
      ),
    );
  }).toList();
}

class EmployeeDataSource extends DataGridSource {
  EmployeeDataSource({
    required this.lists,
    required this.context,
    required this.removeItem,
    required this.editItem,
    required this.onItemPopup1Tap,
    required this.onItemPopup2Tap,
    // required this.onDateTimeSelected,
    required this.onItemPopup3Tap,
    required this.updateAfterPopup,
    required this.columnDefs,
    required this.isEDIT,
    required this.tableFrom,
    required this.onAddTap,
    // required this.mapList,
  }) {
    updateData(lists);
  }

  final List<Map<String, dynamic>> columnDefs;
  List<Map<String, dynamic>> dataMapList = [];
  List<Map<String, dynamic>> lists;
  bool isEDIT;
  String tableFrom;

  // List<List<Map<String, dynamic>>> mapList;
  final BuildContext context;
  final Function(int) removeItem;
  final Function(int) editItem;
  Function(int) onItemPopup1Tap;
  Function(int) onItemPopup2Tap;
  Function onAddTap;

  // Function(DateTime, int)? onDateTimeSelected;
  Function(int) onItemPopup3Tap;
  Function(Map<String, dynamic>, int) updateAfterPopup;
  DateTime? maxTime;

  List<DataGridRow> _rowLists = [];

  @override
  List<DataGridRow> get rows => _rowLists;

  // final firstPriorityCols = {
  //   "coid*",
  //   "vendor*",
  //   "material*",
  //   "plant*",
  //   "month*",
  //   "scheduleddate1*",
  //   "errorremarks",
  // };
  //
  // final lockedCols = {
  //   "coid*",
  //   "errorremarks",
  // };
  //
  // final secondaryCols = {
  //   "scheduleddate2",
  //   "scheduleddate3",
  //   "quantity2",
  //   "quantity3",
  // };
  //
  // final qtyCols = {
  //   "quantity2",
  //   "quantity3",
  // };

  @override
  DataGridRowAdapter? buildRow(DataGridRow row) {
    final rowIndex = effectiveRows.indexOf(row); // compute ONCE

    return DataGridRowAdapter(
      color: Colors.transparent,
      cells: row.getCells().map<Widget>((cell) {
        print(
          "CELL VALUE RUNTYPE -${cell.columnName} ${cell.value.runtimeType}",
        );
        if (cell.value is! String) return cell.value;
        final mapItem = dataMapList[rowIndex];
        return Container(child: _buildDefaultCell(cell, mapItem));
      }).toList(),
    );
  }

  Widget _buildDefaultCell(DataGridCell cell, mapItem) {
    final value = cell.value.toString();
    final col = cell.columnName;

    return value.isEmpty
        ? Stack(
            children: [
              hintText("Tap to Enter"),
              col.contains("popup")
                  ? InkWell(
                      onTap: () {
                        if (col == AddActivityTableFields.col1) {
                          onItemPopup1Tap(dataMapList.indexOf(mapItem));
                        } else if (col == AddActivityTableFields.col2) {
                          onItemPopup2Tap(dataMapList.indexOf(mapItem));
                        } else if (col == AddActivityTableFields.colL5) {
                          onItemPopup3Tap(dataMapList.indexOf(mapItem));
                        }
                      },
                      child: rowText(value, col, col.contains("*"), mapItem),
                    )
                  : rowText(value, col, col.contains("*"), mapItem),
            ],
          )
        : col.contains("popup")
        ? InkWell(
            onTap: () {
              if (col == AddActivityTableFields.col1) {
                onItemPopup1Tap(dataMapList.indexOf(mapItem));
              } else if (col == AddActivityTableFields.col2) {
                onItemPopup2Tap(dataMapList.indexOf(mapItem));
              } else if (col == AddActivityTableFields.colL5) {
                onItemPopup3Tap(dataMapList.indexOf(mapItem));
              }
            },
            child: rowText(value, col, col.contains("*"), mapItem),
          )
        : rowText(value, col, col.contains("*"), mapItem);
  }

  Align hintText(String hint) {
    return Align(
      alignment: Alignment.center,
      child: Text(
        hint,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppUtils.lightThemeTextColor(context),
        ),
      ),
    );
  }

  // customDialog(VoidCallback callback, String text) async {
  //   return await showDialog(
  //     context: context,
  //     builder: (ctx) => CustomAlertDialog(
  //       title: '🚨 Confirm Removal',
  //       isTitleUnderline: true,
  //       message: "Are you sure you want to remove $text",
  //       onPostivePressed: () {
  //         callback();
  //         ctx.pop(true);
  //       },
  //       positiveBtnText: 'Delete',
  //       negativeBtnText: 'Cancel',
  //     ),
  //   );
  // }

  void updateDataGridSource() {
    notifyListeners();
  }

  Widget actionButtons(Map<String, dynamic> model, int index) {
    // print("actionButtons - ${model[index]}");
    // print("actionButton - index - $index");
    // print("dataMapList.length - ${dataMapList.length}");
    return dataMapList.length == 1
        ? addRowButton(model, index, showDelete: false)
        : index == dataMapList.length - 1
        ? addRowButton(model, index)
        : actionButtonInkWell(
            onTap: () => removeItem(dataMapList.indexOf(model)),
            icon: CupertinoIcons.delete,
            iconColor: Colors.red,
          );
  }

  Widget addRowButton(
    Map<String, dynamic> model,
    int index, {
    bool showDelete = true,
  }) {
    // print("modelss - $model");
    return //dataMapList.length > 1
    SizedBox(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: actionButtonInkWell(
              onTap: () async {
                bool isFine = isRowFine(model);
                if (isFine) {
                  onAddTap();
                } else {
                  final pro = await showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text('❗️ Error Found'),
                      content: Text("Please clear the errors to add new Order"),
                      actions: [
                        // TextButton(
                        //   onPressed: () => ctx.pop(false),
                        //   child: Text('Cancel'),
                        // ),
                        TextButton(
                          onPressed: () => ctx.pop(true),
                          child: Text('Ok'),
                        ),
                      ],
                    ),
                  );
                }
              },
              icon: CupertinoIcons.add,
              iconColor: AppColors.primary,
            ),
          ),
          if (showDelete)
            Expanded(
              child: actionButtonInkWell(
                onTap: () => removeItem(dataMapList.indexOf(model)),
                icon: CupertinoIcons.delete,
                iconColor: Colors.red,
              ),
            ),
        ],
      ),
    );
    //: addButton(model);
  }

  Widget actionButtonInkWell({
    required VoidCallback onTap,
    required IconData icon,
    required Color iconColor,
  }) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        alignment: Alignment.center,
        // height: double.infinity,
        // width: double.infinity,
        child: Icon(icon, color: iconColor, size: 15),
      ),
    );
  }

  bool isRowFine(Map<String, dynamic> mapItem) =>
      mapItem[AddActivityTableFields.col1] != "" &&
      mapItem[AddActivityTableFields.col2] != "" &&
      mapItem[AddActivityTableFields.colQ3] != "" &&
      // mapItem[AddActivityTableFields.colU4] != "" &&
      mapItem[AddActivityTableFields.colL5] !=
          "" //&&
  // mapItem[AddActivityTableFields.col1] != ""
  ;

  void updateData(List<Map<String, dynamic>> lists) {
    // print("dataGridCell --- ${lists}");

    dataMapList = lists;
    _rowLists = lists.map<DataGridRow>((e) {
      return DataGridRow(
        cells: List.generate(columnDefs.length, (index) {
          print(
            "columnName - ${columnDefs[index]["name"]} -- ${e[columnDefs[index]["name"]]}",
          );
          return columnDefs[index]["name"] != AddActivityTableFields.actions
              ? DataGridCell<String>(
                  columnName: columnDefs[index]["name"],
                  value: e[columnDefs[index]["name"]].toString(),
                )
              : DataGridCell<Widget>(
                  columnName: columnDefs[index]["name"],
                  value: actionButtons(e, dataMapList.indexOf(e)),
                );
        }),
      );
    }).toList();

    // _models[rows.indexOf(e)].errorRemarksController.text =]
    // TableUtils.hasCellError(colName: '', text: '', model: null);

    notifyListeners();
  }

  Widget rowText(
    String text,
    String colName,
    bool isValidationMandatory,
    Map<String, dynamic> model, {
    bool needHint = false,
  }) {
    (bool, String) data = (false, "");
    // if(tableFrom!= "Create") {
    data = TableUtils().hasCellError(
      colName: colName,
      isEdit: isEDIT,
      text: text,
      model: model,
    );
    // }

    final rowIndex = dataMapList.indexOf(model);

    final hasError = data.$1 ?? "";
    final errorMsg = data.$2 ?? "";

    return Container(
      alignment: Alignment.center,
      // decoration: BoxDecoration(
      //   // color: AppUtils.currentThemeColor(context),
      // ),
      child: Padding(
        padding: const EdgeInsets.all(5.0),
        child: errorMsg.isEmpty
            ? Text(
                text,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  Align(
                    alignment: Alignment.center,
                    child: Text(
                      text,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Tooltip(
                      message: errorMsg,
                      child: Icon(
                        CupertinoIcons.info,
                        size: 10,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  @override
  Widget? buildEditWidget(
    DataGridRow dataGridRow,
    RowColumnIndex rowColumnIndex,
    GridColumn column,
    CellSubmit submitCell,
  ) {
    // Text going to display on editable widget
    final String displayText =
        dataGridRow
            .getCells()
            .firstWhereOrNull(
              (DataGridCell dataGridCell) =>
                  dataGridCell.columnName == column.columnName,
            )
            ?.value
            ?.toString() ??
        '';
    final oldCellValue = dataGridRow
        .getCells()[rowColumnIndex.columnIndex]
        .value;
    // The new cell value must be reset.
    // To avoid committing the [DataGridCell] value that was previously edited
    // into the current non-modified [DataGridCell].
    newCellValue = null;

    // print("dataGridRow - ${dataGridRow.getCells()[rowColumnIndex.columnIndex]}");

    final bool isNumericType = [
      AddActivityTableFields.colQ3,
      AddActivityTableFields.colU4,
    ].contains(column.columnName);

    return Container(
      padding: const EdgeInsets.all(1.0),
      alignment: Alignment.center,
      // color: AppUtils.currentThemeColor(context),
      //isNumericType ? Alignment.centerRight : Alignment.centerLeft,
      child: TextField(
        autofocus: true,
        controller: editingController..text = displayText,
        maxLines: 2,
        // maxLength: column.columnName == AddActivityTableFields.col2?40:null,
        style: Theme.of(context).textTheme.bodySmall,
        textAlign: TextAlign.center,
        //isNumericType ? TextAlign.right : TextAlign.left,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.fromLTRB(0, 0, 0, 16.0),
          border: InputBorder.none,
        ),
        keyboardType: isNumericType ? TextInputType.number : TextInputType.text,
        inputFormatters: [
          if (isNumericType) FilteringTextInputFormatter.digitsOnly,
        ],
        onChanged: (String value) {
          newCellValue = value;
        },
        onSubmitted: (String value) {
          submitCell();
        },
      ),
    );
  }

  dynamic newCellValue;

  // 'quantity1*',
  // 'quantity2',
  // 'quantity3',
  /// Helps to control the editable text in the [TextField] widget.
  TextEditingController editingController = TextEditingController();

  @override
  Future<void> onCellSubmit(
    DataGridRow dataGridRow,
    RowColumnIndex rowColumnIndex,
    GridColumn column,
  ) async {
    final dynamic oldValue =
        dataGridRow
            .getCells()
            .firstWhereOrNull(
              (DataGridCell dataGridCell) =>
                  dataGridCell.columnName == column.columnName,
            )
            ?.value ??
        '';
    final int dataRowIndex = rows.indexOf(dataGridRow);

    if (newCellValue == null || oldValue == newCellValue) {
      return;
    }
    final rowIndex = rows.indexOf(dataGridRow);
    Map<String, dynamic> mapItem = dataMapList[rowIndex];

    // if (column.columnName == AddActivityTableFields.popupOne) {
    //   rows[dataRowIndex]
    //       .getCells()[rowColumnIndex.columnIndex] = DataGridCell<String>(
    //     columnName: AddActivityTableFields.popupOne,
    //     value: newCellValue.toString(),
    //   );
    //   mapItem[AddActivityTableFields.popupOne] = newCellValue.toString();
    //
    //   updateAfterPopup(mapItem, dataRowIndex);
    // } else if (column.columnName == AddActivityTableFields.popupTwo) {
    //   rows[dataRowIndex]
    //       .getCells()[rowColumnIndex.columnIndex] = DataGridCell<String>(
    //     columnName: AddActivityTableFields.popupTwo,
    //     value: newCellValue.toString(),
    //   );
    //   mapItem[AddActivityTableFields.popupTwo] = newCellValue.toString();
    //   updateAfterPopup(mapItem, dataRowIndex);
    // } else if (column.columnName == AddActivityTableFields.popupThree) {
    //   rows[dataRowIndex]
    //       .getCells()[rowColumnIndex.columnIndex] = DataGridCell<String>(
    //     columnName: AddActivityTableFields.popupThree,
    //     value: newCellValue.toString(),
    //   );
    //   mapItem[AddActivityTableFields.popupThree] = newCellValue.toString();
    //   updateAfterPopup(mapItem, dataRowIndex);
    // } else
    if (column.columnName == AddActivityTableFields.colQ3) {
      rows[dataRowIndex]
          .getCells()[rowColumnIndex.columnIndex] = DataGridCell<String>(
        columnName: AddActivityTableFields.colQ3,
        value: newCellValue.toString(),
      );
      mapItem[AddActivityTableFields.colQ3] = newCellValue.toString();
      updateAfterPopup(mapItem, dataRowIndex);
    } else if (column.columnName == AddActivityTableFields.colU4) {
      rows[dataRowIndex]
          .getCells()[rowColumnIndex.columnIndex] = DataGridCell<String>(
        columnName: AddActivityTableFields.colU4,
        value: newCellValue.toString(),
      );
      mapItem[AddActivityTableFields.colU4] = newCellValue.toString();
      updateAfterPopup(mapItem, dataRowIndex);
    }
    notifyListeners();
  }
}
