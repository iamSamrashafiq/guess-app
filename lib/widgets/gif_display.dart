import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/voice_engine.dart';

/// Displays an animated GIF with a bounce-in entrance animation.
///
/// Key the widget on [gifAsset] so Flutter rebuilds (and re-animates)
/// whenever the word changes:
///
/// ```dart
/// GifDisplay(key: ValueKey(state.currentWord.gifAsset), ...)
/// ```
class GifDisplay extends StatefulWidget {
  const GifDisplay({super.key, required this.gifAsset, required this.word});

  /// Path to the GIF asset, e.g. `assets/gifs/apple.gif`.
  final String gifAsset;

  /// The word associated with this image — spoken aloud on tap.
  final String word;

  @override
  State<GifDisplay> createState() => _GifDisplayState();
}

class _GifDisplayState extends State<GifDisplay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scale = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final voiceEngine = context.read<VoiceEngine>();

    return GestureDetector(
      onTap: () => voiceEngine.speakWord(widget.word),
      child: ScaleTransition(
        scale: _scale,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 200, minHeight: 200),
          child: Image.asset(
            widget.gifAsset,
            width: 220,
            height: 220,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.image_not_supported_outlined,
                size: 64,
                color: Colors.white54,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
