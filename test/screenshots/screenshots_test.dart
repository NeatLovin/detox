// README screenshots, rendered from the real screens with demo data.
//
// Skipped by a plain `flutter test`. The `Screenshots` workflow runs it with
//   --dart-define=SCREENSHOTS_DIR=<out> --dart-define=ICONS_FONT=<file>
// where ICONS_FONT is MaterialIcons-Regular.otf from the Flutter SDK (the test
// renderer has no system fonts).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:detox/core/router/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/demo_app.dart';

const _outDir = String.fromEnvironment('SCREENSHOTS_DIR');
const _iconsFont = String.fromEnvironment('ICONS_FONT');

/// A common Android phone: 1080 × 2400 px.
const _pixelRatio = 2.625;
const _physicalSize = Size(1080, 2400);

final _shotKey = GlobalKey();

Future<void> _shoot(
  WidgetTester tester,
  String name, {
  String? route,
  bool dark = false,
  double scroll = 0,
  List<String> taps = const [],
  bool signedIn = true,
  FakeProfiles? profiles,
}) async {
  // flutter_test draws shadows as solid outlines unless told otherwise.
  debugDisableShadows = false;
  tester.view.physicalSize = _physicalSize;
  tester.view.devicePixelRatio = _pixelRatio;
  // Status bar and gesture bar.
  tester.view.padding = const FakeViewPadding(top: 84, bottom: 42);
  tester.view.viewPadding = const FakeViewPadding(top: 84, bottom: 42);
  addTearDown(tester.view.reset);

  await pumpDemo(
    tester,
    route: route,
    dark: dark,
    signedIn: signedIn,
    profiles: profiles,
    key: _shotKey,
  );
  for (final label in taps) {
    await tester.tap(find.text(label).last);
    await settle(tester);
  }
  if (scroll > 0) {
    await tester.drag(find.byType(Scrollable).last, Offset(0, -scroll));
    await settle(tester);
  }

  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: _pixelRatio);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_outDir/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
    image.dispose();
  });
  await closeDemo(tester);
  debugDisableShadows = true;
}

void main() {
  final skip = _outDir.isEmpty || _iconsFont.isEmpty;

  setUpAll(() async {
    if (!skip) await setUpDemo(iconsFont: _iconsFont);
  });

  void shot(
    String name, {
    String? route,
    bool dark = false,
    double scroll = 0,
    List<String> taps = const [],
    bool signedIn = true,
    FakeProfiles? profiles,
  }) => testWidgets(
    name,
    skip: skip,
    (tester) => _shoot(
      tester,
      name,
      route: route,
      dark: dark,
      scroll: scroll,
      taps: taps,
      signedIn: signedIn,
      profiles: profiles,
    ),
  );

  shot('today');
  shot('today-dark', dark: true);
  shot('tracking', route: Routes.tracking);
  shot('tracking-dark', route: Routes.tracking, dark: true);
  shot('trends', route: Routes.tracking, scroll: 1400);
  shot('group', route: Routes.community);
  shot('player', route: Routes.player(maxou));
  shot('profile', route: Routes.profile);
  shot('note', taps: ['Noter']);
  shot('relapse', taps: ['Noter', 'Rechute']);
  shot('craving', taps: ['Noter', 'Envie']);
  shot('day', route: Routes.tracking, taps: ['16']);
  shot('addiction', route: Routes.addiction('a-snus'));
  shot('badges', route: Routes.badges);
  shot('habits', route: Routes.habits);
  shot('new-addiction', route: Routes.newAddiction);
  shot('profile-dark', route: Routes.profile, dark: true);
  shot('relapse-dark', dark: true, taps: ['Noter', 'Rechute']);
  shot('player-trends', route: Routes.player(maxou), scroll: 1400);
  shot('account', route: Routes.account);
  shot('sign-in', signedIn: false);
  shot('sign-in-dark', signedIn: false, dark: true);
  shot('onboarding', profiles: FakeProfiles());
  shot('sharing', profiles: FakeProfiles(profile: demoProfile(historyVisible: null)));
}
