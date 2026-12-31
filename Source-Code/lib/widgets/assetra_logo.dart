import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Custom vector Assetra emblem combining a location pin, letter 'A', and leaf
/// in Forest Green and Gold.
class AssetraLogo extends StatelessWidget {
  const AssetraLogo({
    super.key,
    this.size = 72,
    this.showGroundRing = false,
    this.onDarkBackground = false,
  });

  final double size;
  final bool showGroundRing;
  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Assetra logo featuring the letter A, a location pin, and a leaf',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: AssetraLogoPainter(
            showGroundRing: showGroundRing,
            onDarkBackground: onDarkBackground,
          ),
        ),
      ),
    );
  }
}

/// Branded lockup pairing the Assetra logo mark with clean typography.
class AssetraLogoLockup extends StatelessWidget {
  const AssetraLogoLockup({
    super.key,
    this.logoSize = 40,
    this.title = 'Assetra',
    this.subtitle,
    this.onDarkBackground = false,
  });

  final double logoSize;
  final String title;
  final String? subtitle;
  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    final textColor = onDarkBackground
        ? AssetraPalette.ivory
        : Theme.of(context).colorScheme.onSurface;
    final subColor = onDarkBackground
        ? AssetraPalette.sageMuted
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AssetraLogo(size: logoSize, onDarkBackground: onDarkBackground),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: textColor,
                      ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AssetraPalette.gold,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: subColor,
                      fontWeight: FontWeight.w500,
                    ),
              ),
          ],
        ),
      ],
    );
  }
}

class AssetraLogoPainter extends CustomPainter {
  const AssetraLogoPainter({
    this.showGroundRing = false,
    this.onDarkBackground = false,
  });

