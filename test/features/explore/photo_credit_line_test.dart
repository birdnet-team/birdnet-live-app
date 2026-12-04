import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:birdnet_live/l10n/app_localizations.dart';

import 'package:birdnet_live/features/explore/widgets/photo_credit_line.dart';
import 'package:birdnet_live/shared/utils/photo_credit.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    PhotoCredit credit, {
    Locale locale = const Locale('en'),
  }) => tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: PhotoCreditLine(credit: credit)),
    ),
  );

  /// The text of the line's Text.rich.
  String lineText(WidgetTester tester) => tester
      .widget<RichText>(
        find.descendant(
          of: find.byType(PhotoCreditLine),
          matching: find.byType(RichText),
        ),
      )
      .text
      .toPlainText();

  testWidgets('photographer, license, and source, with the license linked', (
    tester,
  ) async {
    final credit = PhotoCredit.fromFields(
      author: 'Kent Ross',
      license: 'cc-by-nc',
      source: 'iNaturalist',
    )!;
    await pump(tester, credit);

    expect(lineText(tester), 'Photo: Kent Ross · CC\u00A0BY-NC · iNaturalist');
    expect(find.byType(InkWell), findsOneWidget);
    final handle = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.byType(InkWell)),
      matchesSemantics(
        label: 'Photo: Kent Ross · CC\u00A0BY-NC · iNaturalist',
        isLink: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('a Macaulay Library photo as Macaulay credits it', (
    tester,
  ) async {
    final credit = PhotoCredit.fromFields(
      author: 'Ryan Schain',
      license: '© Macaulay Library',
      source: 'Macaulay Library ML68039391',
    )!;
    await pump(tester, credit);

    expect(lineText(tester), 'Photo: © Ryan Schain / Macaulay Library');
    expect(find.byType(InkWell), findsOneWidget);
  });

  testWidgets('public domain is localized, and has no link', (tester) async {
    final credit = PhotoCredit.fromFields(
      author: 'Adrian Pingstone',
      license: 'pd',
      source: 'Wikimedia',
    )!;
    await pump(tester, credit, locale: const Locale('de'));

    expect(lineText(tester), 'Foto: Adrian Pingstone · Gemeinfrei · Wikimedia');
    expect(find.byType(InkWell), findsNothing);
  });
}
