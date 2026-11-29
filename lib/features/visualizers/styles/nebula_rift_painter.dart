import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../base/visualizer_painter.dart';

/// A dramatic, audio-reactive tear through a layered interstellar nebula.
class NebulaRiftPainter extends VisualizerPainter {
  NebulaRiftPainter(super.data, super.config, super.theme);

  double _safe(double value, [double fallback = 0]) =>
      value.isFinite ? value : fallback;

  double _unit(double value) => _safe(value).clamp(0.0, 1.0).toDouble();

  @override
  void paint(Canvas canvas, Size size) {
    if (!size.width.isFinite ||
        !size.height.isFinite ||
        size.width <= 0 ||
        size.height <= 0) {
      return;
    }
    paintBackground(canvas, size);

    final width = size.width;
    final height = size.height;
    final minDim = math.min(width, height);
    final landscape = width > height;
    final center = Offset(width * 0.5, height * 0.51);
    final energy = _unit(data.energy);
    final bass = (_unit(data.bass) *
            _safe(config.bassBoost, 1).clamp(0.5, 3.0).toDouble())
        .clamp(0.0, 1.0)
        .toDouble();
    final mid = _unit(data.mid);
    final high = _unit(data.high);
    final intensity = _safe(config.intensity, 1).clamp(0.3, 2.5).toDouble();
    final phase = _safe(data.phase);

    // Use the already-smoothed spectrum as a bounded contribution to both
    // ends of the palette and to the fine structure around the tear.
    final bands = data.values;
    var lowSpectrum = bass;
    var trebleSpectrum = high;
    if (bands.isNotEmpty) {
      final edgeCount = math.min(4, bands.length);
      var lowSum = 0.0;
      var highSum = 0.0;
      for (var i = 0; i < edgeCount; i++) {
        lowSum += _unit(bands[i]);
        highSum += _unit(bands[bands.length - 1 - i]);
      }
      lowSpectrum =
          (bass * 0.68 + lowSum / edgeCount * 0.32).clamp(0.0, 1.0).toDouble();
      trebleSpectrum =
          (high * 0.68 + highSum / edgeCount * 0.32).clamp(0.0, 1.0).toDouble();
    }

    // In portrait the rupture rises through the frame; in landscape it becomes
    // a diagonal, lateral tear. Its angle and lateral drift remain restrained.
    final longAxis = landscape ? width : height;
    final halfSpan =
        math.min(longAxis * 0.39, (landscape ? height : width) * 0.47);
    final halfWidth = math.min(minDim * 0.20, longAxis * 0.12) *
        (0.90 + bass * 0.10) *
        (0.96 + energy * 0.04);
    final axisAngle = (landscape ? 0.30 : 0.0) +
        math.sin(phase * 0.035) * (landscape ? 0.045 : 0.025) +
        (bass - high) * 0.035;
    final drift = math.sin(phase * 0.055) * minDim * 0.012;
    final coreX = drift;
    final top = -halfSpan;
    final bottom = halfSpan;

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final transform = Matrix4.identity()
      ..translateByDouble(center.dx, center.dy, 0, 1)
      ..rotateZ(axisAngle);
    canvas.transform(transform.storage);

    // One broad, asymmetric nebula mass wraps the aperture; its gradient and
    // continuous silhouette replace disconnected, repeated luminous strokes.
    final cloud = Path()
      ..moveTo(coreX - halfWidth * 0.43, top + halfSpan * 0.10)
      ..cubicTo(
          coreX - halfWidth * 2.0,
          top + halfSpan * 0.18,
          coreX - halfWidth * 2.35,
          -halfSpan * 0.22,
          coreX - halfWidth * 1.25,
          -halfSpan * 0.05)
      ..cubicTo(
          coreX - halfWidth * 0.68,
          halfSpan * 0.08,
          coreX - halfWidth * 1.95,
          halfSpan * 0.36,
          coreX - halfWidth * 1.45,
          halfSpan * 0.57)
      ..cubicTo(
          coreX - halfWidth * 0.86,
          halfSpan * 0.77,
          coreX - halfWidth * 0.95,
          bottom - halfSpan * 0.05,
          coreX - halfWidth * 0.27,
          bottom - halfSpan * 0.08)
      ..cubicTo(
          coreX + halfWidth * 0.82,
          bottom - halfSpan * 0.03,
          coreX + halfWidth * 1.95,
          halfSpan * 0.53,
          coreX + halfWidth * 1.32,
          halfSpan * 0.29)
      ..cubicTo(
          coreX + halfWidth * 0.85,
          halfSpan * 0.08,
          coreX + halfWidth * 1.70,
          -halfSpan * 0.26,
          coreX + halfWidth * 0.86,
          -halfSpan * 0.34)
      ..cubicTo(
          coreX + halfWidth * 0.54,
          -halfSpan * 0.40,
          coreX + halfWidth * 0.55,
          top + halfSpan * 0.12,
          coreX - halfWidth * 0.43,
          top + halfSpan * 0.10)
      ..close();
    canvas.drawPath(
      cloud,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            colorAt(0.10, energy: energy, bass: bass)
                .withValues(alpha: 0.08 + lowSpectrum * 0.035),
            colorAt(0.57 + mid * 0.12, energy: energy, bass: bass)
                .withValues(alpha: 0.105 + mid * 0.035),
            colorAt(0.85, energy: energy, bass: bass)
                .withValues(alpha: 0.075 + trebleSpectrum * 0.03),
          ],
        ).createShader(
            Rect.fromLTRB(-halfWidth * 2.5, top, halfWidth * 2.5, bottom))
        ..blendMode = BlendMode.screen,
    );

    // A skewed, tapered void creates a readable negative-space focal channel.
    final voidPath = Path()
      ..moveTo(coreX - halfWidth * 0.13, top)
      ..cubicTo(
          coreX - halfWidth * 0.70,
          top + halfSpan * 0.28,
          coreX + halfWidth * 0.54,
          -halfSpan * 0.16,
          coreX + halfWidth * 0.03,
          0)
      ..cubicTo(
          coreX - halfWidth * 0.48,
          halfSpan * 0.20,
          coreX + halfWidth * 0.75,
          bottom - halfSpan * 0.24,
          coreX + halfWidth * 0.16,
          bottom)
      ..cubicTo(
          coreX - halfWidth * 0.02,
          bottom - halfSpan * 0.17,
          coreX + halfWidth * 0.18,
          halfSpan * 0.18,
          coreX - halfWidth * 0.04,
          0)
      ..cubicTo(
          coreX - halfWidth * 0.20,
          -halfSpan * 0.18,
          coreX + halfWidth * 0.15,
          top + halfSpan * 0.22,
          coreX - halfWidth * 0.13,
          top)
      ..close();
    canvas.drawPath(
      voidPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF090B16), Color(0xFF010207), Color(0xFF080914)],
        ).createShader(
            Rect.fromLTRB(coreX - halfWidth, top, coreX + halfWidth, bottom)),
    );

    // Unequal, slightly offset edge ribbons give the rupture depth and direction.
    for (var side = -1; side <= 1; side += 2) {
      final bias = side < 0 ? 1.0 : 0.70;
      final edge = Path()
        ..moveTo(coreX + side * halfWidth * 0.18, top + halfSpan * 0.03)
        ..cubicTo(
            coreX - side * halfWidth * 0.76,
            -halfSpan * 0.47,
            coreX + side * halfWidth * 0.65,
            -halfSpan * 0.17,
            coreX + side * halfWidth * 0.04,
            0)
        ..cubicTo(
            coreX - side * halfWidth * 0.58,
            halfSpan * 0.19,
            coreX + side * halfWidth * 0.77,
            halfSpan * 0.48,
            coreX - side * halfWidth * 0.18,
            bottom - halfSpan * 0.025);
      final color = colorAt(side < 0 ? 0.12 + trebleSpectrum * 0.11 : 0.74,
          energy: energy, bass: bass);
      if (config.glow && config.glowRadius > 0) {
        canvas.drawPath(
          edge,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = halfWidth * (side < 0 ? 0.18 : 0.115)
            ..strokeCap = StrokeCap.round
            ..color = color.withValues(alpha: 0.055 + bass * 0.045)
            ..blendMode = BlendMode.screen
            ..maskFilter = MaskFilter.blur(
              BlurStyle.normal,
              (_safe(config.glowRadius).clamp(0.0, 32.0) * 0.075)
                  .clamp(0.5, 2.0)
                  .toDouble(),
            ),
        );
      }
      canvas.drawPath(
        edge,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(
              1.2, minDim * (side < 0 ? 0.009 : 0.0055) * (0.92 + high * 0.08))
          ..strokeCap = StrokeCap.round
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: (0.46 + high * 0.12) * bias),
              colorAt(side < 0 ? 0.89 : 0.27, energy: energy, bass: bass)
                  .withValues(alpha: (0.78 + energy * 0.12) * bias),
              color.withValues(alpha: (0.37 + trebleSpectrum * 0.18) * bias),
            ],
          ).createShader(Rect.fromLTRB(-width, top, width, bottom))
          ..blendMode = BlendMode.screen,
      );
    }

    // Continuous curled gas folds track the same axis, gathering at the throat.
    for (var side = -1; side <= 1; side += 2) {
      final fold = Path()
        ..moveTo(coreX + side * halfWidth * 1.72, -halfSpan * 0.43)
        ..cubicTo(
            coreX + side * halfWidth * 0.86,
            -halfSpan * 0.23,
            coreX + side * halfWidth * 1.45,
            -halfSpan * 0.06,
            coreX + side * halfWidth * 0.70,
            halfSpan * 0.03)
        ..cubicTo(
            coreX + side * halfWidth * 1.30,
            halfSpan * 0.16,
            coreX + side * halfWidth * 0.72,
            halfSpan * 0.36,
            coreX + side * halfWidth * 1.51,
            halfSpan * 0.52);
      canvas.drawPath(
        fold,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = minDim * 0.025
          ..strokeCap = StrokeCap.round
          ..color = colorAt(side < 0 ? 0.16 : 0.80, energy: energy, bass: bass)
              .withValues(alpha: 0.07 + mid * 0.035)
          ..blendMode = BlendMode.screen,
      );
    }

    final horizonRadius = math.max(2.0, minDim * (0.023 + bass * 0.008));
    final horizonRect = Rect.fromCenter(
      center: Offset(coreX, 0),
      width: halfWidth * 1.18,
      height: horizonRadius * 2,
    );
    canvas.drawOval(
      horizonRect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF000105),
            const Color(0xFF050611),
            colorAt(0.76, energy: energy, bass: bass).withValues(alpha: 0.70),
          ],
          stops: const [0, 0.73, 1],
        ).createShader(horizonRect),
    );
    canvas.drawLine(
      Offset(coreX - halfWidth * 0.42, 0),
      Offset(coreX + halfWidth * 0.42, 0),
      Paint()
        ..strokeWidth = math.max(0.8, minDim * 0.002)
        ..color = Colors.white.withValues(alpha: 0.14 + high * 0.14),
    );

    // Sparse shards drift toward the aperture; bass tunes convergence and
    // treble adds only a restrained fine glint.
    const shards = 8;
    for (var i = 0; i < shards; i++) {
      final seed = i + 1;
      final side = i.isEven ? -1.0 : 1.0;
      final along = (((seed * 37) % 83) / 82.0 - 0.5) * halfSpan * 1.72;
      final distance = halfWidth * (1.55 + ((seed * 23) % 63) / 45.0);
      final orbit = math.sin(phase * 0.055 + seed * 1.7) * minDim * 0.004;
      final x = coreX + side * distance + orbit;
      final inward = halfWidth * (0.13 + bass * 0.05);
      final length = minDim * (0.007 + high * 0.006);
      canvas.drawLine(
        Offset(x + side * length, along - length * 0.20),
        Offset(x - side * inward, along + length * 0.14),
        Paint()
          ..strokeWidth = math.max(0.7, minDim * 0.0015)
          ..strokeCap = StrokeCap.round
          ..color = colorAt(i.isEven ? 0.77 : 0.18, energy: energy, bass: bass)
              .withValues(alpha: 0.25 + trebleSpectrum * 0.20),
      );
    }

    // Bass controls jet reach, mid its gentle curvature, and high its fine rim.
    final jetLength = minDim *
        (0.026 + bass * 0.038 + energy * 0.012) *
        intensity.clamp(0.65, 1.3);
    for (var side = -1; side <= 1; side += 2) {
      final start = Offset(coreX, side * horizonRadius * 0.8);
      final end = Offset(coreX + math.sin(phase * 0.05 + side) * minDim * 0.008,
          start.dy + side * jetLength);
      final jet = Path()
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(coreX + math.sin(phase * 0.035) * minDim * 0.01,
            (start.dy + end.dy) * 0.52, end.dx, end.dy);
      canvas.drawPath(
        jet,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(0.8, minDim * (0.0018 + high * 0.001))
          ..strokeCap = StrokeCap.round
          ..color = colorAt(side < 0 ? 0.82 : 0.18, energy: energy, bass: bass)
              .withValues(alpha: 0.27 + energy * 0.12 + high * 0.08)
          ..blendMode = BlendMode.screen,
      );
    }
    canvas.restore();
  }
}