  final bool showGroundRing;
  final bool onDarkBackground;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Optional golden locator pulse ring below the pin tip.
    if (showGroundRing) {
      final ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.028
        ..color = AssetraPalette.goldBright.withValues(alpha: 0.55);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.90),
          width: w * 0.44,
          height: h * 0.11,
        ),
        ringPaint,
      );
    }

    // 2. Location pin outer teardrop path.
    final pinPath = Path()
      ..moveTo(w * 0.50, h * 0.90)
      ..cubicTo(
        w * 0.32,
        h * 0.72,
        w * 0.17,
        h * 0.55,
        w * 0.17,
        h * 0.38,
      )
      ..arcToPoint(
        Offset(w * 0.83, h * 0.38),
        radius: Radius.circular(w * 0.33),
        clockwise: true,
      )
      ..cubicTo(
        w * 0.83,
        h * 0.55,
        w * 0.68,
        h * 0.72,
        w * 0.50,
        h * 0.90,
      )
      ..close();

    // Subtle soft shadow behind the pin.
    canvas.drawShadow(
      pinPath,
      AssetraPalette.forestDeep.withValues(alpha: onDarkBackground ? 0.55 : 0.28),
      w * 0.04,
      false,
    );

    // Rich forest green fill for the location pin.
    final pinFill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AssetraPalette.forestMid,
          AssetraPalette.forestPrimary,
          AssetraPalette.forestDeep,
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(pinPath, pinFill);

    // Inner subtle circular crest accent inside the pin head.
    final innerRingPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.018
      ..color = AssetraPalette.gold.withValues(alpha: 0.28);
    canvas.drawCircle(Offset(w * 0.50, h * 0.38), w * 0.255, innerRingPaint);

    // Metallic gold outer border on the location pin.
    final pinBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.042
      ..strokeJoin = StrokeJoin.round
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AssetraPalette.goldBright,
          AssetraPalette.gold,
          AssetraPalette.goldDeep,
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(pinPath, pinBorder);

    // 3. Architectural letter 'A' centered inside the pin head.
    final aShader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        AssetraPalette.goldBright,
        AssetraPalette.gold,
      ],
    ).createShader(Rect.fromLTWH(w * 0.28, h * 0.16, w * 0.44, h * 0.46));

    final aStrokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.074
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = aShader;

    final aFramePath = Path()
      ..moveTo(w * 0.34, h * 0.58)
      ..lineTo(w * 0.50, h * 0.19)
      ..lineTo(w * 0.66, h * 0.58);
    canvas.drawPath(aFramePath, aStrokePaint);

    // Curved botanical crossbar of the 'A' leading cleanly into the leaf stem.
    final crossbarPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.056
      ..strokeCap = StrokeCap.round
      ..shader = aShader;
    final crossbarPath = Path()
      ..moveTo(w * 0.37, h * 0.46)
      ..quadraticBezierTo(w * 0.47, h * 0.43, w * 0.56, h * 0.45);
    canvas.drawPath(crossbarPath, crossbarPaint);

    // Golden apex jewel dot above the 'A' peak.
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.19),
      w * 0.036,
      Paint()..color = AssetraPalette.goldBright,
    );

    // 4. Organic botanical leaf sprouting cleanly from the 'A' crossbar across the right shoulder.
    final leafOrigin = Offset(w * 0.53, h * 0.44);
    final leafTip = Offset(w * 0.87, h * 0.17);

    final leafTopHalf = Path()
      ..moveTo(leafOrigin.dx, leafOrigin.dy)
      ..cubicTo(
        w * 0.58,
        h * 0.28,
        w * 0.72,
        h * 0.18,
        leafTip.dx,
        leafTip.dy,
      )
      ..cubicTo(
        w * 0.75,
        h * 0.29,
        w * 0.64,
        h * 0.38,
        leafOrigin.dx,
        leafOrigin.dy,
      )
      ..close();

    final leafBottomHalf = Path()
      ..moveTo(leafOrigin.dx, leafOrigin.dy)
      ..cubicTo(
        w * 0.64,
        h * 0.38,
        w * 0.75,
        h * 0.29,
        leafTip.dx,
        leafTip.dy,
      )
      ..cubicTo(
        w * 0.83,
        h * 0.35,
        w * 0.71,
        h * 0.48,
        leafOrigin.dx,
        leafOrigin.dy,
      )
      ..close();

    // Forest-emerald upper blade & metallic gold lower blade for sharp two-tone legibility.
    canvas.drawPath(
      leafTopHalf,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [AssetraPalette.forestMid, AssetraPalette.leafLight],
        ).createShader(Rect.fromLTWH(w * 0.52, h * 0.16, w * 0.36, h * 0.30)),
    );

    canvas.drawPath(
      leafBottomHalf,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [AssetraPalette.gold, AssetraPalette.goldBright],
        ).createShader(Rect.fromLTWH(w * 0.52, h * 0.16, w * 0.36, h * 0.34)),
    );

    // Crisp gold outline around the full leaf silhouette.
    final fullLeafOutline = Path()
      ..moveTo(leafOrigin.dx, leafOrigin.dy)
      ..cubicTo(w * 0.58, h * 0.28, w * 0.72, h * 0.18, leafTip.dx, leafTip.dy)
      ..cubicTo(w * 0.83, h * 0.35, w * 0.71, h * 0.48, leafOrigin.dx, leafOrigin.dy)
      ..close();
    canvas.drawPath(
      fullLeafOutline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.022
        ..strokeJoin = StrokeJoin.round
        ..color = AssetraPalette.goldBright,
    );

    // Central leaf midrib vein kept cleanly inside the blade.
    final midribPath = Path()
      ..moveTo(w * 0.55, h * 0.425)
      ..quadraticBezierTo(w * 0.70, h * 0.32, w * 0.845, h * 0.195);
    canvas.drawPath(
      midribPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.018
        ..strokeCap = StrokeCap.round
        ..color = AssetraPalette.forestDeep,
    );
  }

  @override
  bool shouldRepaint(covariant AssetraLogoPainter oldDelegate) {
    return oldDelegate.showGroundRing != showGroundRing ||
        oldDelegate.onDarkBackground != onDarkBackground;
  }
}
