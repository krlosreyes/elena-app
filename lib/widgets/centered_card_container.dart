import 'package:flutter/material.dart';

class CenteredCardContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;
  final double elevation;
  final Color? cardColor;

  const CenteredCardContainer({
    super.key,
    required this.child,
    this.maxWidth = 420, // Ajusta el ancho máximo de la tarjeta
    this.padding = const EdgeInsets.all(28), // Padding interno
    this.elevation = 8, // Sombra de la tarjeta
    this.cardColor, // Por si quieres customizar el color
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Card(
            color: cardColor ?? Theme.of(context).cardColor,
            elevation: elevation,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: padding!,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
