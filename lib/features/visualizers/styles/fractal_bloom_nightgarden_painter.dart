import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../base/visualizer_painter.dart';

/// A quiet, audio-reactive botanical scene with connected, layered growth.
class FractalBloomNightGardenPainter extends VisualizerPainter {
  FractalBloomNightGardenPainter(super.data, super.config, super.theme);

  double _unit(double value) =>
      value.isFinite ? value.clamp(0.0, 1.0).toDouble() : 0.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (!size.width.isFinite ||
        !size.height.isFinite ||
        size.width <= 0 ||
        size.height <= 0) {
      return;
    }
    final w = size.width;
    final h = size.height;
    final m = math.min(w, h);
    if (m < 1) return;
    final rect = Offset.zero & size;
    final energy = _unit(data.energy);
    final bass = _unit(data.bass);
    final mid = _unit(data.mid);
    final high = _unit(data.high);
    final phase = data.phase.isFinite ? data.phase : 0.0;
    final values = data.values;
    final previous = data.previousValues;

    double band(double t) {
      if (values.isEmpty) return 0;
      final i = ((values.length - 1) * t).round().clamp(0, values.length - 1);
      final now = _unit(values[i]);
      return i < previous.length ? _unit(previous[i]) * .2 + now * .8 : now;
    }

    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -.42),
          radius: 1.22,
          colors: const [
            Color(0xFF142638),
            Color(0xFF08111B),
            Color(0xFF03070D),
          ],
          stops: const [0, .58, 1],
        ).createShader(rect),
    );

    // Moonlight is a quiet source behind the growth, not a competing spotlight.
    final moon = Offset(w * .72, h * .23);
    final moonHalo = Rect.fromCircle(center: moon, radius: m * .31);
    canvas.drawCircle(
      moon,
      m * .31,
      Paint()
        ..shader = RadialGradient(colors: [
          colorAt(.56, energy: energy, bass: bass)
              .withValues(alpha: .10 + energy * .055),
          Colors.transparent,
        ]).createShader(moonHalo)
        ..blendMode = BlendMode.screen,
    );
    final moonDisk = Rect.fromCircle(center: moon, radius: m * .072);
    canvas.drawCircle(
      moon,
      m * .072,
      Paint()
        ..shader = RadialGradient(
          colors: const [
            Color(0xFFC8D4C7),
            Color(0xFF8CA1A3),
            Color(0x008CA1A3)
          ],
          stops: const [0, .68, 1],
        ).createShader(moonDisk),
    );

    // A shallow humidity veil recedes behind the plants.
    final horizon = h * .77;
    final mistRect = Rect.fromLTWH(0, horizon - h * .075, w, h * .15);
    canvas.drawRect(
      mistRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [
            Color(0x003B6866),
            Color(0x183B6866),
            Color(0x103B6866),
            Color(0x003B6866),
          ],
          stops: const [0, .42, .64, 1],
        ).createShader(mistRect)
        ..blendMode = BlendMode.screen,
    );

    final tips = <({Offset point, double vigor, int seed})>[];
    final sensitivity = config.sensitivity.isFinite
        ? config.sensitivity.clamp(.2, 4.0).toDouble()
        : 1.0;
    final audioScale = (sensitivity / 1.4).clamp(.55, 1.5).toDouble();

    // Every new limb begins on its parent. Local spectral samples modulate only
    // that limb's reach and flex, so the whole garden does not pulse as one.
    void stem(
      Offset start,
      double angle,
      double length,
      double thickness,
      int seed,
      int depth,
      double opacity,
      double vigor,
    ) {
      if (length < m * .017 || depth < 0) return;
      final localBand = band((seed * .173 + depth * .19) % 1);
      final localMid = (mid * .58 + localBand * .42).clamp(0.0, 1.0);
      final localBass = (bass * .68 + band(.08 + (seed.abs() % 4) * .035) * .32)
          .clamp(0.0, 1.0);
      final sway = math.sin(phase * (.12 + depth * .018) + seed * 1.71) *
          (.012 + localMid * .024) *
          audioScale;
      final expansion = 1 + localBass * .045 * audioScale;
      final a = angle + sway;
      final end =
          start + Offset(math.cos(a), math.sin(a)) * (length * expansion);
      final normal = Offset(-math.sin(a), math.cos(a));
      final bend = normal *
          length *
          (.045 +
              localMid * .06 * audioScale +
              math.sin(phase * .075 + seed * 1.13) * .008);
      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(
          start.dx + (end.dx - start.dx) * .30 + bend.dx,
          start.dy + (end.dy - start.dy) * .30 + bend.dy,
          start.dx + (end.dx - start.dx) * .72 + bend.dx * .42,
          start.dy + (end.dy - start.dy) * .72 + bend.dy * .42,
          end.dx,
          end.dy,
        );
      final tint = colorAt(
        .24 + depth * .12 + localBand * .16,
        energy: energy,
        bass: bass,
      );
      if (config.glow && depth > 0) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = thickness * 2.15
            ..color = tint.withValues(alpha: .035 + localBass * .024)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6)
            ..blendMode = BlendMode.screen,
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = thickness
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF142326).withValues(alpha: opacity),
              tint.withValues(alpha: opacity * .92),
              const Color(0xFF84927C).withValues(alpha: opacity * .76),
            ],
          ).createShader(Rect.fromPoints(start, end)),
      );

      if (depth == 0) {
        tips.add(
            (point: end, vigor: vigor * (.48 + localBand * .52), seed: seed));
        return;
      }
      // Offset branch origins and unequal angles make a coherent, asymmetrical
      // crown rather than a repeated fork pattern.
      if (depth == 2) {
        final node = start + (end - start) * (.62 + (seed % 3) * .035);
        stem(node, a - .66 + (seed.isEven ? .08 : -.04), length * .55,
            thickness * .56, seed + 3, 1, opacity * .88, vigor * .88);
        stem(end, a + .43 + (seed.isOdd ? .14 : -.08), length * .47,
            thickness * .51, seed + 7, 1, opacity * .82, vigor * .84);
      } else {
        if (seed % 3 != 1) {
          final node = start + (end - start) * .69;
          stem(node, a - .48 + (seed.isOdd ? .12 : -.06), length * .53,
              thickness * .49, seed + 2, 0, opacity * .77, vigor * .78);
        }
        tips.add(
            (point: end, vigor: vigor * (.5 + localBand * .5), seed: seed));
      }
    }

    final growth = 1 + bass * .055 * audioScale + band(.12) * .018;
    // Main growth rises from one shared root crown; shorter outer shoots frame it.
    stem(Offset(w * .48, h * 1.015), -1.73, m * .39 * growth, m * .014, 11, 2,
        .96, .95);
    stem(Offset(w * .46, h * 1.018), -1.32, m * .34 * growth, m * .011, 23, 2,
        .86, .80);
    stem(Offset(w * .51, h * 1.02), -2.08, m * .32 * growth, m * .010, 37, 2,
        .82, .76);
    // Receding silhouettes establish a garden edge without competing for detail.
    stem(Offset(w * .10, h * 1.04), -1.42, m * .24, m * .008, 51, 1, .29, .45);
    stem(Offset(w * .88, h * 1.04), -1.82, m * .26, m * .008, 63, 1, .31, .48);

    // Only branch endpoints receive buds, whose opening is driven by local bands.
    for (var i = 0; i < tips.length; i++) {
      final tip = tips[i];
      final wake =
          (tip.vigor * .42 + high * .20 + mid * .13).clamp(0.0, 1.0).toDouble();
      final opening = (.34 + wake * .66).clamp(.32, 1.0).toDouble();
      final radius = m * (.008 + wake * .009);
      final p = tip.point;
      final color = colorAt(.43 + (i % 4) * .11, energy: energy, bass: bass);
      if (config.glow && wake > .2) {
        final r = radius * 2.7;
        canvas.drawCircle(
          p,
          r,
          Paint()
            ..shader = RadialGradient(colors: [
              color.withValues(alpha: .12 + wake * .10),
              Colors.transparent,
            ]).createShader(Rect.fromCircle(center: p, radius: r))
            ..blendMode = BlendMode.screen,
        );
      }
      final bud = Path()
        ..moveTo(p.dx, p.dy + radius)
        ..quadraticBezierTo(p.dx - radius * opening, p.dy + radius * .12, p.dx,
            p.dy - radius * 1.2)
        ..quadraticBezierTo(
            p.dx + radius * opening, p.dy + radius * .12, p.dx, p.dy + radius)
        ..close();
      canvas.drawPath(
        bud,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFE6E4C9).withValues(alpha: .76 + wake * .18),
              color.withValues(alpha: .72 + wake * .2),
              color.withValues(alpha: .26),
            ],
            stops: const [0, .36, 1],
          ).createShader(Rect.fromCircle(center: p, radius: radius * 1.3)),
      );
      canvas.drawCircle(
        p,
        radius * .13,
        Paint()
          ..color = const Color(0xFFFFF6D9).withValues(alpha: .28 + wake * .5),
      );
    }

    if (config.particles && m > 50) {
      const dew = <Offset>[
        Offset(.16, .28),
        Offset(.32, .19),
        Offset(.58, .25),
        Offset(.91, .34),
        Offset(.76, .57),
        Offset(.08, .62),
      ];
      for (var i = 0; i < dew.length; i++) {
        final p = Offset(w * dew[i].dx, h * dew[i].dy);
        final alpha =
            (.12 + high * .16 + math.sin(phase * .2 + i * 2.1).abs() * .07)
                .clamp(0.0, .38)
                .toDouble();
        canvas.drawCircle(
          p,
          m * .0014,
          Paint()..color = const Color(0xFFD8E8D8).withValues(alpha: alpha),
        );
      }
    }

    final ground = Path()
      ..moveTo(0, h * .93)
      ..quadraticBezierTo(w * .17, h * .88, w * .34, h)
      ..lineTo(0, h)
      ..close();
    final farGround = Path()
      ..moveTo(w, h * .91)
      ..quadraticBezierTo(w * .82, h * .86, w * .67, h)
      ..lineTo(w, h)
      ..close();
    final groundPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [Color(0xFF152624), Color(0xFF050B10)],
      ).createShader(Rect.fromLTWH(0, h * .84, w, h * .16));
    canvas.drawPath(ground, groundPaint);
    canvas.drawPath(farGround, groundPaint);
  }
}
