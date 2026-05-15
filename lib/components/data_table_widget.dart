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
import 'custom_textform_field_widget.dart';

class DataTableWidget extends StatefulWidget {
  DataTableWidget({
    super.key,
    required this.orderItemModels,
    required this.removeItem,
    required this.editItem,
    required this.onItemPopup1Tap,
    required this.onItemPopup2Tap,
    required this.onItemPopup3Tap,
    required this.onSpecificationTap,
    required this.onArtWorkTap,
    required this.onBrandsTap,
    required this.updateAfterPopup,
    required this.columnDefs,
    required this.tableFrom,
    required this.onAddTap,
    this.activityType = "",
    this.isEDIT = false,
  });

  List<Map<String, dynamic>> orderItemModels;
  Function(int) removeItem;
  Function(int) editItem;
  Function(int) onItemPopup1Tap;
  Function(int) onItemPopup2Tap;
  Function(int) onItemPopup3Tap;
  Function(int) onSpecificationTap;
  Function(int) onArtWorkTap;
  Function(int) onBrandsTap;
  Function onAddTap;
  Function(Map<String, dynamic>, int) updateAfterPopup;
  final List<Map<String, dynamic>> columnDefs;
  bool isEDIT;
  String tableFrom;
  String activityType;

  @override
  State<DataTableWidget> createState() => _DataTableWidgetState();
}

class _DataTableWidgetState extends State<DataTableWidget> {
  late EmployeeDataSource employeeDataSource;
  DataGridController dataGridController = DataGridController();

  @override
  void initState() {
    super.initState();
    employeeDataSource = EmployeeDataSource(
      lists: widget.orderItemModels,
      context: context,
      tableFrom: widget.tableFrom,
      columnDefs: widget.columnDefs,
      isEDIT: widget.isEDIT,
      editItem: (index) => widget.editItem(index),
      removeItem: (index) => widget.removeItem(index),
      onItemPopup1Tap: (index) => widget.onItemPopup1Tap(index),
      onItemPopup2Tap: (index) => widget.onItemPopup2Tap(index),
      onItemPopup3Tap: (index) => widget.onItemPopup3Tap(index),
      onBrandsTap: (index) => widget.onBrandsTap(index),
      onSpecificationTap: (index) => widget.onSpecificationTap(index),
      onArtWorkTap: (index) => widget.onArtWorkTap(index),
      onAddTap: () => widget.onAddTap(),
      activityType: widget.activityType,
      updateAfterPopup: (map, index) => widget.updateAfterPopup(map, index),
    );
  }

