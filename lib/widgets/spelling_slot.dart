import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../controllers/game_controller.dart';

/// A drop-target spelling slot.
///
/// [index]  — position in the word.
/// [letter] — currently placed letter, or null if empty.
class SpellingSlot extends StatelessWidget {
  const SpellingSlot({super.key, required this.index, required this.letter});

  final int index;
  final String? letter;

  @override
  Widget build(BuildContext context) {
    final gameController = context.read<GameController>();

    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => letter == null,
      onAcceptWithDetails: (details) =>
          gameController.onLetterDropped(index, details.data),
      builder: (context, candidateData, _) {
        return _SlotWidget(
          letter: letter,
          isHighlighted: candidateData.isNotEmpty,
          onTap: letter != null
              ? () => gameController.onSlotTapped(index)
              : null,
        );
      },
    );
  }
}

/// Internal slot visual — dashed border when empty, gradient fill when occupied.
class _SlotWidget extends StatefulWidget {
  const _SlotWidget({
    required this.letter,
    required this.isHighlighted,
    this.onTap,
  });

  final String? letter;
  final bool isHighlighted;
  final VoidCallback? onTap;

  @override
  State<_SlotWidget> createState() => _SlotWidgetState();
}

class _SlotWidgetState extends State<_SlotWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scale = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    if (widget.letter != null) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(_SlotWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.letter == null && widget.letter != null) {
      // Letter just placed — animate in
      _controller.forward(from: 0.0);
    } else if (widget.letter == null) {
      _controller.value = 0.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isFilled = widget.letter != null;

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 60,
        height: 60,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: isFilled
            ? BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2979FF), Color(0xFFD500F9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2979FF).withValues(alpha: 0.5),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
                border: widget.isHighlighted
                    ? Border.all(color: Colors.white, width: 3)
                    : null,
              )
            : BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: widget.isHighlighted ? Colors.white : Colors.white54,
                  width: widget.isHighlighted ? 3 : 2,
                  // Dashed border via custom painter below
                ),
              ),
        child: isFilled
            ? ScaleTransition(
                scale: _scale,
                child: Center(
                  child: Text(
                    widget.letter!.toUpperCase(),
                    style: GoogleFonts.fredoka(
                      fontSize: 28,
                      color: Colors.white,
                      shadows: const [
                        Shadow(
                          blurRadius: 3,
                          color: Colors.black38,
                          offset: Offset(1, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : CustomPaint(
                painter: _DashedBorderPainter(
                  color: widget.isHighlighted ? Colors.white : Colors.white54,
                  strokeWidth: widget.isHighlighted ? 3 : 2,
                ),
              ),
      ),
    );
  }
}

/// Draws a dashed rounded-rect border.
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    const radius = Radius.circular(12);
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    final rrect = RRect.fromRectAndRadius(rect, radius);
    final path = Path()..addRRect(rrect);

    const dashLength = 6.0;
    const gapLength = 4.0;
    final metrics = path.computeMetrics();

    for (final metric in metrics) {
      double distance = 0;
      while (distance < metric.length) {
        final end = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}
