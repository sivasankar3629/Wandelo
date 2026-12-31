import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the real fonts. The default test font is much wider, so layout checks
/// would not match what people see.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final inter = FontLoader('Inter');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    inter.addFont(rootBundle.load('assets/fonts/Inter-$weight.ttf'));
  }
  final anek = FontLoader('Anek Latin');
  for (final weight in ['Bold', 'ExtraBold']) {
    anek.addFont(rootBundle.load('assets/fonts/AnekLatin-$weight.ttf'));
  }
  await (inter.load(), anek.load()).wait;
  await testMain();
}
