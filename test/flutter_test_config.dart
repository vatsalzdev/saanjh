import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Bundled fonts are the only fonts in tests; never reach the network.
/// Preloading every variant keeps font messages out of individual tests.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  GoogleFonts.baloo2(fontSize: 1, fontWeight: FontWeight.w600);
  GoogleFonts.baloo2(fontSize: 1, fontWeight: FontWeight.w700);
  GoogleFonts.lexend(fontSize: 1, fontWeight: FontWeight.w500);
  await GoogleFonts.pendingFonts();
  await testMain();
}
