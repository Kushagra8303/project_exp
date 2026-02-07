class TransactionHistoryModel {
  bool? success;
  List<TransactionData>? transactions;
  SummaryData? summary;

  TransactionHistoryModel({this.success, this.transactions, this.summary});

  factory TransactionHistoryModel.fromJson(Map<String, dynamic> json) {
    return TransactionHistoryModel(
      success: json["success"],
      transactions: json["transactions"] != null
          ? List<TransactionData>.from(
          json["transactions"].map((x) => TransactionData.fromJson(x)))
          : [],
      summary:
      json["summary"] != null ? SummaryData.fromJson(json["summary"]) : null,
    );
  }
}

class TransactionData {
  String? id;
  String? userId;
  String? item;
  num? amount;
  String? invoice;
  String? paymentMethod;
  String? status;
  String? type;
  String? updatedAt;
  String? createdAt;
  String? category;
  String? icon;
  String? note;
  String? description;

  TransactionData({
    this.id,
    this.userId,
    this.item,
    this.amount,
    this.invoice,
    this.paymentMethod,
    this.status,
    this.type,
    this.updatedAt,
    this.createdAt,
    this.category,
    this.icon,
    this.note,
    this.description,
  });

  factory TransactionData.fromJson(Map<String, dynamic> json) {
    return TransactionData(
      id: json["_id"],
      userId: json["userId"],
      item: json["item"],
      amount: json["amount"],
      invoice: json["invoice"],
      paymentMethod: json["paymentMethod"],
      status: json["status"],
      type: json["type"],
      updatedAt: json["updatedAt"],
      createdAt: json["createdAt"],
      category: json["category"],
      icon: json["icon"],
      note: json["note"],
      description: json["description"],
    );
  }
}

class SummaryData {
  num? totalIncome;
  num? totalExpense;
  num? netAmount;
  int? transactionCount;

  SummaryData({
    this.totalIncome,
    this.totalExpense,
    this.netAmount,
    this.transactionCount,
  });

  factory SummaryData.fromJson(Map<String, dynamic> json) {
    return SummaryData(
      totalIncome: json["totalIncome"],
      totalExpense: json["totalExpense"],
      netAmount: json["netAmount"],
      transactionCount: json["transactionCount"],
    );
  }
}





















// class TransactionHistoryModel {
//   final String id;
//   final String userId;
//   final String item;
//   final int amount;
//   final String? category;
//   final String? invoice;
//   final DateTime date;
//   final String paymentMethod;
//   final String status;
//   final DateTime createdAt;
//   final DateTime updatedAt;
//
//   TransactionHistoryModel({
//     required this.id,
//     required this.userId,
//     required this.item,
//     required this.amount,
//     this.category,
//     this.invoice,
//     required this.date,
//     required this.paymentMethod,
//     required this.status,
//     required this.createdAt,
//     required this.updatedAt,
//   });
//
//   factory TransactionHistoryModel.fromJson(Map<String, dynamic> json) {
//     return TransactionHistoryModel(
//       id: json['_id'],
//       userId: json['userId'],
//       item: json['item'],
//       amount: json['amount'],
//       category: json['category'],
//       invoice: json['invoice'],
//       date: DateTime.parse(json['date']),
//       paymentMethod: json['paymentMethod'],
//       status: json['status'],
//       createdAt: DateTime.parse(json['createdAt']),
//       updatedAt: DateTime.parse(json['updatedAt']),
//     );
//   }
// }
