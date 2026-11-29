import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../base/visualizer_painter.dart';

class HarmonicSkylinePainter extends VisualizerPainter {
  HarmonicSkylinePainter(super.data, super.config, super.theme);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (!w.isFinite || !h.isFinite || w < 2 || h < 2) return;

    double unit(double value) =>
        value.isFinite ? value.clamp(0.0, 1.0).toDouble() : 0.0;
    final energy = unit(data.energy);
    final bass = unit(data.bass);
    final high = unit(data.high);
    final bassEnergy = unit(data.bassEnergy);
    final sensitivity = config.sensitivity.isFinite
        ? config.sensitivity.clamp(0.2, 4.0).toDouble()
        : 1.0;
    final intensity = config.intensity.isFinite
        ? config.intensity.clamp(0.3, 2.5).toDouble()
        : 1.0;
    final bassBoost = config.bassBoost.isFinite
        ? config.bassBoost.clamp(0.5, 3.0).toDouble()
        : 1.0;
    final bassMotion = (bass * sensitivity * bassBoost).clamp(0.0, 1.0);
    final treble = (high * sensitivity).clamp(0.0, 1.0);

    // Reserve a calm but finite sky; the skyline occupies the central band.
    final waterline = h * 0.685;
    final horizon = Offset(w * 0.5, waterline);
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF080F1A), Color(0xFF14212C), Color(0xFF070D14)],
          stops: [0, 0.58, 1],
        ).createShader(bounds),
    );

    // A broad amber-to-rose dusk band gives the architecture a readable edge.
    final halo = Rect.fromCenter(
      center: Offset(horizon.dx, h * 0.57),
      width: w * 1.15,
      height: h * 0.42,
    );
    canvas.drawOval(
      halo,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFE4A968).withValues(alpha: 0.19 + energy * 0.07),
            const Color(0xFFB96E62).withValues(alpha: 0.065),
            const Color(0xFF101820).withValues(alpha: 0),
          ],
          stops: const [0, 0.42, 1],
        ).createShader(halo),
    );

    // Quiet, low-contrast distant blocks establish a second depth plane.
    const farBlocks = <(double, double, double)>[
      (0.00, 0.47, 0.10),
      (0.09, 0.51, 0.12),
      (0.19, 0.45, 0.09),
      (0.27, 0.50, 0.13),
      (0.40, 0.46, 0.11),
      (0.51, 0.50, 0.10),
      (0.61, 0.45, 0.12),
      (0.74, 0.49, 0.10),
      (0.84, 0.46, 0.11),
      (0.94, 0.50, 0.10),
    ];
    for (final block in farBlocks) {
      canvas.drawRect(
        Rect.fromLTRB(
            w * block.$1, h * block.$2, w * (block.$1 + block.$3), waterline),
        Paint()..color = const Color(0xFF202C35).withValues(alpha: 0.72),
      );
    }

    // Midground silhouettes break the roofline into distinct masses.
    const midBlocks = <(double, double, double)>[
      (0.02, 0.405, 0.105),
      (0.13, 0.365, 0.095),
      (0.235, 0.425, 0.09),
      (0.34, 0.385, 0.12),
      (0.48, 0.42, 0.09),
      (0.585, 0.355, 0.11),
      (0.705, 0.405, 0.105),
      (0.82, 0.37, 0.09),
      (0.92, 0.415, 0.08),
    ];
    for (var i = 0; i < midBlocks.length; i++) {
      final b = midBlocks[i];
      final top = h * b.$2;
      final rect = Rect.fromLTRB(w * b.$1, top, w * (b.$1 + b.$3), waterline);
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              i.isEven ? const Color(0xFF29343B) : const Color(0xFF24313A),
              const Color(0xFF17222B),
            ],
          ).createShader(rect),
      );
      // A handful of regular, dim windows; leave most facades quiet.
      final windowPaint = Paint()
        ..color =
            const Color(0xFFE8C58E).withValues(alpha: 0.20 + treble * 0.16);
      final cols = math.max(1, (b.$3 * w / 20).floor());
      final rows = math.min(5, ((waterline - top) / (h * 0.043)).floor());
      final cellW = b.$3 * w / (cols + 1);
      for (var row = 0; row < rows; row++) {
        for (var col = 0; col < cols; col++) {
          if ((row * 3 + col * 5 + i) % 4 == 0) continue;
          final x = w * b.$1 + cellW * (col + 0.55);
          final y = top + h * (0.035 + row * 0.043);
          canvas.drawRect(
              Rect.fromLTWH(x, y, math.max(1.0, cellW * 0.19), h * 0.009),
              windowPaint);
        }
      }
    }

    // Foreground landmarks: stepped shoulders and a slender tapered crown.
    final towerTop = h * (0.245 - bassMotion * 0.012 * intensity);
    final tower = Path()
      ..moveTo(w * 0.675, waterline)
      ..lineTo(w * 0.675, h * 0.37)
      ..lineTo(w * 0.715, h * 0.37)
      ..lineTo(w * 0.715, h * 0.32)
      ..lineTo(w * 0.74, h * 0.32)
      ..lineTo(w * 0.74, towerTop + h * 0.045)
      ..lineTo(w * 0.765, towerTop)
      ..lineTo(w * 0.79, towerTop + h * 0.045)
      ..lineTo(w * 0.79, h * 0.32)
      ..lineTo(w * 0.815, h * 0.32)
      ..lineTo(w * 0.815, h * 0.37)
      ..lineTo(w * 0.855, h * 0.37)
      ..lineTo(w * 0.855, waterline)
      ..close();
    canvas.drawPath(tower, Paint()..color = const Color(0xFF111A22));

    final stepped = Path()
      ..moveTo(w * 0.115, waterline)
      ..lineTo(w * 0.115, h * 0.39)
      ..lineTo(w * 0.205, h * 0.39)
      ..lineTo(w * 0.205, h * 0.335)
      ..lineTo(w * 0.245, h * 0.335)
      ..lineTo(w * 0.245, h * 0.37)
      ..lineTo(w * 0.32, h * 0.37)
      ..lineTo(w * 0.32, h * 0.43)
      ..lineTo(w * 0.375, h * 0.43)
      ..lineTo(w * 0.375, waterline)
      ..close();
    canvas.drawPath(stepped, Paint()..color = const Color(0xFF141D25));

    // Front row fills the skyline down to the water with varied roof heights.
    const front = <(double, double, double)>[
      (0.00, 0.43, 0.115),
      (0.09, 0.47, 0.10),
      (0.185, 0.405, 0.105),
      (0.285, 0.46, 0.105),
      (0.385, 0.425, 0.09),
      (0.47, 0.475, 0.115),
      (0.58, 0.435, 0.095),
      (0.67, 0.47, 0.11),
      (0.775, 0.415, 0.105),
      (0.875, 0.455, 0.09),
      (0.96, 0.42, 0.04),
    ];
    final frontPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF26323A),
          const Color(0xFF18232B),
          const Color(0xFF111820),
        ],
        stops: const [0, 0.43, 1],
      ).createShader(Rect.fromLTWH(0, h * 0.40, w, waterline - h * 0.40));
    for (final b in front) {
      canvas.drawRect(
          Rect.fromLTRB(w * b.$1, h * b.$2, w * (b.$1 + b.$3), waterline),
          frontPaint);
    }

    final warm = Color.lerp(const Color(0xFFFFC477),
        colorAt(0.60, energy: energy, bass: bass), 0.24)!;
    // A crisp warm seam peeks through the gaps at the base of the buildings.
    final seamPaint = Paint()
      ..color = warm.withValues(alpha: 0.70 + bassEnergy * 0.16)
      ..strokeWidth = math.max(1.0, math.min(2.4, h * 0.003));
    canvas.drawLine(
        Offset(w * 0.30, waterline), Offset(w * 0.69, waterline), seamPaint);

    final water = Rect.fromLTWH(0, waterline, w, h - waterline);
    canvas.drawRect(
      water,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF101B23), Color(0xFF080E15)],
        ).createShader(water),
    );

    // Broken, staggered horizontal ripples echo the skyline lights, not pillars.
    final reflectionAlpha =
        (0.23 + bassMotion * 0.14) * intensity.clamp(0.5, 1.5);
    const reflectionColors = [
      Color(0xFFE8B66F),
      Color(0xFF83B9B2),
      Color(0xFFB7A58A)
    ];
    for (var i = 0; i < 27; i++) {
      final row = i ~/ 3;
      final lane = i % 3;
      final center =
          (0.30 + lane * 0.20 + (row.isEven ? 0.025 : -0.02)).clamp(0.08, 0.92);
      final y = waterline + h * (0.018 + row * 0.019 + lane * 0.004);
      if (y > h * 0.985) continue;
      final len = w * (0.025 + ((i * 7) % 5) * 0.009) * (1 + bassMotion * 0.28);
      final x =
          (w * center + (row.isEven ? 1 : -1) * len * 0.45).clamp(0.0, w - len);
      final alpha = reflectionAlpha * (1 - row * 0.045).clamp(0.48, 1.0);
      final thickness = math.max(1.0, h * (0.0022 + (i % 3) * 0.00055));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, len, thickness),
          Radius.circular(thickness),
        ),
        Paint()..color = reflectionColors[lane].withValues(alpha: alpha),
      );
    }

    // Restrained architectural crown and roofline lights.
    final accent = Paint()
      ..color = const Color(0xFFFFD89E).withValues(alpha: 0.42 + treble * 0.28)
      ..strokeWidth = math.max(0.8, math.min(1.5, w * 0.002));
    canvas.drawLine(Offset(w * 0.765, towerTop),
        Offset(w * 0.765, towerTop + h * 0.035), accent);
    canvas.drawLine(
        Offset(w * 0.205, h * 0.335), Offset(w * 0.245, h * 0.335), accent);
    canvas.drawLine(
        Offset(w * 0.585, h * 0.435), Offset(w * 0.64, h * 0.435), accent);

    if (config.glow && config.glowRadius > 0) {
      final glow = Paint()
        ..color = warm.withValues(alpha: 0.09 + bassEnergy * 0.05)
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          (config.glowRadius * 0.12).clamp(0.0, 3.0).toDouble(),
        );
      canvas.drawLine(
        Offset(w * 0.34, waterline),
        Offset(w * 0.65, waterline),
        glow..strokeWidth = math.max(1.0, h * 0.009),
      );
    }
  }
}
