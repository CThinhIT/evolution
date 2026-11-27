import 'package:flutter/material.dart';

import '../../data/config/models/unit_config.dart';

/// Placeholder icon and Vietnamese label for each unit role, used until unit
/// portraits exist.
extension UnitRoleStyle on UnitRole {
  IconData get icon => switch (this) {
    UnitRole.melee => Icons.shield_rounded,
    UnitRole.ranged => Icons.gps_fixed_rounded,
    UnitRole.striker => Icons.bolt_rounded,
    UnitRole.support => Icons.auto_awesome_rounded,
    UnitRole.tank => Icons.security_rounded,
    UnitRole.superUnit => Icons.star_rounded,
  };

  String get label => switch (this) {
    UnitRole.melee => 'Cận chiến',
    UnitRole.ranged => 'Đánh xa',
    UnitRole.striker => 'Đột kích',
    UnitRole.support => 'Hỗ trợ',
    UnitRole.tank => 'Đỡ đòn',
    UnitRole.superUnit => 'Siêu lính',
  };
}
