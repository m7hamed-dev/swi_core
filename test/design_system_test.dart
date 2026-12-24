import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:swi_core/swi_core.dart';

void main() {
  late BuildContext page;

  Widget app({
    Widget? body,
    Brightness brightness = Brightness.light,
    TextDirection direction = TextDirection.rtl,
    double textScale = 1,
    bool still = false,
  }) => MaterialApp(
    theme: buildAppTheme(brightness),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale), disableAnimations: still),
      child: Directionality(textDirection: direction, child: child!),
    ),
    home: Scaffold(
      body: Builder(
        builder: (context) {
          page = context;
          return body ?? const SizedBox();
        },
      ),
    ),
  );

  void screen(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  const phone = Size(360, 640);
  const desktop = Size(1280, 800);

  group('a state', () {
    for (final kind in AppStateKind.values) {
      testWidgets('${kind.name} fits a small phone, in both directions, with large text', (tester) async {
        screen(tester, const Size(320, 480));
        for (final direction in TextDirection.values) {
          for (final brightness in Brightness.values) {
            await tester.pumpWidget(
              app(
                direction: direction,
                brightness: brightness,
                textScale: 1.6,
                body: AppStateView(
                  kind: kind,
                  title: 'استغرق الخادم وقتًا طويلًا في الرد',
                  message: 'تحقق من الشبكة ثم أعد المحاولة، وإن استمر ذلك فأخبر مدير النظام.',
                  actionLabel: 'إعادة المحاولة',
                  onAction: () {},
                  secondaryLabel: 'العودة إلى الرئيسية',
                  onSecondary: () {},
                ),
              ),
            );
            await tester.pump(const Duration(seconds: 1));
            expect(tester.takeException(), isNull);
          }
        }
      });
    }

    testWidgets('offers a way out only when there is one', (tester) async {
      var retried = 0;
      await tester.pumpWidget(app(body: const AppStateView(kind: AppStateKind.offline, title: 'Offline', actionLabel: 'Retry')));
      expect(find.text('Retry'), findsNothing);

      await tester.pumpWidget(
        app(body: AppStateView(kind: AppStateKind.offline, title: 'Offline', actionLabel: 'Retry', onAction: () => retried++)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Retry'));
      expect(retried, 1);
    });

    testWidgets('comes to rest, and starts at rest for someone who asked for less motion', (tester) async {
      await tester.pumpWidget(app(body: const AppStateView(kind: AppStateKind.success, title: 'Saved')));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app(still: true, body: const AppStateView(kind: AppStateKind.empty, title: 'Empty')));
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });

    test('every way a call fails has its own drawing or shares a fitting one', () {
      expect(FailureKind.offline.stateKind, AppStateKind.offline);
      expect(FailureKind.unauthorized.stateKind, AppStateKind.sessionExpired);
      expect(FailureKind.forbidden.stateKind, AppStateKind.forbidden);
      expect(FailureKind.server.stateKind, AppStateKind.serverError);
      expect(FailureKind.timeout.stateKind, FailureKind.connection.stateKind);
    });
  });

  group('a button', () {
    testWidgets('takes no tap while loading or disabled, and says so', (tester) async {
      final semantics = tester.ensureSemantics();
      var taps = 0;
      Future<void> tapOn(AppButton button) async {
        await tester.pumpWidget(app(body: Center(child: button)));
        await tester.pump(const Duration(seconds: 1));
        await tester.tap(find.byType(AppButton));
        await tester.pump(const Duration(milliseconds: 300));
      }

      await tapOn(AppButton(label: 'Save', onPressed: () => taps++));
      expect(taps, 1);
      await tapOn(AppButton(label: 'Save', loading: true, onPressed: () => taps++));
      await tapOn(AppButton(label: 'Save', enabled: false, onPressed: () => taps++));
      await tapOn(const AppButton(label: 'Save', onPressed: null));
      expect(taps, 1);
      expect(tester.getSemantics(find.bySemanticsLabel('Save')), isSemantics(isButton: true, isEnabled: false));
      semantics.dispose();
    });

    testWidgets('keeps its size while loading', (tester) async {
      await tester.pumpWidget(app(body: Center(child: AppButton(label: 'Save', width: 200, onPressed: () {}))));
      final size = tester.getSize(find.byType(AppButton));
      await tester.pumpWidget(app(body: Center(child: AppButton(label: 'Save', width: 200, loading: true, onPressed: () {}))));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.getSize(find.byType(AppButton)), size);
      expect(size.height, greaterThanOrEqualTo(44));
    });

    testWidgets('fits a long name in a narrow place', (tester) async {
      await tester.pumpWidget(
        app(
          textScale: 2,
          body: Center(child: AppButton(label: 'Accept and assign the operation', width: 120, icon: AppIcons.checkCircle, onPressed: () {})),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('a question', () {
    Future<bool> ask() => showAppConfirm(
      page,
      title: 'Delete the customer',
      message: 'It cannot be undone.',
      confirmLabel: 'Delete',
      cancelLabel: 'Cancel',
    );

    for (final (name, size) in [('sheet on a phone', phone), ('dialog on a desktop', desktop)]) {
      testWidgets('is a $name; only its own button is a yes', (tester) async {
        screen(tester, size);
        await tester.pumpWidget(app());

        var answer = ask();
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), size == phone ? findsNothing : findsOneWidget);
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        expect(await answer, isTrue);

        answer = ask();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(await answer, isFalse);

        // Closed by tapping beside it.
        answer = ask();
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        expect(await answer, isFalse);
      });
    }
  });

  group('a panel', () {
    testWidgets('scrolls what is too tall, and closes from its head', (tester) async {
      for (final size in [phone, desktop]) {
        screen(tester, size);
        await tester.pumpWidget(app());
        showAppPanel<void>(page, title: 'Filter', child: const SizedBox(height: 2000, child: Text('tall')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Filter'), findsOneWidget);
        await tester.tap(find.byIcon(AppIcons.close));
        await tester.pumpAndSettle();
        expect(find.text('Filter'), findsNothing);
      }
    });

    testWidgets('keeps its list above the keyboard', (tester) async {
      screen(tester, phone);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpWidget(app());
      showAppPanel<void>(page, title: 'Pick', expand: true, child: ListView(children: const [TextField(), Text('one')]));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getBottomLeft(find.byType(ListView)).dy, lessThanOrEqualTo(phone.height - 300));
    });
  });

  group('a message', () {
    testWidgets('is read, in the app\'s own typeface, then goes by itself', (tester) async {
      await tester.pumpWidget(app());
      AppToast.show(page, message: 'Saved', tone: AppTone.success);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.widget<Text>(find.text('Saved')).style!.fontFamily, AppFonts.family);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsNothing);
    });

    testWidgets('a new one takes the place of the last', (tester) async {
      await tester.pumpWidget(app());
      AppToast.show(page, message: 'One');
      await tester.pump(const Duration(milliseconds: 400));
      AppToast.show(page, message: 'Two', tone: AppTone.error);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('One'), findsNothing);
      expect(find.text('Two'), findsOneWidget);
      await tester.tap(find.text('Two'));
      await tester.pumpAndSettle();
      expect(find.text('Two'), findsNothing);
    });

    testWidgets('its button does its work and closes it', (tester) async {
      var undone = 0;
      await tester.pumpWidget(app());
      AppToast.show(page, message: 'Deleted', actionLabel: 'Undo', onAction: () => undone++);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(undone, 1);
      expect(find.text('Deleted'), findsNothing);
    });

    testWidgets('leaves a phone\'s title bar, and its back button, in reach', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app());
      AppToast.show(page, message: 'Saved');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final card = find.ancestor(of: find.text('Saved'), matching: find.byType(DecoratedBox)).last;
      expect(tester.getTopLeft(card).dy, greaterThanOrEqualTo(kToolbarHeight));
      AppToast.dismiss();
      await tester.pump();
    });

    testWidgets('goes with the app it was shown over', (tester) async {
      await tester.pumpWidget(app());
      AppToast.show(page, message: 'Saved');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpWidget(const SizedBox());
      AppToast.dismiss();
      expect(tester.takeException(), isNull);
    });
  });

  group('a skeleton', () {
    testWidgets('says "loading" once, and stands still when asked', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        app(still: true, body: const AppSkeleton(semanticLabel: 'Loading', child: AppSkeletonList(count: 3))),
      );
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
      semantics.dispose();
    });

    testWidgets('shines otherwise', (tester) async {
      await tester.pumpWidget(app(body: const AppSkeleton(child: AppSkeletonList(count: 3))));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpWidget(const SizedBox());
    });
  });

  test('a width has one layout, and the two apps agree on it', () {
    expect(AppScreen.forWidth(390), AppScreen.phone);
    expect(AppScreen.forWidth(768), AppScreen.tablet);
    expect(AppScreen.forWidth(1023), AppScreen.tablet);
    expect(AppScreen.forWidth(1024), AppScreen.desktop);
  });

  test('every tone reads on its surface', () {
    for (final (tokens, brightness) in [(AppTokens.light, Brightness.light), (AppTokens.dark, Brightness.dark)]) {
      for (final tone in AppTone.values) {
        final ink = StatusLabel.readable(tone.color(tokens), brightness).computeLuminance();
        final ground = tokens.surface.computeLuminance();
        final (light, dark) = ink > ground ? (ink, ground) : (ground, ink);
        expect((light + .05) / (dark + .05), greaterThanOrEqualTo(4.4), reason: '${tone.name}, ${brightness.name}');
      }
    }
  });
}
