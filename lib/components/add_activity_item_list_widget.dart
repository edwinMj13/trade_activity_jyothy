import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trade_activity/components/custom_textform_field_widget.dart';
import 'package:trade_activity/res/app_colors.dart';
import 'package:trade_activity/res/app_dimensions.dart';
import 'package:trade_activity/res/app_theme.dart';
import 'package:trade_activity/utils/app_utils.dart';

import '../utils/table_utils.dart';
import 'custom_default_button.dart';

class AddActivityItemListWidget extends StatelessWidget {
  AddActivityItemListWidget({
    super.key,
    required this.removeItem,
    required this.onItemPopup1Tap,
    required this.onItemPopup2Tap,
    required this.onItemPopup3Tap,
    required this.onSpecificationTap,
    required this.onArtWorkTap,
    required this.onBrandsTap,
    required this.onAddTap,
    required this.columnDefs,
    required this.list,
    required this.updateAfterPopup,
    required this.activityType,
  });

  Function(int) removeItem;
  Function(int) onItemPopup1Tap;
  Function(int) onItemPopup2Tap;
  Function(int) onItemPopup3Tap;
  Function(int) onSpecificationTap;
  Function(int) onArtWorkTap;
  Function(int) onBrandsTap;
  VoidCallback onAddTap;
  String activityType;
  List<Map<String, dynamic>> columnDefs;
  List<Map<String, dynamic>> list;
  Function(Map<String, dynamic>, int) updateAfterPopup;

