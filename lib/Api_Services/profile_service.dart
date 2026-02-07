import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import '../shared_prefrence/SharedPrefrenceMethods.dart';

class ProfileService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: "https://expense-tracker-backend-48vm.onrender.com/api",
      headers: {
        "Content-Type": "application/json",
      },
    ),
  );

  final SharedPreferenceMethods _prefs = SharedPreferenceMethods();

  /// --------------------------------------------------------
  /// UPDATE PROFILE (WEBP + Base64 + Compression)
  /// --------------------------------------------------------
  Future<bool> submitProfile({
    required String userId,
    String? name,
    String? email,
    String? phone,
    String? gender,
    String? currency,
    File? profilePic,
  }) async {
    try {
      final Map<String, dynamic> body = {};

      // 🔹 Normal fields
      if (name != null && name.isNotEmpty) body["name"] = name;
      if (email != null && email.isNotEmpty) body["email"] = email;
      if (phone != null && phone.isNotEmpty) body["phone"] = phone;
      if (gender != null && gender.isNotEmpty) body["gender"] = gender.toLowerCase();
      if (currency != null && currency.isNotEmpty) body["currency"] = currency;

      // 🔥 IMAGE → WEBP → BASE64 STRING
      if (profilePic != null) {
        final dir = await getTemporaryDirectory();
        final targetPath = '${dir.path}/profile.webp';

        final compressed = await FlutterImageCompress.compressAndGetFile(
          profilePic.absolute.path,
          targetPath,
          format: CompressFormat.webp,
          quality: 65,
        );

        if (compressed != null) {
          final bytes = await compressed.readAsBytes();
          final base64Image = base64Encode(bytes);

          debugPrint("ppppp 🧮 Base64 length => ${base64Image.length}");

          // 👇 Backend ko STRING ja rahi hai
          body["profilePicture"] = base64Image;
        }
      }

      // 🔥 API CALL
      final response =
      await _dio.put("/profiles/user/$userId", data: body);

      debugPrint("ppppp 📥 FULL RESPONSE: ${response.data}");

      if (response.statusCode == 200 && response.data["success"] == true) {
        final data = response.data["data"];
        final profile = data["profile"];
        final user = data["user"];

        debugPrint("ppppp 🧾 PROFILE OBJECT: $profile");
        debugPrint("ppppp 👤 USER OBJECT: $user");

        final image =
            user?["profilePicture"] ?? profile?["profilePicture"];

        debugPrint("ppppp ✅ SAVING IMAGE => $image");

        // 🔹 SAVE LOCAL DATA
        await _prefs.saveUserName(profile?["name"] ?? "");
        await _prefs.saveUserEmail(profile?["email"] ?? "");
        await _prefs.saveUserMobileNo(profile?["phone"] ?? "");
        await _prefs.saveUserGender(profile?["gender"] ?? "");
        await _prefs.saveUserCurrency(profile?["currency"] ?? "");

        if (image != null) {
          await _prefs.saveUserImageFilename(image);
        }

        return true;
      }

      return false;
    } catch (e) {
      debugPrint("ppppp 🔥 PROFILE ERROR: $e");
      return false;
    }
  }
}


























