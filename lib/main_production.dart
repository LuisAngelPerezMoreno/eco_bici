import 'package:eco_bici/globals.dart' as globals;
import 'package:eco_bici/init.dart';
import 'package:eco_bici/src/app.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  globals.baseUrlApi = "https://api.citybik.es";
  await init();
  runApp(const App());
}
