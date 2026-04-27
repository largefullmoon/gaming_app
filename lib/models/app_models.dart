import '../utils/date_time_parser.dart';

class OrderItem {
  final String id;
  final String name;
  final String image;
  final int quantity;
  final double price;

  const OrderItem({
    required this.id,
    required this.name,
    required this.image,
    required this.quantity,
    required this.price,
  });

  static String _pickString(dynamic v) {
    final s = v?.toString().trim();
    return (s != null && s.isNotEmpty && s.toLowerCase() != 'null') ? s : '';
  }

  static int _parseInt(dynamic v, {int fallback = 1}) {
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '') ?? fallback;
  }

  static double _parseDouble(dynamic v, {double fallback = 0.0}) {
    if (v is num) return v.toDouble();
    return double.tryParse(v?.toString() ?? '') ?? fallback;
  }

  static String _pickImageFromMap(Map<String, dynamic> j, {int depth = 0}) {
    if (depth > 2) return '';

    for (final key in const ['image', 'product_image', 'thumbnail', 'thumb', 'cover']) {
      final s = _pickString(j[key]);
      if (s.isNotEmpty) return s;
    }

    for (final key in const ['images', 'product_images']) {
      final imgs = j[key];
      if (imgs is List && imgs.isNotEmpty) {
        for (final it in imgs) {
          final s = _pickString(it);
          if (s.isNotEmpty) return s;
        }
      }
    }

    for (final key in const ['product', 'ad', 'item', 'product_details', 'productDetails']) {
      final nested = j[key];
      if (nested is Map<String, dynamic>) {
        final s = _pickImageFromMap(nested, depth: depth + 1);
        if (s.isNotEmpty) return s;
      } else if (nested is Map) {
        final s = _pickImageFromMap(nested.cast<String, dynamic>(), depth: depth + 1);
        if (s.isNotEmpty) return s;
      }
    }

    return '';
  }

  static String _pickNameFromMap(Map<String, dynamic> j, {int depth = 0}) {
    if (depth > 2) return '';

    for (final key in const ['name', 'title', 'product_name']) {
      final s = _pickString(j[key]);
      if (s.isNotEmpty) return s;
    }

    for (final key in const ['product', 'ad', 'item', 'product_details', 'productDetails']) {
      final nested = j[key];
      if (nested is Map<String, dynamic>) {
        final s = _pickNameFromMap(nested, depth: depth + 1);
        if (s.isNotEmpty) return s;
      } else if (nested is Map) {
        final s = _pickNameFromMap(nested.cast<String, dynamic>(), depth: depth + 1);
        if (s.isNotEmpty) return s;
      }
    }

    return '';
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final id = _pickString(json['id']).isNotEmpty ? _pickString(json['id']) : _pickString(json['_id']);
    final name = _pickString(json['name']).isNotEmpty ? _pickString(json['name']) : _pickNameFromMap(json);
    final image = _pickImageFromMap(json);

    return OrderItem(
      id: id,
      name: name,
      image: image,
      quantity: _parseInt(json['quantity'], fallback: 1),
      price: _parseDouble(json['price'], fallback: 0.0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'quantity': quantity,
      'price': price,
    };
  }
}

class Order {
  final String id;
  final String orderNumber;
  final String productName;
  final String? productImage;
  final int quantity;
  final String status;
  final double totalAmount;
  final DateTime createdAt;
  final String? sellerName;
  final String? buyerName;
  final double? traderProfit;
  final List<OrderItem> items;

