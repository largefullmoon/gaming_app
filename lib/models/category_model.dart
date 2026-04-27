import '../utils/date_time_parser.dart';

class Category {
  final String id;
  final String name;
  final String description;
  final String icon;
  final bool isActive;
  final String? createdBy;
  final String? parentId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Category({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.isActive,
    this.createdBy,
    this.parentId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      icon: json['icon'] ?? '',
      isActive: json['is_active'] ?? true,
      createdBy: json['created_by']?.toString(),
      parentId: json['parent_id']?.toString(),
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
      'parent_id': parentId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Category copyWith({
    String? id,
    String? name,
    String? description,
    String? icon,
    bool? isActive,
    String? createdBy,
    String? parentId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      isActive: isActive ?? this.isActive,
      createdBy: createdBy ?? this.createdBy,
      parentId: parentId ?? this.parentId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Category(id: $id, name: $name, description: $description, icon: $icon, isActive: $isActive, createdBy: $createdBy, parentId: $parentId, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is Category &&
      other.id == id &&
      other.name == name &&
      other.description == description &&
      other.icon == icon &&
      other.isActive == isActive &&
      other.createdBy == createdBy &&
      other.parentId == parentId &&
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
      parentId.hashCode ^
      createdAt.hashCode ^
      updatedAt.hashCode;
  }
}