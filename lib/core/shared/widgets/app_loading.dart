import 'package:flutter/material.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:shimmer/shimmer.dart';

/// App-wide unified loading system:
/// - [AppShimmer] / [AppShimmerScope] / [AppSkeletonBox] for content & data skeletons.
/// - [AppLoadingBar] for non-blocking top progress bars during background refreshes.
/// - [AppSpinner] for action buttons, inline image placeholders, and centered loaders.
/// - [AppDropdownSkeleton] for dropdown & selector loading states.

/// Standardized shimmer sweep duration across the entire app.
const Duration kAppShimmerPeriod = Duration(milliseconds: 1100);

/// Provides a single shared animation controller for dense skeleton grids/lists
/// (e.g., calendar cells) to avoid per-item ticker overhead while respecting
/// the user's reduced-motion accessibility preference.
class AppShimmerScope extends StatefulWidget {
  final bool isLoading;
  final Widget child;

  const AppShimmerScope({
    required this.isLoading,
    required this.child,
    super.key,
  });

  static Animation<double>? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_AppShimmerInherited>()
      ?.notifier;

  @override
  State<AppShimmerScope> createState() => _AppShimmerScopeState();
}

class _AppShimmerScopeState extends State<AppShimmerScope>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: kAppShimmerPeriod);
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(AppShimmerScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isLoading != widget.isLoading) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (widget.isLoading && !reduceMotion) {
      if (!_controller.isAnimating) {
        _controller.repeat(reverse: true);
      }
    } else {
      if (_controller.isAnimating) {
        _controller.stop();
      }
      _controller.value = 0.5;
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _AppShimmerInherited(notifier: _animation, child: widget.child);
}

class _AppShimmerInherited extends InheritedNotifier<Animation<double>> {
  const _AppShimmerInherited({required super.notifier, required super.child});
}

/// Unified shimmer wrapper enforcing consistent Ink palette colors,
/// RTL/LTR sweep direction, animation period, and reduced-motion accessibility.
class AppShimmer extends StatelessWidget {
  final Widget child;
  final bool enabled;
  final bool excludeSemantics;
  final Color? baseColor;
  final Color? highlightColor;
  final Duration period;

  const AppShimmer({
    required this.child,
    super.key,
    this.enabled = true,
    this.excludeSemantics = true,
    this.baseColor,
    this.highlightColor,
    this.period = kAppShimmerPeriod,
  });

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final shimmer = Shimmer.fromColors(
      baseColor: baseColor ?? context.colors.shimmerBase,
      highlightColor: highlightColor ?? context.colors.shimmerHighlight,
      enabled: enabled && !reduceMotion,
      direction: isRtl ? ShimmerDirection.rtl : ShimmerDirection.ltr,
      period: period,
      child: child,
    );

    if (excludeSemantics) {
      return ExcludeSemantics(child: shimmer);
    }
    return shimmer;
  }
}

/// Standardized skeleton placeholder block.
/// Automatically syncs with an ancestor [AppShimmerScope] if present, or works
/// cleanly inside [AppShimmer] / standalone with reduced motion support.
class AppSkeletonBox extends StatelessWidget {
  final double? width;
  final double? height;
  final BorderRadiusGeometry borderRadius;
  final BoxShape shape;

  const AppSkeletonBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(4)),
    this.shape = BoxShape.rectangle,
  });

  const AppSkeletonBox.circle({required double size, super.key})
    : width = size,
      height = size,
      borderRadius = BorderRadius.zero,
      shape = BoxShape.circle;

  @override
  Widget build(BuildContext context) {
    final animation = AppShimmerScope.maybeOf(context);
    final base = context.colors.shimmerBase;
    final highlight = context.colors.shimmerHighlight;
    final effectiveRadius = shape == BoxShape.circle ? null : borderRadius;

    if (animation == null) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: base,
          shape: shape,
          borderRadius: effectiveRadius,
        ),
        child: SizedBox(width: width, height: height),
      );
    }

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) => DecoratedBox(
        decoration: BoxDecoration(
          color: Color.lerp(base, highlight, animation.value),
          shape: shape,
          borderRadius: effectiveRadius,
        ),
        child: SizedBox(width: width, height: height),
      ),
    );
  }
}

/// Non-intrusive 2px top progress bar slot that avoids layout jumps when
/// background loading starts or completes.
class AppLoadingBar extends StatelessWidget {
  final bool isLoading;
  final Color? color;
  final Color? backgroundColor;

  const AppLoadingBar({
    required this.isLoading,
    super.key,
    this.color,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 2,
    child: isLoading
        ? LinearProgressIndicator(
            color: color ?? context.colors.primary,
            backgroundColor: backgroundColor ?? context.colors.surface,
          )
        : null,
  );
}

/// Unified circular spinner for action buttons, inline image placeholders,
/// and full-screen loading states.
class AppSpinner extends StatelessWidget {
  final double size;
  final double strokeWidth;
  final Color? color;
  final bool centered;

  const AppSpinner({
    super.key,
    this.size = 20,
    this.strokeWidth = 2.0,
    this.color,
  }) : centered = false;

  const AppSpinner.centered({
    super.key,
    this.size = 28,
    this.strokeWidth = 2.5,
    this.color,
  }) : centered = true;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? context.colors.primary;
    final spinner = SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        valueColor: AlwaysStoppedAnimation<Color>(effectiveColor),
      ),
    );

    if (centered) {
      return Center(child: spinner);
    }
    return spinner;
  }
}

/// Unified skeleton placeholder for dropdowns and employee/filter selectors.
class AppDropdownSkeleton extends StatelessWidget {
  final double height;
  final EdgeInsetsGeometry? margin;

  const AppDropdownSkeleton({super.key, this.height = 46, this.margin});

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    margin: margin,
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      color: context.colors.surface,
      borderRadius: context.radius.mdBorder,
      border: Border.all(color: context.colors.border),
    ),
    child: AppShimmer(
      child: Row(
        children: [
          const AppSkeletonBox.circle(size: 20),
          10.pw,
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppSkeletonBox(
                width: 140,
                height: 13,
                borderRadius: context.radius.xsBorder,
              ),
            ),
          ),
          const AppSkeletonBox.circle(size: 22),
        ],
      ),
    ),
  );
}
