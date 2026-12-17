import 'package:flutter/material.dart';
import '../screens/home/home_screen.dart';
import '../screens/apps/apps_screen.dart';
import '../screens/media/media_screen.dart';
import '../screens/network/network_screen.dart';
import '../screens/tools/tools_screen.dart';
import '../screens/projects/projects_screen.dart';
import '../screens/settings/settings_screen.dart';

class AppRoutes {
  static const String home = '/';
  static const String apps = '/apps';
  static const String media = '/media';
  static const String network = '/network';
  static const String tools = '/tools';
  static const String projects = '/projects';
  static const String settings = '/settings';

  static Map<String, WidgetBuilder> get routes => {
    home: (context) => const HomeScreen(),
    apps: (context) => const AppsScreen(),
    media: (context) => const MediaScreen(),
    network: (context) => const NetworkScreen(),
    tools: (context) => const ToolsScreen(),
    projects: (context) => const ProjectsScreen(),
    settings: (context) => const SettingsScreen(),
  };
}
