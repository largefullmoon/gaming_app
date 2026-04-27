import '../utils/date_time_parser.dart';

class Platform {
  final String id;
  final String name;
  final String description;
  final String icon;
  final bool isActive;
  final String? createdBy;
  final String platformType;
  final DateTime createdAt;
  final DateTime updatedAt;

  Platform({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.isActive,
    this.createdBy,
    required this.platformType,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Platform.fromJson(Map<String, dynamic> json) {
    return Platform(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      icon: json['icon'] ?? '',
      isActive: json['is_active'] ?? true,
      createdBy: json['created_by']?.toString(),
      platformType: json['platform_type'] ?? 'gaming',
      createdAt: DateTimeParser.parse(json['created_at']),
      updatedAt: DateTimeParser.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'is_active': isActive,
      'created_by': createdBy,
      'platform_type': platformType,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Platform copyWith({
    String? id,
    String? name,
    String? description,
    String? icon,
    bool? isActive,
    String? createdBy,
    String? platformType,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Platform(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      isActive: isActive ?? this.isActive,
      createdBy: createdBy ?? this.createdBy,
      platformType: platformType ?? this.platformType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Platform(id: $id, name: $name, description: $description, icon: $icon, isActive: $isActive, createdBy: $createdBy, platformType: $platformType, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is Platform &&
      other.id == id &&
      other.name == name &&
      other.description == description &&
      other.icon == icon &&
      other.isActive == isActive &&
      other.createdBy == createdBy &&
      other.platformType == platformType &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      name.hashCode ^
      description.hashCode ^
      icon.hashCode ^
      isActive.hashCode ^
      createdBy.hashCode ^
      platformType.hashCode ^
      createdAt.hashCode ^
      updatedAt.hashCode;
  }
}