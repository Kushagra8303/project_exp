import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../Api_Models/SignUp_Model.dart';
import '../shared_prefrence/SharedPrefrenceMethods.dart';

class SignUpAuthService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: "https://expense-tracker-backend-48vm.onrender.com/api/auth",
      connectTimeout: const Duration(seconds: 150),
      receiveTimeout: const Duration(seconds: 150),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
    ),
  );

  final SharedPreferenceMethods _prefs = SharedPreferenceMethods();

  /// ✅ Returns true if signup succeeds, false otherwise
  Future<bool> signupWithSaveAndNavigate(
      SignupRequest request,
      BuildContext context,
      ) async {
    try {
      print("📤 Sending Signup Request: ${jsonEncode(request.toJson())}");

      final response = await _dio.post("/signup", data: request.toJson());
      dynamic data = response.data;

      print("📥 API Response: $data"); // 🔹 Print entire API response
      print("📥 Status Code: ${response.statusCode}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        SignupResponse signupResponse = SignupResponse.fromJson(data);
        print("🔹 Parsed SignupResponse: $signupResponse");

        if (signupResponse.success) {
          final user = signupResponse.user;
          final token = signupResponse.token;

          print("🔐 TOKEN RECEIVED: $token");
          print("👤 USER RECEIVED: $user");

          if (token == null || token.isEmpty) {
            print("❌ FAILURE: TOKEN EMPTY");
            return false;
          }

          if (user == null || user["id"] == null) {
            print("❌ FAILURE: USER ID MISSING");
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("User ID missing in response")),
            );
            return false;
          }

          final String userId = user["id"].toString();
          print("👤 USER ID RECEIVED: $userId");

          // SAVE VALUES
          await _prefs.saveUserId(userId);
          await _prefs.saveToken(token);
          await _prefs.saveUserName(request.name);
          await _prefs.saveUserEmail(request.email);
          await _prefs.saveUserMobileNo(request.phone);
          await _prefs.saveUserGender(request.gender);
          await _prefs.saveUserCurrency(request.currency);
          await _prefs.saveIsUserLogin(true);

          // NAVIGATE
          Navigator.pushNamedAndRemoveUntil(context, "/home", (route) => false);

          return true;
        } else {
          print("❌ FAILURE: API returned success=false");
          print("🔹 Message from API: ${signupResponse.message}");
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(signupResponse.message)),
          );
          return false;
        }
      } else {
        print("❌ FAILURE: Status Code Not 200/201");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${response.statusCode}")),
        );
        return false;
      }
    } on DioException catch (e) {
      String msg = "Signup failed";
      if (e.response?.data != null) {
        msg = e.response?.data["message"] ?? msg;
      }
      print("❌ FAILURE: DioException");
      print("🔹 DioException Response: ${e.response?.data}");
      print("🔹 DioException Message: $msg");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
      return false;
    } catch (e) {
      print("❌ FAILURE: Unknown Exception");
      print("🔹 Exception: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
      return false;
    }
  }
}















// import 'dart:convert';
// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import '../Api_Models/SignUp_Model.dart';
// import '../shared_prefrence/SharedPrefrenceMethods.dart';
//
// class SignUpAuthService {
//   final Dio _dio = Dio(
//     BaseOptions(
//       baseUrl: "https://expense-tracker-backend-48vm.onrender.com/api/auth",
//       connectTimeout: const Duration(seconds: 10),
//       receiveTimeout: const Duration(seconds: 10),
//       headers: {
//         "Content-Type": "application/json",
//         "Accept": "application/json",
//       },
//     ),
//   );
//
//   final SharedPreferenceMethods _prefs = SharedPreferenceMethods();
//
//   Future<void> signupWithSaveAndNavigate(
//       SignupRequest request,
//       BuildContext context,
//       ) async {
//     try {
//       print("📤 Sending Signup Request: ${jsonEncode(request.toJson())}");
//
//       final response = await _dio.post("/signup", data: request.toJson());
//
//       dynamic data = response.data;
//
//       if (response.statusCode == 200 || response.statusCode == 201) {
//         SignupResponse signupResponse = SignupResponse.fromJson(data);
//
//         if (signupResponse.success) {
//           final user = signupResponse.user;
//           final token = signupResponse.token;
//
//           print("🔐 TOKEN RECEIVED FROM API: $token");
//
//           if (token == null || token.isEmpty) {
//             print("❌ TOKEN EMPTY ");
//           }
//
//           if (user == null || user["id"] == null) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(content: Text("User ID missing in response")),
//             );
//             return;
//           }
//
//           final String userId = user["id"].toString();
//           print("👤 USER ID RECEIVED: $userId");
//
//           // SAVE CORRECT VALUES
//           await _prefs.saveUserId(userId);
//           await _prefs.saveToken(token!);
//           await _prefs.saveUserName(request.name);
//           await _prefs.saveUserEmail(request.email);
//           await _prefs.saveUserMobileNo(request.phone);
//           await _prefs.saveUserGender(request.gender);
//           await _prefs.saveUserCurrency(request.currency);
//
//           await _prefs.saveIsUserLogin(true);
//
//           // NAVIGATE
//           Navigator.pushNamedAndRemoveUntil(
//               context, "/home", (route) => false);
//         } else {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text(signupResponse.message)),
//           );
//         }
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Error: ${response.statusCode}")),
//         );
//       }
//     } on DioException catch (e) {
//       String msg = "Signup failed";
//
//       if (e.response?.data != null) {
//         msg = e.response?.data["message"] ?? msg;
//       }
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(msg)),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Error: $e")),
//       );
//     }
//   }
// }





















