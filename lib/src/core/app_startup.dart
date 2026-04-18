import 'dart:ui';

import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:window_manager/window_manager.dart';

import 'notifications/notification_service.dart';
import 'platform/platform.dart';

Future<void> initApp() async {
  if (isDesktop) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    await windowManager.ensureInitialized();
    const windowOptions = WindowOptions(
      size: Size(360, 560),
      minimumSize: Size(320, 520),
      center: true,
      title: 'Task Tracker',
      alwaysOnTop: true,
    );
    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
    await windowManager.setPreventClose(true);
  }
  await NotificationService.instance.init();
}
