import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The default test surface is 800x600, which is a tablet width now that
/// the shell is responsive. Tests that expect the phone layout (bottom bar)
/// call this first; the test binding resets the view afterwards.
void usePhoneSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// A wide surface for the rail layout.
void useTabletSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(2560, 1600);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}
