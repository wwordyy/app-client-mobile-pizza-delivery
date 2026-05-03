import 'package:flutter/material.dart';

const String _kHomeRoute = '/home';

class PizzeriaLogo extends StatelessWidget {
  const PizzeriaLogo({super.key, required this.fontSize, this.useInkWell = true});

  final double fontSize;

  final bool useInkWell;

  static void navigateToHome(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      _kHomeRoute,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Text(
      'пиццерия',
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        color: const Color(0xFFFF3E00),
      ),
    );
    final padded = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      child: text,
    );
    if (!useInkWell) return padded;
    return InkWell(
      onTap: () => navigateToHome(context),
      borderRadius: BorderRadius.circular(8),
      child: padded,
    );
  }
}
