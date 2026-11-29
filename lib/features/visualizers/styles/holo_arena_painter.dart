import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../base/visualizer_painter.dart';

/// A holographic arena with a measured platform and a live audio reactor.
class HoloArenaPainter extends VisualizerPainter {
  HoloArenaPainter(super.data, super.config, super.theme);

  @override
  void paint(Canvas canvas, Size size) {
    if (!size.width.isFinite || !size.height.isFinite || size.isEmpty) return;
    paintBackground(canvas, size);

    final minDim = math.min(size.width, size.height);
    if (!minDim.isFinite || minDim < 8) return;
    final sensitivity = _safe(config.sensitivity, fallback: 1).clamp(0.0, 4.0);
    final intensity = _safe(config.intensity, fallback: 1).clamp(0.0, 2.5);
    final bass = _unit(data.bass *
        sensitivity *
        _safe(config.bassBoost, fallback: 1).clamp(0.0, 3.0));
    final mid = _unit(data.mid * sensitivity);
    final high = _unit(data.high * sensitivity);
    final energy = _unit(data.energy * sensitivity);
    final phase = data.phase.isFinite ? data.phase % (math.pi * 2) : 0.0;
    final primary = colorAt(0.62, energy: energy, bass: bass);
    final cool = colorAt(0.08 + high * 0.16, energy: energy, bass: bass);

    final cx = size.width * 0.5;
    final platformW = math.min(size.width * 0.86, minDim * 1.24);
    final platformH = math.min(size.height * 0.25, minDim * 0.30);
    final platformY = size.height * 0.755;
    final deck = Rect.fromCenter(
      center: Offset(cx, platformY),
      width: platformW,
      height: platformH,
    );
    final lipDepth = math.min(minDim * 0.038, size.height * 0.042);
    final lowerLip = deck.shift(Offset(0, lipDepth));
    final reactorCenter = Offset(cx, size.height * 0.405);

    // Sparse perspective cues keep attention on the platform silhouette.
    final guidePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..color = primary.withValues(alpha: 0.08 + energy * 0.055);
    canvas.drawLine(
      Offset(cx - platformW * 0.27, platformY + platformH * 0.44),
      Offset(size.width * 0.10, size.height),
      guidePaint,
    );
    canvas.drawLine(
      Offset(cx + platformW * 0.27, platformY + platformH * 0.44),
      Offset(size.width * 0.90, size.height),
      guidePaint,
    );

    // The front half of the displaced ellipse forms a visible, shallow deck wall.
    final side = Path()
      ..arcTo(deck, 0, math.pi, false)
      ..lineTo(cx - platformW * 0.5, platformY + lipDepth)
      ..arcTo(lowerLip, math.pi, -math.pi, false)
      ..close();
    canvas.drawPath(
      side,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            primary.withValues(alpha: 0.27 + energy * 0.10),
            const Color(0xFF06111D).withValues(alpha: 0.96),
          ],
        ).createShader(Rect.fromLTRB(
          deck.left,
          deck.center.dy,
          deck.right,
          deck.center.dy + lipDepth,
        )),
    );
    canvas.drawArc(
      lowerLip,
      0,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = cool.withValues(alpha: 0.40 + high * 0.14),
    );

    // Surface fill and distinct back/front edges establish a convincing oval deck.
    canvas.drawOval(
      deck,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF0B2030).withValues(alpha: 0.96),
            primary.withValues(alpha: 0.15 + energy * 0.06),
            const Color(0xFF071421).withValues(alpha: 0.94),
          ],
          stops: const [0, 0.52, 1],
        ).createShader(deck),
    );
    canvas.drawArc(
      deck,
      math.pi,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = cool.withValues(alpha: 0.38 + high * 0.12),
    );
    canvas.drawArc(
      deck,
      0,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..strokeCap = StrokeCap.round
        ..color = primary.withValues(alpha: 0.58 + energy * 0.18),
    );

    // A few intentional HUD arcs follow the deck ellipse instead of forming a dial.
    final hudRect = deck.inflate(minDim * 0.045);
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      hudRect,
      math.pi * 1.08,
      math.pi * 0.26,
      false,
      arcPaint
        ..strokeWidth = 1.4
        ..color = primary.withValues(alpha: 0.42 + energy * 0.18),
    );
    canvas.drawArc(
      hudRect,
      math.pi * 1.67,
      math.pi * 0.24,
      false,
      arcPaint
        ..strokeWidth = 1.1
        ..color = cool.withValues(alpha: 0.40 + high * 0.18),
    );
    canvas.drawArc(
      deck.deflate(minDim * 0.025),
      math.pi * 0.12,
      math.pi * 0.22,
      false,
      arcPaint
        ..strokeWidth = 0.85
        ..color = Colors.white.withValues(alpha: 0.16 + mid * 0.12),
    );

    // Reactor floats just above the deck; bass changes scale gently, energy its halo.
    final coreR = minDim * (0.080 + bass * 0.014 + energy * 0.004);
    final orbit =
        Rect.fromCircle(center: reactorCenter, radius: minDim * 0.205);
    canvas.drawArc(
      orbit,
      phase * 0.055 + math.pi * 0.12,
      math.pi * (0.48 + energy * 0.12),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..strokeCap = StrokeCap.round
        ..color = primary.withValues(alpha: 0.35 + energy * 0.18),
    );
    canvas.drawArc(
      orbit,
      -math.pi * 0.79 - phase * 0.035,
      math.pi * (0.24 + high * 0.10),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round
        ..color = cool.withValues(alpha: 0.36 + high * 0.20),
    );
    final coreRect =
        Rect.fromCircle(center: reactorCenter, radius: coreR * 2.0);
    if (config.glow) {
      canvas.drawCircle(
        reactorCenter,
        coreR * 1.8,
        Paint()
          ..shader = RadialGradient(colors: [
            primary.withValues(alpha: 0.18 + energy * 0.12),
            cool.withValues(alpha: 0.07 + high * 0.05),
            Colors.transparent,
          ], stops: const [
            0,
            0.5,
            1
          ]).createShader(coreRect)
          ..blendMode = BlendMode.screen,
      );
    }
    canvas.drawCircle(
      reactorCenter,
      coreR,
      Paint()
        ..shader = RadialGradient(colors: [
          Colors.white.withValues(alpha: 0.94),
          primary.withValues(alpha: 0.93),
          cool.withValues(alpha: 0.44),
        ], stops: const [
          0,
          0.42,
          1
        ]).createShader(
          Rect.fromCircle(center: reactorCenter, radius: coreR),
        ),
    );
    canvas.drawCircle(
      reactorCenter,
      coreR * (1.18 + high * 0.07),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = Colors.white.withValues(alpha: 0.48 + high * 0.16),
    );

    // Group the spectrum into a modest number of luminous columns on the front lip.
    final bands = data.values;
    final bandCount = bands.length;
    final count = math.min(24, bandCount);
    if (count > 0) {
      final width = platformW * 0.56;
      final gap = math.max(1.0, minDim * 0.009);
      final barW = math.max(0.7, (width - gap * (count - 1)) / count);
      final baseY = platformY + platformH * 0.18 + lipDepth * 0.72;
      final maxH = math.min(platformH * 0.34, minDim * 0.105) *
          (0.82 + intensity * 0.12);
      final barPaint = Paint();
      for (var i = 0; i < count; i++) {
        final sampleIndex =
            count == 1 ? 0 : (i * (bandCount - 1) / (count - 1)).round();
        final value = _unit(bands[sampleIndex]);
        final h = maxH * (0.10 + math.sqrt(value) * (0.42 + mid * 0.32));
        final x = cx - width / 2 + i * (barW + gap);
        final rect = Rect.fromLTWH(x, baseY - h, barW, h);
        barPaint.shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colorAt(i / math.max(1, count - 1), energy: energy, bass: bass)
                .withValues(alpha: 0.82 + value * 0.12),
            cool.withValues(alpha: 0.18 + value * 0.12),
          ],
        ).createShader(rect);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(barW * 0.45)),
          barPaint,
        );
      }
      canvas.drawLine(
        Offset(cx - width / 2 - minDim * 0.025, baseY + minDim * 0.009),
        Offset(cx + width / 2 + minDim * 0.025, baseY + minDim * 0.009),
        Paint()
          ..strokeWidth = 0.8
          ..color = primary.withValues(alpha: 0.38 + bass * 0.12),
      );
    }
  }

  double _safe(double value, {required double fallback}) =>
      value.isFinite ? value : fallback;

  double _unit(double value) =>
      value.isFinite ? value.clamp(0.0, 1.0).toDouble() : 0.0;
}
