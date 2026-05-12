import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

abstract class InitializationService {
  static Future<void> preRunAppJobs() async {
    WidgetsFlutterBinding.ensureInitialized();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: [SystemUiOverlay.top]);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }
}
