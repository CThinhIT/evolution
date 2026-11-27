import 'package:flame/components.dart';

import '../../../../data/config/models/unit_config.dart';

/// In-game frame sizes from the sprite spec, plus the width of the unit's
/// body used for spacing and range checks.
extension UnitFrameMetrics on UnitSizeClass {
  Vector2 get frameSize => switch (this) {
    UnitSizeClass.small => Vector2(128, 128),
    UnitSizeClass.medium => Vector2(160, 128),
    UnitSizeClass.large => Vector2(160, 160),
    UnitSizeClass.huge => Vector2(320, 256),
  };

  double get bodyWidth => switch (this) {
    UnitSizeClass.small => 52,
    UnitSizeClass.medium => 104,
    UnitSizeClass.large => 92,
    UnitSizeClass.huge => 240,
  };
}

/// Sprite frames leave this many world units under the feet.
const double unitFootMargin = 8;