  @override
  void didUpdateWidget(covariant DataTableWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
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
        allowEditing: false,
        editingGestureType: EditingGestureType.tap,
        selectionMode: SelectionMode.single,
        navigationMode: GridNavigationMode.cell,
        headerGridLinesVisibility: GridLinesVisibility.both,
        onCellTap: (details) {
          if (details.rowColumnIndex.rowIndex <= 0) return;
          final rowIndex = details.rowColumnIndex.rowIndex - 1;
          final columnName = details.column.columnName;
          final mapItem = widget.orderItemModels[rowIndex];

          if (columnName == AddActivityTableFields.colQ3 ||
              columnName == AddActivityTableFields.colU4 ||
              (columnName == AddActivityTableFields.col2 &&
                  widget.activityType.toLowerCase() == "service")) {
            employeeDataSource.enterValuespopup(
              columnName,
              mapItem,
              rowIndex,
            );
          } else {
            employeeDataSource.popupTaps(columnName, mapItem);
          }
        },
        columns: gridColumns(),
        footerFrozenColumnsCount: 1,
        gridLinesVisibility: GridLinesVisibility.both,
        onQueryRowHeight: (details) {
          final intrinsicHeight =
              details.getIntrinsicRowHeight(details.rowIndex) / 1.5;
          return intrinsicHeight < 50 ? 50 : intrinsicHeight;
        },
      ),
    );
  }

  List<GridColumn> gridColumns() => widget.columnDefs.map((col) {
    return GridColumn(
      columnName: col['name'] ?? "",
      columnWidthMode: ColumnWidthMode.fitByColumnName,
      label: Container(
        padding: const EdgeInsets.symmetric(horizontal: 1),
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
    required this.onItemPopup3Tap,
    required this.updateAfterPopup,
    required this.onBrandsTap,
    required this.onSpecificationTap,
    required this.onArtWorkTap,
    required this.columnDefs,
    required this.isEDIT,
    required this.tableFrom,
    required this.onAddTap,
    required this.activityType,
  }) {
    updateData(lists);
  }

  final List<Map<String, dynamic>> columnDefs;
  List<Map<String, dynamic>> dataMapList = [];
  List<Map<String, dynamic>> lists;
  bool isEDIT;
  String tableFrom;
  Function(int) onSpecificationTap;
  Function(int) onArtWorkTap;
  Function(int) onBrandsTap;
  String activityType;

  final BuildContext context;
  final Function(int) removeItem;
  final Function(int) editItem;
  Function(int) onItemPopup1Tap;
  Function(int) onItemPopup2Tap;
  Function onAddTap;
  Function(int) onItemPopup3Tap;
  Function(Map<String, dynamic>, int) updateAfterPopup;

  List<DataGridRow> _rowLists = [];

  @override
  List<DataGridRow> get rows => _rowLists;

  @override
  DataGridRowAdapter? buildRow(DataGridRow row) {
    final rowIndex = effectiveRows.indexOf(row);
    return DataGridRowAdapter(
      color: Colors.transparent,
      cells: row.getCells().map<Widget>((cell) {
        if (cell.value is! String) return cell.value;
        final mapItem = dataMapList[rowIndex];
        return _buildDefaultCell(cell, mapItem);
      }).toList(),
    );
  }

  Widget _buildDefaultCell(DataGridCell cell, Map<String, dynamic> mapItem) {
    final value = cell.value.toString();
    final colName = cell.columnName;

    IconData? icon;
    final def = columnDefs.firstWhereOrNull((d) => d['name'] == colName);
    if (def != null) icon = def['icon'];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      alignment: Alignment.center,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: AppColors.primary.withOpacity(0.6)),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: (value.isEmpty || value == "null" || value == "0" || value == "0.0")
                ? Text(
                    "Tap to Enter",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                  )
                : Text(
                    value,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
          ),
        ],
      ),
    );
  }

  void popupTaps(String col, Map<String, dynamic> mapItem) {
    final index = dataMapList.indexOf(mapItem);
    if (col == AddActivityTableFields.col1) {
      onItemPopup1Tap(index);
    } else if (col == AddActivityTableFields.col2) {
      if (activityType.toLowerCase() != "service") {
        onItemPopup2Tap(index);
      }
    } else if (col == AddActivityTableFields.colL5) {
      onItemPopup3Tap(index);
    } else if (col == AddActivityTableFields.colBr6) {
      onBrandsTap(index);
    } else if (col == AddActivityTableFields.colSp7) {
      onSpecificationTap(index);
    } else if (col == AddActivityTableFields.colAW8) {
      onArtWorkTap(index);
    }
  }

  Future<void> enterValuespopup(
    String colName,
    Map<String, dynamic> model,
    int index,
  ) async {
    final def = columnDefs.firstWhereOrNull((d) => d['name'] == colName);
    final labelTitle = def?['label'] ?? "Value";
    final textController = TextEditingController(text: model[colName]?.toString() == "0" ? "" : model[colName]?.toString());
    final kTheme = Theme.of(context);

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text("Enter $labelTitle"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextFormFieldWidget(
              label: "Select $labelTitle",
              controller: textController,
              showRupeeSign: false,
              showCommas: false,
              maxLength: (colName == AddActivityTableFields.col2 &&
                      activityType.toLowerCase() == "service")
                  ? 40
                  : null,
              keyboardType: colName == AddActivityTableFields.colQ3
                  ? TextInputType.number
                  : TextInputType.text,
              controllerListener: (val) {},
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () {
                    model[colName] = textController.text;
                    updateAfterPopup(model, index);
                    Navigator.pop(ctx);
                  },
                  child: const Text("OK"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget actionButtons(Map<String, dynamic> model, int index) {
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

  Widget addRowButton(Map<String, dynamic> model, int index, {bool showDelete = true}) {
    return SizedBox(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: actionButtonInkWell(
              onTap: () async {
                if (isRowFine(model)) {
                  onAddTap();
                } else {
                  await showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('❗️ Error Found'),
                      content: const Text("Please clear the errors to add new Order"),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Ok'),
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
  }

  Widget actionButtonInkWell({required VoidCallback onTap, required IconData icon, required Color iconColor}) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        alignment: Alignment.center,
        child: Icon(icon, color: iconColor, size: 15),
      ),
    );
  }

  bool isRowFine(Map<String, dynamic> mapItem) =>
      mapItem[AddActivityTableFields.col1] != "" &&
      mapItem[AddActivityTableFields.col2] != "" &&
      mapItem[AddActivityTableFields.colQ3] != "" &&
      mapItem[AddActivityTableFields.colL5] != "";

  void updateData(List<Map<String, dynamic>> lists) {
    dataMapList = lists;
    _rowLists = lists.map<DataGridRow>((e) {
      return DataGridRow(
        cells: List.generate(columnDefs.length, (index) {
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
    notifyListeners();
  }

  @override
  Future<void> onCellSubmit(DataGridRow dataGridRow, RowColumnIndex rowColumnIndex, GridColumn column) async {}
}
