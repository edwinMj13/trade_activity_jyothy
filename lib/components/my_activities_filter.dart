import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trade_activity/components/simple_dropdown_widget.dart';
import 'package:trade_activity/res/app_colors.dart';

import '../data/local/hardcode_data.dart';
import '../viewModel/common_viewModel.dart';
import 'custom_default_button.dart';
import 'custom_textform_field_widget.dart';

class MyActivitiesFilter extends StatelessWidget {
  MyActivitiesFilter({super.key});

  final cityController = TextEditingController();
  double sliderValue = 0.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      child: StatefulBuilder(
        builder: (context, refreshState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [
              SizedBox(height: 5),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.arrow_back, size: 20),
                    ),
                    Text(
                      "Filters",
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: Text(
                        "Reset",
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: Theme.of(context).primaryColor),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 1,
                width: double.infinity,
                color: Theme.of(
                  context,
                ).colorScheme.inverseSurface.withAlpha(20),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 10,
                  children: [
                    Row(
                      spacing: 10,
                      children: [
                        Expanded(
                          child: SimpleDropdownWidget(
                            list: [],//HardcodeData.zonesDummyList,
                            //response.$1.data?.dataList ?? [],
                            label: "Zone",
                            selectedValue: "Select",
                            onSelected: (val) {
                              // viewModel.setActivityZonePopup(val);
                            },
                          ),
                        ),
                        // const SizedBox(width: 12),
                        Expanded(
                          child: SimpleDropdownWidget(
                            list: [],//HardcodeData.statesDummyList,
                            //response.$1.data?.dataList ?? [],
                            label: "State",
                            selectedValue: "Select",
                            onSelected: (val) {
                              // viewModel.setActivityZonePopup(val);
                            },
                          ),
                        ),
                      ],
                    ),

                    /// City
                    Row(
                      spacing: 10,
                      children: [
                        Expanded(
                          child: CustomTextFormFieldWidget(
                            label: "City",
                            // controller: cityController..text = activityClass.city??"",
                            controller: cityController,
                            keyboardType: TextInputType.text,
                            controllerListener: (text) {
                              final viewModel = context.read<CommonViewModel>();
                              viewModel.setActivityCity(text);
                            },
                          ),
                        ),

                        /// Activity Type
                        Expanded(
                          child: SimpleDropdownWidget(
                            list: [],//HardcodeData.activityTyeDummyList,
                            //response.$1.data?.dataList ?? [],
                            label: "Activity Type",
                            selectedValue: "Select",
                            onSelected: (val) {
                              // viewModel.setActivityZonePopup(val);
                            },
                          ),
                        ),
                      ],
                    ),

                    /// Budget
                    Column(
                      crossAxisAlignment:CrossAxisAlignment.start,
                      children: [
                        Text("Tentative Budget"),
                        budgetSlider(
                          context,
                          (callBack) => refreshState(() => callBack()),
                          maxVal: 100000,
                          readedVal: sliderValue,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("0.0"),
                            Text("100000"),
                          ],
                        )
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                height: 1,
                width: double.infinity,
                color: Theme.of(
                  context,
                ).colorScheme.inverseSurface.withAlpha(20),
              ),

              /// Buttons
              Padding(
                padding: const EdgeInsets.only(
                  left: 10,
                  right: 20,
                  top: 10,
                  bottom: 30,
                ),
                child: actionButtons(context),
              ),
            ],
          );
        },
      ),
    );
  }

  Slider budgetSlider(
      BuildContext context,
    Function(VoidCallback) refresh, {
    required double maxVal,
    required double readedVal,
  }) {
    return Slider(
      value: sliderValue,
      min: 0,
      max: 100000,
      // divisions: 10,
      inactiveColor: Theme.of(context).colorScheme.primary.withAlpha(100),
      allowedInteraction: SliderInteraction.tapAndSlide,
      onChanged: (val) {
        refresh(() => sliderValue = val);
      },
    );
  }

  Row actionButtons(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      spacing: 10,
      children: [
        Expanded(
          child: CustomDefaultButton(
            backgroundColor: theme.colorScheme.primary.withAlpha(20),
            borderColor: theme.colorScheme.primary,
            textStyle: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
            // textColor: theme.colorScheme.inverseSurface,
            text: "Cancel",
            calBack: () {
              Navigator.pop(context);
            },
          ),
        ),
        Expanded(
          child: CustomDefaultButton(
            backgroundColor: theme.colorScheme.primary,
            // textColor: theme.colorScheme.surface,
            borderColor: theme.colorScheme.primary,
            text: "Apply Filters",
            textStyle: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.surface,
            ),
            calBack: () {},
          ),
        ),
      ],
    );
  }
}
