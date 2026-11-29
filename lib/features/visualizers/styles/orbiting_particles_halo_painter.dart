import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../base/visualizer_painter.dart';

/// A dimensional orbital system centered on a responsive luminous nucleus.
class OrbitingParticlesHaloPainter extends VisualizerPainter {
  OrbitingParticlesHaloPainter(super.data, super.config, super.theme);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || !size.width.isFinite || !size.height.isFinite) return;
    final minDimension = math.min(size.width, size.height);
    if (!minDimension.isFinite || minDimension <= 0) return;

    paintBackground(canvas, size);
    final center = size.center(Offset.zero);
    final phase = data.phase.isFinite ? data.phase : 0.0;
    final smoothness = _unit(config.smoothness);
    final response = 1.0 - smoothness * 0.52;
    final energy = _unit(data.energy) * response;
    final bass = _unit(data.bass) * response;
    final mid = _unit(data.mid) * response;
    final high = _unit(data.high) * response;
    final bassBoost = config.bassBoost.isFinite
        ? config.bassBoost.clamp(0.5, 3.0).toDouble()
        : 1.0;
    final bassDrive = (bass * bassBoost).clamp(0.0, 2.0).toDouble();
    final intensity = config.intensity.isFinite
        ? config.intensity.clamp(0.3, 2.5).toDouble()
        : 1.0;
    final bands = data.values;

    // Asymmetric, interrupted orbital tracks read as inclined paths, not rings.
    const orbitRadii = [0.258, 0.316, 0.373];
    const eccentricities = [0.76, 0.62, 0.70];
    const inclinations = [0.20, -0.46, 0.34];
    const tilts = [-0.32, 0.43, 0.12];
    const orbitColors = [0.30, 0.59, 0.83];
    for (var lane = 0; lane < 3; lane++) {
      final rx = minDimension *
          orbitRadii[lane] *
          (1 + bassDrive * (lane == 0 ? 0.018 : 0.009));
      final ry = rx * eccentricities[lane] * (1 + high * 0.018);
      final inclination = inclinations[lane];
      final tilt = tilts[lane] + phase * (lane == 1 ? -0.012 : 0.018);
      final color = colorAt(orbitColors[lane], energy: energy, bass: bass);
      final path = Path();
      final starts = [0.06 + lane * 0.75, 3.54 + lane * 0.49];
      final sweeps = [1.30 + mid * 0.12, 1.08 + high * 0.10];
      for (var segment = 0; segment < starts.length; segment++) {
        const samples = 20;
        for (var step = 0; step <= samples; step++) {
          final theta = starts[segment] + sweeps[segment] * step / samples;
          final point = _orbitPoint(
            theta,
            rx,
            ry,
            eccentricities[lane],
            inclination,
            tilt,
            center,
          );
          if (step == 0) {
            path.moveTo(point.dx, point.dy);
          } else {
            path.lineTo(point.dx, point.dy);
          }
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = lane == 1 ? 0.72 : 0.88
          ..color = color.withValues(alpha: 0.12 + energy * 0.055),
      );
    }

    // Four intentionally staggered satellites respond to distinct band samples.
    const satelliteLanes = [0, 1, 2, 1];
    const phaseOffsets = [0.18, 2.20, 4.17, 5.18];
    const directions = [1.0, -1.0, 1.0, 1.0];
    final satellites = <_Satellite>[];
    for (var i = 0; i < satelliteLanes.length; i++) {
      final lane = satelliteLanes[i];
      final bandValue =
          bands.isEmpty ? 0.0 : _unit(bands[(i * 7 + 3) % bands.length]);
      final rx = minDimension *
          orbitRadii[lane] *
          (1 + bassDrive * (lane == 0 ? 0.018 : 0.009));
      final ry = rx * eccentricities[lane] * (1 + high * 0.018);
      final inclination = inclinations[lane];
      final tilt = tilts[lane] + phase * (lane == 1 ? -0.012 : 0.018);
      final speed = 0.34 +
          high * 0.075 +
          bandValue * 0.045 +
          (lane == 0 ? bass * 0.018 : 0.0);
      final direction = directions[i];
      final angle = phase * speed * direction + phaseOffsets[i];
      final position = _orbitPoint(
        angle,
        rx,
        ry,
        eccentricities[lane],
        inclination,
        tilt,
        center,
      );
      final depth = math.sin(angle) * math.sin(inclination);
      final radius = minDimension *
          (0.0052 +
              bandValue * 0.0015 +
              high * 0.0009 +
              (lane == 0 ? bassDrive * 0.0008 : 0.0)) *
          (0.84 + (depth + 1) * 0.12) *
          intensity.clamp(0.75, 1.35).toDouble();
      satellites.add(
        _Satellite(
          position: position,
          radius: radius
              .clamp(0.72, math.max(0.72, minDimension * 0.012))
              .toDouble(),
          depth: depth,
          angle: angle,
          direction: direction,
          rx: rx,
          ry: ry,
          eccentricity: eccentricities[lane],
          inclination: inclination,
          tilt: tilt,
          color: colorAt(
            (0.24 + lane * 0.17 + high * 0.14 + bandValue * 0.17)
                .clamp(0.0, 1.0)
                .toDouble(),
            energy: energy,
            bass: bass,
          ),
          band: bandValue,
        ),
      );
    }
    satellites.sort((a, b) => a.depth.compareTo(b.depth));
    for (final satellite in satellites) {
      final depthLight =
          (0.70 + (satellite.depth + 1) * 0.15).clamp(0.55, 1.0).toDouble();
      final radius = satellite.radius;
      // The wake is the backward tangent of the same projected orbit.
      final tailAngle = satellite.angle - satellite.direction * 0.12;
      final tail = _orbitPoint(
        tailAngle,
        satellite.rx,
        satellite.ry,
        satellite.eccentricity,
        satellite.inclination,
        satellite.tilt,
        center,
      );
      canvas.drawLine(
        tail,
        satellite.position,
        Paint()
          ..color = satellite.color.withValues(
            alpha: (0.18 + energy * 0.10) * depthLight,
          )
          ..strokeWidth = 0.48 + satellite.band * 0.22
          ..strokeCap = StrokeCap.round,
      );
      if (config.glow && config.glowRadius > 0) {
        final haloRadius = radius * 2.7;
        final bounds =
            Rect.fromCircle(center: satellite.position, radius: haloRadius);
        canvas.drawCircle(
          satellite.position,
          haloRadius,
          Paint()
            ..shader = RadialGradient(
              colors: [
                satellite.color.withValues(alpha: 0.12 * depthLight),
                satellite.color.withValues(alpha: 0.035),
                Colors.transparent,
              ],
              stops: const [0.0, 0.48, 1.0],
            ).createShader(bounds)
            ..blendMode = BlendMode.screen,
        );
      }
      final coreBounds =
          Rect.fromCircle(center: satellite.position, radius: radius);
      canvas.drawCircle(
        satellite.position,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: 0.82 + depthLight * 0.14),
              satellite.color.withValues(alpha: 0.90 * depthLight),
              satellite.color.withValues(alpha: 0.42 * depthLight),
            ],
            stops: const [0.0, 0.52, 1.0],
          ).createShader(coreBounds),
      );
    }

    // Compact nucleus with restrained bloom and an audio-reactive rim.
    final coreRadius = minDimension *
        (0.023 + bassDrive * 0.0025 + mid * 0.0012 + energy * 0.001);
    final coreColor = colorAt(0.56 + high * 0.20, energy: energy, bass: bass);
    if (config.glow && config.glowRadius > 0) {
      final bloomRadius = coreRadius * 3.25;
      final bounds = Rect.fromCircle(center: center, radius: bloomRadius);
      canvas.drawCircle(
        center,
        bloomRadius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              coreColor.withValues(alpha: 0.19 + energy * 0.08),
              coreColor.withValues(alpha: 0.045),
              Colors.transparent,
            ],
            stops: const [0.0, 0.44, 1.0],
          ).createShader(bounds)
          ..blendMode = BlendMode.screen,
      );
    }
    final nucleusBounds = Rect.fromCircle(center: center, radius: coreRadius);
    canvas.drawCircle(
      center,
      coreRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.98),
            coreColor.withValues(alpha: 0.94),
            coreColor.withValues(alpha: 0.62),
          ],
          stops: const [0.0, 0.48, 1.0],
        ).createShader(nucleusBounds),
    );
    canvas.drawCircle(
      center,
      coreRadius * 1.72,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.72 + high * 0.35
        ..color = coreColor.withValues(alpha: 0.24 + energy * 0.12),
    );
    final corona = Rect.fromCircle(center: center, radius: coreRadius * 2.28);
    canvas.drawArc(
      corona,
      phase * 0.22,
      math.pi * (0.39 + high * 0.12),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 0.8
        ..color = colorAt(0.92, energy: energy, bass: bass)
            .withValues(alpha: 0.22 + high * 0.15),
    );
  }

  Offset _orbitPoint(
    double angle,
    double rx,
    double ry,
    double eccentricity,
    double inclination,
    double tilt,
    Offset center,
  ) {
    // Focus offset gives each ellipse a visible periapsis.
    final x = rx * (math.cos(angle) - eccentricity * 0.16);
    final y = ry * math.sin(angle);
    final projectedY = y * math.cos(inclination);
    final rotatedX = x * math.cos(tilt) - projectedY * math.sin(tilt);
    final rotatedY = x * math.sin(tilt) + projectedY * math.cos(tilt);
    return center + Offset(rotatedX, rotatedY);
  }

  double _unit(double value) =>
      value.isFinite ? value.clamp(0.0, 1.0).toDouble() : 0.0;
}

class _Satellite {
  const _Satellite({
    required this.position,
    required this.radius,
    required this.depth,
    required this.angle,
    required this.direction,
    required this.rx,
    required this.ry,
    required this.eccentricity,
    required this.inclination,
    required this.tilt,
    required this.color,
    required this.band,
  });

  final Offset position;
  final double radius;
  final double depth;
  final double angle;
  final double direction;
  final double rx;
  final double ry;
  final double eccentricity;
  final double inclination;
  final double tilt;
  final Color color;
  final double band;
}
