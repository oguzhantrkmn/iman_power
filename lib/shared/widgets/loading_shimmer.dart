import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

/// Shimmer loading placeholder for premium skeleton loading
class LoadingShimmer extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;
  final Widget? child;

  const LoadingShimmer({
    super.key,
    this.width = double.infinity,
    this.height = 60,
    this.borderRadius = 12,
    this.child,
  });

  /// Creates a text-line shaped shimmer
  factory LoadingShimmer.text({
    double width = 200,
    double height = 16,
  }) {
    return LoadingShimmer(
      width: width,
      height: height,
      borderRadius: 4,
    );
  }

  /// Creates a card-shaped shimmer
  factory LoadingShimmer.card({
    double height = 120,
    double borderRadius = 16,
  }) {
    return LoadingShimmer(
      height: height,
      borderRadius: borderRadius,
    );
  }

  /// Creates a circular shimmer (e.g. avatar)
  factory LoadingShimmer.circle({double size = 48}) {
    return LoadingShimmer(
      width: size,
      height: size,
      borderRadius: size / 2,
    );
  }

  @override
  State<LoadingShimmer> createState() => _LoadingShimmerState();
}

class _LoadingShimmerState extends State<LoadingShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    _animation = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(_animation.value - 1, 0),
              end: Alignment(_animation.value + 1, 0),
              colors: const [
                AppColors.shimmerBase,
                AppColors.shimmerHighlight,
                AppColors.shimmerBase,
              ],
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}
