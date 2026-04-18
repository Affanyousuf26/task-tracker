import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:launch_at_startup/launch_at_startup.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';
import 'package:win32_registry/win32_registry.dart';

import 'src/core/app_startup.dart';
import 'src/core/platform/platform.dart';
import 'src/core/theme.dart';
import 'src/presentation/pages/home_page.dart';
import 'src/presentation/providers/task_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initApp();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp>
    with WindowListener, TrayListener {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final actions = ref.read(taskActionsProvider);
      await actions.ensureDailySummary();
      await actions.rescheduleAll();
    });
    if (isDesktop) {
      _initDesktop();
    }
  }

  @override
  void dispose() {
    if (isDesktop) {
      windowManager.removeListener(this);
      trayManager.removeListener(this);
    }
    super.dispose();
  }

  Future<void> _initDesktop() async {
    windowManager.addListener(this);
    trayManager.addListener(this);
    await _setupTray();
    await _configureAutoLaunch();
    await windowManager.show();
    await windowManager.focus();
  }

  Future<void> _configureAutoLaunch() async {
    if (!isWindows) return;
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      _ensureWindowsStartupApprovedRunKey();
      launchAtStartup.setup(
        appName: packageInfo.appName.isEmpty
            ? 'Task Tracker'
            : packageInfo.appName,
        appPath: _quotedWindowsPath(Platform.resolvedExecutable),
      );
      if (!await launchAtStartup.isEnabled()) {
        await launchAtStartup.enable();
      }
    } catch (error) {
      debugPrint('Auto-launch setup failed: $error');
    }
  }

  String _quotedWindowsPath(String path) {
    if (path.startsWith('"') && path.endsWith('"')) return path;
    return '"$path"';
  }

  void _ensureWindowsStartupApprovedRunKey() {
    final explorer = Registry.openPath(
      RegistryHive.currentUser,
      path: r'Software\Microsoft\Windows\CurrentVersion\Explorer',
      desiredAccessRights: AccessRights.allAccess,
    );
    try {
      final startupApproved = explorer.createKey('StartupApproved');
      try {
        final run = startupApproved.createKey('Run');
        run.close();
      } finally {
        startupApproved.close();
      }
    } finally {
      explorer.close();
    }
  }

  Future<void> _setupTray() async {
    final iconPath = await _resolveTrayIconPath();
    await trayManager.setIcon(iconPath);
    await trayManager.setToolTip('Task Tracker');
    await trayManager.setContextMenu(
      Menu(
        items: [
          MenuItem(key: 'show', label: 'Show'),
          MenuItem(key: 'hide', label: 'Hide'),
          MenuItem.separator(),
          MenuItem(key: 'quit', label: 'Quit'),
        ],
      ),
    );
  }

  Future<String> _resolveTrayIconPath() async {
    final exeDir = Directory(Platform.resolvedExecutable).parent.path;
    return p.join(
      exeDir,
      'data',
      'flutter_assets',
      'assets',
      'icons',
      'app_icon.ico',
    );
  }

  @override
  void onTrayIconMouseDown() async {
    final isVisible = await windowManager.isVisible();
    if (isVisible) {
      await windowManager.hide();
    } else {
      await windowManager.show();
      await windowManager.focus();
    }
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) async {
    switch (menuItem.key) {
      case 'show':
        await windowManager.show();
        await windowManager.focus();
        break;
      case 'hide':
        await windowManager.hide();
        break;
      case 'quit':
        await trayManager.destroy();
        await windowManager.setPreventClose(false);
        await windowManager.close();
        break;
    }
  }

  @override
  void onWindowClose() async {
    final isPreventClose = await windowManager.isPreventClose();
    if (isPreventClose) {
      await windowManager.hide();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task Tracker',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const HomePage(),
    );
  }
}
