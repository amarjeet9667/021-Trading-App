// Brief green/red background flash whenever a new tick arrives.
import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/quote.dart';

class PriceFlash extends StatefulWidget {
  const PriceFlash({super.key, required this.quote, required this.child});

  final Quote quote;
  final Widget child;

  @override
  State<PriceFlash> createState() => _PriceFlashState();
}

class _PriceFlashState extends State<PriceFlash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppConstants.flashDuration,
    value: 1, // Start "finished" so nothing flashes on first build.
  );
  Color _color = Colors.transparent;

  @override
  void didUpdateWidget(PriceFlash oldWidget) {
    super.didUpdateWidget(oldWidget);
    final tick = widget.quote;
    if (tick.seq != oldWidget.quote.seq && tick.direction != TickDirection.flat) {
      _color = tick.direction == TickDirection.up ? AppColors.up : AppColors.down;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // RepaintBoundary isolates the animation from neighbouring rows.
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          final fade = 1 - Curves.easeOut.transform(_controller.value);
          return ColoredBox(
            color: _color.withAlpha((70 * fade).round()),
            child: child,
          );
        },
      ),
    );
  }
}
