// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:trade_activity/components/simple_dropdown_widget.dart';
// import 'package:trade_activity/viewModel/custom_list_add_item_widget_provider.dart';
//
// import '../data/remote/response/api_response.dart';
// import '../model/popup_response.dart';
// import '../viewModel/common_viewModel.dart';
// import 'custom_textform_field_widget.dart';
//
// class CustomListAddingWidget extends StatefulWidget {
//   CustomListAddingWidget({
//     super.key,
//     required this.addItem,
//     required this.removeItem,
//     // required this.isLastIndex,
//     required this.refresh,
//     required this.itemMapList,
//     required this.onItemNameSelected,
//     required this.onItem2Selected,
//     required this.onItem3Selected,
//     required this.itemNameList,
//     required this.item2List,
//     required this.item3List,
//     // required this.selectedItemNameData,
//     // required this.selectedItem2ValData,
//     // required this.selectedItem3ValData,
//   });
//
//   List<Map<String, dynamic>> itemMapList;
//   // bool isLastIndex;
//   Function(int) removeItem;
//   VoidCallback refresh;
//   Function(Map<String, dynamic>) addItem;
//   Function(int,Map<String, dynamic>) onItemNameSelected;
//   Function(int,Map<String, dynamic>) onItem2Selected;
//   Function(int,Map<String, dynamic>) onItem3Selected;
//   List<DataPopupList> itemNameList;
//   List<DataPopupList> item2List;
//   List<DataPopupList> item3List;
//   // Data? selectedItemNameData;
//   // Data? selectedItem2ValData;
//   // Data? selectedItem3ValData;
// // Data selectedItemNameData;
// // Data selectedItemNameData;
// // Data selectedItemNameData;
//   @override
//   State<CustomListAddingWidget> createState() => _CustomListAddingWidgetState();
// }
//
// class _CustomListAddingWidgetState extends State<CustomListAddingWidget> {
//   List<TextEditingController> itemQuantityController = [];
//
//   List<TextEditingController> itemPriceController = [];
//   DataPopupList? selectedItemNameData;
//   DataPopupList? selectedItem2ValData;
//   DataPopupList? selectedItem3ValData;
//   Map<String, dynamic> tempSendMap={};
//
//   @override
//   void initState() {
//     // TODO: implement initState
//
//     _syncControllers();
//     super.initState();
//   }
//
//   @override
//   void didUpdateWidget(covariant CustomListAddingWidget oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     _syncControllers();
//   }
//
//   void _syncControllers() {
//     while (itemQuantityController.length < widget.itemMapList.length) {
//       itemQuantityController.add(TextEditingController());
//       itemPriceController.add(TextEditingController());
//     }
//
//     while (itemQuantityController.length > widget.itemMapList.length) {
//       itemQuantityController.removeLast().dispose();
//       itemPriceController.removeLast().dispose();
//     }
//
//     for (int i = 0; i < widget.itemMapList.length; i++) {
//       itemQuantityController[i].text = widget.itemMapList[i]["itemQuantity"] ?? "";
//       itemPriceController[i].text = widget.itemMapList[i]["itemPrice"] ?? "";
//     }
//   }
//
//   bool isLastIndex(int index) {
//     print("widget.itemMapList.length -- ${widget.itemMapList.length}");
//     return index == widget.itemMapList.length - 1;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     // if(widget.itemMapList.length>1){
//     //   widget.itemMapList.removeLast();
//     //   widget.itemMapList.insert(widget.itemMapList.length-1, {
//     //     "itemName": null,
//     //     "item2": null,
//     //     "item3": null,
//     //     "itemQuantity": "",
//     //     "itemPrice": "",
//     //   },);
//     // }
//     return Consumer<CommonViewModel>(
//       builder: (context, viewModel, _) {
//         return ListView.builder(
//           itemBuilder: (context, index) {
//             print("isLastIndex - ${isLastIndex(index)}");
//
//             print("widget.itemMapList --- ${widget.itemMapList}");
//             return Card(
//               child: Padding(
//                 padding: const EdgeInsets.all(10.0),
//                 child: Column(
//                   spacing: 5,
//                   children: [
//                     SimpleDropdownWidget(
//                       list: widget.itemNameList,//commonViewModel.itemNamePopupResponse.data?.data ?? [],
//                       label: 'Item',
//                       minMaxHeight: (30, 20),
//                       labelStyle: Theme.of(context).textTheme.labelSmall,
//                       valueStyle: Theme.of(context).textTheme.bodySmall,
//                       selectedValue: widget.itemMapList[index]["itemName"] ?? "Select",
//                       onSelected: (val){
//                         // // selectedItemNameData= widget.itemNameList.singleWhere((element) => element.id == val);
//                         // tempSendMap ={"itemName":selectedItemNameData?.value,"item2":widget.itemMapList[index]["item2"],"item3":widget.itemMapList[index]["item3"],"itemQuantity":itemQuantityController[index].text,"itemPrice":itemPriceController[index].text};
//                         widget.onItemNameSelected(index,tempSendMap);
//                         },
//                     ),
//                     Row(
//                       spacing: 10,
//                       children: [
//                         Expanded(
//                           child: SimpleDropdownWidget(
//                             list: widget.item2List,//commonViewModel.item2PopupResponse.data?.data ?? [],
//                             minMaxHeight: (30, 20),
//                             label: 'Item2',
//                             labelStyle: Theme.of(context).textTheme.labelSmall,
//                             valueStyle: Theme.of(context).textTheme.bodySmall,
//                             selectedValue: widget.itemMapList[index]["item2"] ?? "Select",
//                             onSelected: (val) {
//                               // selectedItem2ValData = widget.item2List.singleWhere((element) => element.id == val);
//                               // tempSendMap ={"itemName":widget.itemMapList[index]["itemName"],"item2":selectedItem2ValData?.value,"item3":widget.itemMapList[index]["item3"],"itemQuantity":itemQuantityController[index].text,"itemPrice":itemPriceController[index].text};
//                               widget.onItemNameSelected(index,tempSendMap);
//                               },
//                           ),
//                         ),
//                         Expanded(
//                           child: SimpleDropdownWidget(
//                             list: widget.item3List,//commonViewModel.item3PopupResponse.data?.data ?? [],
//                             minMaxHeight: (30, 20),
//                             label: 'Item3',
//                             labelStyle: Theme.of(context).textTheme.labelSmall,
//                             valueStyle: Theme.of(context).textTheme.bodySmall,
//                             selectedValue: widget.itemMapList[index]["Item3"] ?? "Select",
//                             onSelected: (val) {
//                               // selectedItem3ValData = widget.item3List.singleWhere((element) => element.id == val);
//                               // tempSendMap ={"itemName":widget.itemMapList[index]["itemName"],"item2":widget.itemMapList[index]["item2"],"item3":selectedItem3ValData?.value,"itemQuantity":itemQuantityController[index].text,"itemPrice":itemPriceController[index].text};
//                               widget.onItemNameSelected(index,tempSendMap);
//                               },
//                           ),
//                         ),
//                       ],
//                     ),
//                     Row(
//                       spacing: 10,
//                       children: [
//                         Expanded(
//                           child: CustomTextFormFieldWidget(
//                             label: "Quantity",
//                             height: 30,
//                             controllerListener: (text){},
//                             keyboardType: TextInputType.number,
//                             controller: itemQuantityController[index],
//                             labelStyle: Theme.of(context).textTheme.labelSmall,
//                             valueStyle: Theme.of(context).textTheme.bodySmall,
//                           ),
//                         ),
//                         Expanded(
//                           child: CustomTextFormFieldWidget(
//                             label: "Item Price",
//                             controllerListener: (text){},
//                             controller: itemPriceController[index],
//                             height: 30,
//                             keyboardType: TextInputType.numberWithOptions(
//                               decimal: true,
//                             ),
//                             labelStyle: Theme.of(context).textTheme.labelSmall,
//                             valueStyle: Theme.of(context).textTheme.bodySmall,
//                           ),
//                         ),
//                         SizedBox(
//                           child: IconButton(
//                             onPressed: () {
//                               if (isLastIndex(index)) {
//                                 widget.addItem({
//                                   "itemName": widget.itemMapList[index]["itemName"],
//                                   //commonViewModel.itemNamePopup?.value??"",
//                                   "item2": widget.itemMapList[index]["item2"],
//                                   //commonViewModel.item2Popup?.value??"",
//                                   "item3": widget.itemMapList[index]["item3"],
//                                   //commonViewModel.item3Popup?.value??"",
//                                   "itemQuantity": itemQuantityController[index].text,
//                                   "itemPrice": itemPriceController[index].text,
//                                 });
//                               } else {
//                                 widget.removeItem(index);
//                               }
//                               widget.refresh();
//                             },
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Theme.of(context).colorScheme.primary,
//                             ),
//                             icon: Icon(
//                               isLastIndex(index) ? Icons.add : Icons.remove,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             );
//
//             //   CustomAddListItem(
//             //   itemMap: widget.itemMapList[index],
//             //   qtyController: itemQuantityController[index],
//             //   priceController: itemPriceController[index],
//             //   removeItem: (index) => widget.itemMapList.removeAt(index),
//             //   addItem: (map) {
//             //     widget.itemMapList.add(map);
//             //     _syncControllers();
//             //   },
//             //   index: index,
//             //   isLastIndex: isLastIndex(index),
//             //   refresh: () => viewModel.refreshCommonViewModel(),
//             //   // onItemNameSelected:(id)=>onItemNameSelected(id),
//             //   // onItem2Selected:(id)=>onItem2Selected(id),
//             //   // onItem3Selected:(id)=>onItem3Selected(id),
//             // );
//           },
//           itemCount: widget.itemMapList.length,
//         );
//       },
//     );
//   }
// }
//
