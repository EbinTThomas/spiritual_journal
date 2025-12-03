import 'package:flutter/material.dart';

class MarqueeText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final int maxLines;

  const MarqueeText({
    super.key,
    required this.text,
    this.style,
    this.maxLines = 1,
  });

  @override
  State<MarqueeText> createState() => _MarqueeTextState();
}

class _MarqueeTextState extends State<MarqueeText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _needsScroll = false;
  double _textWidth = 0;
  double _containerWidth = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 15),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _checkIfNeedsScroll() {
    if (_textWidth > _containerWidth && _containerWidth > 0 && mounted) {
      if (!_needsScroll) {
        setState(() {
          _needsScroll = true;
        });
        _controller.repeat();
      }
    } else {
      if (_needsScroll) {
        setState(() {
          _needsScroll = false;
        });
        _controller.stop();
        _controller.reset();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _containerWidth = constraints.maxWidth;
        
        // Measure text width
        final textPainter = TextPainter(
          text: TextSpan(
            text: widget.text,
            style: widget.style ?? const TextStyle(),
          ),
          maxLines: widget.maxLines,
          textDirection: TextDirection.ltr,
        );
        textPainter.layout(maxWidth: double.infinity);
        _textWidth = textPainter.size.width;
        
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _checkIfNeedsScroll();
        });
        
        if (!_needsScroll) {
          return Text(
            widget.text,
            style: widget.style,
            maxLines: widget.maxLines,
            overflow: TextOverflow.ellipsis,
          );
        }
        
        final scrollDistance = _textWidth - _containerWidth + 50;
        final animation = Tween<double>(begin: 0, end: scrollDistance).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.linear,
          ),
        );
        
        return SizedBox(
          width: _containerWidth,
          child: ClipRect(
            child: AnimatedBuilder(
              animation: animation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(-animation.value, 0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.text,
                        style: widget.style,
                        maxLines: widget.maxLines,
                      ),
                      const SizedBox(width: 50),
                      Text(
                        widget.text,
                        style: widget.style,
                        maxLines: widget.maxLines,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