  Order({
    required this.id,
    required this.orderNumber,
    required this.productName,
    this.productImage,
    this.quantity = 1,
    required this.status,
    required this.totalAmount,
    required this.createdAt,
    this.sellerName,
    this.buyerName,
    this.traderProfit,
    this.items = const [],
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(String? dateStr) {
      if (dateStr == null || dateStr.isEmpty) {
        return DateTime.now();
      }
      return DateTimeParser.parse(dateStr);
    }

    String _pickString(dynamic v) {
      final s = v?.toString().trim();
      return (s != null && s.isNotEmpty && s.toLowerCase() != 'null') ? s : '';
    }

    Map<String, dynamic>? firstItemMap() {
      final items = json['items'];
      if (items is List && items.isNotEmpty) {
        final first = items.first;
        if (first is Map<String, dynamic>) return first;
        if (first is Map) return first.cast<String, dynamic>();
      }
      return null;
    }

    final firstItem = firstItemMap();

    String pickImageFromMap(Map<String, dynamic> j, {int depth = 0}) {
      if (depth > 2) return '';

      // Common direct keys
      for (final key in const ['image', 'product_image', 'thumbnail', 'thumb', 'cover']) {
        final s = _pickString(j[key]);
        if (s.isNotEmpty) return s;
      }

      // Common list keys
      for (final key in const ['images', 'product_images']) {
        final imgs = j[key];
        if (imgs is List && imgs.isNotEmpty) {
          for (final it in imgs) {
            final s = _pickString(it);
            if (s.isNotEmpty) return s;
          }
        }
      }

      // Nested product/ad objects
      for (final key in const ['product', 'ad', 'item', 'product_details', 'productDetails']) {
        final nested = j[key];
        if (nested is Map<String, dynamic>) {
          final s = pickImageFromMap(nested, depth: depth + 1);
          if (s.isNotEmpty) return s;
        } else if (nested is Map) {
          final s = pickImageFromMap(nested.cast<String, dynamic>(), depth: depth + 1);
          if (s.isNotEmpty) return s;
        }
      }

      return '';
    }

    final productImage = (() {
      final s1 = pickImageFromMap(json);
      if (s1.isNotEmpty) return s1;
      if (firstItem != null) {
        final s2 = pickImageFromMap(firstItem);
        if (s2.isNotEmpty) return s2;
      }
      return '';
    })();

    final items = (() {
      final raw = json['items'];
      if (raw is List) {
        return raw
            .where((e) => e != null)
            .map((e) => e is Map<String, dynamic> ? e : (e as Map).cast<String, dynamic>())
            .map((m) => OrderItem.fromJson(m))
            .toList();
      }
      return <OrderItem>[];
    })();

    final quantity = (() {
      final v = json['quantity'] ?? firstItem?['quantity'] ?? 1;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString()) ?? 1;
    })();

    return Order(
      id: json['id'] ?? json['_id'] ?? '',
      orderNumber: json['order_number'] ?? json['orderId'] ?? json['order_id'] ?? '',
      productName: json['product_name'] ??
          (() {
            if (firstItem != null) {
              return firstItem['product_name'] ??
                  firstItem['title'] ??
                  firstItem['name'] ??
                  '';
            }
            return '';
          })(),
      productImage: productImage.trim().isNotEmpty ? productImage.trim() : null,
      quantity: quantity,
      status: json['status'] ?? '',
      totalAmount: (() {
        final v = json['total_amount'] ?? json['total'] ?? 0;
        if (v is num) return v.toDouble();
        return double.tryParse(v.toString()) ?? 0.0;
      })(),
      createdAt: parseDate(json['created_at']?.toString()),
      sellerName: json['seller_name'],
      buyerName: json['buyer_name'],
      traderProfit: json['trader_profit']?.toDouble(),
      items: items,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_number': orderNumber,
      'product_name': productName,
      'product_image': productImage,
      'quantity': quantity,
      'status': status,
      'total_amount': totalAmount,
      'created_at': createdAt.toIso8601String(),
      'seller_name': sellerName,
      'buyer_name': buyerName,
      'trader_profit': traderProfit,
      'items': items.map((e) => e.toJson()).toList(),
    };
  }
}

class Chat {
  final String id;
  final String otherPartyId;
  final String otherPartyName;
  final String chatType;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final int unreadCount;
  final DateTime updatedAt;

  Chat({
    required this.id,
    required this.otherPartyId,
    required this.otherPartyName,
    required this.chatType,
    this.lastMessage,
    this.lastMessageTime,
    required this.unreadCount,
    required this.updatedAt,
  });

  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      id: json['id'] ?? json['_id'] ?? '',
      otherPartyId: json['other_party_id'] ?? '',
      otherPartyName: json['other_party_name'] ?? '',
      chatType: json['chat_type'] ?? '',
      lastMessage: json['last_message'],
      lastMessageTime: json['last_message_time'] != null 
          ? DateTimeParser.parse(json['last_message_time']) 
          : null,
      unreadCount: json['unread_count'] ?? 0,
      updatedAt: DateTimeParser.parse(json['updated_at']),
    );
  }
}

class Message {
  final String id;
  final String chatId;
  final String senderId;
  final String content;
  final String messageType;
  final DateTime timestamp;
  final bool isRead;
  final Map<String, dynamic>? metadata;

