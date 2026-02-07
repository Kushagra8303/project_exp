import 'package:flutter/material.dart';
import 'package:currency_picker/currency_picker.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../Api_Models/SignUp_Model.dart';
import '../../Api_Services/SignUp_Service.dart';
import '../../Api_Services/google_signup_login.dart';
import '../../Api_Services/linkedIn_signIn_linkedIn.dart';

class SignUpForm extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController fullNameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController phoneController;

  const SignUpForm({
    super.key,
    required this.formKey,
    required this.fullNameController,
    required this.emailController,
    required this.passwordController,
    required this.phoneController,
  });

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  String? _selectedGender;
  bool _isPasswordVisible = false;
 // Currency? _selectedCurrency;
  //String? _selectedGender;
  String? _selectedCurrencySymbol; // ✅ ₹ $ ¥
  bool isValidator = false;
  bool _isLoading = false; // ✅ Loading state
  final SignUpAuthService _authService = SignUpAuthService(); // ✅ API service

  String countryCodeToEmoji(String countryCode) {
    if (countryCode.length != 2) return '';
    return String.fromCharCodes(
      countryCode.toUpperCase().codeUnits.map((codeUnit) => codeUnit + 127397),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;
        final isTablet = screenWidth > 600;

        return ScreenUtilInit(
          designSize: isTablet ? const Size(834, 1194) : const Size(390, 844),
          minTextAdapt: true,
          builder: (context, child) {
            final isDarkMode = Theme.of(context).brightness == Brightness.dark;

            return Container(
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.black : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(40.r),
                  topRight: Radius.circular(40.r),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.only(left: 15.w, right: 15.w, top: 10.h),
                child: SingleChildScrollView(
                  child: Form(
                    key: widget.formKey,
                    child: Column(
                      children: [
                        SizedBox(height: 8.h),
                        _buildInputField(
                          controller: widget.fullNameController,
                          hintText: 'Full name',
                          icon: Icons.person_outline,
                        ),
                        SizedBox(height: 8.h),
                        _buildInputField(
                          controller: widget.emailController,
                          hintText: 'Email',
                          icon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        SizedBox(height: 8.h),
                        _buildInputField(
                          controller: widget.passwordController,
                          hintText: 'Password',
                          icon: Icons.lock_outline,
                          obscureText: true,
                        ),
                        SizedBox(height: 8.h),
                        _buildInputField(
                          controller: widget.phoneController,
                          hintText: 'Phone number',
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        SizedBox(height: 8.h),
                        _buildGenderDropdown(),
                        SizedBox(height: 8.h),
                        _buildCurrencyDropdown(),
                        SizedBox(height: 20.h),
                        _buildSignUpButton(context),
                        SizedBox(height: 20.h),
                        _buildDivider(),
                        SizedBox(height: 20.h),
                        _buildSocialButtons(context),
                        isDarkMode
                            ? SizedBox(height: 0)
                            : SizedBox(height: screenHeight > 600 ? 88.h : 40.h),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ------------------ Currency Dropdown ------------------

  Widget _buildCurrencyDropdown() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return FormField<String>(
      validator: (value) {
        if (_selectedCurrencySymbol == null) {
          return "Please select currency";
        }
        return null;
      },
      builder: (FormFieldState<String> field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 50.h,
              decoration: BoxDecoration(
                color: isDarkMode
                    ? Theme.of(context).scaffoldBackgroundColor
                    : Colors.grey[50],
                borderRadius: BorderRadius.circular(15.r),
                border: Border.all(color: Colors.grey[400]!, width: 1.5.w),
              ),
              child: InkWell(
                onTap: () {
                  showCurrencyPicker(
                    context: context,
                    showFlag: true,
                    showCurrencyName: true,
                    showCurrencyCode: false,
                    onSelect: (Currency currency) {
                      setState(() {
                        _selectedCurrencySymbol = currency.symbol; // ✅ SAVE
                      });
                      field.didChange(currency.symbol);
                    },
                  );
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15.w),
                  child: Row(
                    children: [
                      Icon(
                        Icons.monetization_on_outlined,
                        color: isDarkMode
                            ? Colors.white
                            : Theme.of(context).colorScheme.primary,
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Text(
                          _selectedCurrencySymbol ?? "Select Currency",
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: _selectedCurrencySymbol == null
                                ? (isDarkMode
                                ? Colors.white
                                : Colors.grey[600])
                                : (isDarkMode
                                ? Colors.white
                                : Colors.black),
                          ),
                        ),
                      ),
                      Icon(Icons.arrow_drop_down, color: Colors.grey[400]!),
                    ],
                  ),
                ),
              ),
            ),

            if (field.hasError)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                child: Text(
                  field.errorText!,
                  style: TextStyle(color: Colors.red, fontSize: 12.sp),
                ),
              ),
          ],
        );
      },
    );
  }




  // Widget _buildCurrencyDropdown() {
  //   final isDarkMode = Theme.of(context).brightness == Brightness.dark;
  //
  //   return FormField<Currency>(
  //     validator: (value) {
  //       if (_selectedCurrency == null) {
  //         return "Please select currency";
  //       }
  //       return null;
  //     },
  //     builder: (FormFieldState<Currency> field) {
  //       return Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Container(
  //             height: 50.h,
  //             decoration: BoxDecoration(
  //               color: isDarkMode
  //                   ? Theme.of(context).scaffoldBackgroundColor
  //                   : Colors.grey[50],
  //               borderRadius: BorderRadius.circular(15.r),
  //               border: Border.all(color: Colors.grey[400]!, width: 1.5.w),
  //             ),
  //             child: InkWell(
  //               onTap: () {
  //                 showCurrencyPicker(
  //                   context: context,
  //                   showFlag: true,
  //                   showCurrencyName: true,
  //                   showCurrencyCode: true,
  //                   onSelect: (Currency currency) {
  //                     setState(() {
  //                       _selectedCurrency = currency;
  //                     });
  //                     field.didChange(currency);
  //                   },
  //                 );
  //               },
  //               child: Padding(
  //                 padding: EdgeInsets.symmetric(horizontal: 15.w),
  //                 child: Row(
  //                   children: [
  //                     Icon(
  //                       Icons.monetization_on_outlined,
  //                       color: isDarkMode
  //                           ? Colors.white
  //                           : Theme.of(context).colorScheme.primary,
  //                     ),
  //                     SizedBox(width: 10.w),
  //                     Expanded(
  //                       child: Text(
  //                         _selectedCurrency == null
  //                             ? "Select Currency"
  //                             : "${countryCodeToEmoji(_selectedCurrency!.code.substring(0, 2))}  ${_selectedCurrency!.code} - ${_selectedCurrency!.name}",
  //                         style: TextStyle(
  //                           fontSize: 13.sp,
  //                           color: _selectedCurrency == null
  //                               ? (isDarkMode ? Colors.white : Colors.grey[600])
  //                               : (isDarkMode ? Colors.white : Colors.black),
  //                         ),
  //                         overflow: TextOverflow.ellipsis,
  //                       ),
  //                     ),
  //                     Icon(Icons.arrow_drop_down, color: Colors.grey[400]!),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           ),
  //           if (field.hasError)
  //             Padding(
  //               padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
  //               child: Text(
  //                 field.errorText!,
  //                 style: TextStyle(color: Colors.red, fontSize: 12.sp),
  //               ),
  //             ),
  //         ],
  //       );
  //     },
  //   );
  // }

  // ------------------ Gender Dropdown ------------------
  Widget _buildGenderDropdown() {
    String? errorText;
    return StatefulBuilder(
      builder: (context, setState) {
        final isDarkMode = Theme.of(context).brightness == Brightness.dark;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 50.h,
              decoration: BoxDecoration(
                color: isDarkMode
                    ? Theme.of(context).scaffoldBackgroundColor
                    : Colors.grey[50],
                borderRadius: BorderRadius.circular(15.r),
                border: Border.all(color: Colors.grey[400]!, width: 1.5.w),
              ),
              child: DropdownButtonFormField<String>(
                value: _selectedGender,
                decoration: InputDecoration(
                  prefixIcon: Icon(
                    Icons.people_outline,
                    color: isDarkMode
                        ? Colors.white
                        : Theme.of(context).colorScheme.primary,
                    size: 22.w,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 20.w),
                  errorStyle: const TextStyle(height: 0),
                ),
                hint: Text(
                  "Select Gender",
                  style: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.grey[600],
                    fontSize: 12.sp,
                  ),
                ),
                padding: EdgeInsets.only(top: 12.h),
                items: ["Male", "Female", "Other"]
                    .map(
                      (gender) => DropdownMenuItem(
                    value: gender,
                    child: Text(gender, style: TextStyle(fontSize: 14.sp)),
                  ),
                )
                    .toList(),
                validator: (value) {
                  String? message;
                  if (value == null || value.isEmpty) {
                    message = 'Please select gender';
                  }
                  setState(() => errorText = message);
                  return null;
                },
                onChanged: (value) {
                  setState(() {
                    _selectedGender = value;
                    errorText = null;
                  });
                },
              ),
            ),
            if (errorText != null)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Text(
                  errorText!,
                  style: TextStyle(color: Colors.red, fontSize: 12.sp),
                ),
              ),
          ],
        );
      },
    );
  }

  // ------------------ Input Field ------------------
  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    String? errorText;

    return StatefulBuilder(
      builder: (context, setState) {
        final isDarkMode = Theme.of(context).brightness == Brightness.dark;

        final bool isPasswordField = hintText == 'Password';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 45.h,
              decoration: BoxDecoration(
                color: isDarkMode
                    ? Theme.of(context).scaffoldBackgroundColor
                    : Colors.grey[50],
                borderRadius: BorderRadius.circular(15.r),
                border: Border.all(color: Colors.grey[400]!, width: 1.5.w),
              ),
              child: TextFormField(
                controller: controller,
                obscureText: isPasswordField
                    ? !_isPasswordVisible
                    : obscureText,
                keyboardType: keyboardType,
                decoration: InputDecoration(
                  hintText: hintText,
                  hintStyle: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.grey[600],
                    fontSize: 12.sp,
                  ),
                  prefixIcon: Icon(
                    icon,
                    color: isDarkMode
                        ? Colors.white
                        : Theme.of(context).colorScheme.primary,
                    size: 22.w,
                  ),

                  // 👁️ Suffix Eye Icon (ONLY for password)
                  suffixIcon: isPasswordField
                      ? IconButton(
                    icon: Icon(
                      _isPasswordVisible
                          ? Icons.visibility
                          : Icons.visibility_off,
                      color: isDarkMode?Colors.grey[500]:Theme.of(context).colorScheme.primary,
                    ),
                    onPressed: () {
                      setState(() {
                        _isPasswordVisible = !_isPasswordVisible;
                      });
                    },
                  )
                      : null,

                  border: InputBorder.none,
                  contentPadding:
                  EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                  errorStyle: const TextStyle(height: 0),
                ),
                validator: (value) {
                  String? message;
                  if (value == null || value.isEmpty) {
                    message = 'This field is required';
                  } else if (hintText == 'Email' && !value.contains('@')) {
                    message = 'Please enter a valid email';
                  }
                  setState(() => errorText = message);
                  return null;
                },
              ),
            ),
            if (errorText != null)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Text(
                  errorText!,
                  style: TextStyle(color: Colors.red, fontSize: 12.sp),
                ),
              ),
          ],
        );
      },
    );
  }

  // ------------------ Sign Up Button (API Integrated) ------------------
  Widget _buildSignUpButton(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: 150.w,
      height: 38.h,
      child: ElevatedButton(
        onPressed: _isLoading
            ? null
            : () async {
          if (widget.formKey.currentState!.validate()) {
            if (_selectedCurrencySymbol  == null || _selectedGender == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                      "Please select both gender and currency."),
                ),
              );
              return;
            }

            setState(() => _isLoading = true);

            final req = SignupRequest(
              name: widget.fullNameController.text.trim(),
              email: widget.emailController.text.trim(),
              password: widget.passwordController.text.trim(),
              phone: widget.phoneController.text.trim(),
              gender: _selectedGender!.toLowerCase(),
              currency: _selectedCurrencySymbol!,
            );

            // ✅ Wait for signup and get success status
            bool isSuccess =
            await _authService.signupWithSaveAndNavigate(
                req, context);

            setState(() => _isLoading = false);

            if (isSuccess) {
              // ✅ Clear fields only if signup succeeded
              widget.fullNameController.clear();
              widget.emailController.clear();
              widget.passwordController.clear();
              widget.phoneController.clear();
            }
            // ❌ Do NOT clear fields if signup failed
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: isDarkMode
              ? const Color(0xFFD44D5C)
              : Theme.of(context).colorScheme.secondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30.r),
          ),
          elevation: 3,
        ),
        child: _isLoading
            ? SizedBox(
          height: 20.h,
          width: 20.w,
          child: const CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2.2,
          ),
        )
            : Text(
          'Sign up',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ------------------ Divider + Social Buttons ------------------
  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(child: Container(height: 1.h, color: Colors.grey[300])),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Text(
            'or sign up with',
            style: TextStyle(color: Colors.grey, fontSize: 14.sp),
          ),
        ),
        Expanded(child: Container(height: 1.h, color: Colors.grey[300])),
      ],
    );
  }

  Widget _buildSocialButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildSocialButton(
            "assets/images/icon_Images/icons8-google-480.png",
            'Google',
            Colors.white,
            Colors.black87,
                () async {
              final msg = await GoogleAuthService().signInWithGoogle(); // 👈 wait

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(msg ?? "Something went wrong")),
              );
            },
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: _buildSocialButton(
            "assets/images/icon_Images/icons8-linkedin-480.png",
            'LinkedIn',
            Colors.white,
            Colors.black87,
                () async {
              final msg =
              await LinkedInAuthService().signInWithLinkedIn(context);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(msg ?? "Something went wrong")),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSocialButton(
      String image,
      String text,
      Color backgroundColor,
      Color textColor,
      VoidCallback onPressed,
      ) {
    return SizedBox(
      height: 40.h,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: backgroundColor,
          side: BorderSide(color: Colors.grey[300]!, width: 1.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        child: Row(
          children: [
            SizedBox(height: 30.h, width: 30.w, child: Image.asset(image)),
            SizedBox(width: 10.w),
            Text(
              text,
              style: TextStyle(
                color: textColor,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}















// import 'package:flutter/material.dart';
// import 'package:currency_picker/currency_picker.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import '../../Api_Models/SignUp_Model.dart';
// import '../../Api_Services/SignUp_Service.dart';
// import '../../Api_Services/google_signup_login.dart';
// import '../../Api_Services/linkedIn_signIn_linkedIn.dart';
//
// class SignUpForm extends StatefulWidget {
//   final GlobalKey<FormState> formKey;
//   final TextEditingController fullNameController;
//   final TextEditingController emailController;
//   final TextEditingController passwordController;
//   final TextEditingController phoneController;
//
//   const SignUpForm({
//     super.key,
//     required this.formKey,
//     required this.fullNameController,
//     required this.emailController,
//     required this.passwordController,
//     required this.phoneController,
//   });
//
//   @override
//   State<SignUpForm> createState() => _SignUpFormState();
// }
//
// class _SignUpFormState extends State<SignUpForm> {
//   String? _selectedGender;
//   Currency? _selectedCurrency;
//   bool isValidator = false;
//   bool _isLoading = false; // ✅ Loading state
//   final SignUpAuthService _authService = SignUpAuthService(); // ✅ API service
//
//   String countryCodeToEmoji(String countryCode) {
//     if (countryCode.length != 2) return '';
//     return String.fromCharCodes(
//       countryCode.toUpperCase().codeUnits.map((codeUnit) => codeUnit + 127397),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final screenWidth = constraints.maxWidth;
//         final screenHeight = constraints.maxHeight;
//         final isTablet = screenWidth > 600;
//
//         return ScreenUtilInit(
//           designSize: isTablet ? const Size(834, 1194) : const Size(390, 844),
//           minTextAdapt: true,
//           builder: (context, child) {
//             final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//
//             return Container(
//
//               decoration: BoxDecoration(
//                 color: isDarkMode ? Colors.black : Colors.white,
//                 borderRadius: BorderRadius.only(
//                   topLeft: Radius.circular(40.r),
//                   topRight: Radius.circular(40.r),
//                 ),
//               ),
//               child: Padding(
//                 padding: EdgeInsets.only(left: 15.w, right: 15.w, top: 10.h),
//                 child: SingleChildScrollView(
//                   child: Form(
//                     key: widget.formKey,
//                     child: Column(
//                       children: [
//                         SizedBox(height: 8.h),
//                         _buildInputField(
//                           controller: widget.fullNameController,
//                           hintText: 'Full name',
//                           icon: Icons.person_outline,
//                         ),
//                         SizedBox(height: 8.h),
//                         _buildInputField(
//                           controller: widget.emailController,
//                           hintText: 'Email',
//                           icon: Icons.email_outlined,
//                           keyboardType: TextInputType.emailAddress,
//                         ),
//                         SizedBox(height: 8.h),
//                         _buildInputField(
//                           controller: widget.passwordController,
//                           hintText: 'Password',
//                           icon: Icons.lock_outline,
//                           obscureText: true,
//                         ),
//                         SizedBox(height: 8.h),
//                         _buildInputField(
//                           controller: widget.phoneController,
//                           hintText: 'Phone number',
//                           icon: Icons.phone_outlined,
//                           keyboardType: TextInputType.phone,
//                         ),
//                         SizedBox(height: 8.h),
//                         _buildGenderDropdown(),
//                         SizedBox(height: 8.h),
//                         _buildCurrencyDropdown(),
//                         SizedBox(height: 20.h),
//                         _buildSignUpButton(context),
//                         SizedBox(height: 20.h),
//                         _buildDivider(),
//                         SizedBox(height: 20.h),
//                         _buildSocialButtons(context),
//                         isDarkMode?
//                             SizedBox(height: 0,):
//                         SizedBox(height:screenHeight>600?88.h:40.h)
//
//                         //:,
//
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//
//   // ------------------ Currency Dropdown ------------------
//   Widget _buildCurrencyDropdown() {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//
//     return FormField<Currency>(
//       validator: (value) {
//         if (_selectedCurrency == null) {
//           return "Please select currency";
//         }
//         return null;
//       },
//       builder: (FormFieldState<Currency> field) {
//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               height: 50.h,
//               decoration: BoxDecoration(
//                 color: isDarkMode
//                     ? Theme.of(context).scaffoldBackgroundColor
//                     : Colors.grey[50],
//                 borderRadius: BorderRadius.circular(15.r),
//                 border: Border.all(color: Colors.grey[400]!, width: 1.5.w),
//               ),
//               child: InkWell(
//                 onTap: () {
//                   showCurrencyPicker(
//                     context: context,
//                     showFlag: true,
//                     showCurrencyName: true,
//                     showCurrencyCode: true,
//                     onSelect: (Currency currency) {
//                       setState(() {
//                         _selectedCurrency = currency;
//                       });
//                       field.didChange(currency);
//                     },
//                   );
//                 },
//                 child: Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 15.w),
//                   child: Row(
//                     children: [
//                       Icon(
//                         Icons.monetization_on_outlined,
//                         color: isDarkMode
//                             ? Colors.white
//                             : Theme.of(context).colorScheme.primary,
//                       ),
//                       SizedBox(width: 10.w),
//                       Expanded(
//                         child: Text(
//                           _selectedCurrency == null
//                               ? "Select Currency"
//                               : "${countryCodeToEmoji(_selectedCurrency!.code.substring(0, 2))}  ${_selectedCurrency!.code} - ${_selectedCurrency!.name}",
//                           style: TextStyle(
//                             fontSize: 13.sp,
//                             color: _selectedCurrency == null
//                                 ? (isDarkMode ? Colors.white : Colors.grey[600])
//                                 : (isDarkMode ? Colors.white : Colors.black),
//                           ),
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                       Icon(Icons.arrow_drop_down, color: Colors.grey[400]!),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             if (field.hasError)
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
//                 child: Text(
//                   field.errorText!,
//                   style: TextStyle(color: Colors.red, fontSize: 12.sp),
//                 ),
//               ),
//           ],
//         );
//       },
//     );
//   }
//
//   // ------------------ Gender Dropdown ------------------
//   Widget _buildGenderDropdown() {
//     String? errorText;
//     return StatefulBuilder(
//       builder: (context, setState) {
//         final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               height: 50.h,
//               decoration: BoxDecoration(
//                 color: isDarkMode
//                     ? Theme.of(context).scaffoldBackgroundColor
//                     : Colors.grey[50],
//                 borderRadius: BorderRadius.circular(15.r),
//                 border: Border.all(color: Colors.grey[400]!, width: 1.5.w),
//               ),
//               child: DropdownButtonFormField<String>(
//                 value: _selectedGender,
//                 decoration: InputDecoration(
//                   prefixIcon: Icon(
//                     Icons.people_outline,
//                     color: isDarkMode
//                         ? Colors.white
//                         : Theme.of(context).colorScheme.primary,
//                     size: 22.w,
//                   ),
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.symmetric(horizontal: 20.w),
//                   errorStyle: const TextStyle(height: 0),
//                 ),
//                 hint: Text(
//                   "Select Gender",
//                   style: TextStyle(
//                     color: isDarkMode ? Colors.white : Colors.grey[600],
//                     fontSize: 12.sp,
//                   ),
//                 ),
//                 padding: EdgeInsets.only(top: 12.h),
//                 items: ["Male", "Female", "Other"]
//                     .map(
//                       (gender) => DropdownMenuItem(
//                     value: gender,
//                     child: Text(gender, style: TextStyle(fontSize: 14.sp)),
//                   ),
//                 )
//                     .toList(),
//                 validator: (value) {
//                   String? message;
//                   if (value == null || value.isEmpty) {
//                     message = 'Please select gender';
//                   }
//                   setState(() => errorText = message);
//                   return null;
//                 },
//                 onChanged: (value) {
//                   setState(() {
//                     _selectedGender = value;
//                     errorText = null;
//                   });
//                 },
//               ),
//             ),
//             if (errorText != null)
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 12.w),
//                 child: Text(
//                   errorText!,
//                   style: TextStyle(color: Colors.red, fontSize: 12.sp),
//                 ),
//               ),
//           ],
//         );
//       },
//     );
//   }
//
//   // ------------------ Input Field ------------------
//   Widget _buildInputField({
//     required TextEditingController controller,
//     required String hintText,
//     required IconData icon,
//     bool obscureText = false,
//     TextInputType keyboardType = TextInputType.text,
//   }) {
//     String? errorText;
//     return StatefulBuilder(
//       builder: (context, setState) {
//         final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               height: 45.h,
//               decoration: BoxDecoration(
//                 color: isDarkMode
//                     ? Theme.of(context).scaffoldBackgroundColor
//                     : Colors.grey[50],
//                 borderRadius: BorderRadius.circular(15.r),
//                 border: Border.all(color: Colors.grey[400]!, width: 1.5.w),
//               ),
//               child: TextFormField(
//                 controller: controller,
//                 obscureText: obscureText,
//                 keyboardType: keyboardType,
//                 decoration: InputDecoration(
//                   hintText: hintText,
//                   hintStyle: TextStyle(
//                     color: isDarkMode ? Colors.white : Colors.grey[600],
//                     fontSize: 12.sp,
//                   ),
//                   prefixIcon: Icon(
//                     icon,
//                     color: isDarkMode
//                         ? Colors.white
//                         : Theme.of(context).colorScheme.primary,
//                     size: 22.w,
//                   ),
//                   border: InputBorder.none,
//                   contentPadding:
//                   EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
//                   errorStyle: const TextStyle(height: 0),
//                 ),
//                 validator: (value) {
//                   String? message;
//                   if (value == null || value.isEmpty) {
//                     message = 'This field is required';
//                   } else if (hintText == 'Email' &&
//                       value != null &&
//                       !value.contains('@')) {
//                     message = 'Please enter a valid email';
//                   }
//                   setState(() => errorText = message);
//                   return null;
//                 },
//               ),
//             ),
//             if (errorText != null)
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 12.w),
//                 child: Text(
//                   errorText!,
//                   style: TextStyle(color: Colors.red, fontSize: 12.sp),
//                 ),
//               ),
//           ],
//         );
//       },
//     );
//   }
//
//   // ------------------ Sign Up Button (API Integrated) ------------------
//   Widget _buildSignUpButton(BuildContext context) {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//
//     return SizedBox(
//       width: 150.w,
//       height: 38.h,
//       child: ElevatedButton(
//         onPressed: _isLoading
//             ? null
//             : () async {
//           if (widget.formKey.currentState!.validate()) {
//             if (_selectedCurrency == null || _selectedGender == null) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(
//                   content:
//                   Text("Please select both gender and currency."),
//                 ),
//               );
//               return;
//             }
//
//             setState(() => _isLoading = true);
//
//             final req = SignupRequest(
//               name: widget.fullNameController.text.trim(),
//               email: widget.emailController.text.trim(),
//               password: widget.passwordController.text.trim(),
//               phone: widget.phoneController.text.trim(),
//               gender: _selectedGender!.toLowerCase(),
//               currency: _selectedCurrency!.code,
//             );
//
//             // ✅ Pass context and await, no return value
//             await _authService.signupWithSaveAndNavigate(req, context);
//
//             setState(() => _isLoading = false);
//
//             // ✅ Clear fields after navigation / success
//             widget.fullNameController.clear();
//             widget.emailController.clear();
//             widget.passwordController.clear();
//             widget.phoneController.clear();
//           }
//         },
//         style: ElevatedButton.styleFrom(
//           backgroundColor: isDarkMode
//               ? const Color(0xFFD44D5C)
//               : Theme.of(context).colorScheme.secondary,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(30.r),
//           ),
//           elevation: 3,
//         ),
//         child: _isLoading
//             ? SizedBox(
//           height: 20.h,
//           width: 20.w,
//           child: const CircularProgressIndicator(
//             color: Colors.white,
//             strokeWidth: 2.2,
//           ),
//         )
//             : Text(
//           'Sign up',
//           style: TextStyle(
//             color: Colors.white,
//             fontSize: 16.sp,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       ),
//     );
//   }
//
//
//   // ------------------ Divider + Social Buttons ------------------
//   Widget _buildDivider() {
//     return Row(
//       children: [
//         Expanded(child: Container(height: 1.h, color: Colors.grey[300])),
//         Padding(
//           padding: EdgeInsets.symmetric(horizontal: 20.w),
//           child: Text(
//             'or sign up with',
//             style: TextStyle(color: Colors.grey, fontSize: 14.sp),
//           ),
//         ),
//         Expanded(child: Container(height: 1.h, color: Colors.grey[300])),
//       ],
//     );
//   }
//
//   Widget _buildSocialButtons(BuildContext context) {
//     return Row(
//       children: [
//         Expanded(
//           child: _buildSocialButton(
//             "assets/images/icon_Images/icons8-google-480.png",
//             'Google',
//             Colors.white,
//             Colors.black87,
//                 () async {
//               final msg = await GoogleAuthService().signInWithGoogle(); // 👈 wait karo
//
//               ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(content: Text(msg ?? "Something went wrong")),
//               );
//             },
//           ),
//         ),
//         SizedBox(width: 10.w),
//         Expanded(
//           child: _buildSocialButton(
//             "assets/images/icon_Images/icons8-linkedin-480.png",
//             'LinkedIn',
//             Colors.white,
//             Colors.black87,
//                 () async {
//               final msg =
//               await LinkedInAuthService().signInWithLinkedIn(context);
//
//               ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(content: Text(msg ?? "Something went wrong")),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildSocialButton(
//       String image,
//       String text,
//       Color backgroundColor,
//       Color textColor,
//       VoidCallback onPressed,
//       ) {
//     return SizedBox(
//       height: 40.h,
//       child: OutlinedButton(
//         onPressed: onPressed,
//         style: OutlinedButton.styleFrom(
//           backgroundColor: backgroundColor,
//           side: BorderSide(color: Colors.grey[300]!, width: 1.w),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12.r),
//           ),
//         ),
//         child: Row(
//           children: [
//             SizedBox(height: 30.h, width: 30.w, child: Image.asset(image)),
//             SizedBox(width: 10.w),
//             Text(
//               text,
//               style: TextStyle(
//                 color: textColor,
//                 fontSize: 14.sp,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }








































// import 'package:flutter/material.dart';
// import 'package:currency_picker/currency_picker.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// class SignUpForm extends StatefulWidget {
//   final GlobalKey<FormState> formKey;
//   final TextEditingController fullNameController;
//   final TextEditingController emailController;
//   final TextEditingController passwordController;
//   final TextEditingController phoneController;
//
//   const SignUpForm({
//     super.key,
//     required this.formKey,
//     required this.fullNameController,
//     required this.emailController,
//     required this.passwordController,
//     required this.phoneController,
//   });
//
//   @override
//   State<SignUpForm> createState() => _SignUpFormState();
// }
//
// class _SignUpFormState extends State<SignUpForm> {
//   String? _selectedGender;
//   Currency? _selectedCurrency;
//   bool isValidator = false; // ✅ NEW VARIABLE
//
//   String countryCodeToEmoji(String countryCode) {
//     if (countryCode.length != 2) return '';
//     return String.fromCharCodes(
//       countryCode.toUpperCase().codeUnits.map((codeUnit) => codeUnit + 127397),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final screenWidth = constraints.maxWidth;
//         final screenHeight = constraints.maxHeight;
//         final isTablet = screenWidth > 600;
//
//         return ScreenUtilInit(
//           designSize: isTablet ? const Size(834, 1194) : const Size(390, 844),
//           minTextAdapt: true,
//           builder: (context, child) {
//             final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//
//             return Container(
//               // margin: EdgeInsets.only(top: 8.h),
//               decoration: BoxDecoration(
//                 color: isDarkMode?Colors.black:Colors.white,
//
//                 borderRadius:  BorderRadius.only(
//                   topLeft: Radius.circular(40.r),
//                   topRight: Radius.circular(40.r),
//                 ),
//               ),
//
//               child: Padding(
//                 padding: EdgeInsets.only(left: 15.w,right: 15.w,top: 10.h),
//                 child: Container(
//                   padding: EdgeInsets.only(
// ///////////////////////////////////////////////////////////////////////
//                      bottom:screenHeight>800
//                          ? MediaQuery.of(context).size.height * .071
//                          :MediaQuery.of(context).size.height * .071,
//                   ), ////////////////
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.only(
//                       topLeft: Radius.circular(40.r),
//                       topRight: Radius.circular(40.r),
//                     ),
//                     //  border: (
//                     // //   // color: isDarkMode
//                     // //   //     ? const Color(0xFFD44D5C)
//                     // //   //     : Colors.transparent,
//                     // //   // width: 4.w,
//                     // ),
//                   ),
//                   child: Padding(
//                     padding: EdgeInsets.symmetric(
//                      // horizontal: 15.w,
//                       //vertical: 15.h,
//                     ),
//                     child: Form(
//                       key: widget.formKey,
//                       child: Column(
//                         children: [
//                           SizedBox(height: 8.h),
//                           _buildInputField(
//                             controller: widget.fullNameController,
//                             hintText: 'Full name',
//                             icon: Icons.person_outline,
//                           ),
//                           SizedBox(height: 8.h),
//                           _buildInputField(
//                             controller: widget.emailController,
//                             hintText: 'Email',
//                             icon: Icons.email_outlined,
//                             keyboardType: TextInputType.emailAddress,
//                           ),
//                           SizedBox(height: 8.h),
//                           _buildInputField(
//                             controller: widget.passwordController,
//                             hintText: 'Password',
//                             icon: Icons.lock_outline,
//                             obscureText: true,
//                           ),
//                           SizedBox(height: 8.h),
//                           _buildInputField(
//                             controller: widget.phoneController,
//                             hintText: 'Phone number',
//                             icon: Icons.phone_outlined,
//                             keyboardType: TextInputType.phone,
//                           ),
//                           SizedBox(height: 8.h),
//                           _buildGenderDropdown(),
//                           SizedBox(height: 8.h),
//                           _buildCurrencyDropdown(),
//                           SizedBox(height: 20.h),
//                           _buildSignUpButton(context),
//                           SizedBox(height: 20.h),
//                           _buildDivider(),
//                           SizedBox(height: 20.h),
//                           _buildSocialButtons(context),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//
//   // ------------------ Currency Dropdown ------------------
//   Widget _buildCurrencyDropdown() {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//
//     return FormField<Currency>(
//       validator: (value) {
//         if (_selectedCurrency == null) {
//           return "Please select currency";
//         }
//         return null;
//       },
//       builder: (FormFieldState<Currency> field) {
//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               height: 50.h,
//               decoration: BoxDecoration(
//                 color: isDarkMode
//                     ? Theme.of(context).scaffoldBackgroundColor
//                     : Colors.grey[50],
//                 borderRadius: BorderRadius.circular(15.r),
//                 border: Border.all(color: Colors.grey[400]!, width: 1.5.w),
//               ),
//               child: InkWell(
//                 onTap: () {
//                   showCurrencyPicker(
//                     context: context,
//                     showFlag: true,
//                     showCurrencyName: true,
//                     showCurrencyCode: true,
//                     onSelect: (Currency currency) {
//                       setState(() {
//                         _selectedCurrency = currency;
//                       });
//                       field.didChange(currency);
//                     },
//                   );
//                 },
//                 child: Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 15.w),
//                   child: Row(
//                     children: [
//                       Icon(
//                         Icons.monetization_on_outlined,
//                         color: isDarkMode
//                             ? Colors.white
//                             : Theme.of(context).colorScheme.primary,
//                       ),
//                       SizedBox(width: 10.w),
//                       Expanded(
//                         child: Text(
//                           _selectedCurrency == null
//                               ? "Select Currency"
//                               : "${countryCodeToEmoji(_selectedCurrency!.code.substring(0, 2))}  ${_selectedCurrency!.code} - ${_selectedCurrency!.name}",
//                           style: TextStyle(
//                             fontSize: 13.sp,
//                             color: _selectedCurrency == null
//                                 ? (isDarkMode ? Colors.white : Colors.grey[600])
//                                 : (isDarkMode ? Colors.white : Colors.black),
//                           ),
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                       Icon(Icons.arrow_drop_down, color: Colors.grey[400]!),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             if (field.hasError)
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
//                 child: Text(
//                   field.errorText!,
//                   style: TextStyle(color: Colors.red, fontSize: 12.sp),
//                 ),
//               ),
//           ],
//         );
//       },
//     );
//   }
//
//   // ------------------ Gender Dropdown ------------------
//   Widget _buildGenderDropdown() {
//     String? errorText;
//     return StatefulBuilder(
//       builder: (context, setState) {
//         final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               height: 50.h,
//               decoration: BoxDecoration(
//                 color: isDarkMode
//                     ? Theme.of(context).scaffoldBackgroundColor
//                     : Colors.grey[50],
//                 borderRadius: BorderRadius.circular(15.r),
//                 border: Border.all(color: Colors.grey[400]!, width: 1.5.w),
//               ),
//               child: DropdownButtonFormField<String>(
//                 value: _selectedGender,
//                 decoration: InputDecoration(
//                   prefixIcon: Icon(
//                     Icons.people_outline,
//                     color: isDarkMode
//                         ? Colors.white
//                         : Theme.of(context).colorScheme.primary,
//                     size: 22.w,
//                   ),
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.symmetric(horizontal: 20.w),
//                   errorStyle: const TextStyle(height: 0),
//                 ),
//                 hint: Text(
//                   "Select Gender",
//                   style: TextStyle(
//                     color: isDarkMode ? Colors.white : Colors.grey[600],
//                     fontSize: 12.sp,
//                   ),
//                 ),
//                 items: ["Male", "Female", "Other"]
//                     .map(
//                       (gender) => DropdownMenuItem(
//                         value: gender,
//                         child: Text(gender, style: TextStyle(fontSize: 14.sp)),
//                       ),
//                     )
//                     .toList(),
//                 validator: (value) {
//                   String? message;
//                   if (value == null || value.isEmpty) {
//                     message = 'Please select gender';
//                   }
//                   setState(() => errorText = message);
//                   return null;
//                 },
//                 onChanged: (value) {
//                   setState(() {
//                     _selectedGender = value;
//                     errorText = null;
//                   });
//                 },
//               ),
//             ),
//             if (errorText != null)
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 12.w),
//                 child: Text(
//                   errorText!,
//                   style: TextStyle(color: Colors.red, fontSize: 12.sp),
//                 ),
//               ),
//           ],
//         );
//       },
//     );
//   }
//
//   // ------------------ Input Field ------------------
//   Widget _buildInputField({
//     required TextEditingController controller,
//     required String hintText,
//     required IconData icon,
//     bool obscureText = false,
//     TextInputType keyboardType = TextInputType.text,
//   }) {
//     String? errorText;
//     return StatefulBuilder(
//       builder: (context, setState) {
//         final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               height: 45.h,
//               decoration: BoxDecoration(
//                 color: isDarkMode
//                     ? Theme.of(context).scaffoldBackgroundColor
//                     : Colors.grey[50],
//                 borderRadius: BorderRadius.circular(15.r),
//                 border: Border.all(color: Colors.grey[400]!, width: 1.5.w),
//               ),
//               child: TextFormField(
//                 controller: controller,
//                 obscureText: obscureText,
//                 keyboardType: keyboardType,
//                 decoration: InputDecoration(
//                   hintText: hintText,
//                   hintStyle: TextStyle(
//                     color: isDarkMode ? Colors.white : Colors.grey[600],
//                     fontSize: 12.sp,
//                   ),
//                   prefixIcon: Icon(
//                     icon,
//                     color: isDarkMode
//                         ? Colors.white
//                         : Theme.of(context).colorScheme.primary,
//                     size: 22.w,
//                   ),
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.symmetric(horizontal: 20.w,
//                       vertical:isValidator
//                           ? MediaQuery.of(context).size.width * .025
//                           : MediaQuery.of(context).size.width * .025
//                   ),
//                   errorStyle: const TextStyle(height: 0),
//                 ),
//                 validator: (value) {
//                   String? message;
//                   if (value == null || value.isEmpty) {
//                     message = 'This field is required';
//                   }
//                   if (hintText == 'Email' &&
//                       value != null &&
//                       !value.contains('@')) {
//                     message = 'Please enter a valid email';
//                   }
//                   setState(() => errorText = message);
//                   return null;
//                 },
//               ),
//             ),
//             if (errorText != null)
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 12.w),
//                 child: Text(
//                   errorText!,
//                   style: TextStyle(color: Colors.red, fontSize: 12.sp),
//                 ),
//               ),
//           ],
//         );
//       },
//     );
//   }
//
//   // ------------------ Sign Up Button ------------------
//   Widget _buildSignUpButton(BuildContext context) {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//     return SizedBox(
//       width: 150.w,
//       height: 38.h,
//       child: ElevatedButton(
//         onPressed: () {
//           if (widget.formKey.currentState!.validate()) {
//             if (_selectedCurrency == null) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(content: Text("Please select a currency")),
//               );
//               setState(() {
//                 isValidator = true; // ✅ FORM VALID => change padding
//               });
//               return;
//             }
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                 content: Text(
//                   'Sign up with ${_selectedCurrency!.code} - ${_selectedCurrency!.name}',
//                 ),
//               ),
//             );
//           }
//         },
//         style: ElevatedButton.styleFrom(
//           backgroundColor: isDarkMode
//               ? const Color(0xFFD44D5C)
//               : Theme.of(context).colorScheme.secondary,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(30.r),
//           ),
//           elevation: 3,
//         ),
//         child: Text(
//           'Sign up',
//           style: TextStyle(
//             color: Colors.white,
//             fontSize: 16.sp,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ------------------ Divider + Social Buttons ------------------
//   Widget _buildDivider() {
//     return Row(
//       children: [
//         Expanded(
//           child: Container(height: 1.h, color: Colors.grey[300]),
//         ),
//         Padding(
//           padding: EdgeInsets.symmetric(horizontal: 20.w),
//           child: Text(
//             'or sign up with',
//             style: TextStyle(color: Colors.grey, fontSize: 14.sp),
//           ),
//         ),
//         Expanded(
//           child: Container(height: 1.h, color: Colors.grey[300]),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildSocialButtons(BuildContext context) {
//     return Row(
//       children: [
//         Expanded(
//           child: _buildSocialButton(
//             "assets/images/icon_Images/icons8-google-480.png",
//             'Google',
//             Colors.white,
//             Colors.black87,
//             () {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(
//                   content: Text('Google sign up would be implemented here'),
//                 ),
//               );
//             },
//           ),
//         ),
//         SizedBox(width: 10.w),
//         Expanded(
//           child: _buildSocialButton(
//             "assets/images/icon_Images/icons8-linkedin-480.png",
//             'LinkedIn',
//             Colors.white,
//             Colors.black87,
//             () {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(
//                   content: Text('LinkedIn sign up would be implemented here'),
//                 ),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildSocialButton(
//     String image,
//     String text,
//     Color backgroundColor,
//     Color textColor,
//     VoidCallback onPressed,
//   ) {
//     return SizedBox(
//       height: 40.h,
//       child: OutlinedButton(
//         onPressed: onPressed,
//         style: OutlinedButton.styleFrom(
//           backgroundColor: backgroundColor,
//           side: BorderSide(color: Colors.grey[300]!, width: 1.w),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12.r),
//           ),
//         ),
//         child: Row(
//           children: [
//             SizedBox(
//               height: 30.h,
//               width: 30.w,
//               child: Image.asset(image, fit: BoxFit.cover),
//             ),
//             SizedBox(width: 10.w),
//             Text(
//               text,
//               style: TextStyle(
//                 color: textColor,
//                 fontSize: 14.sp,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:currency_picker/currency_picker.dart';
//
// class SignUpForm extends StatefulWidget {
//   final GlobalKey<FormState> formKey;
//   final TextEditingController fullNameController;
//   final TextEditingController emailController;
//   final TextEditingController passwordController;
//   final TextEditingController phoneController;
//
//   const SignUpForm({
//     super.key,
//     required this.formKey,
//     required this.fullNameController,
//     required this.emailController,
//     required this.passwordController,
//     required this.phoneController,
//   });
//
//   @override
//   State<SignUpForm> createState() => _SignUpFormState();
// }
//
// class _SignUpFormState extends State<SignUpForm> {
//   String? _selectedGender;
//   Currency? _selectedCurrency;
//
//   // Country code → flag emoji converter
//   String countryCodeToEmoji(String countryCode) {
//     if (countryCode.length != 2) return '';
//     return String.fromCharCodes(
//       countryCode.toUpperCase().codeUnits.map((codeUnit) => codeUnit + 127397),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//     return Container(
//       margin: const EdgeInsets.only(top: 8),
//       decoration: BoxDecoration(
//         color: isDarkMode
//             ? Theme.of(context).colorScheme.primary
//             : Colors.white,
//         borderRadius: const BorderRadius.only(
//           topLeft: Radius.circular(30),
//           topRight: Radius.circular(30),
//         ),
//       ),
//
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 15.0),
//         child: Container(
//           padding: EdgeInsets.only(bottom: MediaQuery.of(context).size.height * .14),//////////////////
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.only(
//               topLeft: Radius.circular(40),
//               topRight: Radius.circular(40),
//             ),
//             border: Border.all(
//               color: isDarkMode ? Color(0xFFD44D5C) : Colors.transparent,
//               width: 4,
//             ),
//           ),
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 15),
//             child: Form(
//               key: widget.formKey,
//               child: Column(
//                 children: [
//                   const SizedBox(height: 8),
//                   _buildInputField(
//                     controller: widget.fullNameController,
//                     hintText: 'Full name',
//                     icon: Icons.person_outline,
//                   ),
//                   const SizedBox(height: 8),
//                   _buildInputField(
//                     controller: widget.emailController,
//                     hintText: 'Email',
//                     icon: Icons.email_outlined,
//                     keyboardType: TextInputType.emailAddress,
//                   ),
//                   const SizedBox(height: 8),
//                   _buildInputField(
//                     controller: widget.passwordController,
//                     hintText: 'Password',
//                     icon: Icons.lock_outline,
//                     obscureText: true,
//                   ),
//                   const SizedBox(height: 8),
//                   _buildInputField(
//                     controller: widget.phoneController,
//                     hintText: 'Phone number',
//                     icon: Icons.phone_outlined,
//                     keyboardType: TextInputType.phone,
//                   ),
//                   const SizedBox(height: 8),
//                   _buildGenderDropdown(),
//                   const SizedBox(height: 8),
//                   _buildCurrencyDropdown(), // 🔹 Currency Dropdown Added
//                   const SizedBox(height: 20),
//                   _buildSignUpButton(context),
//                   const SizedBox(height: 20),
//                   _buildDivider(),
//                   const SizedBox(height: 20),
//                   _buildSocialButtons(context),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//
//     );
//   }
//
//   // ------------------ Currency Dropdown ------------------
//   Widget _buildCurrencyDropdown() {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//
//     return FormField<Currency>(
//       validator: (value) {
//         if (_selectedCurrency == null) {
//           return "Please select currency";
//         }
//         return null;
//       },
//       builder: (FormFieldState<Currency> field) {
//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               height: MediaQuery.of(context).size.width * .12,////////////////////////////
//               decoration: BoxDecoration(
//                 color: isDarkMode
//                     ? Theme.of(context).scaffoldBackgroundColor
//                     : Colors.grey[50],
//                 borderRadius: BorderRadius.circular(15),
//                 border: Border.all(color: Colors.grey[400]!, width: 1.5),
//               ),
//               child: InkWell(
//                 onTap: () {
//                   showCurrencyPicker(
//                     context: context,
//                     showFlag: true,
//                     showCurrencyName: true,
//                     showCurrencyCode: true,
//                     onSelect: (Currency currency) {
//                       _selectedCurrency = currency;
//                       field.didChange(
//                         currency,
//                       ); // update karega aur error hata dega
//                     },
//                   );
//                 },
//                 child: Padding(
//                   padding: EdgeInsets.only(
//                     left: 15.0,
//                     right: MediaQuery.of(context).size.width * .02,
//                   ),
//                   child: Row(
//                     children: [
//                       Icon(
//                         Icons.monetization_on_outlined,
//                         color: isDarkMode
//                             ? Colors.white
//                             : Theme.of(context).colorScheme.primary,
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: Text(
//                           _selectedCurrency == null
//                               ? "Select Currency"
//                               : "${countryCodeToEmoji(_selectedCurrency!.code.substring(0, 2))}  ${_selectedCurrency!.code} - ${_selectedCurrency!.name}",
//                           style: TextStyle(
//                             fontSize: 13,
//                             color: _selectedCurrency == null
//                                 ? (isDarkMode ? Colors.white : Colors.grey[600])
//                                 : (isDarkMode ? Colors.white : Colors.black),
//                           ),
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                       Icon(Icons.arrow_drop_down, color: Colors.grey[400]!),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             if (field.hasError)
//               Padding(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 12.0,
//                   vertical: 4,
//                 ),
//                 child: Text(
//                   field.errorText!,
//                   style: const TextStyle(color: Colors.red, fontSize: 12),
//                 ),
//               ),
//           ],
//         );
//       },
//     );
//   }
//
//   // ------------------ Existing Code (Gender + Inputs + Buttons) ------------------
//   Widget _buildGenderDropdown() {
//     String? errorText;
//     return StatefulBuilder(
//       builder: (context, setState) {
//         final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               height: MediaQuery.of(context).size.width * .12,
//               decoration: BoxDecoration(
//                 color: isDarkMode
//                     ? Theme.of(context).scaffoldBackgroundColor
//                     : Colors.grey[50],
//                 borderRadius: BorderRadius.circular(15),
//                 border: Border.all(color: Colors.grey[400]!, width: 1.5),
//               ),
//               child: Padding(
//                 padding: EdgeInsets.only(right: 8.0),
//                 child: DropdownButtonFormField<String>(
//                   value: _selectedGender,
//                   decoration: InputDecoration(
//                     prefixIcon: Icon(
//                       Icons.people_outline,
//                       color: isDarkMode
//                           ? Colors.white
//                           : Theme.of(context).colorScheme.primary,
//                       size: 22,
//                     ),
//                     border: InputBorder.none,
//                     contentPadding: EdgeInsets.symmetric(
//                       horizontal: 20,
//                       vertical: MediaQuery.of(context).size.width * .025,
//                     ),
//                     errorStyle: const TextStyle(height: 0),
//                   ),
//                   hint: Text(
//                     "Select Gender",
//                     style: TextStyle(
//                       color: isDarkMode ? Colors.white : Colors.grey[600],
//                       fontSize: 12,
//                     ),
//                   ),
//                   items: ["Male", "Female", "Other"]
//                       .map(
//                         (gender) => DropdownMenuItem(
//                           value: gender,
//                           child: Text(
//                             gender,
//                             style: const TextStyle(fontSize: 14),
//                           ),
//                         ),
//                       )
//                       .toList(),
//                   validator: (value) {
//                     String? message;
//                     if (value == null || value.isEmpty) {
//                       message = 'Please select gender';
//                     }
//                     setState(() => errorText = message);
//                     return null;
//                   },
//                   onChanged: (value) {
//                     setState(() {
//                       _selectedGender = value;
//                       errorText = null;
//                     });
//                   },
//                 ),
//               ),
//             ),
//             if (errorText != null) ...[
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 12.0),
//                 child: Text(
//                   errorText!,
//                   style: const TextStyle(color: Colors.red, fontSize: 12),
//                 ),
//               ),
//             ],
//           ],
//         );
//       },
//     );
//   }
//
//   // ------------------ Input Field (same as your code) ------------------
//   Widget _buildInputField({
//     required TextEditingController controller,
//     required String hintText,
//     required IconData icon,
//     bool obscureText = false,
//     TextInputType keyboardType = TextInputType.text,
//   }) {
//     String? errorText;
//     return StatefulBuilder(
//       builder: (context, setState) {
//         final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               height: MediaQuery.of(context).size.width * .10,
//               decoration: BoxDecoration(
//                 color: isDarkMode
//                     ? Theme.of(context).scaffoldBackgroundColor
//                     : Colors.grey[50],
//                 borderRadius: BorderRadius.circular(15),
//                 border: Border.all(color: Colors.grey[400]!, width: 1.5),
//               ),
//               child: TextFormField(
//                 controller: controller,
//                 obscureText: obscureText,
//                 keyboardType: keyboardType,
//                 decoration: InputDecoration(
//                   hintText: hintText,
//                   hintStyle: TextStyle(
//                     color: isDarkMode ? Colors.white : Colors.grey[600],
//                     fontSize: 12,
//                   ),
//                   prefixIcon: Icon(
//                     icon,
//                     color: isDarkMode
//                         ? Colors.white
//                         : Theme.of(context).colorScheme.primary,
//                     size: 22,
//                   ),
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.symmetric(
//                     horizontal: 20,
//                     vertical: MediaQuery.of(context).size.width * .005,
//                   ),
//                   errorStyle: const TextStyle(height: 0),
//                 ),
//                 validator: (value) {
//                   String? message;
//                   if (value == null || value.isEmpty) {
//                     message = 'This field is required';
//                   }
//                   if (hintText == 'Email' &&
//                       value != null &&
//                       !value.contains('@')) {
//                     message = 'Please enter a valid email';
//                   }
//                   setState(() => errorText = message);
//                   return null;
//                 },
//               ),
//             ),
//             if (errorText != null) ...[
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 12.0),
//                 child: Text(
//                   errorText!,
//                   style: const TextStyle(color: Colors.red, fontSize: 12),
//                 ),
//               ),
//             ],
//           ],
//         );
//       },
//     );
//   }
//
//   // ------------------ SignUp Button ------------------
//   Widget _buildSignUpButton(BuildContext context) {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//     return SizedBox(
//       width: MediaQuery.of(context).size.width * .4,
//       height: 38,
//       child: ElevatedButton(
//         onPressed: () {
//           if (widget.formKey.currentState!.validate()) {
//             if (_selectedCurrency == null) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(content: Text("Please select a currency")),
//               );
//               return;
//             }
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                 content: Text(
//                   'Sign up with ${_selectedCurrency!.code} - ${_selectedCurrency!.name}',
//                 ),
//               ),
//             );
//           }
//         },
//         style: ElevatedButton.styleFrom(
//           backgroundColor: isDarkMode
//               ? Color(0xFFD44D5C)
//               : Theme.of(context).colorScheme.secondary,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(30),
//           ),
//           elevation: 3,
//         ),
//         child: const Text(
//           'Sign up',
//           style: TextStyle(
//             color: Colors.white,
//             fontSize: 16,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ------------------ Divider + Social Buttons (same as your code) ------------------
//   Widget _buildDivider() {
//     return Row(
//       children: [
//         Expanded(child: Container(height: 1, color: Colors.grey[300])),
//         const Padding(
//           padding: EdgeInsets.symmetric(horizontal: 20),
//           child: Text(
//             'or sign up with',
//             style: TextStyle(color: Colors.grey, fontSize: 14),
//           ),
//         ),
//         Expanded(child: Container(height: 1, color: Colors.grey[300])),
//       ],
//     );
//   }
//
//   Widget _buildSocialButtons(BuildContext context) {
//     return Row(
//       children: [
//         Expanded(
//           child: _buildSocialButton(
//             "assets/images/icon_Images/icons8-google-480.png",
//             'Google',
//             Colors.white,
//             Colors.black87,
//             () {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(
//                   content: Text('Google sign up would be implemented here'),
//                 ),
//               );
//             },
//           ),
//         ),
//         const SizedBox(width: 10),
//         Expanded(
//           child: _buildSocialButton(
//             "assets/images/icon_Images/icons8-linkedin-480.png",
//             'LinkedIn',
//             Colors.white,
//             Colors.black87,
//             () {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(
//                   content: Text('LinkedIn sign up would be implemented here'),
//                 ),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildSocialButton(
//     String image,
//     String text,
//     Color backgroundColor,
//     Color textColor,
//     VoidCallback onPressed,
//   ) {
//     return SizedBox(
//       height: 40,
//       width: MediaQuery.of(context).size.width * .3,
//       child: OutlinedButton(
//         onPressed: onPressed,
//         style: OutlinedButton.styleFrom(
//           backgroundColor: backgroundColor,
//           side: BorderSide(color: Colors.grey[300]!, width: 1),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//         ),
//         child: Row(
//           children: [
//             SizedBox(
//               height: 30,
//               width: MediaQuery.of(context).size.width * .08,
//               child: Image.asset(image, fit: BoxFit.cover),
//             ),
//             const SizedBox(width: 10),
//             Text(
//               text,
//               style: TextStyle(
//                 color: textColor,
//                 fontSize: 14,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
