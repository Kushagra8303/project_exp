import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../../Api_Models/Bar_graph_model.dart';
import '../../Api_Services/Bar_graph_services.dart';
import '../../component/bar_Graph_time_filter.dart';
import '../../shared_prefrence/SharedPrefrenceMethods.dart';
import '../home_Screen_Widegets/currency_notifier.dart';
import 'package:provider/provider.dart';

class BarChartWidget extends StatefulWidget {
  const BarChartWidget({Key? key}) : super(key: key);

  @override
  State<BarChartWidget> createState() => _BarChartWidgetState();
}

class _BarChartWidgetState extends State<BarChartWidget> {
  String selectedFilter = 'Monthly';
  DateTime? selectedDate;
  late CurrencyNotifier _currencyNotifier;

  late TooltipBehavior _tooltipBehavior;

  BarGraphResponse? barGraphResponse;
  bool isLoading = true;

  SharedPreferenceMethods _pref = SharedPreferenceMethods();

  @override
  void initState() {
    super.initState();

    _currencyNotifier = context.read<CurrencyNotifier>();
    _currencyNotifier.addListener(_onCurrencyChanged);

    _tooltipBehavior = TooltipBehavior(
      enable: true,
      header: '',
      canShowMarker: false,
      textStyle: const TextStyle(color: Colors.white),
    );

    _fetchBarGraphData();
  }



  void _onCurrencyChanged() {
    if (!mounted) return;
    _fetchBarGraphData();
  }



  @override
  void dispose() {
    _currencyNotifier.removeListener(_onCurrencyChanged);
    super.dispose();
  }


