import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../Widgets/ExpenseScreenWidget/ExpenseAnalysisHeader.dart';
import '../Widgets/ExpenseScreenWidget/bar_chart.dart';
import '../Widgets/ExpenseScreenWidget/pie_chart.dart';
import '../Widgets/home_Screen_Widegets/Income_Help_Banner.dart';
import '../component/transaction_list.dart';

class ExpenseAnalysisScreen extends StatelessWidget {
  final bool active;
  const ExpenseAnalysisScreen({Key? key, this.active = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final mediaHeight = MediaQuery.of(context).size.height;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // if (_buttonOffset == null) {
    //   // still calculating offset → avoid rendering
    //   return const SizedBox();
    // }

    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        body: Stack(
          children: [
            Column(
              children: [
                Stack(
                  children: [
                    SizedBox(height: mediaHeight * 0.12, child: ExpenseanalysisHeader()),
                    // Padding(
                    //   padding: EdgeInsets.only(
                    //       left: 30.0, right: 30, top: mediaHeight * 0.22),
                    //   child: BalanceCard(
                    //     //  budgetNotifier: _budgetNotifier
                    //   ),
                    // ),
                    // IncomeHelpBanner(),
                  ],
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.only(top: mediaHeight * 0.125),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const BarChartWidget(),
                    SizedBox(height: 10.h),
                    RadialChartWidget(active: active),
                    SizedBox(height: 10.h),
                    const TransactionList(),
                    SizedBox(height: 100.h),
                  ],
                ),
              ),
            ),

            // Draggable Floating Button
            // Positioned(
            //   left: _buttonOffset!.dx,
            //   top: _buttonOffset!.dy,
            //   child: Draggable(
            //     feedback: FloatingActionButton(
            //       onPressed: () {},
            //       child: const Icon(Icons.add),
            //     ),
            //     childWhenDragging: Container(),
            //     onDragEnd: (details) {
            //       setState(() {
            //         _buttonOffset = details.offset;
            //       });
            //     },
            //     child: FloatingActionButton(
            //       onPressed: _showBudgetForm,
            //       child: const Icon(Icons.add),
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}



















// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import '../Widgets/ExpenseScreenWidget/bar_chart.dart';
// import '../Widgets/ExpenseScreenWidget/pie_chart.dart';
// import '../component/transaction_list.dart';
// class ExpenseAnalysisScreen extends StatefulWidget {
//   const ExpenseAnalysisScreen({Key? key}) : super(key: key);
//
//   @override
//   _ExpenseAnalysisScreenState createState() => _ExpenseAnalysisScreenState();
// }
//
// class _ExpenseAnalysisScreenState extends State<ExpenseAnalysisScreen> {
//   String _selectedFilter = 'Weekly';
//
//   @override
//   Widget build(BuildContext context) {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//
//     return Scaffold(
//       backgroundColor: isDarkMode
//           ? Theme.of(context).colorScheme.primary
//           : Colors.white,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: EdgeInsets.all(5.w),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const BarChartWidget(),
//               SizedBox(height: 10.h),
//               PieChartWidget(
//
//
//               ),
//               SizedBox(height: 10.h),
//               const TransactionList(),
//               SizedBox(height: 100.h),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }























// // main.dart
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:uiproject/Widgets/home_Screen_Widegets/transaction_list.dart';
// import '../Widgets/ExpenseScreenWidget/bar_chart.dart';
// import '../Widgets/ExpenseScreenWidget/pie_chart.dart';
//
// class ExpenseAnalysisScreen extends StatefulWidget {
//   const ExpenseAnalysisScreen({super.key});
//
//   @override
//   State<ExpenseAnalysisScreen> createState() => _ExpenseAnalysisScreenState();
// }
//
// class _ExpenseAnalysisScreenState extends State<ExpenseAnalysisScreen> {
//   final int _selectedIndex = 0;
//
//   @override
//
//   Widget build(BuildContext context) {
//     final int selectedIndex = ModalRoute.of(context)?.settings.arguments as int? ?? 0;
// final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//     return Scaffold(
//       backgroundColor:isDarkMode? Theme.of(context).colorScheme.primary: Colors.white,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: EdgeInsets.all(5.w),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const BarChartWidget(),
//               SizedBox(height: 10.h),
//               const
//
//               PieChartWidget(
//                   selectedFilter: '',
//                   onFilterChanged: (value) {}
//               ),
//               SizedBox(height: 10.h),
//               SizedBox(
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 0.0),
//                   child: Container(
//                     decoration:  BoxDecoration(
//                       color: isDarkMode? Theme.of(context).colorScheme.primary : Colors.white,
//
//                     ),
//                     child:  const TransactionList(),
//                   ),
//                 ),
//               ),
//               SizedBox(height: 100.h), // Space for bottom navigation
//             ],
//           ),
//         ),
//       ),
//      // bottomNavigationBar: BottomNavBar(selectedIndex: selectedIndex),
//
//
//     );
//   }
// }
//
