import 'package:flutter/material.dart';

enum ActionType {
  launchApp,
  openFolder,
  openUrl,
  keyboardShortcut,
  mediaAction,
  systemAction,
}

class PanelAction {
  final String id;
  final String name;
  final ActionType type;
  final String target;
  final int iconCodePoint;
  final int color;
  final int order;
  final Map<String, dynamic>? metadata;

  const PanelAction({
    required this.id,
    required this.name,
    required this.type,
    required this.target,
    this.iconCodePoint = 57658,
    this.color = 0xFF3B82F6,
    this.order = 0,
    this.metadata,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.index,
      'target': target,
      'iconCodePoint': iconCodePoint,
      'color': color,
      'order': order,
      'metadata': metadata,
    };
  }

  factory PanelAction.fromMap(Map<String, dynamic> map) {
    return PanelAction(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      type: ActionType.values[map['type'] ?? 0],
      target: map['target'] ?? '',
      iconCodePoint: map['iconCodePoint'] ?? Icons.apps.codePoint,
      color: map['color'] ?? 0xFF3B82F6,
      order: map['order'] ?? 0,
      metadata: map['metadata'],
    );
  }

  PanelAction copyWith({
    String? name,
    String? target,
    int? iconCodePoint,
    int? color,
    int? order,
    Map<String, dynamic>? metadata,
  }) {
    return PanelAction(
      id: id,
      name: name ?? this.name,
      type: type,
      target: target ?? this.target,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      color: color ?? this.color,
      order: order ?? this.order,
      metadata: metadata ?? this.metadata,
    );
  }

  IconData get icon => IconData(iconCodePoint, fontFamily: 'MaterialIcons');

  Color get colorValue => Color(color);
}