// import 'dart:convert';
// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import '../Api_Models/SignUp_Model.dart';
// import '../shared_prefrence/SharedPrefrenceMethods.dart';
// // HomePage ka import
//
// class SignUpAuthService {
//   final Dio _dio = Dio(
//     BaseOptions(
//       baseUrl: "https://expense-tracker-backend-48vm.onrender.com/api/auth",
//       connectTimeout: const Duration(seconds: 10),
//       receiveTimeout: const Duration(seconds: 10),
//       headers: {
//         "Content-Type": "application/json",
//         "Accept": "application/json",
//       },
//     ),
//   );
//
//   final SharedPreferenceMethods _prefs = SharedPreferenceMethods();
//
//   Future<void> signupWithSaveAndNavigate(
//     SignupRequest request,
//     BuildContext context,
//   ) async {
//     try {
//       print("🔹 Sending Signup Request: ${jsonEncode(request.toJson())}");
//
//       final response = await _dio.post("/signup", data: request.toJson());
//
//       dynamic data;
//
//       if (response.data is String) {
//         final raw = response.data.toString().trim();
//         if (raw.isEmpty) {
//           data = "";
//         } else {
//           try {
//             data = jsonDecode(raw);
//           } catch (e) {
//             data = raw;
//           }
//         }
//       } else {
//         data = response.data;
//       }
//
//       if (response.statusCode == 200 || response.statusCode == 201) {
//         bool success = true;
//         String message = "Signup successful.";
//
//         if (data is Map<String, dynamic>) {
//           success = data["success"] ?? true;
//           message = data["message"] ?? message;
//         } else if (data is String) {
//           message = data.trim().isEmpty ? message : data;
//         }
//
//         if (success) {
//           print("qqqqqqqqqqqq ${data.user.id}");
//           // ✅ Save to SharedPreferences
//           await _prefs.saveUserName(request.name);
//           await _prefs.saveUserEmail(request.email);
//           await _prefs.saveUserMobileNo(request.phone);
//           await _prefs.saveUserGender(request.gender);
//           await _prefs.saveUserCurrency(request.currency);
//           await _prefs.saveUserId(data.user.id);
//           await _prefs.saveIsUserLogin(true); // ✅ Save login status
//
//
//           // ✅ Navigate to HomePage
//           Navigator.pushNamedAndRemoveUntil(context, "/home", (route) => false);
//         } else {
//           ScaffoldMessenger.of(
//             context,
//           ).showSnackBar(SnackBar(content: Text(message)));
//         }
//       } else {
//         String message = data is Map<String, dynamic>
//             ? data["message"] ??
//                   "Unexpected status code: ${response.statusCode}"
//             : "Unexpected status code: ${response.statusCode}";
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text(message)));
//       }
//     } on DioException catch (e) {
//       String errorMessage = "Signup failed";
//
//       if (e.response?.data != null) {
//         if (e.response!.data is String) {
//           final raw = e.response!.data.toString().trim();
//           try {
//             final decoded = jsonDecode(raw);
//             errorMessage = decoded["message"] ?? raw;
//           } catch (_) {
//             errorMessage = raw;
//           }
//         } else {
//           errorMessage = e.response!.data["message"] ?? errorMessage;
//         }
//       } else {
//         errorMessage = e.message ?? errorMessage;
//       }
//
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text(errorMessage)));
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text("Error: $e")));
//     }
//   }
// }

