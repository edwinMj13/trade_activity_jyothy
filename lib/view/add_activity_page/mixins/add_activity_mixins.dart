// import 'package:flutter/material.dart';
//
// import '../../../components/custom_textform_field_widget.dart';
// import '../../../utils/app_utils.dart';
// import '../../../viewModel/common_viewModel.dart';
//
// mixin AddActivityMixins{
//   void itemSpecificationPopupClick(
//       BuildContext context,
//       Size size,
//       int index,
//       CommonViewModel viewModel,
//       VoidCallback onOk,
//       ThemeData kTheme,
//       ) {
//     final kTheme = Theme.of(context);
//     final specificationController = TextEditingController(
//       text: itemMapList[index][AddActivityTableFields.colSp7]?.toString() ?? "",
//     );
//     List<dynamic> attachedFiles = List.from(
//       itemMapList[index][AddActivityTableFields.speciAttachment] ?? [],
//     );
//     print("itemSpecificationPopupClick");
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (ctx) {
//         return StatefulBuilder(
//           builder: (context, setStateDialog) {
//             return AlertDialog(
//               contentPadding: const EdgeInsets.all(20),
//               // title: const Text("Specification"),
//               content: SizedBox(
//                 width: size.width * 0.8,
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     CustomTextFormFieldWidget(
//                       label: "Enter Specification",
//                       controller: specificationController,
//                       keyboardType: TextInputType.text,
//                       controllerListener: (text) {},
//                     ),
//                     const SizedBox(height: 15),
//                     TextButton.icon(
//                       onPressed: () async {
//                         final files = await AppUtils.pickFile();
//                         if (AppUtils.checkListTrueFalse(files)) {
//                           setStateDialog(() {
//                             attachedFiles.addAll(files);
//                           });
//                         }
//                       },
//                       style: TextButton.styleFrom(
//                         shape: RoundedRectangleBorder(
//                           side: BorderSide(
//                             width: 0.5,
//                             color: Theme.of(context).colorScheme.primary,
//                           ),
//                           borderRadius: BorderRadius.circular(5),
//                         ),
//                       ),
//                       icon: const Icon(Icons.attach_file),
//                       label: Text(
//                         "Attach Files",
//                         style: Theme.of(context).textTheme.labelMedium,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     if (attachedFiles.isNotEmpty)
//                       SizedBox(
//                         height: 60,
//                         child: ListView.builder(
//                           shrinkWrap: true,
//                           scrollDirection: Axis.horizontal,
//                           itemCount: attachedFiles.length,
//                           itemBuilder: (context, fileIndex) {
//                             final file = attachedFiles[fileIndex];
//                             return Card(
//                               color: kTheme.colorScheme.surface,
//                               margin: const EdgeInsets.only(right: 5),
//                               child: Container(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 5,
//                                 ),
//                                 decoration: BoxDecoration(
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                                 child: Row(
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     AppUtils.getFileIcon(file.name),
//                                     const SizedBox(width: 5),
//                                     Column(
//                                       crossAxisAlignment:
//                                       CrossAxisAlignment.start,
//                                       mainAxisAlignment:
//                                       MainAxisAlignment.center,
//                                       children: [
//                                         SizedBox(
//                                           width: 80,
//                                           child: Text(
//                                             file.name ?? "",
//                                             overflow: TextOverflow.ellipsis,
//                                             maxLines: 1,
//                                             style: Theme.of(context)
//                                                 .textTheme
//                                                 .titleSmall
//                                                 ?.copyWith(fontSize: 10),
//                                           ),
//                                         ),
//                                         Text(
//                                           "${file.size ?? ""} KB",
//                                           style: Theme.of(context)
//                                               .textTheme
//                                               .bodySmall
//                                               ?.copyWith(
//                                             color: Theme.of(context)
//                                                 .colorScheme
//                                                 .inverseSurface
//                                                 .withAlpha(100),
//                                             fontSize: 9,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                     const SizedBox(width: 5),
//                                     InkWell(
//                                       onTap: () {
//                                         setStateDialog(() {
//                                           attachedFiles.removeAt(fileIndex);
//                                         });
//                                       },
//                                       child: const Icon(
//                                         Icons.close,
//                                         color: Colors.red,
//                                         size: 15,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             );
//                           },
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(ctx),
//                   child: const Text("Cancel"),
//                 ),
//                 TextButton(
//                   onPressed: ()=>onOk(),
//                   child: const Text("Ok"),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }
// }