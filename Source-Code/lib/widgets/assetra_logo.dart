import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Custom vector Assetra emblem uniting a sculpted monogram 'A', a geospatial
/// location pin crest, and a sweeping botanical leaf in Forest Green and Gold.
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

    const goldHighlight = Color(0xFFF6E39C);
    const emeraldBright = Color(0xFF439A72);

    // 1. Sculpted geospatial location pin crest path + drop shadow first so
    // ground ripples render crisply around the tip.
    final pinPath = Path()
      ..moveTo(w * 0.50, h * 0.89)
      ..cubicTo(
        w * 0.30,
        h * 0.70,
        w * 0.155,
        h * 0.54,
        w * 0.155,
        h * 0.375,
      )
      ..arcToPoint(
        Offset(w * 0.845, h * 0.375),
        radius: Radius.circular(w * 0.345),
        clockwise: true,
      )
      ..cubicTo(
        w * 0.845,
        h * 0.54,
        w * 0.70,
        h * 0.70,
        w * 0.50,
        h * 0.89,
      )
      ..close();

    canvas.drawShadow(
      pinPath,
      AssetraPalette.forestDeep.withValues(alpha: onDarkBackground ? 0.55 : 0.26),
      w * 0.045,
      false,
    );

    // 2. Optional concentric golden locator ripples below the pin tip.
    if (showGroundRing) {
      final outerRipple = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.016
        ..color = AssetraPalette.goldBright.withValues(alpha: 0.34);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.90),
          width: w * 0.58,
          height: h * 0.145,
        ),
        outerRipple,
      );

      final innerRipple = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.024
        ..color = AssetraPalette.goldBright.withValues(alpha: 0.74);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.90),
          width: w * 0.36,
          height: h * 0.088,
        ),
        innerRipple,
      );
    }

    final pinFill = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.22, -0.30),
        radius: 0.95,
        colors: [
          AssetraPalette.forestMid,
          AssetraPalette.forestPrimary,
          AssetraPalette.forestDeep,
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(pinPath, pinFill);

    // Inner compass crest ring + subtle cardinal ticks inside the pin head.
    final crestCenter = Offset(w * 0.50, h * 0.38);
    final crestRadius = w * 0.275;
    final crestPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.015
      ..color = AssetraPalette.goldBright.withValues(alpha: 0.30);
    canvas.drawCircle(crestCenter, crestRadius, crestPaint);

    final tickPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.016
      ..strokeCap = StrokeCap.round
      ..color = AssetraPalette.goldBright.withValues(alpha: 0.50);
    // North, West, South micro compass markers
    canvas.drawLine(
      Offset(w * 0.50, h * 0.115),
      Offset(w * 0.50, h * 0.145),
      tickPaint,
    );
    canvas.drawLine(
      Offset(w * 0.215, h * 0.38),
      Offset(w * 0.245, h * 0.38),
      tickPaint,
    );
    canvas.drawLine(
      Offset(w * 0.50, h * 0.625),
      Offset(w * 0.50, h * 0.655),
      tickPaint,
    );

    // Beveled metallic gold outer pin rim.
    final pinBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.044
      ..strokeJoin = StrokeJoin.round
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          goldHighlight,
          AssetraPalette.goldBright,
          AssetraPalette.gold,
          AssetraPalette.goldDeep,
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(pinPath, pinBorder);

    // 3. Architectural polygon monogram 'A' centered cleanly in the pin crest.
    final aShader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        goldHighlight,
        AssetraPalette.goldBright,
        AssetraPalette.gold,
      ],
    ).createShader(Rect.fromLTWH(w * 0.28, h * 0.17, w * 0.44, h * 0.45));

    final aPolygon = Path()
      // Outer left foot
      ..moveTo(w * 0.315, h * 0.575)
      ..quadraticBezierTo(w * 0.305, h * 0.595, w * 0.335, h * 0.595)
      // Inner left foot
      ..lineTo(w * 0.378, h * 0.595)
      ..quadraticBezierTo(w * 0.398, h * 0.595, w * 0.405, h * 0.572)
      // Up inner left slope to inner arch
      ..lineTo(w * 0.494, h * 0.312)
      ..quadraticBezierTo(w * 0.50, h * 0.296, w * 0.506, h * 0.312)
      // Down inner right slope
      ..lineTo(w * 0.595, h * 0.572)
      ..quadraticBezierTo(w * 0.602, h * 0.595, w * 0.622, h * 0.595)
      // Outer right foot
      ..lineTo(w * 0.665, h * 0.595)
      ..quadraticBezierTo(w * 0.695, h * 0.595, w * 0.685, h * 0.575)
      // Outer right slope up to sculpted apex
      ..lineTo(w * 0.532, h * 0.195)
      ..quadraticBezierTo(w * 0.50, h * 0.162, w * 0.468, h * 0.195)
      ..close();

    canvas.drawPath(aPolygon, Paint()..shader = aShader);

    // Subtle crisp bevel outline around 'A' for extra definition.
    canvas.drawPath(
      aPolygon,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.010
        ..strokeJoin = StrokeJoin.round
        ..color = goldHighlight.withValues(alpha: 0.70),
    );

    // 4. Sweeping organic crossbar stem flowing seamlessly into the leaf base.
    final stemPath = Path()
      ..moveTo(w * 0.375, h * 0.468)
      ..cubicTo(
        w * 0.455,
        h * 0.436,
        w * 0.525,
        h * 0.422,
        w * 0.585,
        h * 0.398,
      )
      ..lineTo(w * 0.578, h * 0.436)
      ..cubicTo(
        w * 0.520,
        h * 0.462,
        w * 0.450,
        h * 0.486,
        w * 0.372,
        h * 0.508,
      )
      ..close();
    canvas.drawPath(stemPath, Paint()..shader = aShader);

    // 5. Two-tone botanical leaf emerging cleanly off the sweeping stem.
    final leafOrigin = Offset(w * 0.545, h * 0.415);
    final leafTip = Offset(w * 0.895, h * 0.138);

    final leafUpperBlade = Path()
      ..moveTo(leafOrigin.dx, leafOrigin.dy)
      ..cubicTo(
        w * 0.585,
        h * 0.252,
        w * 0.730,
        h * 0.148,
        leafTip.dx,
        leafTip.dy,
      )
      ..cubicTo(
        w * 0.768,
        h * 0.268,
        w * 0.655,
        h * 0.358,
        leafOrigin.dx,
        leafOrigin.dy,
      )
      ..close();

    final leafLowerBlade = Path()
      ..moveTo(leafOrigin.dx, leafOrigin.dy)
      ..cubicTo(
        w * 0.655,
        h * 0.358,
        w * 0.768,
        h * 0.268,
        leafTip.dx,
        leafTip.dy,
      )
      ..cubicTo(
        w * 0.848,
        h * 0.328,
        w * 0.728,
        h * 0.468,
        leafOrigin.dx,
        leafOrigin.dy,
      )
      ..close();

    final leafBounds = Rect.fromLTWH(w * 0.54, h * 0.13, w * 0.37, h * 0.35);

    canvas.drawPath(
      leafUpperBlade,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [AssetraPalette.forestPrimary, emeraldBright],
        ).createShader(leafBounds),
    );

    canvas.drawPath(
      leafLowerBlade,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [AssetraPalette.gold, goldHighlight],
        ).createShader(leafBounds),
    );

    final leafSilhouette = Path()
      ..moveTo(leafOrigin.dx, leafOrigin.dy)
      ..cubicTo(w * 0.585, h * 0.252, w * 0.730, h * 0.148, leafTip.dx, leafTip.dy)
      ..cubicTo(w * 0.848, h * 0.328, w * 0.728, h * 0.468, leafOrigin.dx, leafOrigin.dy)
      ..close();

    canvas.drawPath(
      leafSilhouette,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.020
        ..strokeJoin = StrokeJoin.round
        ..color = goldHighlight,
    );

    // Delicate luminous gold midrib and secondary botanical veins.
    final veinPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.015
      ..strokeCap = StrokeCap.round
      ..color = goldHighlight.withValues(alpha: 0.92);

    final midrib = Path()
      ..moveTo(w * 0.565, h * 0.402)
      ..quadraticBezierTo(w * 0.715, h * 0.292, w * 0.865, h * 0.165);
    canvas.drawPath(midrib, veinPaint);

    final lateralVeinPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.011
      ..strokeCap = StrokeCap.round
      ..color = goldHighlight.withValues(alpha: 0.72);

    canvas.drawLine(
      Offset(w * 0.655, h * 0.335),
      Offset(w * 0.665, h * 0.255),
      lateralVeinPaint,
    );
    canvas.drawLine(
      Offset(w * 0.735, h * 0.275),
      Offset(w * 0.745, h * 0.205),
      lateralVeinPaint,
    );
  }

  @override
  bool shouldRepaint(covariant AssetraLogoPainter oldDelegate) {
    return oldDelegate.showGroundRing != showGroundRing ||
        oldDelegate.onDarkBackground != onDarkBackground;
  }
}
