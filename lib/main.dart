import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'design/board.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  final catalog = await BoardCatalog.load();
  runApp(FitLifeApp(catalog: catalog));
}
