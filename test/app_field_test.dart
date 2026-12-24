import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:swi_core/swi_core.dart';

Widget _host(Widget child, {double width = 320.0}) => MaterialApp(
  theme: buildAppTheme(Brightness.light),
  home: Scaffold(
    body: Center(child: SizedBox(width: width, child: child)),
  ),
);

void main() {
  testWidgets('a picker is as tall as a text input beside it', (tester) async {
    await tester.pumpWidget(
      _host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const TextField(
              style: AppTypography.fieldText,
              decoration: InputDecoration(hintText: 'name'),
            ),
            AppPickerField(text: 'pick', onTap: () {}),
          ],
        ),
      ),
    );
    final input = tester.getSize(find.byType(TextField)).height;
    expect((tester.getSize(find.byType(AppPickerField)).height - input).abs(), lessThanOrEqualTo(2.0));
  });

  group('a segmented switch shares its width', () {
    Future<List<double>> widths(WidgetTester tester, List<String> labels, {double width = 320.0}) async {
      await tester.pumpWidget(
        _host(
          AppSegmented<int>(
            segments: [for (final (i, label) in labels.indexed) AppSegment(value: i, label: label)],
            selected: 0,
            onSelected: (_) {},
          ),
          width: width,
        ),
      );
      expect(tester.takeException(), isNull);
      return [for (final segment in tester.widgetList<Text>(find.byType(Text))) segment.data!]
          .map((label) => tester.getSize(find.ancestor(of: find.text(label), matching: find.byType(AnimatedContainer))).width)
          .toList();
    }

    testWidgets('equally while every label fits', (tester) async {
      final [one, two] = await widths(tester, ['one', 'two']);
      expect(one, two);
    });

    testWidgets('by the labels when one is long', (tester) async {
      final [short, long] = await widths(tester, ['one', 'a much longer label'], width: 300.0);
      expect(long, greaterThan(short));
      expect(short + long, closeTo(300.0 - 8.0, .01));
    });

    testWidgets('and stays inside it when there is no room at all', (tester) async {
      final narrow = await widths(tester, ['first of three', 'second of three', 'third of three'], width: 150.0);
      expect(narrow.reduce((a, b) => a + b), closeTo(150.0 - 8.0, .01));
      await widths(tester, ['first of three', 'second of three', 'third of three'], width: 40.0);
    });
  });

  testWidgets('a segment is chosen once, and the chosen one takes no tap', (tester) async {
    final chosen = <int>[];
    await tester.pumpWidget(
      _host(
        AppSegmented<int>(
          segments: const [AppSegment(value: 0, label: 'one'), AppSegment(value: 1, label: 'two')],
          selected: 0,
          onSelected: chosen.add,
        ),
      ),
    );
    await tester.tap(find.text('one'));
    await tester.tap(find.text('two'));
    expect(chosen, [1]);
  });

  testWidgets('a long choice shrinks rather than overflowing', (tester) async {
    await tester.pumpWidget(
      _host(
        AppSegmented<int>(
          segments: const [
            AppSegment(value: 0, label: 'numbers and also letters', icon: AppIcons.text),
            AppSegment(value: 1, label: 'numbers only', icon: AppIcons.number),
          ],
          selected: 0,
          onSelected: (_) {},
        ),
        width: 180.0,
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
