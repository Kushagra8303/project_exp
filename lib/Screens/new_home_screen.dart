// new_home_screen.dart
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../Api_Services/getBudgetStream.dart';
import '../Api_Services/monthlyBudgetServices.dart';
import '../Widgets/home_Screen_Widegets/Income_Help_Banner.dart';
import '../Widgets/home_Screen_Widegets/balance_card.dart';
import '../Widgets/home_Screen_Widegets/home_header.dart';
import '../component/transaction_list.dart';
import '../shared_prefrence/SharedPrefrenceMethods.dart';
import 'incomeTax&Expenses_help_Screen.dart';

class NewHomeScreen extends StatefulWidget {
  const NewHomeScreen({super.key});

  @override
  State<NewHomeScreen> createState() => _NewHomeScreenState();
}
class _NewHomeScreenState extends State<NewHomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final ValueNotifier<int> _budgetNotifier = ValueNotifier<int>(0);

  Offset? _buttonOffset; // will calculate in initState
  late BudgetStreamService _budgetStreamService;
  bool _budgetReady = false;
  @override
  void initState() {
    super.initState();
    _initBudgetService();
    _controller =
    AnimationController(duration: const Duration(seconds: 4), vsync: this)
      ..repeat();

    // Delay offset calculation until first frame (need MediaQuery)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final size = MediaQuery.of(context).size;
      setState(() {
        _buttonOffset = Offset(
          size.width - 80, // 80 px from left → roughly button width from right
          size.height - 150, // 150 px from top → roughly bottom padding
        );
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _budgetNotifier.dispose();
    super.dispose();
  }


  Future<void> _initBudgetService() async {
    final token = await SharedPreferenceMethods().getToken();
    final userId = await SharedPreferenceMethods().getUserId();

    _budgetStreamService = BudgetStreamService(
      token: token!,
      userId: userId!,
    );

    setState(() {
      _budgetReady = true;
    });
  }



  void _showBudgetForm() {
    final TextEditingController _controller = TextEditingController();
    bool _isLoading = false;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("set_monthly_budget".tr()),
        content: TextField(
          controller: _controller,
          keyboardType: TextInputType.number,
          decoration:  InputDecoration(hintText: "enter_amount".tr()),
        ),
        actions: [
          TextButton(
            onPressed: () {
              print("hhhhhhhhhhhhhhh Cancel clicked");
              Navigator.of(ctx).pop();
            },
            child:  Text("cancel".tr()),
          ),
          TextButton(
            onPressed: () async {
              final int? value = int.tryParse(_controller.text);
              print("hhhhhhhhhhhhhhh Entered value: ${_controller.text}");

              if (value == null) {
                print("hhhhhhhhhhhhhhh Invalid number entered");
                return;
              }

              setState(() => _isLoading = true);
              print("hhhhhhhhhhhhhhh Loading started");

              try {
                /// 🔐 Get token & userId
                final prefs = SharedPreferenceMethods();

                final token = await prefs.getToken() ?? "";
                final userId = await prefs.getUserId() ?? "";

                print("hhhhhhhhhhhhhhh Token: $token");
                print("hhhhhhhhhhhhhhh UserId: $userId");

                if (token.isEmpty || userId.isEmpty) {
                  print("hhhhhhhhhhhhhhh User not logged in");

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("User not logged in"),
                      backgroundColor: Colors.red,
                    ),
                  );

                  setState(() => _isLoading = false);
                  return;
                }

                /// 📤 POST API CALL
                print("hhhhhhhhhhhhhhh Calling updateBudget API");

                final budgetService = BudgetService(token: token);

                final budget = await budgetService.updateBudget(
                  userId: userId,
                  totalBudget: value,
                );

                print(
                  "hhhhhhhhhhhhhhh API Response totalBudget: ${budget.totalBudget}",
                );

                /// 💾 SAVE totalBudget in SharedPreferences (INT)
                await prefs.saveUserMonthlyBudget(budget.totalBudget.toString());

                print(
                  "hhhhhhhhhhhhhhh totalBudget saved in SharedPreferences: ${budget.totalBudget}",
                );

                /// 🔄 Update UI
                //_budgetNotifier.value = budget.totalBudget;
                _budgetStreamService.updateLocalBudget(budget.totalBudget);

                print("hhhhhhhhhhhhhhh BudgetNotifier updated");

                Navigator.of(ctx).pop();
                print("hhhhhhhhhhhhhhh Dialog closed");
              } catch (e) {
                print("hhhhhhhhhhhhhhh ERROR: $e");

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(e.toString()),
                    backgroundColor: Colors.red,
                  ),
                );
              } finally {
                setState(() => _isLoading = false);
                print("hhhhhhhhhhhhhhh Loading stopped");
              }
            },
            child:  Text("save".tr()),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    if (!_budgetReady) {
      return const SizedBox(); // prevent crash
    }

    final mediaHeight = MediaQuery.of(context).size.height;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    if (_buttonOffset == null) {
      return const SizedBox();
    }


    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              Stack(
                children: [
                  SizedBox(height: mediaHeight * 0.3, child: HomeHeader()),
                  Padding(
                    padding: EdgeInsets.only(
                        left: 30.0, right: 30, top: mediaHeight * 0.22),
                    child: BalanceCard(
                      budgetStreamService: _budgetStreamService,
                      // budgetStreamService: _budgetStreamService,
                      //  budgetNotifier: _budgetNotifier
                    ),
                  ),
                  IncomeHelpBanner(),
                ],
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(top: mediaHeight * 0.465),
            child: SingleChildScrollView(
              child: Container(
                color: isDarkMode
                    ? Theme.of(context).scaffoldBackgroundColor
                    : Colors.white,
                child: const TransactionList(),
              ),
            ),
          ),

          // Draggable Floating Button
          Positioned(
            left: _buttonOffset!.dx,
            top: _buttonOffset!.dy,
            child: Draggable(
              feedback: FloatingActionButton(
                onPressed: () {},
                child: const Icon(Icons.add),
              ),
              childWhenDragging: Container(),
              onDragEnd: (details) {
                setState(() {
                  _buttonOffset = details.offset;
                });
              },
              child: FloatingActionButton(
                onPressed: _showBudgetForm,
                child: const Icon(Icons.add),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
































// // NEW UPDATED FILE: new_home_screen.dart
//
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:uiproject/component/transaction_list.dart';
// import '../Widgets/home_Screen_Widegets/balance_card.dart';
// import '../Widgets/home_Screen_Widegets/home_header.dart';
//
// class NewHomeScreen extends StatefulWidget {
//   const NewHomeScreen({super.key});
//
//   @override
//   State<NewHomeScreen> createState() => _NewHomeScreenState();
// }
//
// class _NewHomeScreenState extends State<NewHomeScreen>   with SingleTickerProviderStateMixin{
//   late AnimationController _controller;
//
//
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     _controller = AnimationController(
//       duration: Duration(seconds: 4),
//       vsync: this,
//     )..repeat();
//   }
// @override
// void dispose() {
//   _controller.dispose();
//   super.dispose();
// }
//
//
//
// @override
//   Widget build(BuildContext context) {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//     final mediaHeight = MediaQuery.of(context).size.height;
//
//     return Scaffold(
//       body: Stack(
//         children: [
//           // Background: HomeHeader and BalanceCard (fixed)
//           Column(
//             children: [
//
//
//              Stack(
//                children: [
//
//                  SizedBox(
//                    height: mediaHeight * 0.3,
//                    child:  HomeHeader(),
//                  ),
//                   Padding(
//                    padding: EdgeInsets.only(left: 30.0,right: 30,top: mediaHeight * 0.23),
//                    child: BalanceCard(),
//                  ),
// //////////////////////////////////////////////////////////////////////////////////
//                  Padding(
//                    padding:  EdgeInsets.only(left: 20.0,right: 20,top: 120.h),
//                    child: Center(
//                      child: AnimatedBuilder(
//                        animation: _controller,
//                        builder: (context, child) {
//                          return Container(
//                            padding:isDarkMode? EdgeInsets.all(3):EdgeInsets.all(1), // border thickness
//                            decoration: BoxDecoration(
//                              borderRadius: BorderRadius.circular(20),
//                              gradient: SweepGradient(
//                                startAngle: 0.0,
//                                endAngle: 3.14 * 2,
//                                colors:isDarkMode
//                                     ?[Color(0xFFD44D5C), Colors.blue, Color(0xFFD44D5C)]
//                                    :[Colors.white.withOpacity(0.7),
//                                  Colors.white.withOpacity(0.7), Colors.white.withOpacity(0.7)],
//                                transform: GradientRotation(_controller.value * 6.28),
//                              ),
//                            ),
//                            child: Container(
//                              height: 40.h,
//                              padding: EdgeInsets.symmetric(horizontal: 16),
//                              decoration: BoxDecoration(
//                                borderRadius: BorderRadius.circular(20),
//                                color: isDarkMode?Theme.of(context).scaffoldBackgroundColor:
//                                    Theme.of(context).colorScheme.primary.withOpacity(0.1),
//
//                              ),
//                              child: Row(
//                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                children: [
//                                  FaIcon(
//                                    FontAwesomeIcons.handHoldingDollar,
//                                    color: isDarkMode
//                                        ? Color(0xFFD44D5C)
//                                        : Theme.of(context).colorScheme.primary,
//                                  ),
//                                  Text("Hii did need any Help",style: TextStyle(fontSize: 18.sp,fontWeight: FontWeight.bold),),
//                                  InkWell(
//                                      onTap:(){
//
//                                      },
//                                      child: Icon(Icons.arrow_forward_ios_outlined,color:isDarkMode?Color(0xFFD44D5C): Theme.of(context).colorScheme.primary,)),
//                                ],
//                              ),
//                            ),
//                          );
//                        },
//                      ),
//                    ),
//                  ),
//                ],
//              ),
//
//
//             ],
//           ),
//
//           // Foreground: Scrollable content
//           Padding(
//             padding: EdgeInsets.only(top: mediaHeight * 0.45),
//             child: SingleChildScrollView(
//
//               child: Column(
//
//                 children: [
//                   Container(
//
//                     decoration: BoxDecoration(
//                       color: isDarkMode
//                           ? Theme.of(context).scaffoldBackgroundColor
//                           : Colors.white
//                       ,
//                     ),
//                     child: const TransactionList(),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//           // Container(
//           //   height: 20.h,
//           //
//           //   decoration: BoxDecoration(
//           //     borderRadius: BorderRadius.circular(20),
//           //     color:Theme.of(context).scaffoldBackgroundColor,
//           //     border: Border.(
//           //         gradient:
//           //     )
//           //
//           //   ),
//           //   child:Row(
//           //     children: [
//           //       FaIcon(FontAwesomeIcons.handHoldingDollar, color:isDarkMode?Color(0xFFD44D5C):Colors.yellowAccent,),
//           //       SizedBox(width: 20.w,),
//           //       Text("Hii did need any Help"),
//           //       SizedBox(width: 20.w,),
//           //       Icon(Icons.arrow_forward_ios_outlined)
//           //     ],
//           //   ) ,
//           // )
//         ],
//       ),
//     );
//   }
// }
//
































// import 'package:flutter/material.dart';
// import 'package:uiproject/Widgets/home_Screen_Widegets/transaction_list.dart';
//
// import '../Widgets/home_Screen_Widegets/balance_card.dart';
// import '../Widgets/home_Screen_Widegets/home_header.dart';
//
//
// class NewHomeScreen extends StatefulWidget {
//   const NewHomeScreen({super.key});
//
//   @override
//   State<NewHomeScreen> createState() => _NewHomeScreenState();
// }
//
// class _NewHomeScreenState extends State<NewHomeScreen> {
//   int _selectedIndex = 0;
//
//   void _onItemTapped(int index) {
//     setState(() {
//       _selectedIndex = index;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//     return SizedBox(
//       child: Stack(
//         children: [
//           Scaffold(
//             body: SingleChildScrollView(
//               child: Stack(
//                 children:[ Container(
//                   child: Column(
//                     children: [
//                       Stack(
//                         children: [
//                           HomeHeader(),
//                           const Positioned(
//                             child: Padding(
//                               padding: EdgeInsets.only(left: 30.0,right: 30,top: 180),
//                               child: SizedBox(
//
//                                 child: BalanceCard(),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 20),
//
//                       // Transaction History Section
//                       SizedBox(
//                         child: Padding(
//                           padding:  EdgeInsets.symmetric(horizontal: 0),
//                           child: Container(
//                             decoration:  BoxDecoration(
//                               color:isDarkMode?Theme.of(context).scaffoldBackgroundColor : Colors.white,
//
//                             ),
//                             child:  TransactionList(),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 ]
//               ),
//             ),
//
//             // bottomNavigationBar:
//             //     BottomNavBar(),
// //bottomNavigationBar: BottomNavBar(),
//           ),
//
//         ],
//       ),
//     );
//   }
// }
