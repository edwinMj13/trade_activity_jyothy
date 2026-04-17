import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trade_activity/model/popup_response.dart';
import 'package:trade_activity/res/app_colors.dart';
import 'package:trade_activity/utils/app_utils.dart';
import 'package:trade_activity/viewModel/common_viewModel.dart';

import '../model/sales_popup_response.dart';

class SimpleDropdownWidget extends StatefulWidget {
  SimpleDropdownWidget({
    super.key,
    required this.list,
    required this.label,
    required this.selectedValue,
    required this.onSelected,
    this.minMaxHeight = (60, 35),
    this.labelStyle,
    this.valueStyle,
  });

  List<PopupDataList> list;
  String label;
  String selectedValue;
  Function(int) onSelected;
  (double, double) minMaxHeight;
  TextStyle? labelStyle;
  TextStyle? valueStyle;

  @override
  State<SimpleDropdownWidget> createState() => _SimpleDropdownWidgetState();
}

class _SimpleDropdownWidgetState extends State<SimpleDropdownWidget> {
  @override
  void didChangeDependencies() {
    widget.labelStyle =
        widget.labelStyle ?? Theme.of(context).textTheme.labelSmall;
    widget.valueStyle =
        widget.valueStyle ?? Theme.of(context).textTheme.bodyMedium;

    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Select ${widget.label}", style: widget.labelStyle),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            border: AppUtils.buildOutlinedBorder(context),
          ),
          constraints: BoxConstraints(
            maxHeight: widget.minMaxHeight.$1,
            minHeight: widget.minMaxHeight.$2,
          ),
          child: PopupMenuButton<int>(
            padding: EdgeInsetsGeometry.zero,
            tooltip: widget.label,
            itemBuilder: (ctx) {
              return List.generate(widget.list.length, (index) {
                return PopupMenuItem(
                  value: widget.list[index].dropDownId?.toInt() ?? 1,
                  child: Text(
                    widget.list[index].dropDownValue ?? "",
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12),
                  ),
                );
              });
            },
            constraints: BoxConstraints(
              maxHeight: 160,
              // minHeight: ,
            ),
            initialValue: widget.selectedValue == "Select"
                ? 0
                : widget.list
                          .singleWhere(
                            (elem) => elem.dropDownValue == widget.selectedValue,
                          )
                          .dropDownId
                          ?.toInt() ??
                      0,
            onSelected: (val) {
              widget.onSelected(val);
            },
            child: Padding(
              padding: const EdgeInsets.all(5.0),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      widget.selectedValue,
                      overflow: TextOverflow.ellipsis,
                      style: widget.valueStyle,
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }


}
