import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'app/app.dart';
import 'services/storage_service.dart';
import 'services/media_service.dart';
import 'services/volume_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final appDataPath = Platform.environment['APPDATA'] ?? Directory.current.path;
  final hivePath = '$appDataPath\\TouchPanel';
  final hiveDir = Directory(hivePath);
  if (!await hiveDir.exists()) {
    await hiveDir.create(recursive: true);
  }
  Hive.init(hivePath);

  await StorageService.initialize();
  await MediaService.initialize();
  await VolumeService.initialize();

  runApp(const TouchPanelApp());
}
