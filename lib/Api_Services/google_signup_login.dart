import 'package:dio/dio.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GoogleAuthService {
  final Dio _dio = Dio();

  // ✅ Android OAuth Client ID (Google Cloud Console se)
  static const String _androidClientId =
      "YOUR_ANDROID_CLIENT_ID.apps.googleusercontent.com";

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: _androidClientId,
    scopes: ['email', 'profile'],
  );

  // ================= GOOGLE SIGN IN =================
  Future<String?> signInWithGoogle() async {
    try {
      // 🔹 Start Google Login
      final GoogleSignInAccount? googleUser =
      await _googleSignIn.signIn();

      if (googleUser == null) {
        return "User cancelled login";
      }

      // 🔹 Authentication data
      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;

      final String? idToken = googleAuth.idToken;

      if (idToken == null) {
        return "Failed to get ID Token";
      }

      // 🔹 Basic user info
      final String? fullName = googleUser.displayName;
      final String email = googleUser.email;
      final String? profileImage = googleUser.photoUrl;
      final String googleId = googleUser.id;

      print("GOOGLE LOGIN SUCCESS");
      print("Name: $fullName");
      print("Email: $email");
      print("Google ID: $googleId");

      // 🔹 Send ID TOKEN to backend
      final response = await _dio.post(
        "https://your-backend-url.com/api/auth/google",
        data: {
          "idToken": idToken,
        },
        options: Options(
          headers: {
            "Content-Type": "application/json",
          },
        ),
      );

      // 🔹 Backend response
      final data = response.data;

      // ================= SAVE DATA LOCALLY =================
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool("isLogin", true);
      await prefs.setString("userName", fullName ?? "");
      await prefs.setString("userEmail", email);
      await prefs.setString("googleId", googleId);
      await prefs.setString("profileImage", profileImage ?? "");
      await prefs.setString("appToken", data['token']); // JWT from backend

      return "Login Success";
    } catch (e) {
      print("Google Sign-In Error: $e");
      return "Google Sign-In Failed";
    }
  }

  // ================= LOGOUT =================
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}

















// import 'dart:typed_data';
// import 'package:dio/dio.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:uiproject/shared_prefrence/SharedPrefrenceMethods.dart';
//
// class GoogleAuthService {
//   final Dio _dio = Dio();
//   SharedPreferenceMethods _prefs = SharedPreferenceMethods();
//
//   final GoogleSignIn _googleSignIn = GoogleSignIn(
//     scopes: ['email', 'profile'],
//   );
//
//   // ⭐ Download image using DIO
//   Future<Uint8List?> downloadImageAsBytes(String url) async {
//     try {
//       final response = await _dio.get(
//         url,
//         options: Options(responseType: ResponseType.bytes),
//       );
//
//       if (response.statusCode == 200) {
//         return Uint8List.fromList(response.data);
//       }
//     } catch (e) {
//       print("Image download error: $e");
//     }
//     return null;
//   }
//
//   Future<String?> signInWithGoogle() async {
//     try {
//       final googleUser = await _googleSignIn.signIn();
//
//       if (googleUser == null) {
//         return "User cancelled login";
//       }
//
//       final googleAuth = await googleUser.authentication;
//
//       // ----------- USER DATA -----------------
//       final String? fullName = googleUser.displayName;
//       final String? email = googleUser.email;
//       final String? profileImage = googleUser.photoUrl;
//       final String? googleId = googleUser.id;
//       final String? accessToken = googleAuth.accessToken;
//
//       print("GOOGLE USER DATA");
//       print("Full Name: $fullName");
//       print("Email: $email");
//       print("Profile: $profileImage");
//       print("Google ID: $googleId");
//       print("Access Token: $accessToken");
//
//       // ⭐ SAVE BASIC DATA IN SHARED PREFS
//       await _prefs.saveUserId(googleId!);
//       await _prefs.saveToken(accessToken!);
//       await _prefs.saveUserName(fullName!);
//       await _prefs.saveUserEmail(email!);
//       await _prefs.saveUserMobileNo("");
//       await _prefs.saveUserGender("");
//       await _prefs.saveIsUserLogin(true);
//
//       // ⭐ SAVE GOOGLE PROFILE IMAGE (with DIO)
//       if (profileImage != null) {
//         Uint8List? imgBytes = await downloadImageAsBytes(profileImage);
//         if (imgBytes != null) {
//           await _prefs.saveUserImage(imgBytes);
//           print("Google Profile Image Saved to SharedPreferences!");
//         } else {
//           print("Failed to save Google image.");
//         }
//       }
//
//       // ----------- SEND TO BACKEND ---------------
//       final response = await _dio.post(
//         "https://your-backend-url.com/api/auth/google",
//         data: {
//           "fullName": fullName,
//           "email": email,
//           "profileImage": profileImage,
//           "googleId": googleId,
//           "accessToken": accessToken,
//         },
//         options: Options(headers: {
//           "Content-Type": "application/json",
//         }),
//       );
//
//       print("SERVER RESPONSE: ${response.data}");
//
//       return response.data['message'] ?? "Login success";
//     } catch (e) {
//       print("Google Sign In Error: $e");
//       return "Google Sign-In Error";
//     }
//   }
// }















// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:dio/dio.dart';
// import 'package:uiproject/shared_prefrence/SharedPrefrenceMethods.dart';
//
// class GoogleAuthService {
//   final Dio _dio = Dio();
//
//
// SharedPreferenceMethods _prefs=new SharedPreferenceMethods();
//   final GoogleSignIn _googleSignIn = GoogleSignIn(
//     scopes: [
//       'email',
//       'profile',
//     ],
//   );
//
//   Future<String?> signInWithGoogle() async {
//     try {
//       final googleUser = await _googleSignIn.signIn();
//
//       if (googleUser == null) {
//         return "User cancelled login";
//       }
//
//       final googleAuth = await googleUser.authentication;
//
//       // ----------- USER DATA -----------------
//       final String? fullName = googleUser.displayName; // 👈 Direct Full Name
//       final String? email = googleUser.email;
//       final String? profileImage = googleUser.photoUrl;
//       final String? googleId = googleUser.id;
//       final String? accessToken = googleAuth.accessToken;
//
//       print("GOOGLE USER DATA");
//       print("Full Name: $fullName");
//       print("Email: $email");
//       print("Profile: $profileImage");
//       print("Google ID: $googleId");
//       print("Access Token: $accessToken");
//
//       // ----------- SEND TO BACKEND ---------------
//       final response = await _dio.post(
//         "https://your-backend-url.com/api/auth/google",
//         data: {
//           "fullName": fullName,
//           "email": email,
//           "profileImage": profileImage,
//           "googleId": googleId,
//           "accessToken": accessToken,
//           "gender": null,
//           "phone": null,
//         },
//         options: Options(
//           headers: {"Content-Type": "application/json"},
//         ),
//       );
//
//
//       await _prefs.saveUserId(googleId!);
//       await _prefs.saveToken(accessToken!);
//       await _prefs.saveUserName(fullName!);
//       await _prefs.saveUserEmail(email!);
//       await _prefs.saveUserMobileNo(request.phone);
//       await _prefs.s
//
//       print("SERVER RESPONSE: ${response.data}");
//
//       return response.data['message'] ?? "Login success";
//     } catch (e) {
//       print("Google Sign In Error: $e");
//       return "Google Sign-In Error";
//     }
//   }
// }















// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:dio/dio.dart';
//
// class GoogleAuthService {
//   final Dio _dio = Dio();
//
//   final GoogleSignIn _googleSignIn = GoogleSignIn(
//     scopes: ['email', 'profile'],
//   );
//
//   Future<void> signInWithGoogle() async {
//     try {
//       final googleUser = await _googleSignIn.signIn();
//
//       if (googleUser == null) {
//         print("User cancelled login");
//         return;
//       }
//
//       final googleAuth = await googleUser.authentication;
//
//       final response = await _dio.post(
//         "https://your-backend-url.com/api/auth/google",
//         data: {
//           "idToken": googleAuth.idToken,
//         },
//         options: Options(
//           headers: {"Content-Type": "application/json"},
//         ),
//       );
//
//       print("SERVER RESPONSE: ${response.data}");
//     } catch (e) {
//       print("Google Sign In Error: $e");
//     }
//   }
// }