// import 'dart:convert';
// import 'dart:io';
// import 'package:dio/dio.dart';
// import 'package:flutter/foundation.dart';
// import '../shared_prefrence/SharedPrefrenceMethods.dart';
//
// class ProfileService {
//   final Dio _dio = Dio(
//     BaseOptions(
//       baseUrl: "https://expense-tracker-backend-48vm.onrender.com/api",
//     ),
//   );
//
//   final SharedPreferenceMethods _prefs = SharedPreferenceMethods();
//
//   /// --------------------------------------------------------
//   /// UPDATE PROFILE
//   /// PUT /profiles/user/:userId
//   /// --------------------------------------------------------
//   Future<bool> submitProfile({
//     required String userId,
//     String? name,
//     String? email,
//     String? phone,
//     String? gender,
//     String? currency,
//     File? profilePic,
//   }) async {
//     try {
//       final Map<String, dynamic> body = {};
//
//       if (name != null && name.isNotEmpty) body['name'] = name;
//       if (email != null && email.isNotEmpty) body['email'] = email;
//       if (phone != null && phone.isNotEmpty) body['phone'] = phone;
//       if (gender != null && gender.isNotEmpty) {
//         body['gender'] = gender.toLowerCase();
//       }
//       if (currency != null && currency.isNotEmpty) {
//         body['currency'] = currency;
//       }
//
//       /// ------------------------------
//       /// Convert image to Base64 string
//       /// ------------------------------
//       if (profilePic != null) {
//         final bytes = await profilePic.readAsBytes();
//         final base64Image = base64Encode(bytes);
//         final extension = profilePic.path.split('.').last;
//
//         /// ✅ Backend expects "profilePicture" as key
//         body['profilePicture'] = "data:image/$extension;base64,$base64Image";
//       }
//
//       /// ------------------------------
//       /// Send request as JSON
//       /// ------------------------------
//       final response = await _dio.put(
//         "/profiles/user/$userId",
//         data: body,
//       );
//
//       /// ------------------ DEBUG PRINT ------------------
//       debugPrint("pppppppppp 📥 FULL RESPONSE: ${response.data}");
//       debugPrint("pppppppppp 📥 DATA: ${response.data['data']}");
//       debugPrint("pppppppppp 📥 USER: ${response.data['data']['user']}");
//       debugPrint("pppppppppp 📥 PROFILE: ${response.data['data']['profile']}");
//
//       if (response.statusCode == 200) {
//         final data = response.data["data"];
//         final user = data["user"];
//         final profile = data["profile"];
//
//         /// ✅ SAVE PROFILE DATA
//         if (profile != null) {
//           await _prefs.saveUserName(profile["name"]);
//           await _prefs.saveUserEmail(profile["email"]);
//           await _prefs.saveUserMobileNo(profile["phone"]);
//           await _prefs.saveUserGender(profile["gender"]);
//           await _prefs.saveUserCurrency(profile["currency"]);
//         }
//
//         /// ✅ DECODE IMAGE if base64 returned
//         if (user != null && user["profilePicture"] != null) {
//           final profilePicBase64 = user["profilePicture"];
//           final base64Data = profilePicBase64.contains(',')
//               ? profilePicBase64.split(',').last
//               : profilePicBase64;
//
//           final bytes = base64Decode(base64Data);
//
//           /// Save decoded image in SharedPreferences
//           await _prefs.saveUserImage(bytes);
//           debugPrint("pppppppppp 📥 PROFILE IMAGE DECODED & SAVED ✅");
//         }
//
//         return true;
//       }
//
//       return false;
//     } catch (e) {
//       if (e is DioError) {
//         debugPrint("🔥 DIO ERROR: ${e.response?.data}");
//       } else {
//         debugPrint("🔥 ERROR: $e");
//       }
//       return false;
//     }
//   }
// }


class aa{}



















// import 'dart:io';
// import 'package:dio/dio.dart';
// import 'package:flutter/foundation.dart';
// import '../shared_prefrence/SharedPrefrenceMethods.dart';
//
// class ProfileService {
//   final Dio _dio = Dio(
//     BaseOptions(
//       baseUrl: "https://expense-tracker-backend-48vm.onrender.com/api",
//     ),
//   );
//
//   final SharedPreferenceMethods _prefs = SharedPreferenceMethods();
//
//   /// --------------------------------------------------------
//   /// UPDATE PROFILE
//   /// PUT /profiles/user/:userId
//   /// --------------------------------------------------------
//   Future<bool> submitProfile({
//     required String userId,
//     String? name,
//     String? email,
//     String? phone,
//     String? gender,
//     String? currency,
//     File? profilePic,
//   }) async {
//     try {
//       final Map<String, dynamic> body = {};
//
//       if (name != null && name.isNotEmpty) body['name'] = name;
//       if (email != null && email.isNotEmpty) body['email'] = email;
//       if (phone != null && phone.isNotEmpty) body['phone'] = phone;
//       if (gender != null && gender.isNotEmpty) {
//         body['gender'] = gender.toLowerCase();
//       }
//       if (currency != null && currency.isNotEmpty) {
//         body['currency'] = currency;
//       }
//
//       dynamic dataToSend;
//
//       if (profilePic != null) {
//         dataToSend = FormData.fromMap({
//           ...body,
//           "profilePic": await MultipartFile.fromFile(
//             profilePic.path,
//             filename: profilePic.path.split('/').last,
//           ),
//         });
//       } else {
//         dataToSend = body;
//       }
//
//       final response = await _dio.put(
//         "/profiles/user/$userId",
//         data: dataToSend,
//       );
//       /// ------------------ DEBUG PRINT ------------------
//       debugPrint("pppppppppp 📥 FULL RESPONSE: ${response.data}");
//       debugPrint("pppppppppp 📥 DATA: ${response.data['data']}");
//       debugPrint("pppppppppp 📥 USER: ${response.data['data']['user']}");
//       debugPrint("pppppppppp 📥 PROFILE: ${response.data['data']['profile']}");
//       /// --
//       debugPrint("📥 PROFILE UPDATE RESPONSE: ${response.data}");
//
//       if (response.statusCode == 200) {
//         final data = response.data["data"];
//         final user = data["user"];
//         final profile = data["profile"];
//
//         /// ✅ SAVE PROFILE DATA
//         if (profile != null) {
//           await _prefs.saveUserName(profile["name"]);
//           await _prefs.saveUserEmail(profile["email"]);
//           await _prefs.saveUserMobileNo(profile["phone"]);
//           await _prefs.saveUserGender(profile["gender"]);
//           await _prefs.saveUserCurrency(profile["currency"]);
//         }
//
//         /// ✅ SAVE IMAGE URL (if backend returns)
//         if (user != null && user["profilePicture"] != null) {
//           await _prefs.saveUserImage(user["profilePicture"]);
//         }
//
//         return true;
//       }
//
//       return false;
//     } catch (e) {
//       if (e is DioError) {
//         debugPrint("🔥 DIO ERROR: ${e.response?.data}");
//       }
//       return false;
//     }
//   }
// }




