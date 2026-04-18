import 'package:flutter/foundation.dart';

bool get isWeb => kIsWeb;

bool get isWindows =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;
bool get isMacOS =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;
bool get isLinux =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.linux;

bool get isDesktop => isWindows || isMacOS || isLinux;

bool get isMobile =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);
