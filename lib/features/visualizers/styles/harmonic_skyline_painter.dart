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

    final bands = data.values;
    double safe(double value) =>
        value.isFinite ? value.clamp(0.0, 1.0).toDouble() : 0.0;
    double sample(int index) {
      if (bands.isEmpty) return 0;
      final i = index.clamp(0, bands.length - 1).toInt();
      final current = safe(bands[i]);
      final previous = data.previousValues;
      if (i >= previous.length) return current;
      return safe(previous[i]) * 0.2 + current * 0.8;
    }

    final energy = safe(data.energy);
    final bass = safe(data.bass);
    final mid = safe(data.mid);
    final midEnergy = safe(data.midEnergy);
    final high = safe(data.high);
    final bassEnergy = safe(data.bassEnergy);
    final highEnergy = safe(data.highEnergy);
    final phase = data.phase.isFinite ? data.phase : 0.0;
    final beat = data.beatPhase.isFinite ? data.beatPhase : phase;
    final intensity = config.intensity.isFinite
        ? config.intensity.clamp(0.3, 2.5).toDouble()
        : 1.0;
    final boost = config.bassBoost.isFinite
        ? config.bassBoost.clamp(0.5, 3.0).toDouble()
        : 1.0;
    final sensitivity = config.sensitivity.isFinite
        ? config.sensitivity.clamp(0.2, 4.0).toDouble()
        : 1.0;
    final response = (0.45 + sensitivity * 0.28).clamp(0.5, 1.35).toDouble();
    final horizonY = h * 0.43;
    final groundY = h * 0.86;
    final pulse = 0.5 + 0.5 * math.sin(beat * 1.35);
    final compact = math.min(w, h);

    paintBackground(canvas, size);

    // A softly lit horizon separates the distant city from the deep sky.
    final haze = Rect.fromLTWH(0, h * 0.27, w, h * 0.38);
    canvas.drawRect(
      haze,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            colorAt(0.58, energy: mid, bass: bass)
                .withValues(alpha: 0.035 + mid * 0.04),
            colorAt(0.42, energy: energy, bass: bass)
                .withValues(alpha: 0.025 + bassEnergy * 0.035),
            Colors.transparent,
          ],
          stops: const [0, 0.42, 0.7, 1],
        ).createShader(haze)
        ..blendMode = BlendMode.screen,
    );

    // Background silhouettes sit tightly around a single, readable horizon.
    final farPath = Path()..moveTo(0, horizonY + h * 0.055);
    const far = <(double, double, double)>[
      (0.00, 0.13, 0.085),
      (0.10, 0.18, 0.11),
      (0.21, 0.10, 0.095),
      (0.31, 0.16, 0.125),
      (0.43, 0.09, 0.105),
      (0.53, 0.14, 0.13),
      (0.64, 0.085, 0.09),
      (0.73, 0.17, 0.12),
      (0.85, 0.11, 0.10),
      (0.94, 0.15, 0.13),
      (1.00, 0.12, 0.08),
    ];
    for (final (x, width, height) in far) {
      final left = x * w;
      final right = math.min(w, (x + width) * w).toDouble();
      final roof = horizonY - h * height;
      farPath
        ..lineTo(left, horizonY + h * 0.055)
        ..lineTo(left, roof + h * 0.015)
        ..lineTo(left + (right - left) * 0.13, roof + h * 0.015)
        ..lineTo(left + (right - left) * 0.13, roof)
        ..lineTo(right - (right - left) * 0.13, roof)
        ..lineTo(right - (right - left) * 0.13, roof + h * 0.015)
        ..lineTo(right, roof + h * 0.015)
        ..lineTo(right, horizonY + h * 0.055);
    }
    farPath
      ..lineTo(w, groundY)
      ..lineTo(0, groundY)
      ..close();
    canvas.drawPath(
      farPath,
      Paint()
        ..color =
            colorAt(0.27, energy: energy, bass: mid).withValues(alpha: 0.32),
    );

    // Mid-rise blocks form a coherent central cluster; only selected towers
    // respond to the spectrum, so the silhouette remains architecturally calm.
    final midPath = Path()..moveTo(0, groundY);
    const centers = <double>[
      0.045,
      0.17,
      0.30,
      0.435,
      0.565,
      0.70,
      0.83,
      0.955
    ];
    const widths = <double>[0.12, 0.145, 0.13, 0.14, 0.14, 0.13, 0.145, 0.12];
    final midRoofs = <double>[];
    final midXs = <double>[];
    for (var i = 0; i < centers.length; i++) {
      final x = centers[i] * w;
      final half = widths[i] * w * 0.5;
      final side = (i - 3.5).abs() / 3.5;
      final audio = (i == 2 || i == 5) ? sample(i * 3 + 1) : mid;
      final towerH = h * (0.16 + (1 - side) * 0.105 + audio * 0.035 * response);
      final roof = horizonY + h * 0.045 - towerH;
      final left = math.max(0.0, x - half).toDouble();
      final right = math.min(w, x + half).toDouble();
      midPath
        ..lineTo(left, groundY)
        ..lineTo(left, roof + towerH * 0.075)
        ..lineTo(left + (right - left) * 0.11, roof + towerH * 0.075)
        ..lineTo(left + (right - left) * 0.11, roof)
        ..lineTo(right - (right - left) * 0.11, roof)
        ..lineTo(right - (right - left) * 0.11, roof + towerH * 0.075)
        ..lineTo(right, roof + towerH * 0.075)
        ..lineTo(right, groundY);
      midRoofs.add(roof);
      midXs.add(x);
    }
    midPath
      ..lineTo(w, groundY)
      ..lineTo(0, groundY)
      ..close();
    canvas.drawPath(
      midPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colorAt(0.38, energy: mid, bass: bass).withValues(alpha: 0.56),
            colorAt(0.23, energy: energy, bass: bass).withValues(alpha: 0.78),
          ],
        ).createShader(Rect.fromLTWH(0, horizonY - h * 0.28, w, h * 0.72)),
    );

    // Sparse paired window bands on the middle skyline make it read as a city,
    // rather than a field of unrelated glowing specks.
    final midWindow = Paint();
    for (var i = 1; i < midXs.length; i += 2) {
      final roof = midRoofs[i];
      final left = midXs[i] - w * widths[i] * 0.19;
      final winW = w * widths[i] * 0.11;
      final audioGlow = (i == 3 || i == 5) ? highEnergy : midEnergy;
      final alpha =
          (0.19 + audioGlow * 0.2) * (0.84 + 0.16 * math.sin(phase * 0.38 + i));
      midWindow.color = colorAt(0.72, energy: high, bass: mid)
          .withValues(alpha: alpha.clamp(0.0, 0.48).toDouble());
      for (var row = 0; row < 3; row++) {
        final y = roof + h * (0.048 + row * 0.052);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(left, y, winW, math.max(1.0, h * 0.009).toDouble()),
            Radius.circular(math.max(0.5, compact * 0.002).toDouble()),
          ),
          midWindow,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(left + winW * 1.65, y, winW,
                math.max(1.0, h * 0.009).toDouble()),
            Radius.circular(math.max(0.5, compact * 0.002).toDouble()),
          ),
          midWindow,
        );
      }
    }

    // Foreground shoulders frame the center and provide a near-field depth cue.
    final foreground = Path()..moveTo(0, groundY);
    const nearBuildings = <(double, double, double, double)>[
      (0.00, 0.24, 0.34, 0.18),
      (0.25, 0.16, 0.25, 0.12),
      (0.59, 0.15, 0.27, 0.13),
      (0.76, 0.24, 0.35, 0.19),
    ];
    final nearRoofs = <double>[];
    final nearCenters = <double>[];
    for (var i = 0; i < nearBuildings.length; i++) {
      final (x, width, baseHeight, roofDetail) = nearBuildings[i];
      final left = x * w;
      final right = math.min(w, (x + width) * w).toDouble();
      final energyBand = (i == 1 || i == 2) ? sample(i * 6 + 2) : bass;
      final height = h *
          (baseHeight + energyBand * 0.035 * response) *
          (0.94 + 0.06 * boost.clamp(0.5, 1.8)) *
          intensity.clamp(0.78, 1.35);
      final roof =
          (groundY - height).clamp(h * 0.28, groundY - h * 0.12).toDouble();
      final inset = (right - left) * 0.07;
      final roofY = roof + height * roofDetail;
      foreground
        ..lineTo(left, groundY)
        ..lineTo(left + inset, groundY)
        ..lineTo(left + inset, roofY)
        ..lineTo(left + inset * 1.5, roofY)
        ..lineTo(left + inset * 1.5, roof)
        ..lineTo(right - inset, roof)
        ..lineTo(right - inset, roofY)
        ..lineTo(right, roofY)
        ..lineTo(right, groundY);
      nearRoofs.add(roof);
      nearCenters.add((left + right) * 0.5);
    }
    foreground
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      foreground,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colorAt(0.34, energy: high, bass: mid).withValues(alpha: 0.94),
            colorAt(0.20, energy: energy, bass: bass).withValues(alpha: 0.97),
            const Color(0xFF050712),
          ],
          stops: const [0, 0.45, 1],
        ).createShader(Rect.fromLTWH(0, h * 0.25, w, h * 0.75)),
    );

    // A few close facade seams are limited to the two framing buildings.
    final seam = Paint()
      ..color = colorAt(0.48, energy: mid, bass: bass).withValues(alpha: 0.14)
      ..strokeWidth = math.max(0.65, math.min(1.0, compact / 700)).toDouble();
    for (final i in const [0, 3]) {
      canvas.drawLine(
        Offset(nearCenters[i], nearRoofs[i] + h * 0.07),
        Offset(nearCenters[i], groundY - h * 0.035),
        seam,
      );
    }

    // A restrained three-ray perspective floor leads the eye into the avenue.
    // Its vanishing point is visible above the mid-rise roofs.
    final avenueTop = Offset(w * 0.5, horizonY + h * 0.105);
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, horizonY + h * 0.08, w, h * 0.92));
    final lane = Paint()
      ..color = colorAt(0.58, energy: energy, bass: bass)
          .withValues(alpha: 0.15 + bassEnergy * (0.08 + pulse * 0.045))
      ..strokeWidth = math.max(0.7, math.min(1.15, compact / 600)).toDouble();
    for (final x in const [0.08, 0.5, 0.92]) {
      canvas.drawLine(avenueTop, Offset(w * x, h * 1.04), lane);
    }
    final cross = Paint()
      ..color = colorAt(0.64, energy: high, bass: bass)
          .withValues(alpha: 0.055 + highEnergy * 0.055)
      ..strokeWidth = math.max(0.55, compact / 1100).toDouble();
    for (var row = 1; row <= 3; row++) {
      final t = row / 4;
      final y = avenueTop.dy + (h * 1.02 - avenueTop.dy) * t * t;
      canvas.drawLine(Offset(w * (0.5 - 0.42 * t), y),
          Offset(w * (0.5 + 0.42 * t), y), cross);
    }
    canvas.restore();

    // Warm, selected roof markers echo the window clusters without outlining
    // every building. Bass lifts only these beacons and the avenue, not the city.
    final beacon = Paint()
      ..color = colorAt(0.78, energy: high, bass: mid).withValues(
          alpha: (0.3 + highEnergy * 0.26).clamp(0.0, 0.56).toDouble());
    for (final i in const [2, 5]) {
      canvas.drawCircle(
        Offset(midXs[i], midRoofs[i] - h * 0.006),
        math.max(0.9, compact * (0.0022 + highEnergy * 0.001)).toDouble(),
        beacon,
      );
    }

    final horizon = Paint()
      ..color = colorAt(0.56, energy: energy, bass: bass)
          .withValues(alpha: 0.15 + pulse * bassEnergy * 0.09)
      ..strokeWidth = math.max(0.7, math.min(1.1, compact / 420)).toDouble();
    canvas.drawLine(Offset(w * 0.12, horizonY + h * 0.055),
        Offset(w * 0.88, horizonY + h * 0.055), horizon);
  }
}
