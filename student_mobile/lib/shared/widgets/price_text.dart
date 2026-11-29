import 'package:flutter/material.dart';

import '../../core/utils/money_formatter.dart';

/// Displays integer paise as Indian rupees with one consistent style.
class PriceText extends StatelessWidget {
  const PriceText(this.paise, {super.key, this.style});

  final int paise;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Text(
      MoneyFormatter.inr(paise),
      style: style ??
          Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    );
  }
}
