import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../base/visualizer_painter.dart';

/// A quiet botanical illustration shaped by moonlight and restrained audio.
class FractalBloomNightGardenPainter extends VisualizerPainter {
  FractalBloomNightGardenPainter(super.data, super.config, super.theme);

  double _safe(double value, {double limit = 1}) =>
      value.isFinite ? value.clamp(0.0, limit).toDouble() : 0.0;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (!w.isFinite || !h.isFinite || w <= 0 || h <= 0) return;
    final unit = math.min(w, h);
    final rect = Offset.zero & size;
    final sensitivity = _safe(config.sensitivity, limit: 4);
    final intensity = _safe(config.intensity, limit: 2.5);
    final bass =
        (_safe(data.bass) * sensitivity * _safe(config.bassBoost, limit: 3))
            .clamp(0.0, 1.0)
            .toDouble();
    final energy =
        (_safe(data.energy) * sensitivity).clamp(0.0, 1.0).toDouble();
    final high = (_safe(data.high) * sensitivity).clamp(0.0, 1.0).toDouble();
    final bands = data.values;
    double band(int index) =>
        bands.isEmpty ? 0 : _safe(bands[index.clamp(0, bands.length - 1)]);

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF091923), Color(0xFF040C12), Color(0xFF020609)],
          stops: [0, .57, 1],
        ).createShader(rect),
    );

    // Restrained moon, positioned away from the main flowering silhouette.
    final moon = Offset(w * .80, h * .20);
    final moonRadius = unit * .068;
    canvas.drawCircle(
      moon,
      moonRadius,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.25, -.3),
          colors: [Color(0xFFE9E5CF), Color(0xFFB4C3B5), Color(0xFF566D6B)],
          stops: [0, .62, 1],
        ).createShader(Rect.fromCircle(center: moon, radius: moonRadius)),
    );

    final bank = Path()
      ..moveTo(0, h * .88)
      ..cubicTo(w * .18, h * .83, w * .29, h * .93, w * .47, h * .91)
      ..cubicTo(w * .68, h * .87, w * .83, h * .96, w, h * .87)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(bank, Paint()..color = const Color(0xFF071411));

    // Leaf is a filled lanceolate form with a tapered tip, midrib and light edge.
    void leaf(Offset base, Offset tip, double width,
        {bool lit = false, bool back = false}) {
      final delta = tip - base;
      final length = delta.distance;
      if (!length.isFinite || length < unit * .023) return;
      final normal = Offset(-delta.dy / length, delta.dx / length);
      final belly = base + delta * .52;
      final path = Path()
        ..moveTo(base.dx, base.dy)
        ..cubicTo(
            belly.dx + normal.dx * width,
            belly.dy + normal.dy * width,
            tip.dx - delta.dx * .20 + normal.dx * width * .43,
            tip.dy - delta.dy * .20 + normal.dy * width * .43,
            tip.dx,
            tip.dy)
        ..cubicTo(
            tip.dx - delta.dx * .20 - normal.dx * width * .42,
            tip.dy - delta.dy * .20 - normal.dy * width * .42,
            belly.dx - normal.dx * width * .70,
            belly.dy - normal.dy * width * .70,
            base.dx,
            base.dy)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
            colors: back
                ? const [
                    Color(0xFF0A2824),
                    Color(0xFF164238),
                    Color(0xFF315643)
                  ]
                : lit
                    ? const [
                        Color(0xFF17483A),
                        Color(0xFF39765A),
                        Color(0xFF899A79)
                      ]
                    : const [
                        Color(0xFF10382E),
                        Color(0xFF286047),
                        Color(0xFF4C7954)
                      ],
          ).createShader(path.getBounds()),
      );
      final midrib = Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(belly.dx, belly.dy, tip.dx, tip.dy);
      canvas.drawPath(
        midrib,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(.55, unit * .0013)
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFB5C39A).withValues(alpha: lit ? .48 : .29),
      );
    }

    final stemPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final mainWidth = unit * (.009 + bass * .0025);
    final main = Path()
      ..moveTo(w * .34, h * .91)
      ..cubicTo(w * .35, h * .72, w * .48, h * .62, w * .45, h * .48)
      ..cubicTo(w * .42, h * .36, w * .48, h * .27, w * .58, h * .25);
    canvas.drawPath(
        main,
        stemPaint
          ..strokeWidth = mainWidth
          ..color = const Color(0xFF32664D));

    // Four fan-like branches connect foliage to the curved central stalk.
    final branchSpecs = <(Offset, Offset, bool)>[
      (Offset(w * .36, h * .77), Offset(w * .17, h * .63), false),
      (Offset(w * .39, h * .68), Offset(w * .60, h * .57), true),
      (Offset(w * .43, h * .52), Offset(w * .22, h * .41), false),
      (Offset(w * .44, h * .43), Offset(w * .65, h * .34), true),
    ];
    for (final (a, b, right) in branchSpecs) {
      final branch = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(
            (a.dx + b.dx) * .5, a.dy - (a.dy - b.dy) * .55, b.dx, b.dy);
      canvas.drawPath(
          branch,
          stemPaint
            ..strokeWidth = mainWidth * .48
            ..color = const Color(0xFF397653));
      leaf(a, Offset(a.dx + (b.dx - a.dx) * .83, a.dy + (b.dy - a.dy) * .83),
          unit * .055,
          lit: right);
      leaf(
          a + Offset(0, -unit * .012),
          Offset(a.dx + (b.dx - a.dx) * .48, a.dy + (b.dy - a.dy) * .45) +
              Offset(0, unit * .055),
          unit * .043,
          back: !right);
    }
    // Main stem foliage, alternating to form a continuous broad crown.
    leaf(Offset(w * .38, h * .73), Offset(w * .24, h * .62), unit * .048,
        back: true);
    leaf(Offset(w * .40, h * .64), Offset(w * .53, h * .55), unit * .052,
        lit: true);
    leaf(Offset(w * .43, h * .52), Offset(w * .31, h * .44), unit * .044);
    leaf(Offset(w * .44, h * .42), Offset(w * .56, h * .35), unit * .049,
        lit: true);
    leaf(Offset(w * .47, h * .33), Offset(w * .40, h * .26), unit * .036,
        back: true);

    // Two shorter companion plants create depth and a garden-like frame.
    final companions = <(Offset, Offset, double, Color)>[
      (
        Offset(w * .15, h * .89),
        Offset(w * .24, h * .49),
        .007,
        const Color(0xFF214F3D)
      ),
      (
        Offset(w * .79, h * .89),
        Offset(w * .70, h * .55),
        .006,
        const Color(0xFF244D3C)
      ),
    ];
    for (var i = 0; i < companions.length; i++) {
      final (root, tip, widthFactor, color) = companions[i];
      final bend = i == 0 ? w * .10 : -w * .10;
      final path = Path()
        ..moveTo(root.dx, root.dy)
        ..cubicTo(root.dx + bend * .35, h * .73, tip.dx - bend * .6, h * .67,
            tip.dx, tip.dy);
      canvas.drawPath(
          path,
          stemPaint
            ..strokeWidth = unit * widthFactor
            ..color = color);
      for (var j = 0; j < 4; j++) {
        final t = .20 + j * .17;
        final attach = Offset(
            root.dx + (tip.dx - root.dx) * t + bend * t * (1 - t),
            root.dy + (tip.dy - root.dy) * t);
        final side = (j.isEven ? -1.0 : 1.0) * (i == 0 ? 1 : -1);
        final end = attach +
            Offset(side * w * (.10 + .015 * (j % 2)),
                -h * (.065 + .008 * (j % 2)));
        canvas.drawPath(
            Path()
              ..moveTo(attach.dx, attach.dy)
              ..quadraticBezierTo((attach.dx + end.dx) * .5,
                  attach.dy - h * .035, end.dx, end.dy),
            stemPaint
              ..strokeWidth = unit * .002
              ..color = color);
        leaf(attach, end, unit * (.034 + .004 * (j % 2)),
            lit: j == 2, back: j == 0);
        final opposite = attach + Offset(-side * w * .075, -h * .046);
        leaf(attach, opposite, unit * .029, back: true);
      }
    }

    // Elegant open flowers: overlapping filled petals, each with its own contour and heart.
    void flower(Offset center, double scale, Color petalColor,
        {int count = 7}) {
      final pulse = (bass * .10 + band(2) * .05) * intensity;
      final radius = unit * scale * (1 + pulse * .12);
      for (var layer = 0; layer < 2; layer++) {
        final n = layer == 0 ? count : math.max(5, count - 2);
        for (var i = 0; i < n; i++) {
          final angle = (math.pi * 2 * i / n) +
              (layer == 0 ? 0 : math.pi / n) -
              math.pi / 2;
          final len = radius * (layer == 0 ? 1.0 : .76);
          final end = center +
              Offset(math.cos(angle) * len * .64, math.sin(angle) * len);
          final side = radius * (layer == 0 ? .27 : .21);
          final path = Path()
            ..moveTo(center.dx, center.dy)
            ..cubicTo(
                center.dx + math.cos(angle - math.pi / 2) * side,
                center.dy + math.sin(angle - math.pi / 2) * side,
                end.dx -
                    math.cos(angle) * len * .28 +
                    math.cos(angle - math.pi / 2) * side * .48,
                end.dy -
                    math.sin(angle) * len * .28 +
                    math.sin(angle - math.pi / 2) * side * .48,
                end.dx,
                end.dy)
            ..cubicTo(
                end.dx -
                    math.cos(angle) * len * .25 -
                    math.cos(angle - math.pi / 2) * side * .45,
                end.dy -
                    math.sin(angle) * len * .25 -
                    math.sin(angle - math.pi / 2) * side * .45,
                center.dx - math.cos(angle - math.pi / 2) * side * .34,
                center.dy - math.sin(angle - math.pi / 2) * side * .34,
                center.dx,
                center.dy)
            ..close();
          canvas.drawPath(
              path,
              Paint()
                ..shader = LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      petalColor.withValues(alpha: .78),
                      petalColor,
                      const Color(0xFFE8D9BB)
                    ]).createShader(path.getBounds()));
        }
      }
      canvas.drawCircle(
          center, unit * scale * .12, Paint()..color = const Color(0xFFD9BE78));
      canvas.drawCircle(center, unit * scale * .052,
          Paint()..color = const Color(0xFF55452E));
    }

    // Lateral blooms and a smaller high bud are distributed across the canopy.
    flower(Offset(w * .62, h * .32), .083, const Color(0xFFB87882), count: 7);
    flower(Offset(w * .28, h * .47), .066, const Color(0xFFB8A0B8), count: 6);
    flower(Offset(w * .49, h * .24), .048, const Color(0xFFC98E80), count: 5);

    // Low grasses and just a few firefly/dew points ground the bottom without clutter.
    final grassPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1, unit * .003)
      ..color = const Color(0xFF315A43).withValues(alpha: .8);
    for (final x in [.06, .31, .69, .94]) {
      final baseY = h * (.90 + (x == .31 ? .015 : 0));
      for (var i = -1; i <= 1; i++) {
        final path = Path()
          ..moveTo(w * x, baseY)
          ..quadraticBezierTo(w * (x + i * .035), h * .86, w * (x + i * .055),
              h * (.82 + (i.abs() * .018)));
        canvas.drawPath(path, grassPaint);
      }
    }
    if (config.glow && config.glowRadius > 0 && unit > 70) {
      canvas.drawPath(
          main,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = mainWidth * 1.35
            ..strokeCap = StrokeCap.round
            ..color =
                const Color(0xFF85B593).withValues(alpha: .025 + energy * .035)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal,
                math.min(_safe(config.glowRadius, limit: 32) * .10, 1.8)));
    }
    if (config.particles && unit > 90) {
      final alpha = (.16 + high * .14).clamp(0.0, .28).toDouble();
      for (final p in <Offset>[
        Offset(w * .69, h * .43),
        Offset(w * .12, h * .34),
        Offset(w * .86, h * .66)
      ]) {
        canvas.drawCircle(p, math.max(.8, unit * .002),
            Paint()..color = const Color(0xFFE6E9C4).withValues(alpha: alpha));
      }
    }
  }
}
