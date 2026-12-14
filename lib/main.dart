import 'package:flutter/material.dart';

import 'app.dart';
import 'data/app_data.dart';
import 'data/settings.dart';
import 'services/audio_service.dart';
import 'services/notifications.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppData.instance.load();
  final settings = await Settings.load();
  await Notifications.init();
  await AudioService.initHandler();
  runApp(SakinaApp(settings: settings));
}