  /// 🔥 API CALL
  Future<void> _fetchBarGraphData() async {
    try {
      final service = BarGraphService();
      final response = await service.getBarGraphData();

      if (mounted) {
        setState(() {
          barGraphResponse = response;
        });
      }
    } catch (e) {
      debugPrint("❌ Widget BarGraph Error: $e");
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  /// 🔥 Chart Data from API
  List<_ChartData> _getChartData() {
    if (barGraphResponse == null) return [];

    final data = barGraphResponse!.data;

    if (selectedFilter == 'Monthly') {
      return data.weeklyExpenses.entries
          .map((e) => _ChartData(e.key, e.value.toDouble()))
          .toList();
    }

    if (selectedFilter == 'Yearly') {
      return data.monthlyExpenses.entries
          .map((e) => _ChartData(e.key.substring(0, 3), e.value.toDouble()))
          .toList();
    }

    if (selectedFilter == 'Lifetime') {
      return data.yearlyTotal.entries
          .map((e) => _ChartData(e.key, e.value.toDouble()))
          .toList();
    }

    return [];
  }

  /// 🔥 Max Y Calculation
  double _getMaxY(List<_ChartData> data) {
    if (data.isEmpty) return 1000;
    double maxVal =
    data.map((e) => e.amount).reduce((a, b) => a > b ? a : b);
    return maxVal + (maxVal * 0.2);
  }

  /// 🔥 Date Picker
  Future<void> _pickDate() async {
    DateTime now = DateTime.now();
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDarkMode
                ? const ColorScheme.dark(
              primary: Colors.orange,
              onPrimary: Colors.white,
              surface: Colors.black,
              onSurface: Colors.white,
            )
                : ColorScheme.light(
              primary: Theme.of(context).colorScheme.primary,
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
        selectedFilter = 'Date';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final chartData = _getChartData();
    final maxY = _getMaxY(chartData);

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: BoxDecoration(
        color: isDarkMode
            ? Theme.of(context).colorScheme.primary
            : Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Container(
        padding: EdgeInsets.all(6.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          color: isDarkMode
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.primary.withOpacity(.2),
        ),
        child: Column(
          children: [
            /// HEADER
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'how_much_you_spend'.tr(),
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: isDarkMode ? Colors.white : Colors.black87,
                    ),
                  ),
                  BarGraphTimeFilter(
                    selectedOption: selectedFilter,
                    onChanged: (newValue) async {
                      if (newValue == 'Date') {
                        await _pickDate();
                      } else {
                        setState(() {
                          selectedDate = null;
                          selectedFilter = newValue;
                        });
                      }
                    },
                  ),
                ],
              ),
            ),

            SizedBox(height: 10.h),

            /// CHART
            SizedBox(
              height: 250.h,
              child: SfCartesianChart(
                plotAreaBorderWidth: 0,
                tooltipBehavior: _tooltipBehavior,

                /// ✅ Dynamic Currency Tooltip
                onTooltipRender: (TooltipArgs args) {
                  final int index = args.pointIndex!.toInt();
                  final yValue = args.dataPoints?[index].y;

                  final currency =
                      context.watch<CurrencyNotifier>().currency;

                  args.text =
                  '$currency ${yValue?.toStringAsFixed(0) ?? ''}';
                },

                primaryXAxis: CategoryAxis(
                  majorGridLines: const MajorGridLines(width: 0),
                  labelStyle: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.black54,
                    fontSize: 10.sp,
                  ),
                ),

                primaryYAxis: NumericAxis(
                  axisLine: const AxisLine(width: 0),
                  majorGridLines: const MajorGridLines(width: 0.3),
                  labelStyle: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.black54,
                    fontSize: 10.sp,
                  ),

                  /// ✅ Dynamic currency on Y Axis
                  axisLabelFormatter: (AxisLabelRenderDetails details) {
                    final currency = context.watch<CurrencyNotifier>().currency;
                    return ChartAxisLabel(
                      '$currency ${details.text}',
                      details.textStyle,
                    );
                  },

                  interval: (maxY / 5).clamp(1, double.infinity),
                  maximum: maxY,
                ),


                series: <CartesianSeries<_ChartData, String>>[
                  ColumnSeries<_ChartData, String>(
                    dataSource: chartData,
                    xValueMapper: (_ChartData data, _) => data.day,
                    yValueMapper: (_ChartData data, _) => data.amount,
                    borderRadius: BorderRadius.circular(6.r),
                    color: const Color(0xFFD44D5C),
                    width: 0.6,
                    animationDuration: 1200,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 🔥 Chart Model
class _ChartData {
  final String day;
  final double amount;

  _ChartData(this.day, this.amount);
}





















// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:syncfusion_flutter_charts/charts.dart';
// import '../../Api_Models/Bar_graph_model.dart';
// import '../../Api_Services/Bar_graph_services.dart';
// import '../../component/bar_Graph_time_filter.dart';
// import '../../shared_prefrence/SharedPrefrenceMethods.dart';
//
// class BarChartWidget extends StatefulWidget {
//   const BarChartWidget({Key? key}) : super(key: key);
//
//   @override
//   State<BarChartWidget> createState() => _BarChartWidgetState();
// }
//
// class _BarChartWidgetState extends State<BarChartWidget> {
//   String selectedFilter = 'Monthly';
//   DateTime? selectedDate;
//
//   late TooltipBehavior _tooltipBehavior;
//
//   BarGraphResponse? barGraphResponse;
//   bool isLoading = true;
//
//   SharedPreferenceMethods _pref=new SharedPreferenceMethods();
//
//   @override
//   void initState() {
//     super.initState();
//
//     _tooltipBehavior = TooltipBehavior(
//       enable: true,
//       header: '',
//       format: 'point.x : \$point.y',
//       //format: 'point.x : \$point.y',
//       canShowMarker: false,
//       textStyle: const TextStyle(color: Colors.white),
//     );
//
//     _fetchBarGraphData();
//   }
//
//   /// 🔥 API CALL
//   Future<void> _fetchBarGraphData() async {
//     try {
//       final service = BarGraphService();
//       final response = await service.getBarGraphData();
//
//       if (mounted) {
//         setState(() {
//           barGraphResponse = response;
//         });
//       }
//     } catch (e) {
//       debugPrint("❌ Widget BarGraph Error: $e");
//     } finally {
//       if (mounted) {
//         setState(() {
//           isLoading = false; // ✅ loader ALWAYS stops
//         });
//       }
//     }
//   }
//
//
//   /// 🔥 Chart Data from API
//   List<_ChartData> _getChartData() {
//     if (barGraphResponse == null) return [];
//
//     final data = barGraphResponse!.data;
//
//     /// Weekly → Last 28 Days
//     if (selectedFilter == 'Monthly') {
//       return data.weeklyExpenses.entries
//           .map((e) => _ChartData(e.key, e.value.toDouble()))
//           .toList();
//     }
//
//     /// Yearly → Last 12 Months
//     if (selectedFilter == 'Yearly') {
//       return data.monthlyExpenses.entries
//           .map((e) => _ChartData(e.key.substring(0, 3), e.value.toDouble()))
//           .toList();
//     }
//
//     /// Lifetime → Year wise
//     if (selectedFilter == 'Lifetime') {
//       return data.yearlyTotal.entries
//           .map((e) => _ChartData(e.key, e.value.toDouble()))
//           .toList();
//     }
//
//     return [];
//   }
//
//   /// 🔥 Max Y Calculation
//   double _getMaxY(List<_ChartData> data) {
//     if (data.isEmpty) return 1000;
//     double maxVal =
//     data.map((e) => e.amount).reduce((a, b) => a > b ? a : b);
//     return maxVal + (maxVal * 0.2);
//   }
//
//   /// 🔥 Date Picker (UI same)
//   Future<void> _pickDate() async {
//     DateTime now = DateTime.now();
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//
//     DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: now,
//       firstDate: DateTime(now.year - 2),
//       lastDate: now,
//       builder: (context, child) {
//         return Theme(
//           data: Theme.of(context).copyWith(
//             colorScheme: isDarkMode
//                 ? const ColorScheme.dark(
//               primary: Colors.orange,
//               onPrimary: Colors.white,
//               surface: Colors.black,
//               onSurface: Colors.white,
//             )
//                 : ColorScheme.light(
//               primary: Theme.of(context).colorScheme.primary,
//               onPrimary: Colors.white,
//               onSurface: Colors.black87,
//             ),
//           ),
//           child: child!,
//         );
//       },
//     );
//
//     if (picked != null) {
//       setState(() {
//         selectedDate = picked;
//         selectedFilter = 'Date';
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//     final chartData = _getChartData();
//     final maxY = _getMaxY(chartData);
//
//     if (isLoading) {
//       return const Center(child: CircularProgressIndicator());
//     }
//
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 10.w),
//       decoration: BoxDecoration(
//         color: isDarkMode
//             ? Theme.of(context).colorScheme.primary
//             : Colors.white,
//         borderRadius: BorderRadius.circular(12.r),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.1),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Container(
//         padding: EdgeInsets.all(6.w),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(12.r),
//           color: isDarkMode
//               ? Theme.of(context).colorScheme.primary
//               : Theme.of(context).colorScheme.primary.withOpacity(.2),
//         ),
//         child: Column(
//           children: [
//             /// HEADER
//             Padding(
//               padding: const EdgeInsets.only(top: 8),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     'how_much_you_spend'.tr(),
//                     style: TextStyle(
//                       fontSize: 18.sp,
//                       fontWeight: FontWeight.w600,
//                       color: isDarkMode ? Colors.white : Colors.black87,
//                     ),
//                   ),
//                   BarGraphTimeFilter(
//                     selectedOption: selectedFilter,
//                     onChanged: (newValue) async {
//                       if (newValue == 'Date') {
//                         await _pickDate();
//                       } else {
//                         setState(() {
//                           selectedDate = null;
//                           selectedFilter = newValue;
//                         });
//                       }
//                     },
//                   ),
//                 ],
//               ),
//             ),
//
//             SizedBox(height: 10.h),
//
//             /// CHART
//             SizedBox(
//               height: 250.h,
//               child: SfCartesianChart(
//                 plotAreaBorderWidth: 0,
//                 tooltipBehavior: _tooltipBehavior,
//                 primaryXAxis: CategoryAxis(
//                   majorGridLines: const MajorGridLines(width: 0),
//                   labelStyle: TextStyle(
//                     color: isDarkMode ? Colors.white : Colors.black54,
//                     fontSize: 10.sp,
//                   ),
//                 ),
//                 primaryYAxis: NumericAxis(
//                   axisLine: const AxisLine(width: 0),
//                   majorGridLines: const MajorGridLines(width: 0.3),
//                   labelStyle: TextStyle(
//                     color: isDarkMode ? Colors.white : Colors.black54,
//                     fontSize: 10.sp,
//                   ),
//                   labelFormat: '\${value}',
//                   interval: (maxY / 5).clamp(1, double.infinity),
//                   maximum: maxY,
//                 ),
//                 series: <CartesianSeries<_ChartData, String>>[
//                   ColumnSeries<_ChartData, String>(
//                     dataSource: chartData,
//                     xValueMapper: (_ChartData data, _) => data.day,
//                     yValueMapper: (_ChartData data, _) => data.amount,
//                     borderRadius: BorderRadius.circular(6.r),
//                     color: const Color(0xFFD44D5C),
//                     width: 0.6,
//                     animationDuration: 1200,
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// /// 🔥 Chart Model
// class _ChartData {
//   final String day;
//   final double amount;
//
//   _ChartData(this.day, this.amount);
// }
//


class a{}















// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:syncfusion_flutter_charts/charts.dart';
// import '../../component/time_filter.dart';
//
// class BarChartWidget extends StatefulWidget {
//   const BarChartWidget({Key? key}) : super(key: key);
//
//   @override
//   State<BarChartWidget> createState() => _BarChartWidgetState();
// }
//
// class _BarChartWidgetState extends State<BarChartWidget>
//     with SingleTickerProviderStateMixin {
//   String selectedFilter = 'Weekly';
//   late AnimationController _controller;
//   late Animation<double> _animation;
//
//   final Map<String, List<double>> filterData = {
//     'Lifetime': [3000, 2500, 2800, 3500, 4000, 3700, 3900],
//     'Weekly': [1500, 2000, 1200, 2500, 1800, 3200, 3600],
//     'Monthly': [2000, 2300, 2100, 2400, 2600, 2800, 3000],
//     'Yearly': [2500, 2700, 3000, 3200, 3300, 3500, 3700],
//   };
//
//   final List<String> days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
//
//   late TooltipBehavior _tooltipBehavior;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _tooltipBehavior = TooltipBehavior(
//       enable: true,
//       header: '',
//       format: 'point.x : \$point.y',
//       canShowMarker: false,
//       textStyle: const TextStyle(color: Colors.white),
//     );
//
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1200),
//     );
//
//     _animation = CurvedAnimation(
//       parent: _controller,
//       curve: Curves.easeOutCubic,
//     );
//
//     // Trigger animation when widget appears
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _controller.forward();
//     });
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   List<_ChartData> _getChartData() {
//     final values = filterData[selectedFilter]!;
//     return List.generate(values.length, (index) {
//       return _ChartData(days[index], values[index] * _animation.value);
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//
//     return AnimatedBuilder(
//       animation: _animation,
//       builder: (context, child) {
//         return Container(
//           padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.w),
//           decoration: BoxDecoration(
//             color: isDarkMode
//                 ? Theme.of(context).colorScheme.primary
//                 : Colors.white,
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.grey.withOpacity(0.1),
//                 spreadRadius: 1,
//                 blurRadius: 10,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Container(
//                 padding: EdgeInsets.only(left: 6.w, right: 6.w),
//                 decoration: BoxDecoration(
//                   color: isDarkMode
//                       ? Theme.of(context).colorScheme.primary
//                       : Theme.of(context).colorScheme.primary.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(12.r),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.grey.withOpacity(0.1),
//                       spreadRadius: 1,
//                       blurRadius: 10,
//                       offset: const Offset(0, 2),
//                     ),
//                   ],
//                 ),
//                 child: Column(
//                   children: [
//                     /// Header row
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           'How much you spend?',
//                           style: TextStyle(
//                             fontSize: 18.sp,
//                             fontWeight: FontWeight.w600,
//                             color: isDarkMode ? Colors.white : Colors.black87,
//                           ),
//                         ),
//                         TransactionTimeFilterDropdown(
//                           selectedOption: selectedFilter,
//                           onChanged: (newValue) {
//                             setState(() {
//                               selectedFilter = newValue;
//                               _controller.reset();
//                               _controller.forward();
//                             });
//                           },
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: 10.h),
//
//                     /// Chart
//                     Container(
//                       padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
//                       decoration: BoxDecoration(
//                         border: Border.all(
//                           color: isDarkMode
//                               ? Colors.white
//                               : Colors.grey.shade500,
//                         ),
//                         borderRadius: BorderRadius.circular(12.r),
//                       ),
//                       child: SizedBox(
//                         height: 200.h,
//                         child: SfCartesianChart(
//                           plotAreaBorderWidth: 0,
//                           tooltipBehavior: _tooltipBehavior,
//                           primaryXAxis: CategoryAxis(
//                             majorGridLines: const MajorGridLines(width: 0),
//                             labelStyle: TextStyle(
//                               color: isDarkMode ? Colors.white : Colors.black54,
//                               fontSize: 12.sp,
//                             ),
//                           ),
//                           primaryYAxis: NumericAxis(
//                             axisLine: const AxisLine(width: 0),
//                             majorGridLines: const MajorGridLines(width: 0.3),
//                             labelStyle: TextStyle(
//                               color: isDarkMode ? Colors.white : Colors.black54,
//                               fontSize: 10.sp,
//                             ),
//                             labelFormat: '\${value}K',
//                             interval: 1000,
//                             maximum: 4000,
//                           ),
//                           series: <CartesianSeries<_ChartData, String>>[
//                             ColumnSeries<_ChartData, String>(
//                               dataSource: _getChartData(),
//                               xValueMapper: (_ChartData data, _) => data.day,
//                               yValueMapper: (_ChartData data, _) => data.amount,
//                               borderRadius: BorderRadius.circular(6.r),
//                               color: const Color(0xFFD44D5C),
//                               width: 0.6,
//                               animationDuration: 0, // disable built-in animation
//                             )
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }
//
// class _ChartData {
//   final String day;
//   final double amount;
//   _ChartData(this.day, this.amount);
// }
//
