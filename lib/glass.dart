import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'theme.dart';

/// Панель в стиле Liquid Glass: размытие фона, объёмная заливка,
/// градиентная кромка и блик по верхнему краю.
class GlassPanel extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double blur;
  final double strength;
  final bool shadow;

  const GlassPanel({
    super.key,
    required this.child,
    this.radius = 24,
    this.padding = EdgeInsets.zero,
    this.blur = 28,
    this.strength = 1.0,
    this.shadow = true,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        if (shadow)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _ShadowPainter(radius)),
            ),
          ),
        ClipRRect(
          borderRadius: borderRadius,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.20 * strength),
                          Colors.white.withValues(alpha: 0.06 * strength),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _RimPainter(radius)),
                ),
              ),
              Padding(padding: padding, child: child),
            ],
          ),
        ),
      ],
    );
  }
}

class _ShadowPainter extends CustomPainter {
  final double radius;
  const _ShadowPainter(this.radius);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    // Тень рисуем только снаружи панели, чтобы она не темнила стекло.
    final outside = Path.combine(
      PathOperation.difference,
      Path()..addRect(rect.inflate(90)),
      Path()..addRRect(rrect),
    );
    canvas.save();
    canvas.clipPath(outside);
    canvas.drawRRect(
      rrect.shift(const Offset(0, 14)),
      Paint()
        ..color = const Color(0x59000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShadowPainter old) => old.radius != radius;
}

class _RimPainter extends CustomPainter {
  final double radius;
  const _RimPainter(this.radius);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = math.max(radius - 0.6, 0.0);

    // Верхний блик (спекуляр) внутри стекла.
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.55),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.16),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(rect),
    );
    canvas.restore();

    // Внутренняя «преломляющая» кромка.
    if (size.shortestSide > 24) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(3), Radius.circular(math.max(radius - 3, 0))),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = Colors.white.withValues(alpha: 0.045),
      );
    }

    // Внешняя кромка: яркая сверху-слева, затухает, снова вспыхивает снизу-справа.
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(0.6), Radius.circular(r)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.70),
            Colors.white.withValues(alpha: 0.10),
            Colors.white.withValues(alpha: 0.03),
            Colors.white.withValues(alpha: 0.38),
          ],
          stops: const [0.0, 0.35, 0.65, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RimPainter old) => old.radius != radius;
}

/// Нажатие с лёгким «пружинящим» сжатием, как в iOS.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final String? semanticLabel;

  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.94,
    this.semanticLabel,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? widget.scale : 1.0,
          duration: const Duration(milliseconds: 130),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}

class GlassCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final double iconSize;
  final Color color;
  final String semanticLabel;
  final bool shadow;

  const GlassCircleButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.semanticLabel,
    this.size = 52,
    this.iconSize = 24,
    this.color = Colors.white,
    this.shadow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: GlassPanel(
        radius: size / 2,
        blur: 22,
        shadow: shadow,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, color: color, size: iconSize),
        ),
      ),
    );
  }
}

/// Живой фон: медленно дрейфующие цветные пятна под стеклом.
class AmbientBackground extends StatefulWidget {
  final List<Color> colors;
  final double intensity;

  const AmbientBackground({
    super.key,
    required this.colors,
    this.intensity = 1.0,
  });

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 26),
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c1 = widget.colors.first;
    final c2 = widget.colors.length > 1 ? widget.colors[1] : c1;
    return RepaintBoundary(
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: c1),
        duration: const Duration(milliseconds: 900),
        builder: (context, a, _) => TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: c2),
          duration: const Duration(milliseconds: 900),
          builder: (context, b, _) => CustomPaint(
            painter: _AmbientPainter(
              animation: _ctrl,
              a: a ?? c1,
              b: b ?? c2,
              intensity: widget.intensity,
            ),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _AmbientPainter extends CustomPainter {
  final Animation<double> animation;
  final Color a;
  final Color b;
  final double intensity;

  _AmbientPainter({
    required this.animation,
    required this.a,
    required this.b,
    required this.intensity,
  }) : super(repaint: animation);

  void _blob(Canvas canvas, Offset c, double r, Color color, double alpha) {
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value * 2 * math.pi;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppleMusicTheme.background,
    );
    final w = size.width;
    final h = size.height;
    _blob(
      canvas,
      Offset(w * (0.15 + 0.22 * math.sin(t)), h * (0.14 + 0.07 * math.cos(t))),
      w * 1.0,
      a,
      0.60 * intensity,
    );
    _blob(
      canvas,
      Offset(w * (0.90 - 0.20 * math.cos(t + 1)), h * (0.48 + 0.10 * math.sin(t + 2))),
      w * 0.95,
      b,
      0.50 * intensity,
    );
    _blob(
      canvas,
      Offset(w * (0.30 + 0.25 * math.sin(t + 3)), h * (0.92 - 0.05 * math.cos(t))),
      w * 0.9,
      a,
      0.34 * intensity,
    );
  }

  @override
  bool shouldRepaint(_AmbientPainter old) =>
      old.a != a || old.b != b || old.intensity != intensity;
}
