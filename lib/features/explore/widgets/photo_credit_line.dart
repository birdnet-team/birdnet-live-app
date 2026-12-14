// =============================================================================
// Photo Credit Line — the credit under a species photo
// =============================================================================
//
// One line of small text under the photo on the species details, for example
// "Photo: Kent Ross · CC BY-NC · iNaturalist", or, for a Macaulay Library
// photo, "Photo: © Ryan Schain / Macaulay Library". Plain text: the app links
// to no license or photo page (the HTML report does).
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

import '../../../shared/utils/photo_credit.dart';

/// The credit of a species photo: photographer, license, and source.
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

    final author = credit.author;
    final license = credit.license;
    final parts = credit.isMacaulay
        ? ['© ${author != null ? '$author / ' : ''}Macaulay Library']
        : [
            ?author,
            if (license != null)
              // Non-breaking spaces keep a name like "CC BY-SA 3.0 AU" on one
              // line
              license.isPublicDomain
                  ? l10n.speciesPhotoPublicDomain
                  : license.name.replaceAll(' ', '\u00A0'),
            ?credit.source,
          ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        '${l10n.speciesPhotoCreditLabel}: ${parts.join(' · ')}',
        style: style,
      ),
    );
  }
}
