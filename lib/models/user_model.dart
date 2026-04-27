import 'dart:convert';
import '../utils/date_time_parser.dart';

class User {
  final String id;
  final String email;
  final String name;
  final String role;
  final String? phone;
  final String? avatar;
  final bool? verified;
  final DateTime? createdAt;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.phone,
    this.avatar,
    this.verified,
    this.createdAt,
  });

  // Getter for profile image (alias for avatar)
  String? get profileImage => avatar;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? json['_id'] ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      role: json['role'] ?? 'user',
      phone: json['phone'],
      avatar: json['avatar'],
      verified: json['verified'],
      createdAt: json['created_at'] != null ? DateTimeParser.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'role': role,
      'phone': phone,
      'avatar': avatar,
      'verified': verified,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  String toJsonString() => json.encode(toJson());

  factory User.fromJsonString(String jsonString) => 
      User.fromJson(json.decode(jsonString));

  User copyWith({
    String? id,
    String? email,
    String? name,
    String? role,
    String? phone,
    String? avatar,
    bool? verified,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      verified: verified ?? this.verified,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get isTrader => role == 'trader';
  bool get isUser => role == 'user';
  bool get isAdmin => role == 'admin';
}

class AuthResponse {
  final String message;
  final String accessToken;
  final String refreshToken;
  final User user;

  AuthResponse({
    required this.message,
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      message: json['msg'] ?? json['message'] ?? '',
      accessToken: json['access_token'] ?? '',
      refreshToken: json['refresh_token'] ?? '',
      user: User.fromJson(json['user'] ?? {}),
    );
  }
}

class Wallet {
  final double balance;
  final String currency;
  final List<Transaction> recentTransactions;
  final double? availableBalance;
  final double? pendingBalance;
  final double? totalBalance;

  Wallet({
    required this.balance,
    required this.currency,
    required this.recentTransactions,
    this.availableBalance,
    this.pendingBalance,
    this.totalBalance,
  });

  factory Wallet.fromJson(Map<String, dynamic> json) {
    // Helper function to safely convert to double
    double? safeToDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      if (value is String) {
        final parsed = double.tryParse(value);
        return parsed;
      }
      return null;
    }

    // Handle nested balance structure (from web version) or flat structure
    final balanceObj = json['balance'];
    double? availableBalance;
    double? pendingBalance;
    double? totalBalance;
    double mainBalance = 0.0;
    String currency = 'SAR';

    if (balanceObj is Map<String, dynamic>) {
      // Nested structure: { balance: { available: X, pending: Y, currency: 'SAR' } }
      availableBalance = safeToDouble(balanceObj['available']);
      pendingBalance = safeToDouble(balanceObj['pending']);
      currency = balanceObj['currency']?.toString() ?? json['currency']?.toString() ?? 'SAR';
      mainBalance = availableBalance ?? 0.0;
    } else {
      // Flat structure: { available_balance: X, pending_balance: Y, balance: Z, currency: 'SAR' }
      availableBalance = safeToDouble(json['available_balance']);
      pendingBalance = safeToDouble(json['pending_balance']);
      totalBalance = safeToDouble(json['total_balance']);
      mainBalance = safeToDouble(json['balance']) ?? availableBalance ?? 0.0;
      currency = json['currency']?.toString() ?? 'SAR';
    }

    return Wallet(
      balance: mainBalance,
      currency: currency,
      recentTransactions: (json['recent_transactions'] as List? ?? json['transactions'] as List?)
          ?.map((item) => Transaction.fromJson(item))
          .toList() ?? [],
      availableBalance: availableBalance,
      pendingBalance: pendingBalance,
      totalBalance: totalBalance,
    );
  }
}

class Transaction {
  final String id;
  final String type;
  final String description;
  final double amount;
  final String currency;
  final String status;
  final DateTime createdAt;

  Transaction({
    required this.id,
    required this.type,
    required this.description,
    required this.amount,
    required this.currency,
    required this.status,
    required this.createdAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    // Helper function to safely convert to double
    double safeToDouble(dynamic value, {double defaultValue = 0.0}) {
      if (value == null) return defaultValue;
      if (value is num) return value.toDouble();
      if (value is String) {
        final parsed = double.tryParse(value);
        return parsed ?? defaultValue;
      }
      return defaultValue;
    }

    return Transaction(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      amount: safeToDouble(json['amount']),
      currency: json['currency']?.toString() ?? 'SAR',
      status: json['status']?.toString() ?? '',
      createdAt: DateTimeParser.parse(json['created_at']),
    );
  }
}