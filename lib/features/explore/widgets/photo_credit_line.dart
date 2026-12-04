// =============================================================================
// Photo Credit Line — the credit under a species photo
// =============================================================================
//
// One line of small text under the photo on the species details, for example
// "Photo: Kent Ross · CC BY-NC · iNaturalist", or, for a Macaulay Library
// photo, "Photo: © Ryan Schain / Macaulay Library". The license (or the
// Macaulay credit) is underlined, and tapping the line opens its page.
//
// ### Usage
//
// ```dart
// final credit = PhotoCredit.of(species);
// if (credit != null) PhotoCreditLine(credit: credit);
// ```
// =============================================================================

import 'package:flutter/material.dart';
import 'package:birdnet_live/l10n/app_localizations.dart';

import '../../../shared/services/link_launcher.dart';
import '../../../shared/utils/photo_credit.dart';

/// The credit of a species photo, with its license linked.
class PhotoCreditLine extends StatelessWidget {
  const PhotoCreditLine({
    super.key,
    required this.credit,
    this.highContrast = false,
  });

  /// The credit to show.
  final PhotoCredit credit;

  /// Full-contrast text instead of the dimmed default.
  final bool highContrast;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final style = theme.textTheme.bodySmall?.copyWith(
      color: highContrast ? onSurface : onSurface.withAlpha(100),
    );
    final url = credit.url;
    final linkStyle = url == null
        ? null
        : style?.copyWith(
            decoration: TextDecoration.underline,
            decorationColor: style.color,
          );

    final parts = <TextSpan>[];
    if (credit.isMacaulay) {
      final author = credit.author;
      parts.add(
        TextSpan(
          text: '© ${author != null ? '$author / ' : ''}Macaulay Library',
          style: linkStyle,
        ),
      );
    } else {
      final license = credit.license;
      if (credit.author != null) parts.add(TextSpan(text: credit.author));
      if (license != null) {
        parts.add(
          TextSpan(
            // Non-breaking spaces keep a name like "CC BY-SA 3.0 AU" on one line
            text: license.isPublicDomain
                ? l10n.speciesPhotoPublicDomain
                : license.name.replaceAll(' ', '\u00A0'),
            style: linkStyle,
          ),
        );
      }
      if (credit.source != null) parts.add(TextSpan(text: credit.source));
    }

    final children = <InlineSpan>[
      TextSpan(text: '${l10n.speciesPhotoCreditLabel}: '),
    ];
    for (var i = 0; i < parts.length; i++) {
      if (i > 0) children.add(const TextSpan(text: ' · '));
      children.add(parts[i]);
    }
    final line = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text.rich(TextSpan(style: style, children: children)),
    );

    if (url == null) return line;
    return Semantics(
      link: true,
      child: InkWell(onTap: () => openExternalUrl(context, url), child: line),
    );
  }
}
