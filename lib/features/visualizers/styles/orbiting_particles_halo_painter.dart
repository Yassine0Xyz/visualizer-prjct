import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../base/visualizer_painter.dart';

/// A restrained, clock-like orbital composition with one luminous nucleus.
class OrbitingParticlesHaloPainter extends VisualizerPainter {
  OrbitingParticlesHaloPainter(super.data, super.config, super.theme);

  @override
  void paint(Canvas canvas, Size size) {
    if (!size.width.isFinite ||
        !size.height.isFinite ||
        size.width <= 0 ||
        size.height <= 0) {
      return;
    }
    final dimension = math.min(size.width, size.height);
    if (!dimension.isFinite || dimension <= 0) return;

    double unit(double value) =>
        value.isFinite ? value.clamp(0.0, 1.0).toDouble() : 0.0;
    final phase = data.phase.isFinite ? data.phase : 0.0;
    final sensitivity = config.sensitivity.isFinite
        ? config.sensitivity.clamp(0.2, 4.0).toDouble()
        : 1.0;
    final response = (sensitivity / 1.4).clamp(0.35, 1.8).toDouble();
    final energy = (unit(data.energy) * response).clamp(0.0, 1.0).toDouble();
    final bass = (unit(data.bass) * response).clamp(0.0, 1.0).toDouble();
    final high = (unit(data.high) * response).clamp(0.0, 1.0).toDouble();
    final boost = config.bassBoost.isFinite
        ? config.bassBoost.clamp(0.5, 3.0).toDouble()
        : 1.0;
    final drive = (bass * boost).clamp(0.0, 1.5).toDouble();
    final intensity = config.intensity.isFinite
        ? config.intensity.clamp(0.3, 2.5).toDouble()
        : 1.0;
    final glowScale = config.glowRadius.isFinite
        ? (config.glowRadius / 12).clamp(0.0, 2.67).toDouble()
        : 1.0;

    paintBackground(canvas, size);
    final center = size.center(Offset.zero);
    final colorA = colorAt(0.22, energy: energy, bass: bass);
    final colorB = colorAt(0.63, energy: energy, bass: bass);
    final colorC = colorAt(0.88, energy: energy, bass: bass);

    // Broad, broken orbital tracks fill the available frame without clipping.
    final orbitX = math.min(dimension * 0.45, size.width * 0.43);
    final orbitY = math.min(dimension * 0.42, size.height * 0.31);
    _arc(canvas, center, orbitX * 0.48, orbitY * 0.39, phase * 0.10 + 0.15,
        2.12, -1, colorA, 0.58, dimension * 0.0028);
    _arc(canvas, center, orbitX * 0.72, orbitY * 0.65, phase * -0.075 + 1.93,
        1.82, 1, colorB, 0.52, dimension * 0.0025);
    _arc(canvas, center, orbitX * 0.96, orbitY * 0.84, phase * 0.055 + 3.08,
        1.68, -1, colorC, 0.46, dimension * 0.0023);
    _arc(canvas, center, orbitX * 0.78, orbitY * 0.96, phase * 0.035 + 0.82,
        1.22, 1, colorA, 0.42, dimension * 0.0021);

    // Five substantial moons occupy separated sectors; the draw order builds depth.
    final moons = <_Moon>[
      _Moon(0.96, 0.84, 3.08, phase * -0.055 + 4.42, 0.017, colorC, 0.60),
      _Moon(0.72, 0.65, 1.93, phase * 0.075 + 0.47, 0.021, colorB, 0.76),
      _Moon(0.48, 0.39, 0.15, phase * -0.10 + 2.44, 0.024, colorA, 0.88),
      _Moon(0.78, 0.96, 0.82, phase * 0.035 + 5.02, 0.019, colorB, 0.72),
      _Moon(0.72, 0.65, 1.93, phase * 0.075 + 3.52, 0.027, colorB, 1.0),
    ];
    for (var i = 0; i < moons.length; i++) {
      final moon = moons[i];
      final point = _orbitPoint(center, orbitX * moon.radius,
          orbitY * moon.flattening, moon.rotation, moon.angle);
      final radius = (dimension *
              moon.size *
              (0.92 + high * 0.22) *
              (0.94 + energy * 0.06))
          .clamp(1.0, math.max(1.0, dimension * 0.032))
          .toDouble();
      canvas.drawCircle(point + Offset(radius * 0.28, radius * 0.36),
          radius * 1.14, Paint()..color = Colors.black.withValues(alpha: 0.72));
      if (config.glow && glowScale > 0) {
        final halo = radius * (1.8 + glowScale * 0.24);
        canvas.drawCircle(
          point,
          halo,
          Paint()
            ..shader = RadialGradient(colors: [
              moon.color.withValues(alpha: 0.055 * glowScale),
              Colors.transparent,
            ]).createShader(Rect.fromCircle(center: point, radius: halo))
            ..blendMode = BlendMode.screen,
        );
      }
      canvas.drawCircle(
        point,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: 0.96 * moon.light),
              moon.color.withValues(alpha: 0.96 * moon.light),
              Color.lerp(moon.color, const Color(0xFF111321), 0.68)!,
            ],
            stops: const [0.0, 0.48, 1.0],
          ).createShader(Rect.fromCircle(center: point, radius: radius)),
      );
      canvas.drawCircle(
          point,
          radius * 1.12,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = math.max(0.8, dimension * 0.0018)
            ..color = moon.color.withValues(alpha: 0.68));
      // A tiny specular glint is the only fine detail and answers treble.
      if (i == 3 && high > 0.04) {
        canvas.drawCircle(
          point + Offset(-radius * 0.24, -radius * 0.25),
          math.max(0.45, radius * (0.12 + high * 0.08)),
          Paint()..color = Colors.white.withValues(alpha: 0.48 + high * 0.25),
        );
      }
    }

    // Compact, sharply legible nucleus. Bass/energy alter its scale, while
    // glow remains a thin, optional veil rather than a large bloom.
    final coreRadius = dimension *
        (0.052 + drive * 0.006 + energy * 0.003) *
        (0.82 + intensity * 0.18);
    final nucleusColor = colorAt(0.54, energy: energy, bass: bass);
    canvas.drawCircle(center, coreRadius * 1.58,
        Paint()..color = Colors.black.withValues(alpha: 0.68));
    canvas.drawCircle(
        center,
        coreRadius * 1.40,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.2, dimension * 0.004)
          ..color = colorC.withValues(alpha: 0.82));
    canvas.drawCircle(
        center,
        coreRadius * 1.22,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(0.8, dimension * 0.002)
          ..color = Colors.white.withValues(alpha: 0.52));
    if (config.glow && glowScale > 0) {
      final halo = coreRadius * (1.8 + glowScale * 0.3);
      canvas.drawCircle(
        center,
        halo,
        Paint()
          ..shader = RadialGradient(colors: [
            nucleusColor.withValues(alpha: 0.105 * glowScale),
            Colors.transparent,
          ]).createShader(Rect.fromCircle(center: center, radius: halo))
          ..blendMode = BlendMode.screen,
      );
    }
    canvas.drawCircle(
      center,
      coreRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white,
            nucleusColor.withValues(alpha: 0.99),
            colorA.withValues(alpha: 0.94),
            const Color(0xFF151226),
          ],
          stops: const [0.0, 0.28, 0.72, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: coreRadius)),
    );
    canvas.drawCircle(center, coreRadius * 0.34,
        Paint()..color = Colors.white.withValues(alpha: 0.76));
    // Fine broken inner rim; high frequencies adjust only its line weight.
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: coreRadius * 1.48),
      phase * 0.12 + 0.3,
      math.pi * 0.78,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 0.7 + high * 0.35
        ..color = colorC.withValues(alpha: 0.28 + high * 0.12),
    );
  }

  void _arc(
    Canvas canvas,
    Offset center,
    double rx,
    double ry,
    double rotation,
    double extent,
    int direction,
    Color color,
    double alpha,
    double width,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: rx * 2,
      height: ry * 2,
    );
    canvas.drawArc(
      rect,
      direction < 0 ? -0.36 : math.pi + 0.42,
      direction * extent,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width
        ..color = color.withValues(alpha: alpha),
    );
    canvas.drawArc(
        rect,
        (direction < 0 ? -0.36 : math.pi + 0.42) + extent * 0.62,
        direction * extent * 0.17,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = width * 1.25
          ..color = Colors.white.withValues(alpha: 0.40));
    canvas.restore();
  }

  Offset _orbitPoint(
    Offset center,
    double rx,
    double ry,
    double rotation,
    double angle,
  ) {
    final x = math.cos(angle) * rx;
    final y = math.sin(angle) * ry;
    return center +
        Offset(
          x * math.cos(rotation) - y * math.sin(rotation),
          x * math.sin(rotation) + y * math.cos(rotation),
        );
  }
}

class _Moon {
  const _Moon(
    this.radius,
    this.flattening,
    this.rotation,
    this.angle,
    this.size,
    this.color,
    this.light,
  );

  final double radius;
  final double flattening;
  final double rotation;
  final double angle;
  final double size;
  final Color color;
  final double light;
}
