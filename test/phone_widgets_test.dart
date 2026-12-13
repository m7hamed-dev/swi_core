import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:swi_core/swi_core.dart';

void main() {
  Widget app(Widget child, {Brightness brightness = Brightness.light, double textScale = 1}) => MaterialApp(
    theme: ThemeData(brightness: brightness),
    builder: (context, page) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
      child: page!,
    ),
    home: child,
  );

  FloatingNavBar bar({int? selected = 0, ValueChanged<int>? onSelected}) => FloatingNavBar(
    items: const [
      NavBarItem(icon: AppIcons.report, label: 'Home'),
      NavBarItem(icon: AppIcons.notification, label: 'A much longer name than fits'),
      NavBarItem(icon: AppIcons.settings, label: 'Settings'),
    ],
    selectedIndex: selected,
    onSelected: onSelected ?? (_) {},
  );

  group('the floating bar', () {
    testWidgets('tells the tab tapped, and lights the one it is given', (tester) async {
      final semantics = tester.ensureSemantics();
      int? tapped;
      await tester.pumpWidget(app(Scaffold(bottomNavigationBar: bar(onSelected: (i) => tapped = i))));
      await tester.tap(find.text('Settings'));
      expect(tapped, 2);
      expect(tester.getSemantics(find.bySemanticsLabel('Home')), isSemantics(isSelected: true, isButton: true));
      semantics.dispose();
    });

    testWidgets('a badge is a dot to see and words to hear', (tester) async {
      final semantics = tester.ensureSemantics();
      Widget page(String? badge) => app(
        Scaffold(
          bottomNavigationBar: FloatingNavBar(
            items: [
              NavBarItem(icon: AppIcons.notification, label: 'News', badge: badge),
              const NavBarItem(icon: AppIcons.settings, label: 'Settings'),
            ],
            selectedIndex: 1,
            onSelected: (_) {},
          ),
        ),
      );
      double scale(int tab) => tester.widgetList<AnimatedScale>(find.byType(AnimatedScale)).elementAt(tab).scale;

      await tester.pumpWidget(page(null));
      expect([scale(0), scale(1)], [0, 0]);
      expect(find.bySemanticsLabel('News'), findsOneWidget);
      await tester.pumpWidget(page('unread'));
      await tester.pumpAndSettle();
      expect([scale(0), scale(1)], [1, 0]);
      expect(find.bySemanticsLabel('News, unread'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('the body runs under it and knows how much it covers', (tester) async {
      late double covered;
      await tester.pumpWidget(
        app(
          Scaffold(
            extendBody: true,
            body: Builder(
              builder: (context) {
                covered = MediaQuery.paddingOf(context).bottom;
                return const SizedBox.expand();
              },
            ),
            bottomNavigationBar: bar(),
          ),
        ),
      );
      expect(covered, tester.getSize(find.byType(FloatingNavBar)).height);
      expect(covered, greaterThanOrEqualTo(FloatingNavBar.height));
    });

    for (final inset in [0.0, 24.0, 48.0]) {
      testWidgets('stands clear of the phone\'s edge, inset $inset', (tester) async {
        tester.view.viewPadding = FakeViewPadding(bottom: inset * tester.view.devicePixelRatio);
        tester.view.padding = FakeViewPadding(bottom: inset * tester.view.devicePixelRatio);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(app(Scaffold(extendBody: true, bottomNavigationBar: bar())));
        final screen = tester.getRect(find.byType(Scaffold)).bottom;
        final capsule = tester.getRect(find.byType(ClipRRect).first).bottom;
        // The three buttons (48) are never covered.
        expect(screen - capsule, greaterThanOrEqualTo(inset >= 40 ? inset : 12.0));
      });
    }

    for (final brightness in Brightness.values) {
      testWidgets('the phone\'s own icons, at both ends, read on a ${brightness.name} page', (tester) async {
        await tester.pumpWidget(app(Scaffold(bottomNavigationBar: bar()), brightness: brightness));
        final icons = brightness == Brightness.light ? Brightness.dark : Brightness.light;
        final style = tester
            .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
              find.descendant(
                of: find.byType(FloatingNavBar),
                matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
              ),
            )
            .value;
        expect(style.statusBarIconBrightness, icons);
        expect(style.systemNavigationBarIconBrightness, icons);
      });
    }

    testWidgets('large text and a narrow phone do not overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(Scaffold(bottomNavigationBar: bar(selected: null)), textScale: 2));
      expect(tester.takeException(), isNull);
    });
  });

  test('a status reads on its ground, whatever colour the server sends', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return ((x > y ? x : y) + .05) / ((x > y ? y : x) + .05);
    }

    for (final color in const [Color(0xFFFFF700), Color(0xFF014ED7), Color(0xFF000000), Color(0xFFFFFFFF), Color(0xFFF59E0B)]) {
      expect(contrast(StatusLabel.readable(color, Brightness.light), Colors.white), greaterThanOrEqualTo(4.5), reason: '$color');
      expect(
        contrast(StatusLabel.readable(color, Brightness.dark), AppTokens.dark.surface),
        greaterThanOrEqualTo(4.0),
        reason: '$color',
      );
    }
  });

  testWidgets('a row is tapped and held; only a group\'s ends are round', (tester) async {
    var taps = 0, holds = 0;
    await tester.pumpWidget(
      app(
        Scaffold(
          body: Column(
            children: [
              GroupedTile(isLast: false, onTap: () => taps++, onLongPress: () => holds++, child: const Text('first')),
              const GroupedTile(isFirst: false, child: Text('last')),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('first'));
    await tester.longPress(find.text('first'));
    expect((taps, holds), (1, 1));
    final shapes = [
      for (final m in tester.widgetList<Material>(
        find.descendant(of: find.byType(GroupedTile), matching: find.byType(Material)),
      ))
        m.borderRadius! as BorderRadius,
    ];
    expect(shapes.first.bottomLeft, Radius.zero);
    expect(shapes.first.topLeft, GroupedTile.radius);
    expect(shapes.last.topLeft, Radius.zero);
  });

  testWidgets('a pill tells its place; the current one does nothing', (tester) async {
    final picked = <int>[];
    await tester.pumpWidget(
      app(Scaffold(body: PillTabs(tabs: const ['a', 'b'], selectedIndex: 0, onSelected: picked.add))),
    );
    await tester.tap(find.text('a'));
    await tester.tap(find.text('b'));
    expect(picked, [1]);
  });
}
