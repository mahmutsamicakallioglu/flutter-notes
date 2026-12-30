import 'package:flutter/material.dart';

class Group {
  String id;
  String name;
  String description;
  Color color;
  IconData icon;
  DateTime? createdAt;

  Group({
    required String id,
    this.name = 'New Group',
    this.description = 'New Group Description',
    this.color = Colors.black,
    this.icon = Icons.group,
    DateTime? createdAt,
  })  : id = id.isNotEmpty ? id : UniqueKey().toString(),
        createdAt = createdAt ?? DateTime.now();

  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'New Group',
      description: (json['description'] as String?) ?? '',
      color: Color((json['color'] as int?) ?? Colors.black.value),
      icon: IconData(
        (json['icon'] as int?) ?? Icons.group.codePoint,
        fontFamily: 'MaterialIcons',
      ),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id.isNotEmpty ? id : UniqueKey().toString(),
      'name': name,
      'description': description,
      'color': color.value,
      'icon': icon.codePoint,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Group && runtimeType == other.runtimeType && id == other.id);

  @override
  int get hashCode => id.hashCode;
}