class aaa{}















// import 'dart:io';
// import 'package:dio/dio.dart';
// import 'package:flutter/foundation.dart';
//
// import '../shared_prefrence/SharedPrefrenceMethods.dart';
//
// class ProfileService {
//   final Dio _dio = Dio(
//     BaseOptions(
//       baseUrl: "https://expense-tracker-backend-48vm.onrender.com/api",
//     ),
//   );
//   final SharedPreferenceMethods _prefs = SharedPreferenceMethods();
//   /// --------------------------------------------------------
//   /// CREATE / UPDATE PROFILE  -> POST /profiles
//   /// --------------------------------------------------------
//   Future<bool> submitProfile({
//     required String userId,
//     String? name,
//     String? email,
//     String? phone,
//     File? profilePic,
//   }) async {
//     try {
//       Map<String, dynamic> body = {};
//
//       if (name != null && name.isNotEmpty) body['name'] = name;
//       if (email != null && email.isNotEmpty) body['email'] = email;
//       if (phone != null && phone.isNotEmpty) body['phone'] = phone;
//
//       dynamic dataToSend;
//
//       if (profilePic != null) {
//         dataToSend = FormData.fromMap({
//           ...body,
//           "profilePic": await MultipartFile.fromFile(
//             profilePic.path,
//             filename: profilePic.path.split('/').last,
//           ),
//         });
//       } else {
//         dataToSend = body;
//       }
//
//       final response = await _dio.put(
//         "/profiles/user/$userId",
//         data: dataToSend,
//       );
//
//       debugPrint("📥 PROFILE UPDATE RESPONSE: ${response.data}");
//
//       if (response.statusCode == 200) {
//         final updatedData = response.data["data"]; // backend se jo actual updated data आया
//
//         debugPrint("📥 PROFILE UPDATE SAVE TO PREFS: $updatedData");
//         debugPrint("ppppppppppppp ${updatedData["name"]}");
//         print("ppppppppppppp ${updatedData["name"]}");
//         print("ppppppppppppp ${updatedData["name"]}");
//         print("iiiiiiiiiiiiiiiii ${updatedData["profilePicture"]}");
//         print("iiiiiiiiiiiiiiiii ${updatedData["profile"]}");
//         // 🔥 Save to SharedPreferences safely
//         if (updatedData != null) {
//           if (updatedData["name"] != null) {
//             await _prefs.saveUserName(updatedData["name"]);
//           }
//           if (updatedData["email"] != null) {
//             await _prefs.saveUserEmail(updatedData["email"]);
//           }
//           if (updatedData["phone"] != null) {
//             await _prefs.saveUserMobileNo(updatedData["phone"]);
//           }
//           if (updatedData["profilePic"] != null) {
//             await _prefs.saveUserImage(updatedData["profilePic"]);
//           }
//         }
//       }
//
//       return response.statusCode == 200;
//
//     } catch (e) {
//       if (e is DioError) {
//         debugPrint("🔥 DIO ERROR DATA: ${e.response?.data}");
//       }
//       return false;
//     }
//   }
//
//
// }
//
//
//
//
