import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../base/visualizer_painter.dart';

/// A vast, diagonal rupture edged by restrained teal and violet light.
class NebulaRiftPainter extends VisualizerPainter {
  NebulaRiftPainter(super.data, super.config, super.theme);

  double _finite(double value, [double fallback = 0]) =>
      value.isFinite ? value : fallback;

  double _unit(double value) => _finite(value).clamp(0.0, 1.0).toDouble();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (!w.isFinite || !h.isFinite || w <= 0 || h <= 0) return;

    final bounds = Offset.zero & size;
    final minSide = math.min(w, h);
    final bass = _unit(_unit(data.bass) *
        _finite(config.bassBoost, 1).clamp(0.5, 3.0).toDouble());
    final energy = _unit(data.energy);
    final high = _unit(data.high);
    final phase = _finite(data.phase);
    final sensitivity = _finite(config.sensitivity, 1).clamp(0.2, 4.0);
    final intensity = _finite(config.intensity, 1).clamp(0.3, 2.5);
    final drive = ((bass * 0.72 + energy * 0.28) *
            (0.72 + sensitivity * 0.14) *
            (0.8 + intensity * 0.12))
        .clamp(0.0, 1.0)
        .toDouble();
    final small = minSide < 170;

    canvas.save();
    canvas.clipRect(bounds);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.12, -0.24),
          radius: 1.12,
          colors: [Color(0xFF101522), Color(0xFF070A12), Color(0xFF03050A)],
          stops: [0, 0.55, 1],
        ).createShader(bounds),
    );

    final cx = w * 0.51 + math.sin(phase * 0.055) * minSide * 0.012;
    final cy = h * 0.52;
    final axisX = 0.79;
    final axisY = 0.61;
    final nx = -axisY;
    final ny = axisX;
    final halfLength = math.sqrt(w * w + h * h) * 0.69;
    final thickness = minSide * (0.205 + drive * 0.035);
    Offset point(double along, double across) => Offset(
          cx + axisX * along + nx * across,
          cy + axisY * along + ny * across,
        );

    // Layered, broad gas folds spread on both sides of the rupture. The color
    // masses are filled, irregular ribbons rather than faint outline strokes.
    final drift = math.sin(phase * 0.025) * minSide * 0.012;
    final gasLayers =
        <({double side, double width, Color color, double alpha})>[
      (side: -1.62, width: 0.58, color: const Color(0xFF286E83), alpha: 0.30),
      (side: -1.05, width: 0.52, color: const Color(0xFF514078), alpha: 0.27),
      (side: 1.24, width: 0.62, color: const Color(0xFF8A4B72), alpha: 0.23),
      (side: 1.83, width: 0.55, color: const Color(0xFF235B76), alpha: 0.26),
      (side: 0.02, width: 0.42, color: const Color(0xFF287F83), alpha: 0.13),
    ];
    for (var i = 0; i < gasLayers.length; i++) {
      final layer = gasLayers[i];
      final shift = drift + math.sin(phase * 0.018 + i * 1.7) * minSide * 0.018;
      final c = layer.side * thickness + shift;
      final a = point(-halfLength * 0.72, c - thickness * layer.width);
      final b = point(-halfLength * 0.22, c - thickness * 1.18);
      final d = point(halfLength * 0.34, c - thickness * 0.72);
      final e = point(halfLength * 0.86, c - thickness * 0.24);
      final f = point(halfLength * 0.86, c + thickness * 0.34);
      final g = point(halfLength * 0.25, c + thickness * 0.88);
      final j = point(-halfLength * 0.28, c + thickness * 0.82);
      final k = point(-halfLength * 0.72, c + thickness * 0.42);
      final cloud = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(b.dx, b.dy, d.dx, d.dy, e.dx, e.dy)
        ..cubicTo(point(halfLength, c - thickness * 0.05).dx,
            point(halfLength, c - thickness * 0.05).dy, f.dx, f.dy, g.dx, g.dy)
        ..cubicTo(j.dx, j.dy, k.dx, k.dy, a.dx, a.dy)
        ..close();
      canvas.drawPath(
        cloud,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              layer.color.withValues(alpha: layer.alpha * 0.42),
              layer.color.withValues(alpha: layer.alpha),
              const Color(0xFF101827).withValues(alpha: layer.alpha * 0.3),
            ],
          ).createShader(cloud.getBounds()),
      );
      // A subtle internal filament gives each large cloud fold texture.
      final filament = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(b.dx, b.dy, d.dx, d.dy, e.dx, e.dy);
      canvas.drawPath(
        filament,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1, minSide * 0.012)
          ..strokeCap = StrokeCap.round
          ..color = layer.color.withValues(alpha: layer.alpha * 0.40),
      );
    }

    // Deep, wide aperture with an uneven silhouette and subtly colored depth.
    final upper = Path()
      ..moveTo(point(-halfLength, -thickness * 0.38).dx,
          point(-halfLength, -thickness * 0.38).dy)
      ..cubicTo(
        point(-halfLength * 0.40, -thickness * 0.57).dx,
        point(-halfLength * 0.40, -thickness * 0.57).dy,
        point(halfLength * 0.18, -thickness * 0.51).dx,
        point(halfLength * 0.18, -thickness * 0.51).dy,
        point(halfLength, -thickness * 0.27).dx,
        point(halfLength, -thickness * 0.27).dy,
      );
    final lower = Path()
      ..moveTo(point(-halfLength, thickness * 0.29).dx,
          point(-halfLength, thickness * 0.29).dy)
      ..cubicTo(
        point(-halfLength * 0.25, thickness * 0.51).dx,
        point(-halfLength * 0.25, thickness * 0.51).dy,
        point(halfLength * 0.34, thickness * 0.46).dx,
        point(halfLength * 0.34, thickness * 0.46).dy,
        point(halfLength, thickness * 0.23).dx,
        point(halfLength, thickness * 0.23).dy,
      );
    final aperture = Path()
      ..addPath(upper, Offset.zero)
      ..lineTo(point(halfLength, thickness * 0.23).dx,
          point(halfLength, thickness * 0.23).dy)
      ..cubicTo(
        point(halfLength * 0.34, thickness * 0.46).dx,
        point(halfLength * 0.34, thickness * 0.46).dy,
        point(-halfLength * 0.25, thickness * 0.51).dx,
        point(-halfLength * 0.25, thickness * 0.51).dy,
        point(-halfLength, thickness * 0.29).dx,
        point(-halfLength, thickness * 0.29).dy,
      )
      ..close();
    canvas.drawPath(
      aperture,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF03060D), Color(0xFF010207), Color(0xFF080512)],
          stops: [0, 0.58, 1],
        ).createShader(bounds),
    );
    // A central black core keeps the aperture legible over the gas underneath.
    final core = Path()
      ..moveTo(point(-halfLength * 0.94, -thickness * 0.20).dx,
          point(-halfLength * 0.94, -thickness * 0.20).dy)
      ..cubicTo(
        point(-halfLength * 0.28, -thickness * 0.34).dx,
        point(-halfLength * 0.28, -thickness * 0.34).dy,
        point(halfLength * 0.30, -thickness * 0.30).dx,
        point(halfLength * 0.30, -thickness * 0.30).dy,
        point(halfLength * 0.96, -thickness * 0.10).dx,
        point(halfLength * 0.96, -thickness * 0.10).dy,
      )
      ..lineTo(point(halfLength * 0.96, thickness * 0.11).dx,
          point(halfLength * 0.96, thickness * 0.11).dy)
      ..cubicTo(
        point(halfLength * 0.25, thickness * 0.32).dx,
        point(halfLength * 0.25, thickness * 0.32).dy,
        point(-halfLength * 0.34, thickness * 0.37).dx,
        point(-halfLength * 0.34, thickness * 0.37).dy,
        point(-halfLength * 0.94, thickness * 0.19).dx,
        point(-halfLength * 0.94, thickness * 0.19).dy,
      )
      ..close();
    canvas.drawPath(core, Paint()..color = const Color(0xFF010207));

    final rimWidth = math.max(1.2, minSide * (small ? 0.013 : 0.009));
    if (config.glow && config.glowRadius > 0 && !small) {
      final blur = _finite(config.glowRadius).clamp(0.0, 32.0) * 0.035;
      canvas.drawPath(
        upper,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = rimWidth * 3.8
          ..strokeCap = StrokeCap.round
          ..color =
              const Color(0xFF42D9CF).withValues(alpha: 0.18 + drive * 0.12)
          ..maskFilter =
              MaskFilter.blur(BlurStyle.normal, blur.clamp(0.4, 1.2)),
      );
    }
    canvas.drawPath(
      upper,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = rimWidth
        ..strokeCap = StrokeCap.round
        ..color =
            const Color(0xFF72F2E2).withValues(alpha: 0.84 + drive * 0.12),
    );
    canvas.drawPath(
      lower,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = rimWidth * 0.72
        ..strokeCap = StrokeCap.round
        ..color =
            const Color(0xFF9464BF).withValues(alpha: 0.48 + drive * 0.14),
    );
    // Short edge facets imply fractured rock without turning the rift into a net.
    for (var i = 0; i < 5; i++) {
      final t = 0.16 + i * 0.16;
      final p = point((t - 0.5) * halfLength * 1.7,
          (i.isEven ? -1 : 1) * thickness * (0.49 + (i % 3) * 0.035));
      final q = point((t - 0.5) * halfLength * 1.7 + minSide * 0.035,
          (i.isEven ? -1 : 1) * thickness * 0.61);
      canvas.drawLine(
        p,
        q,
        Paint()
          ..color =
              (i.isEven ? const Color(0xFF7EE7DD) : const Color(0xFFAD77CB))
                  .withValues(alpha: 0.34)
          ..strokeWidth = math.max(1, rimWidth * 0.55)
          ..strokeCap = StrokeCap.round,
      );
    }

    // A few fragments and light streaks converge toward the dark center.
    for (var i = 0; i < 6; i++) {
      final along = (i - 2.5) * minSide * 0.105;
      final side = (i.isEven ? -1 : 1) * thickness * (0.82 + (i % 3) * 0.20);
      final start = point(along - minSide * 0.075, side);
      final end = point(along + minSide * 0.015, side * 0.40);
      canvas.drawLine(
        start,
        end,
        Paint()
          ..color =
              (i.isEven ? const Color(0xFF58D5D4) : const Color(0xFFAA7AD1))
                  .withValues(alpha: 0.40 + high * 0.22)
          ..strokeWidth = math.max(1, minSide * 0.004)
          ..strokeCap = StrokeCap.round,
      );
      final shard = point(along + minSide * 0.025, side * 0.55);
      canvas.drawCircle(
        shard,
        math.max(1.2, minSide * 0.006),
        Paint()
          ..color =
              const Color(0xFFC4E4E8).withValues(alpha: 0.45 + high * 0.2),
      );
    }

    const stars = <(double, double, double)>[
      (0.13, 0.17, 1.0),
      (0.84, 0.14, 0.8),
      (0.91, 0.73, 1.1),
      (0.18, 0.82, 0.75),
      (0.69, 0.90, 0.9),
      (0.42, 0.08, 0.65),
      (0.07, 0.54, 0.7),
      (0.96, 0.43, 0.65),
    ];
    for (var i = 0; i < stars.length; i++) {
      final star = stars[i];
      final twinkle = 0.72 + 0.28 * math.sin(phase * 0.16 + i * 1.9).abs();
      canvas.drawCircle(
        Offset(w * star.$1, h * star.$2),
        math.max(0.65, minSide * 0.0018 * star.$3 * (1 + high * 0.25)),
        Paint()
          ..color = const Color(0xFFD3E7EE)
              .withValues(alpha: (0.32 + high * 0.2) * twinkle),
      );
    }
    canvas.restore();
  }
}