  @override
  Widget build(BuildContext context) {
    print("LISST - $list");
    final kTheme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    return AppDimensions.isWebSize(context) ||
            AppDimensions.isTabletSize(context)
        ? LayoutBuilder(
            builder: (context, constraints) {
              // double itemWidth = (constraints.maxWidth - 20) / 3; // 2 items + spacing
              int columns = constraints.maxWidth > 900 ? 3 : 2;
              double itemWidth =
                  (constraints.maxWidth - (columns - 1) * 10) / columns;
              return Wrap(
                alignment: WrapAlignment.start, // 👈 important
                spacing: 10,
                runSpacing: 10,
                children: List.generate(list.length, (index) {
                  final item = list[index];

                  return SizedBox(
                    width: itemWidth,
                    child: buildCard(context, kTheme, item, index, size),
                  );
                }),
              );
            },
          )
        : ListView.builder(
            itemCount: list.length,
            shrinkWrap: true,
            scrollDirection: Axis.vertical,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              final item = list[index];
              return buildCard(context, kTheme, item, index, size);
            },
          );
  }

  Widget buildCard(
    BuildContext context,
    ThemeData kTheme,
    Map<String, dynamic> model,
    int index,
    Size size,
  ) {
    print("MODEL - $model");
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      surfaceTintColor: kTheme.colorScheme.surface,
      elevation: 2,
      child: Container(
        margin: EdgeInsets.all(5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: kTheme.colorScheme.secondary,
          gradient: LinearGradient(
            colors: [
              kTheme.colorScheme.primary.withAlpha(30),
              kTheme.colorScheme.primary.withAlpha(10),
            ],
            begin: AlignmentGeometry.topCenter,
            end: AlignmentGeometry.bottomCenter,
            stops: [0.3, 0.9],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              margin: const EdgeInsets.all(10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              surfaceTintColor: kTheme.colorScheme.surface,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10.0,
                  vertical: 10,
                ),
                child: Column(
                  // spacing: 5,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ...List.generate(columnDefs.length, (defIndex) {
                      final names = columnDefs[defIndex]["name"];
                      print("names -- $names-- ");

                      final labelTitle = columnDefs[defIndex]["label"];
                      if (labelTitle == "Actions") return SizedBox();
                      return Column(
                        children: [
                          _cardField(
                            model,
                            names,
                            columnDefs[defIndex]["icon"],
                            labelTitle,
                            // "Activity",
                            model[names] ?? "",
                            () {
                              if (names == AddActivityTableFields.col1) {
                                onItemPopup1Tap(list.indexOf(model));
                              } else if (names == AddActivityTableFields.col2) {
                                onItemPopup2Tap(list.indexOf(model));
                              } else if (names ==
                                  AddActivityTableFields.colL5) {
                                onItemPopup3Tap(list.indexOf(model));
                              } else if (names ==
                                  AddActivityTableFields.colBr6) {
                                onBrandsTap(list.indexOf(model));
                              } else if (names ==
                                  AddActivityTableFields.colSp7) {
                                onSpecificationTap(list.indexOf(model));
                              } else if (names ==
                                  AddActivityTableFields.colAW8) {
                                onArtWorkTap(list.indexOf(model));
                              }
                            },
                            context,
                            kTheme,
                            size,
                            defIndex,
                            index,
                          ),
                          if (defIndex != columnDefs.length - 2)
                            Container(
                              height: 1,
                              color: kTheme.colorScheme.inverseSurface
                                  .withAlpha(20),
                            ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),

            /// ART WORK EXPANSION UI
            // if (model[AddActivityTableFields.colAW8] == "Yes" &&)
            //   Padding(
            //     padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5),
            //     child: Card(
            //       color: kTheme.colorScheme.surface,
            //       shape: RoundedRectangleBorder(
            //         borderRadius: BorderRadius.circular(10),
            //       ),
            //       child: Padding(
            //         padding: const EdgeInsets.all(12.0),
            //         child: Column(
            //           crossAxisAlignment: CrossAxisAlignment.stretch,
            //           children: [
            //             Text(
            //               "Art Work Brands",
            //               style: kTheme.textTheme.titleSmall?.copyWith(
            //                 color: kTheme.primaryColor,
            //                 fontWeight: FontWeight.bold,
            //               ),
            //             ),
            //             const SizedBox(height: 8),
            //             Wrap(
            //               spacing: 8,
            //               runSpacing: 8,
            //               children: (model[AddActivityTableFields.artWorkBrands] as List).map((brand) {
            //                 return Container(
            //                   padding: const EdgeInsets.symmetric(
            //                     horizontal: 10,
            //                     vertical: 5,
            //                   ),
            //                   decoration: BoxDecoration(
            //                     color: kTheme.colorScheme.primary.withAlpha(20),
            //                     borderRadius: BorderRadius.circular(20),
            //                     border: Border.all(
            //                       color: kTheme.colorScheme.primary.withAlpha(50),
            //                     ),
            //                   ),
            //                   child: Text(
            //                     brand.toString(),
            //                     style: kTheme.textTheme.bodySmall?.copyWith(
            //                       color: kTheme.colorScheme.primary,
            //                     ),
            //                   ),
            //                 );
            //               }).toList(),
            //             ),
            //           ],
            //         ),
            //       ),
            //     ),
            //   ),

            /// ACTION BUTTONS
            if (list.length - 1 != 0)
              actionButtons(kTheme, model, context, index),
          ],
        ),
      ),
    );
  }

  Padding actionButtons(
    ThemeData kTheme,
    Map<String, dynamic> model,
    BuildContext context,
    int index,
  ) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: 10,
        children: [
          // if (list.length - 1 == index)
          //   Expanded(
          //     child: CustomDefaultButton(
          //       text: "Add",
          //       borderColor: kTheme.colorScheme.primary,
          //       backgroundColor: kTheme.colorScheme.primary.withAlpha(50),
          //       textStyle: kTheme.textTheme.bodySmall?.copyWith(
          //         color: kTheme.colorScheme.primary,
          //       ),
          //       calBack: () async {
          //         bool isFine = isRowFine(model);
          //         if (isFine) {
          //           onAddTap();
          //         } else {
          //           final pro = await showDialog(
          //             context: context,
          //             builder: (ctx) => AlertDialog(
          //               title: Text('❗️ Error Found'),
          //               content: Text(
          //                 "Please clear the errors to add new Order",
          //               ),
          //               actions: [
          //                 // TextButton(
          //                 //   onPressed: () => ctx.pop(false),
          //                 //   child: Text('Cancel'),
          //                 // ),
          //                 TextButton(
          //                   onPressed: () => ctx.pop(true),
          //                   child: Text('Ok'),
          //                 ),
          //               ],
          //             ),
          //           );
          //         }
          //       },
          //     ),
          //   ),
          // if (list.length - 1 != 0)
          Expanded(
            child: CustomDefaultButton(
              text: "Delete",
              borderColor: kTheme.colorScheme.error,
              backgroundColor: kTheme.colorScheme.error.withAlpha(50),
              textStyle: kTheme.textTheme.bodySmall?.copyWith(
                color: kTheme.colorScheme.error,
              ),
              calBack: () async {
                final pro = await showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(
                      '❗ Alert',
                      style: kTheme.textTheme.titleMedium?.copyWith(
                        color: kTheme.colorScheme.error,
                      ),
                    ),
                    content: Text("Do you want to delete this Item"),
                    actions: [
                      // TextButton(
                      //   onPressed: () => ctx.pop(false),
                      //   child: Text('Cancel'),
                      // ),
                      TextButton(
                        onPressed: () {
                          removeItem(index);
                          ctx.pop(true);
                        },
                        child: Text('Yes'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          // Expanded(
          //   child: InkWell(
          //     onTap: () => onAddTap(),
          //     child: Container(
          //       padding: EdgeInsets.all(10),
          //       decoration: BoxDecoration(
          //         color: kTheme.colorScheme.primary.withAlpha(40),
          //         borderRadius: BorderRadius.only(
          //           bottomLeft: Radius.circular(10),
          //         ),
          //       ),
          //       child: Center(child: Row(
          //         mainAxisAlignment: MainAxisAlignment.center,
          //         spacing: 5,
          //         children: [
          //           Icon(CupertinoIcons.add,size: 15,color: kTheme.primaryColor),
          //           Text("Add",style: kTheme.textTheme.bodyMedium?.copyWith(color: kTheme.primaryColor),),
          //         ],
          //       )),
          //
          //       // text: "Add",
          //       // borderColor: kTheme.primaryColor,
          //       // backgroundColor: kTheme.primaryColor.withAlpha(50),
          //       // textStyle: kTheme.textTheme.bodySmall?.copyWith(color: AppColors.primary),
          //       // calBack:  () => onAddTap(),
          //     ),
          //   ),
          // ),
          // Expanded(
          //   child: InkWell(
          //     onTap: () => removeItem(index),
          //     child: Container(
          //       padding: EdgeInsets.all(10),
          //       decoration: BoxDecoration(
          //         color: Theme.of(
          //           context,
          //         ).colorScheme.error.withAlpha(40),
          //         borderRadius: BorderRadius.only(
          //           bottomRight: Radius.circular(10),
          //         ),
          //       ),
          //       child: Center(child: Row(
          //         mainAxisAlignment: MainAxisAlignment.center,
          //         spacing: 5,
          //         children: [
          //           Icon(CupertinoIcons.delete,size: 15,color: kTheme.colorScheme.error),
          //           Text("Delete",style: kTheme.textTheme.bodyMedium?.copyWith(color: kTheme.colorScheme.error)),
          //         ],
          //       )),
          //     ),
          //   ),
          // ),
        ],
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

  Widget _cardField(
    Map<String, dynamic> model,
    String names,
    IconData icon,
    String labelTitle,
    dynamic value,
    VoidCallback onTap,
    BuildContext context,
    ThemeData kTheme,
    Size size,
    int defIndex,
    int index,
  ) {
    final textController = TextEditingController();
    return InkWell(
      onTap: () async {
        final hasPopup = names.contains("popup");
        final isItem = activityType == "item";
        final hasUom = names.contains("uom");

        print(names);
        print(!isItem && names.contains("quant"));
        print("${!isItem} -- ${names.contains("quant")}");

        if (hasPopup) {
          if (names == AddActivityTableFields.col2 &&
              activityType.toLowerCase() == "service") {
            // Fall through to enterValuespopup
          } else {
            onTap();
            return;
          }
        }

        if (isItem && hasUom) {
          return;
        }

        await enterValuespopup(
          context,
          labelTitle,
          textController,
          value,
          names,
          model,
          index,
          kTheme,
        );
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 7),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 5,
          children: [
            SizedBox(
              // width: size.width * 0.2,
              child: Row(
                spacing: 10,
                children: [
                  Icon(
                    icon,
                    size: 18,
                    color: Colors.accents[defIndex].withAlpha(200),
                  ),
                  Text(
                    labelTitle,
                    style: kTheme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Row(
                spacing: 10,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: Text(
                      (value == null ||
                              value.toString().isEmpty ||
                              value.toString() == "0" ||
                              value.toString() == "0.0")
                          ? "Tap to enter"
                          : value.toString(),
                      style: kTheme.textTheme.bodySmall,
                      maxLines: 3,
                      textAlign: TextAlign.end,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 15,
                    color: kTheme.colorScheme.inverseSurface,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<dynamic> enterValuespopup(
    BuildContext context,
    String labelTitle,
    TextEditingController textController,
    dynamic value,
    String names,
    Map<String, dynamic> model,
    int index,
    ThemeData kTheme,
  ) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        // title: Text(labelTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextFormFieldWidget(
              label: "Select $labelTitle",
              controller: textController..text = value,
              showRupeeSign: false,
              showCommas: false,
              keyboardType: names.contains("quant")
                  ? TextInputType.number
                  : TextInputType.text,
              maxLength: names == AddActivityTableFields.col2 ? 40 : null,
              controllerListener: (val) {},
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    if (names == AddActivityTableFields.colQ3) {
                      model[AddActivityTableFields.colQ3] = textController.text;
                      updateAfterPopup(model, index);
                      ctx.pop(true);
                    } else if (names == AddActivityTableFields.colU4) {
                      model[AddActivityTableFields.colU4] = textController.text
                          .toString();
                      updateAfterPopup(model, index);
                      ctx.pop(true);
                    } else if (names == AddActivityTableFields.col2) {
                      model[AddActivityTableFields.col2] = textController.text;
                      updateAfterPopup(model, index);
                      ctx.pop(true);
                    }
                  },
                  child: Text(
                    'Ok',
                    style: kTheme.textTheme.titleMedium?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        // contentPadding: EdgeInsets.all(15),
        // actions: [
        //   // TextButton(
        //   //   onPressed: () => ctx.pop(false),
        //   //   child: Text('Cancel'),
        //   // ),
        //   TextButton(
        //     onPressed: () => ctx.pop(true),
        //     style: TextButton.styleFrom(
        //       padding: EdgeInsets.zero,
        //     ),
        //     // highlightColor: kTheme.primaryColor.withAlpha(100),
        //     // borderRadius: BorderRadius.circular(10),
        //     child: Padding(
        //       padding: EdgeInsets.symmetric(
        //         vertical: 10.0,
        //         horizontal: 15,
        //       ),
        //       child: Text(
        //         'Ok',
        //         style: kTheme.textTheme.titleMedium?.copyWith(
        //           color: AppColors.primary,
        //         ),
        //       ),
        //     ),
        //   ),
        // ],
      ),
    );
  }
}