  Message({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.content,
    required this.messageType,
    required this.timestamp,
    required this.isRead,
    this.metadata,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] ?? json['_id'] ?? '',
      chatId: json['chat_id'] ?? '',
      senderId: json['sender_id'] ?? '',
      content: json['content'] ?? '',
      messageType: json['message_type'] ?? 'text',
      timestamp: DateTimeParser.parse(json['timestamp']),
      isRead: json['is_read'] ?? false,
      metadata: json['metadata'],
    );
  }
}

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final DateTime createdAt;
  final Map<String, dynamic>? data;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.data,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? json['_id'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      type: json['type'] ?? '',
      isRead: json['is_read'] ?? false,
      createdAt: DateTimeParser.parse(json['created_at']),
      data: json['data'],
    );
  }
}

class TraderDashboard {
  final TraderStats stats;
  final List<Order> recentOrders;

  TraderDashboard({
    required this.stats,
    required this.recentOrders,
  });

  factory TraderDashboard.fromJson(Map<String, dynamic> json) {
    return TraderDashboard(
      stats: TraderStats.fromJson(json['stats'] ?? {}),
      recentOrders: (json['recent_orders'] as List?)
          ?.map((item) => Order.fromJson(item))
          .toList() ?? [],
    );
  }
}

class TraderStats {
  final int totalProducts;
  final int activeProducts;
  final int pendingOrders;
  final int completedOrders;
  final double balance;

  TraderStats({
    required this.totalProducts,
    required this.activeProducts,
    required this.pendingOrders,
    required this.completedOrders,
    required this.balance,
  });

  factory TraderStats.fromJson(Map<String, dynamic> json) {
    return TraderStats(
      totalProducts: json['total_products'] ?? 0,
      activeProducts: json['active_products'] ?? 0,
      pendingOrders: json['pending_orders'] ?? 0,
      completedOrders: json['completed_orders'] ?? 0,
      balance: (json['balance'] ?? 0).toDouble(),
    );
  }
}

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String currency;
  final String status;
  final String category;
  final String platform;
  final List<String> images;
  final DateTime createdAt;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.currency,
    required this.status,
    required this.category,
    required this.platform,
    required this.images,
    required this.createdAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'SAR',
      status: json['status'] ?? '',
      category: json['category'] ?? '',
      platform: json['platform'] ?? '',
      images: List<String>.from(json['images'] ?? []),
      createdAt: DateTimeParser.parse(json['created_at']),
    );
  }
}

class WalletBalance {
  final double available;
  final double pending;
  final double total;
  final String currency;

  WalletBalance({
    required this.available,
    required this.pending,
    required this.total,
    required this.currency,
  });

  factory WalletBalance.fromJson(Map<String, dynamic> json) {
    return WalletBalance(
      available: (json['available'] ?? 0).toDouble(),
      pending: (json['pending'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'SAR',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'available': available,
      'pending': pending,
      'total': total,
      'currency': currency,
    };
  }
}

class Transaction {
  final String id;
  final String type;
  final double amount;
  final String status;
  final String description;
  final DateTime createdAt;
  final String? orderId;
  final String? reference;

  Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.status,
    required this.description,
    required this.createdAt,
    this.orderId,
    this.reference,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    try {
      DateTime parseDate(dynamic dateValue) {
        return DateTimeParser.parse(dateValue);
      }

      return Transaction(
        id: (json['id'] ?? json['_id'] ?? '').toString(),
        type: (json['type'] ?? 'unknown').toString(),
        amount: (json['amount'] ?? 0).toDouble(),
        status: (json['status'] ?? 'pending').toString(),
        description: (json['description'] ?? 'No description').toString(),
        createdAt: parseDate(json['created_at'] ?? json['createdAt']),
        orderId: json['order_id']?.toString(),
        reference: json['reference']?.toString(),
      );
    } catch (e) {
      // Return a default transaction if parsing fails
      return Transaction(
        id: '',
        type: 'error',
        amount: 0.0,
        status: 'error',
        description: 'Failed to parse transaction data',
        createdAt: DateTime.now(),
      );
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'amount': amount,
      'status': status,
      'description': description,
      'created_at': createdAt.toIso8601String(),
      'order_id': orderId,
      'reference': reference,
    };
  }
}
