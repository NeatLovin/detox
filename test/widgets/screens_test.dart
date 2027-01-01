import 'package:detox/core/router/routes.dart';
import 'package:detox/features/addictions/domain/addiction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/demo_app.dart';

void main() {
  setUpAll(setUpDemo);

  final routes = {
    'today': Routes.home,
    'tracking': Routes.tracking,
    'group': Routes.community,
    'player': Routes.player(maxou),
    'profile': Routes.profile,
    'edit profile': Routes.editProfile,
    'addictions': Routes.addictions,
    'habits': Routes.habits,
    'reasons': Routes.reasons,
    'badges': Routes.badges,
    'account': Routes.account,
    'addiction': Routes.addiction('a-snus'),
    'edit addiction': Routes.editAddiction('a-snus'),
    'new addiction': Routes.newAddiction,
  };

  // A layout that overflows or throws fails the test on its own.
  for (final MapEntry(key: name, value: route) in routes.entries) {
    for (final (label, size, textScale, dark) in const [
      ('phone', Size(412, 915), 1.0, false),
      ('small phone, large text', Size(340, 620), 1.4, true),
    ]) {
      testWidgets('$name fits on a $label', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = textScale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpDemo(tester, route: route, dark: dark);
        // Down to the end of the page.
        for (var i = 0; i < 6; i++) {
          await tester.drag(find.byType(Scrollable).last, const Offset(0, -500));
          await tester.pump(const Duration(milliseconds: 300));
        }
        expect(tester.takeException(), isNull);
        await closeDemo(tester);
      });
    }
  }

  void usePhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('sign-in and onboarding fit on a small phone', (tester) async {
    tester.view.physicalSize = const Size(340, 620);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpDemo(tester, signedIn: false);
    expect(find.text('Recevoir mon code'), findsOneWidget);
    await closeDemo(tester);
    await pumpDemo(tester, profiles: FakeProfiles());
    expect(find.text('Choisis ton pseudo'), findsOneWidget);
    await closeDemo(tester);
  });

  testWidgets('onboarding goes through its four steps', (tester) async {
    usePhone(tester);
    await pumpDemo(tester, profiles: FakeProfiles());
    await tester.enterText(find.byType(TextFormField), 'Maxou');
    await settle(tester);
    Future<void> next() async {
      await tester.tap(find.text('Continuer'));
      await settle(tester);
    }

    await next();
    expect(find.text('Tu arrêtes quoi ?'), findsOneWidget);
    await next();
    expect(find.text('Choisis au moins une addiction.'), findsOneWidget);
    await tester.tap(find.text('Snus'));
    await settle(tester);
    await next();
    expect(find.text('Quelles habitudes tu veux suivre ?'), findsOneWidget);
    await next();
    expect(find.text('Derniers réglages'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await closeDemo(tester);
  });

  testWidgets('home says how long it has held', (tester) async {
    usePhone(tester);
    await pumpDemo(tester);
    expect(find.text('Jeudi 31 décembre'), findsOneWidget);
    expect(find.text('Sans snus depuis'), findsOneWidget);
    expect(find.text('4 jours 19 h'), findsOneWidget);
    expect(find.text('Ton record est de 11 jours.'), findsOneWidget);
    expect(find.text('Engagé pour aujourd’hui'), findsOneWidget);
    await closeDemo(tester);
  });

  testWidgets('the calendar sums the month up, and a day opens', (tester) async {
    usePhone(tester);
    await pumpDemo(tester, route: Routes.tracking);
    expect(find.text('Décembre'), findsOneWidget);
    expect(find.text('26 jours sans rechute, 12 avec sport.'), findsOneWidget);
    await tester.tap(find.text('16'));
    await settle(tester);
    expect(find.text('Mercredi 16 décembre'), findsOneWidget);
    expect(find.text('Rechute (Snus) à 21 h 15'), findsOneWidget);
    expect(find.text('Après le repas'), findsNWidgets(2));
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    await closeDemo(tester);
  });

  testWidgets('a relapse is shared by default', (tester) async {
    usePhone(tester);
    final tracking = FakeTracking();
    await pumpDemo(tester, tracking: tracking);
    await tester.tap(find.text('Noter'));
    await settle(tester);
    await tester.tap(find.text('Rechute').last);
    await settle(tester);
    await tester.tap(find.text('Enregistrer la rechute'));
    await settle(tester);
    expect(tracking.added, hasLength(1));
    expect(tracking.added.single.$1, 'a-snus');
    expect(tracking.added.single.$3, isTrue);
    await closeDemo(tester);
  });

  testWidgets('a private addiction is not shared by default', (tester) async {
    usePhone(tester);
    final tracking = FakeTracking();
    final Addiction private = demoAddictions.first.copyWith(isPrivate: true);
    await pumpDemo(tester, tracking: tracking, addictions: [private]);
    await tester.tap(find.text('Noter'));
    await settle(tester);
    await tester.tap(find.text('Rechute').last);
    await settle(tester);
    await tester.tap(find.text('Enregistrer la rechute'));
    await settle(tester);
    expect(tracking.added.single.$3, isFalse);
    await closeDemo(tester);
  });

  testWidgets('a habit is ticked from its line', (tester) async {
    usePhone(tester);
    await pumpDemo(tester);
    bool isOn(int days) => find
        .bySemanticsLabel(RegExp('^Sport, $days jours sur 7'))
        .evaluate()
        .isNotEmpty;
    expect(isOn(2), isTrue);
    await tester.tap(find.text('Sport'));
    await settle(tester);
    expect(isOn(3), isTrue);
    await closeDemo(tester);
  });

  testWidgets('sharing is asked once, before anything shows', (tester) async {
    usePhone(tester);
    final profiles = FakeProfiles(profile: demoProfile(historyVisible: null));
    await pumpDemo(tester, profiles: profiles);
    expect(find.text('Le groupe peut maintenant voir ton suivi'), findsOneWidget);
    await tester.tap(find.text('Passer en profil privé'));
    await settle(tester);
    expect(profiles.profile!.isPrivate, isTrue);
    expect(find.text('Sans snus depuis'), findsOneWidget);
    await closeDemo(tester);
  });

  testWidgets('another player shows what they share', (tester) async {
    usePhone(tester);
    await pumpDemo(tester, route: Routes.player(maxou));
    expect(find.text('Sans clope depuis'), findsOneWidget);
    expect(find.text('10 jours 20 h'), findsOneWidget);
    expect(find.text('27 jours sans rechute, 10 avec sport.'), findsOneWidget);
    await closeDemo(tester);
  });

  testWidgets('works with nothing followed yet', (tester) async {
    usePhone(tester);
    await pumpDemo(tester, addictions: const [], habits: const []);
    expect(find.text('Ajouter une addiction'), findsOneWidget);
    await tester.tap(find.text('Suivi'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    await closeDemo(tester);
  });
}
