import 'package:dio/dio.dart';
import '../Api_Models/Bar_graph_model.dart';
import '../shared_prefrence/SharedPrefrenceMethods.dart';

class BarGraphService {
  static const String baseUrl =
      "https://expense-tracker-backend-48vm.onrender.com/api/expenses/bar-graph";

  final Dio _dio = Dio();
  final SharedPreferenceMethods _pref = SharedPreferenceMethods();

  /// 📊 Get Bar Graph Data
  Future<BarGraphResponse?> getBarGraphData() async {
    try {
      String? token = await _pref.getToken();

      print("🔐 BAR GRAPH TOKEN: $token");
      print("🌐 URL => $baseUrl");

      final response = await _dio.get(
        baseUrl,

        options: Options(
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $token",
          },
        ),
      );

      print("📊 BAR GRAPH RESPONSE: ${response.data}");

      if (response.statusCode == 200) {
        return BarGraphResponse.fromJson(response.data);
      }
    } catch (e) {
      print("❌ Bar Graph API Error: $e");
    }
    return null;
  }
}
