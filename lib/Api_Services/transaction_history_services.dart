import 'package:dio/dio.dart';

import '../Api_Models/transaction_History_model.dart';
import '../shared_prefrence/SharedPrefrenceMethods.dart';

class TransactionHistoryService {
  final Dio _dio = Dio();
SharedPreferenceMethods _pref=new SharedPreferenceMethods();
  final String apiUrl =
      "https://expense-tracker-backend-48vm.onrender.com/api/transactions/transaction-history";

  Future<TransactionHistoryModel?> getTransactionHistory() async {
    try {
      String? token = await _pref.getToken();

      Response response = await _dio.get(
        apiUrl,
        options: Options(
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $token",
          },
        ),
      );

      print("API RESPONSE: ${response.data}");

      return TransactionHistoryModel.fromJson(response.data);
    } catch (e) {
      print("Transaction History Error: $e");
      return null;
    }
  }


  // ---------------- STREAM FOR REALTIME INCOME + EXPENSE -----------------

  Stream<Map<String, dynamic>> getIncomeExpenseStream() async* {
    while (true) {
      final data = await getTransactionHistory();

      yield {
        "income": data?.summary?.totalIncome ?? 0,
        "expense": data?.summary?.totalExpense ?? 0,
      };

      await Future.delayed(Duration(seconds: 3)); // auto refresh every 3 sec
    }
  }


}





















// import 'package:dio/dio.dart';
// import 'package:uiproject/Api_Models/transaction_History_model.dart';
// import '../shared_prefrence/SharedPrefrenceMethods.dart';
//
// class TransactionHistoryService {
//   final Dio _dio = Dio();
//
//   final String baseUrl =
//       "https://expense-tracker-backend-48vm.onrender.com/api/transactions/transaction-history";
//
//   Future<TransactionHistoryModel?> getTransactionHistory() async {
//     try {
//       String? token = await SharedPreferenceMethods().getToken();
//
//       final response = await _dio.get(
//         baseUrl,
//         options: Options(
//           headers: {
//             "Authorization": "Bearer $token",
//             "Content-Type": "application/json",
//           },
//         ),
//       );
//
//       print("TRANSACTION HISTORY RES: ${response.data}");
//
//       return TransactionHistoryModel.fromJson(response.data);
//     } on DioException catch (e) {
//       print("TRANSACTION HISTORY ERROR: $e");
//       return null;
//     }
//   }
// }





















// import 'package:dio/dio.dart';
// import 'package:uiproject/Api_Models/transaction_History_model.dart';
// import 'package:uiproject/shared_prefrence/SharedPrefrenceMethods.dart';
//
// class TransactionHistoryService {
//   final SharedPreferenceMethods pref = SharedPreferenceMethods();
//
//   final Dio _dio = Dio(
//     BaseOptions(
//       baseUrl:
//       "https://expense-tracker-backend-48vm.onrender.com/api/transactions",
//       connectTimeout: Duration(seconds: 10),
//       receiveTimeout: Duration(seconds: 10),
//     ),
//   );
//
//   /// GET /transaction-history/:userId
//   Future<List<TransactionHistoryModel>> getTransactionHistory(String userId) async {
//     try {
//       String? token = await pref.getToken();
//
//       // 🔥 REQUIRED HOST HEADER
//       _dio.options.headers.addAll({
//         "Authorization": "Bearer $token",
//         "Host": "expense-tracker-backend-48vm.onrender.com", // <<=== HERE
//       });
//
//       Response response = await _dio.get("/transaction-history");
//
//       if (response.statusCode == 200 && response.data["success"] == true) {
//         List<dynamic> dataList = response.data["transactions"];
//
//         return dataList
//             .map((json) => TransactionHistoryModel.fromJson(json))
//             .toList();
//       } else {
//         return [];
//       }
//     } catch (e) {
//       print("❌ TRANSACTION HISTORY ERROR: $e");
//       return [];
//     }
//   }
// }













// import 'package:dio/dio.dart';
// import 'package:uiproject/Api_Models/transaction_History_model.dart';
//
//
// class TransactionHistoryService {
//   final Dio _dio = Dio(
//     BaseOptions(
//       baseUrl: "https://expense-tracker-backend-48vm.onrender.com/api/transactions",
//       connectTimeout: Duration(seconds: 10),
//       receiveTimeout: Duration(seconds: 10),
//     ),
//   );
//
//   /// --------------------------------------------------------
//   /// GET TRANSACTION HISTORY BY USER ID
//   /// --------------------------------------------------------
//   Future<List<TransactionHistoryModel>> getTransactionHistory(String userId) async {
//     try {
//       Response response = await _dio.get("/transaction-history");
//
//       if (response.statusCode == 200 && response.data["success"] == true) {
//         List<dynamic> dataList = response.data["data"];
//
//         return dataList
//             .map((json) => TransactionHistoryModel.fromJson(json))
//             .toList();
//       } else {
//         return [];
//       }
//     } catch (e) {
//       print("❌ TRANSACTION HISTORY ERROR: $e");
//       return [];
//     }
//   }
// }
