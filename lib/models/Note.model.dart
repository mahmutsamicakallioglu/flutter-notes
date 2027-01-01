import 'package:blog/models/Group.model.dart';
import 'package:flutter/material.dart';

const int MAX_PREVIEW_LENGTH = 250;
const int MAX_TITLE_LENGTH = 20;

const int MAXIMUM_PREVIEW_NEW_LINE = 5;

class Note {
  final String id;
  String title;
  String description;
  String content;
  final DateTime? createdAt;

  List<Group> groups;

  Color color;

  Note({
    String? id,
    String title = 'New Note',
    this.description = 'Basic Note',
    this.content = '',
    this.color = Colors.black,
    DateTime? createdAt,
    List<Group>? groups,
  })  : id = (id != null && id.isNotEmpty) ? id : UniqueKey().toString(),
        createdAt = createdAt ?? DateTime.now(),
        groups = groups != null ? List<Group>.from(groups) : [],
        title = title.length > MAX_TITLE_LENGTH
            ? '${title.substring(0, MAX_TITLE_LENGTH)}...'
            : title;

  String get preview {
    int newLineCount = 0;
    for (int i = 0; i < content.length; i++) {
      if (content[i] == '\n') {
        newLineCount++;
      }
    }

    if (newLineCount > MAXIMUM_PREVIEW_NEW_LINE) {
      String preview = '';
      int count = 0;
      for (int i = 0; i < content.length; i++) {
        if (content[i] == '\n') {
          count++;
        }
        if (count == MAXIMUM_PREVIEW_NEW_LINE) {
          break;
        }
        preview += content[i];
      }
      return '$preview...';
    }

    if (content.length > MAX_PREVIEW_LENGTH) {
      return '${content.substring(0, MAX_PREVIEW_LENGTH)}...';
    }
    return content;
  }

  // Kimlik esitligi yalnizca degismez id alani uzerinden tanimlanmistir;
  // title/content gibi alanlar degisse bile ayni kayit eslesmeye devam eder.
  void addGroup(Group group) {
    if (!groups.any((existing) => existing.id == group.id)) {
      groups.add(group);
    }
  }

  void removeGroup(Group group) {
    groups.removeWhere((existing) => existing.id == group.id);
  }

  void removeGroupById(String groupId) {
    groups.removeWhere((existing) => existing.id == groupId);
  }

  void setGroup(List<Group> groups) {
    this.groups = List<Group>.from(groups);
  }

  factory Note.fromJson(Map<String, dynamic> json) {
    final Note note = Note(
      id: json['id'] as String?,
      title: (json['title'] as String?) ?? 'New Note',
      description: (json['description'] as String?) ?? '',
      content: (json['content'] as String?) ?? '',
      color: Color((json['color'] as int?) ?? Colors.black.value),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : null,
    );

    if (json['groups'] != null) {
      final List<dynamic> jsonData = json['groups'] as List<dynamic>;
      final List<Group> loadedGroups = jsonData
          .map((jsonItem) => Group.fromJson(jsonItem as Map<String, dynamic>))
          .toList();
      note.setGroup(loadedGroups);
    }

    return note;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt?.toIso8601String(),
      'title': title,
      'description': description,
      'content': content,
      'color': color.value,
      'groups': groups.map((group) => group.toJson()).toList(),
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Note && runtimeType == other.runtimeType && id == other.id);

  @override
  int get hashCode => id.hashCode;
}
