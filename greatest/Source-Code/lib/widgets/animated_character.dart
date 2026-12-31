import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/color_utils.dart';
import '../core/enums.dart';
import '../models/character_companion.dart';

class AnimatedCharacter extends StatefulWidget {
  const AnimatedCharacter({
    super.key,
    required this.character,
    required this.mood,
    this.size = 112,
    this.reducedMotion = false,
    this.onTap,
  });

  final CharacterCompanion character;
  final CharacterMood mood;
  final double size;
  final bool reducedMotion;
  final VoidCallback? onTap;

  @override
  State<AnimatedCharacter> createState() => _AnimatedCharacterState();
}

class _AnimatedCharacterState extends State<AnimatedCharacter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant AnimatedCharacter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood || oldWidget.reducedMotion != widget.reducedMotion) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (widget.reducedMotion || widget.mood == CharacterMood.sleepy) {
      _controller.stop();
      _controller.value = 0.0;
      return;
    }
    final duration = switch (widget.mood) {
      CharacterMood.tapReact => const Duration(milliseconds: 360),
      CharacterMood.cheer => const Duration(milliseconds: 420),
      CharacterMood.dance => const Duration(milliseconds: 520),
      CharacterMood.sing => const Duration(milliseconds: 680),
      _ => const Duration(milliseconds: 1400),
    };
    _controller.duration = duration;
    if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = colorFromHex(widget.character.colorHex);
    final accentColor = colorFromHex(widget.character.accentHex);

    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        button: widget.onTap != null,
        label: '${widget.character.nameEn}, ${widget.character.speciesEn}',
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final t = _controller.value;
            final double dy = switch (widget.mood) {
              CharacterMood.tapReact => -14.0 * math.sin(t * math.pi),
              CharacterMood.cheer => -18.0 * math.sin(t * math.pi),
              CharacterMood.dance => -8.0 * t,
              CharacterMood.sing => -5.0 * t,
              CharacterMood.idle => -3.5 * t,
              CharacterMood.sleepy => 0.0,
            };
            final double tilt = switch (widget.mood) {
              CharacterMood.dance => 0.12 * math.sin(t * math.pi * 2),
              CharacterMood.cheer => 0.10 * math.cos(t * math.pi * 2),
              CharacterMood.tapReact => 0.08 * math.sin(t * math.pi),
              _ => 0.0,
            };
            final double scale = widget.mood == CharacterMood.tapReact
                ? 1.0 + 0.08 * math.sin(t * math.pi)
                : 1.0;

            return Transform.translate(
              offset: Offset(0, widget.reducedMotion ? 0 : dy),
              child: Transform.rotate(
                angle: widget.reducedMotion ? 0 : tilt,
                child: Transform.scale(scale: widget.reducedMotion ? 1.0 : scale, child: child),
              ),
            );
          },
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: CustomPaint(
              painter: _MascotPainter(
                characterId: widget.character.id,
                baseColor: baseColor,
                accentColor: accentColor,
                mood: widget.mood,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MascotPainter extends CustomPainter {
  _MascotPainter({
    required this.characterId,
    required this.baseColor,
    required this.accentColor,
    required this.mood,
  });

  final String characterId;
  final Color baseColor;
  final Color accentColor;
  final CharacterMood mood;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + size.height * 0.04;
    final r = size.width * 0.34;

    // Soft halo behind mascot
    canvas.drawCircle(
      Offset(cx, cy),
      r * 1.24,
      Paint()..color = accentColor.withValues(alpha: 0.22),
    );

    final bodyPaint = Paint()..color = baseColor;
    final accentPaint = Paint()..color = accentColor;
    final whitePaint = Paint()..color = Colors.white;
    final inkPaint = Paint()..color = const Color(0xFF1F2937);

    // Character-specific silhouette extras
    if (characterId == 'kavi') {
      // Peacock fan feathers
      for (var i = -2; i <= 2; i++) {
        final angle = -math.pi / 2 + i * 0.42;
        final fx = cx + math.cos(angle) * r * 1.02;
        final fy = cy + math.sin(angle) * r * 1.02;
        canvas.drawCircle(Offset(fx, fy), r * 0.26, accentPaint);
        canvas.drawCircle(Offset(fx, fy), r * 0.13, Paint()..color = const Color(0xFF1E3A8A));
      }
    } else if (characterId == 'milo') {
      // Monkey round ears
      canvas.drawCircle(Offset(cx - r * 0.92, cy - r * 0.12), r * 0.34, bodyPaint);
      canvas.drawCircle(Offset(cx + r * 0.92, cy - r * 0.12), r * 0.34, bodyPaint);
      canvas.drawCircle(Offset(cx - r * 0.92, cy - r * 0.12), r * 0.20, accentPaint);
      canvas.drawCircle(Offset(cx + r * 0.92, cy - r * 0.12), r * 0.20, accentPaint);
    } else if (characterId == 'bolo') {
      // Elephant big floppy ears
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx - r * 0.95, cy), width: r * 0.72, height: r * 1.1),
        accentPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx + r * 0.95, cy), width: r * 0.72, height: r * 1.1),
        accentPaint,
      );
    } else if (characterId == 'tara') {
      // Firefly wings
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx - r * 0.85, cy - r * 0.1),
          width: r * 0.9,
          height: r * 0.52,
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.75),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + r * 0.85, cy - r * 0.1),
          width: r * 0.9,
          height: r * 0.52,
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.75),
      );
    }

    // Main face/head
    canvas.drawCircle(Offset(cx, cy), r, bodyPaint);

    // Belly/face patch
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + r * 0.26), width: r * 1.25, height: r * 0.86),
      Paint()..color = Colors.white.withValues(alpha: 0.88),
    );

    // Eyes
    final eyeOffsetX = r * 0.34;
    final eyeY = cy - r * 0.14;
    if (mood == CharacterMood.sleepy) {
      final line = Paint()
        ..color = const Color(0xFF1F2937)
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawLine(Offset(cx - eyeOffsetX - 6, eyeY), Offset(cx - eyeOffsetX + 6, eyeY), line);
      canvas.drawLine(Offset(cx + eyeOffsetX - 6, eyeY), Offset(cx + eyeOffsetX + 6, eyeY), line);
    } else {
      canvas.drawCircle(Offset(cx - eyeOffsetX, eyeY), r * 0.18, whitePaint);
      canvas.drawCircle(Offset(cx + eyeOffsetX, eyeY), r * 0.18, whitePaint);
      canvas.drawCircle(Offset(cx - eyeOffsetX, eyeY), r * 0.10, inkPaint);
      canvas.drawCircle(Offset(cx + eyeOffsetX, eyeY), r * 0.10, inkPaint);
      canvas.drawCircle(Offset(cx - eyeOffsetX + 3, eyeY - 3), r * 0.04, whitePaint);
      canvas.drawCircle(Offset(cx + eyeOffsetX + 3, eyeY - 3), r * 0.04, whitePaint);
    }

    // Rosy cheeks
    final cheekPaint = Paint()..color = const Color(0xFFFF8FA3).withValues(alpha: 0.55);
    canvas.drawCircle(Offset(cx - r * 0.52, cy + r * 0.16), r * 0.13, cheekPaint);
    canvas.drawCircle(Offset(cx + r * 0.52, cy + r * 0.16), r * 0.13, cheekPaint);

    // Nose/beak/trunk + mouth
    if (characterId == 'kavi') {
      final beak = Path()
        ..moveTo(cx - r * 0.14, cy + r * 0.08)
        ..lineTo(cx + r * 0.14, cy + r * 0.08)
        ..lineTo(cx, cy + r * 0.30)
        ..close();
      canvas.drawPath(beak, Paint()..color = const Color(0xFFF59E0B));
    } else if (characterId == 'bolo') {
      final trunk = Paint()
        ..color = baseColor
        ..strokeWidth = r * 0.24
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      final path = Path()
        ..moveTo(cx, cy + r * 0.12)
        ..quadraticBezierTo(cx + r * 0.18, cy + r * 0.44, cx - r * 0.05, cy + r * 0.56);
      canvas.drawPath(path, trunk);
    } else {
      final isOpen = mood == CharacterMood.sing || mood == CharacterMood.cheer || mood == CharacterMood.tapReact;
      if (isOpen) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, cy + r * 0.30), width: r * 0.36, height: r * 0.28),
          Paint()..color = const Color(0xFFEF4444),
        );
      } else {
        final smile = Paint()
          ..color = const Color(0xFF1F2937)
          ..strokeWidth = 3.0
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
        canvas.drawArc(
          Rect.fromCenter(center: Offset(cx, cy + r * 0.20), width: r * 0.44, height: r * 0.28),
          0.15,
          math.pi - 0.3,
          false,
          smile,
        );
      }
    }

    // Sparkles on cheer / tapReact
    if (mood == CharacterMood.cheer || mood == CharacterMood.tapReact) {
      final sparklePaint = Paint()..color = const Color(0xFFFFD166);
      canvas.drawCircle(Offset(cx - r * 1.15, cy - r * 0.72), r * 0.12, sparklePaint);
      canvas.drawCircle(Offset(cx + r * 1.15, cy - r * 0.68), r * 0.10, sparklePaint);
      canvas.drawCircle(Offset(cx, cy - r * 1.24), r * 0.11, sparklePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MascotPainter oldDelegate) {
    return oldDelegate.characterId != characterId ||
        oldDelegate.baseColor != baseColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.mood != mood;
  }
}
