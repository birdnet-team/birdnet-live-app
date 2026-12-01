// =============================================================================
// Score Blacklist — Per-model sensitivity for noisy labels
// =============================================================================
//
// Some model labels are known to produce common false positives in the field.
// This helper parses a model-specific JSON asset that maps English common names
// from the classifier labels to a sensitivity, then builds a dense vector of
// logit offsets aligned with the model output tensor. App-level species-name
// localization happens later in UI/export layers, so user language settings do
// not affect these model-label matches.
//
// A listed label gets its own sensitivity on top of the one the user chose:
// the same shift along the sigmoid curve as `PostProcessor.applySensitivity`,
// `(sensitivity - 1.0) * 5.0` in logit space. A value below 1.0 pushes weak
// and middling scores of that label down and leaves confident ones nearly
// unchanged, so a clear call is still reported with its real confidence.
// (Until November 2026 the values were score multipliers, which also capped
// the score of a real detection.)
//
// Example JSON:
//
// ```json
// {
//   "Red Fox": 0.71
// }
// ```
//
// The feature is intentionally internal: users do not see or edit it from the
// app UI, but the plain JSON asset remains easy to tune for each model.
// =============================================================================

import 'dart:convert';

import 'models/species.dart';

/// Parses the per-label sensitivities and turns them into logit offsets.
abstract final class ScoreBlacklist {
  /// Logit offset per unit of sensitivity, as in the user-facing sensitivity
  /// (see `PostProcessor.applySensitivity`).
  static const double logitsPerSensitivity = 5.0;

  /// Parse a JSON object mapping English common names to a sensitivity in
  /// [0, 1]. `1.0` leaves the label unchanged.
  static Map<String, double> parse(String content) {
    if (content.trim().isEmpty) return const <String, double>{};

    final decoded = jsonDecode(content);
    if (decoded is! Map) {
      throw const FormatException('Score blacklist must be a JSON object.');
    }

    final sensitivities = <String, double>{};
    for (final entry in decoded.entries) {
      final name = entry.key.toString().trim();
      if (name.isEmpty) {
        throw const FormatException(
          'Score blacklist contains an empty label name.',
        );
      }

      final rawValue = entry.value;
      if (rawValue is! num) {
        throw FormatException(
          'Score blacklist sensitivity for "$name" must be numeric.',
        );
      }

      final sensitivity = rawValue.toDouble();
      if (sensitivity.isNaN ||
          sensitivity.isInfinite ||
          sensitivity < 0.0 ||
          sensitivity > 1.0) {
        throw FormatException(
          'Score blacklist sensitivity for "$name" must be between 0 and 1.',
        );
      }

      sensitivities[name] = sensitivity;
    }

    return Map.unmodifiable(sensitivities);
  }

  /// The logit offset of a label with [sensitivity]; `0.0` for `1.0`.
  static double biasFor(double sensitivity) =>
      (sensitivity - 1.0) * logitsPerSensitivity;

  /// Build a dense vector of logit offsets aligned with [labels], for
  /// `PostProcessor.applySensitivityAll`.
  ///
  /// Unknown label names throw so model-tuning mistakes are caught on load.
  /// An empty blacklist, or one whose entries are all 1.0, returns an empty
  /// vector, which callers can treat as a fast no-op.
  static List<double> buildBiasVector({
    required List<Species> labels,
    required Map<String, double> sensitivities,
  }) {
    if (sensitivities.isEmpty) return const <double>[];

    final biases = List<double>.filled(labels.length, 0.0);
    final unmatched = sensitivities.keys.toSet();

    for (var i = 0; i < labels.length; i++) {
      final sensitivity = sensitivities[labels[i].commonName];
      if (sensitivity == null) continue;
      biases[i] = biasFor(sensitivity);
      unmatched.remove(labels[i].commonName);
    }

    if (unmatched.isNotEmpty) {
      final names = unmatched.toList()..sort();
      throw FormatException(
        'Score blacklist contains unknown model label names: ${names.join(', ')}',
      );
    }

    if (biases.every((bias) => bias == 0.0)) return const <double>[];
    return biases;
  }
}
