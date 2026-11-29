import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../base/visualizer_painter.dart';

/// A purpose-built holographic esports arena with a low, faceted stage.
class HoloArenaPainter extends VisualizerPainter {
  HoloArenaPainter(super.data, super.config, super.theme);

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
    final minDim = math.min(w, h);
    final cx = w * 0.5;
    final sensitivity = _finite(config.sensitivity, 1).clamp(0.2, 4.0);
    final intensity = _finite(config.intensity, 1).clamp(0.3, 2.5);
    final bass = _unit(
        _finite(data.bass, 0) * sensitivity * _finite(config.bassBoost, 1));
    final energy = _unit(_finite(data.energy, 0) * sensitivity);
    final high = _unit(_finite(data.high, 0) * sensitivity);
    final phase = _finite(data.phase, 0);
    final primary = colorAt(0.62, energy: energy, bass: bass);
    final accent = colorAt(0.10, energy: energy, bass: bass);
    final bounds = Offset.zero & size;

    canvas.drawRect(bounds, Paint()..color = const Color(0xFF030811));
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, 0.12),
          radius: 1.05,
          colors: [
            const Color(0xFF10263B).withValues(alpha: 0.58),
            const Color(0xFF07111D).withValues(alpha: 0.18),
            Colors.transparent,
          ],
          stops: const [0, 0.62, 1],
        ).createShader(bounds),
    );

    // Wide, shallow arena deck; the same proportions work in either orientation.
    final stageW = math.min(w * 0.94, minDim * 1.72);
    final stageH = math.min(h * 0.17, minDim * 0.34);
    final stageY = h * 0.735;
    final halfW = stageW * 0.5;
    final halfH = stageH * 0.5;
    final shoulderY = stageY - halfH * 0.15;
    final backY = stageY - halfH;
    final frontY = stageY + halfH * 0.62;

    // A restrained rear bowl and two compact architectural wings frame the core.
    final bowl = Path()
      ..moveTo(cx - stageW * 0.43, h * 0.57)
      ..quadraticBezierTo(cx, h * 0.48, cx + stageW * 0.43, h * 0.57)
      ..lineTo(cx + stageW * 0.38, h * 0.68)
      ..quadraticBezierTo(cx, h * 0.61, cx - stageW * 0.38, h * 0.68)
      ..close();
    canvas.drawPath(
      bowl,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF11263A).withValues(alpha: 0.42),
            const Color(0xFF07111C).withValues(alpha: 0.08),
          ],
        ).createShader(
            Rect.fromLTRB(cx - halfW, h * 0.48, cx + halfW, h * 0.69)),
    );
    final architecture = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.8, minDim * 0.0028)
      ..color = const Color(0xFF476781).withValues(alpha: 0.55);
    final edgeLight = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, minDim * 0.0035)
      ..strokeCap = StrokeCap.round
      ..color = primary.withValues(alpha: 0.48 + energy * 0.18);
    for (final side in [-1.0, 1.0]) {
      final outer = cx + side * stageW * 0.43;
      final inner = cx + side * stageW * 0.31;
      final wing = Path()
        ..moveTo(outer, h * 0.55)
        ..lineTo(outer, h * 0.64)
        ..lineTo(inner, h * 0.69)
        ..lineTo(inner, h * 0.62);
      canvas.drawPath(wing, architecture);
      canvas.drawLine(
          Offset(outer, h * 0.57), Offset(outer, h * 0.625), edgeLight);
      canvas.drawLine(
        Offset(cx + side * stageW * 0.30, h * 0.665),
        Offset(cx + side * stageW * 0.37, h * 0.665),
        Paint()
          ..color = accent.withValues(alpha: 0.42)
          ..strokeWidth = math.max(1, minDim * 0.003),
      );
    }

    // Elevated reactor hangs over the playing surface, with a broad energy tether.
    final coreY = h * 0.48;
    final coreCenter = Offset(cx, coreY);
    final coreRadius = minDim * (0.055 + bass * 0.009 * intensity);
    final tetherTop = coreY + coreRadius * 0.82;
    final tetherBottom = backY + stageH * 0.56;
    if (tetherBottom > tetherTop) {
      final tether = Rect.fromLTRB(
          cx - minDim * 0.017, tetherTop, cx + minDim * 0.017, tetherBottom);
      canvas.drawRRect(
        RRect.fromRectAndRadius(tether, Radius.circular(minDim * 0.01)),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              accent.withValues(alpha: 0.52),
              primary.withValues(alpha: 0.10)
            ],
          ).createShader(tether),
      );
      canvas.drawLine(
        Offset(cx, tetherTop),
        Offset(cx, tetherBottom),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.24 + energy * 0.14)
          ..strokeWidth = math.max(0.7, minDim * 0.002),
      );
    }
    if (config.glow && minDim >= 20) {
      final blur = _finite(config.glowRadius, 8).clamp(0.0, 14.0);
      if (blur > 0) {
        canvas.drawCircle(
          coreCenter,
          coreRadius * 2.5,
          Paint()
            ..color = primary.withValues(alpha: 0.12 + energy * 0.12)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
        );
      }
    }
    canvas.drawCircle(
      coreCenter,
      coreRadius * 1.36,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, minDim * 0.004)
        ..color = accent.withValues(alpha: 0.55),
    );
    canvas.drawCircle(
      coreCenter,
      coreRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.96),
            accent.withValues(alpha: 0.92),
            primary.withValues(alpha: 0.42),
          ],
          stops: const [0, 0.35, 1],
        ).createShader(Rect.fromCircle(center: coreCenter, radius: coreRadius)),
    );

    // Ground halo and recessed arena footprint add contact, scale, and depth.
    final halo = Rect.fromCenter(
      center: Offset(cx, frontY + stageH * 0.13),
      width: stageW * 1.12,
      height: stageH * 1.45,
    );
    canvas.drawOval(
      halo,
      Paint()
        ..shader = RadialGradient(
          colors: [
            primary.withValues(alpha: 0.20 + energy * 0.12),
            Colors.transparent
          ],
        ).createShader(halo),
    );
    final footprint = Rect.fromCenter(
      center: Offset(cx, frontY + stageH * 0.25),
      width: stageW * 0.82,
      height: stageH * 0.35,
    );
    canvas.drawOval(
      footprint,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.8, minDim * 0.0025)
        ..color = primary.withValues(alpha: 0.28),
    );

    // Top deck, dark beveled fascia, and two distinct illuminated rim layers.
    final top = Path()
      ..moveTo(cx - halfW * 0.78, backY)
      ..lineTo(cx + halfW * 0.78, backY)
      ..lineTo(cx + halfW, shoulderY)
      ..lineTo(cx + halfW * 0.78, frontY - stageH * 0.06)
      ..lineTo(cx - halfW * 0.78, frontY - stageH * 0.06)
      ..lineTo(cx - halfW, shoulderY)
      ..close();
    final face = Path()
      ..moveTo(cx - halfW, shoulderY)
      ..lineTo(cx + halfW, shoulderY)
      ..lineTo(cx + halfW * 0.78, frontY)
      ..lineTo(cx - halfW * 0.78, frontY)
      ..close();
    canvas.drawPath(
      face,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF183149),
            const Color(0xFF07111C),
            const Color(0xFF030811)
          ],
          stops: const [0, 0.5, 1],
        ).createShader(
            Rect.fromLTRB(cx - halfW, shoulderY, cx + halfW, frontY)),
    );
    canvas.drawPath(
      top,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF203B53),
            const Color(0xFF102235),
            const Color(0xFF0B1928)
          ],
        ).createShader(Rect.fromLTRB(cx - halfW, backY, cx + halfW, frontY)),
    );
    canvas.drawPath(
      top,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, minDim * 0.003)
        ..color = primary.withValues(alpha: 0.78),
    );
    canvas.drawLine(
      Offset(cx - halfW * 0.78, frontY - stageH * 0.06),
      Offset(cx + halfW * 0.78, frontY - stageH * 0.06),
      Paint()
        ..color = accent.withValues(alpha: 0.62 + energy * 0.16)
        ..strokeWidth = math.max(1.1, minDim * 0.004),
    );
    canvas.drawLine(
      Offset(cx - halfW * 0.68, frontY + stageH * 0.13),
      Offset(cx + halfW * 0.68, frontY + stageH * 0.13),
      Paint()
        ..color = primary.withValues(alpha: 0.42)
        ..strokeWidth = math.max(1, minDim * 0.003),
    );

    // Audio bars sit inside the deck rather than standing on its front edge.
    final rawValues = data.values;
    final available = rawValues.length;
    final count = math.min(16, available);
    final meterW = stageW * 0.63;
    final gap = math.max(1.0, minDim * 0.008);
    final barW = count > 0 ? (meterW - gap * (count - 1)) / count : 0.0;
    final meterBase = stageY + stageH * 0.22;
    final meterMax =
        math.min(stageH * 0.40, minDim * 0.105) * (0.72 + 0.28 * intensity);
    if (count > 0 && barW > 0) {
      canvas.save();
      canvas.clipPath(top);
      for (var i = 0; i < count; i++) {
        final sampleIndex =
            ((i + 0.5) * available / count).floor().clamp(0, available - 1);
        final sample = _unit(_finite(rawValues[sampleIndex], 0));
        final bh = meterMax * (0.16 + math.sqrt(sample) * 0.84);
        final x = cx - meterW / 2 + i * (barW + gap);
        final rect = Rect.fromLTWH(x, meterBase - bh, barW, bh);
        final color = (i % 4 == 1 || i % 4 == 2) ? accent : primary;
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(barW * 0.24)),
          Paint()..color = color.withValues(alpha: 0.46 + sample * 0.48),
        );
        canvas.drawLine(
          Offset(x + barW * 0.5, meterBase - bh + 2),
          Offset(x + barW * 0.5, meterBase - bh + math.min(5, bh)),
          Paint()..color = Colors.white.withValues(alpha: 0.48 + sample * 0.32),
        );
      }
      canvas.restore();
    }

    // Small inlaid side markers and a compact phase indicator; no stray scaffold.
    final detailAlpha = 0.28 + high * 0.42;
    final detailPaint = Paint()
      ..color = Colors.white.withValues(alpha: detailAlpha)
      ..strokeWidth = math.max(0.7, minDim * 0.0018)
      ..strokeCap = StrokeCap.round;
    for (final side in [-1.0, 1.0]) {
      final x = cx + side * stageW * 0.39;
      canvas.drawLine(
        Offset(x, shoulderY + stageH * 0.10),
        Offset(x - side * stageW * 0.055, shoulderY + stageH * 0.10),
        detailPaint,
      );
      canvas.drawCircle(
        Offset(cx + side * stageW * 0.33, stageY + stageH * 0.14),
        math.max(1, minDim * 0.003),
        Paint()..color = accent.withValues(alpha: detailAlpha),
      );
    }
    final phaseW = stageW * 0.22;
    final phaseY = math.min(h - 1, frontY + stageH * 0.43);
    canvas.drawLine(
      Offset(cx - phaseW / 2, phaseY),
      Offset(cx + phaseW / 2, phaseY),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..strokeWidth = math.max(0.7, minDim * 0.0015),
    );
    final mark = (phase % (math.pi * 2)) / (math.pi * 2);
    final markX = cx - phaseW / 2 + phaseW * mark;
    canvas.drawLine(
      Offset(markX, phaseY - minDim * 0.009),
      Offset(markX, phaseY + minDim * 0.009),
      Paint()
        ..color = accent.withValues(alpha: 0.82)
        ..strokeWidth = math.max(1, minDim * 0.0025),
    );
  }

  double _finite(double value, double fallback) =>
      value.isFinite ? value : fallback;

  double _unit(double value) =>
      value.isFinite ? value.clamp(0.0, 1.0).toDouble() : 0.0;
}
