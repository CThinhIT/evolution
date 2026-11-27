import 'package:flutter/widgets.dart';

/// Short side of a typical phone in landscape, in logical pixels. UI sizes are
/// authored for this height and scaled for smaller or larger screens.
const double _referenceShortSide = 390;
const double _minScale = 0.85;
const double _maxScale = 1.35;

extension UiScale on BuildContext {
  double get uiScale =>
      (MediaQuery.sizeOf(this).shortestSide / _referenceShortSide).clamp(_minScale, _maxScale);
}
