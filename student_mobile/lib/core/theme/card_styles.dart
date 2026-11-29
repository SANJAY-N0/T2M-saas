import 'package:flutter/material.dart';

import 'app_radius.dart';
import 'app_spacing.dart';

abstract final class AppCardStyles {
  static const CardThemeData theme = CardThemeData(
    elevation: 0,
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
      side: BorderSide(color: Color(0x14000000)),
    ),
  );

  static const EdgeInsets padding = EdgeInsets.all(AppSpacing.l);
}
