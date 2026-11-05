import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class ContextualLokoLauncher extends StatefulWidget {
  const ContextualLokoLauncher({
    required this.label,
    required this.onPressed,
    this.minimumExpandedWidth = 132,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final double minimumExpandedWidth;

  @override
  State<ContextualLokoLauncher> createState() => _ContextualLokoLauncherState();
}

class _ContextualLokoLauncherState extends State<ContextualLokoLauncher> {
  Timer? _collapseTimer;
  bool _expanded = true;

  @override
  void initState() {
    super.initState();
    _scheduleCollapse();
  }

  @override
  void didUpdateWidget(covariant ContextualLokoLauncher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.label != widget.label) {
      _expanded = true;
      _scheduleCollapse();
    }
  }

  void _scheduleCollapse() {
    _collapseTimer?.cancel();
    _collapseTimer = Timer(const Duration(milliseconds: 2400), () {
      if (mounted) setState(() => _expanded = false);
    });
  }

  @override
  void dispose() {
    _collapseTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final labelStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
      color: AppColors.navy,
      fontWeight: FontWeight.w800,
    );
    final labelPainter = TextPainter(
      text: TextSpan(text: widget.label, style: labelStyle),
      maxLines: 1,
      textDirection: Directionality.of(context),
    )..layout();
    final availableWidth = MediaQuery.sizeOf(context).width - 32;
    final expandedWidth = (44 + 9 + labelPainter.width + 34)
        .clamp(widget.minimumExpandedWidth, math.min(220.0, availableWidth))
        .toDouble();
    return Semantics(
      button: true,
      label: '${widget.label}, Journey Assistant Loko',
      child: Material(
        color: Colors.transparent,
        elevation: 0,
        borderRadius: BorderRadius.circular(19),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const Key('contextual-loko-launcher'),
          onTap: widget.onPressed,
          borderRadius: BorderRadius.circular(19),
          child: AnimatedContainer(
            key: const Key('contextual-loko-surface'),
            duration: reducedMotion
                ? Duration.zero
                : const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            width: _expanded ? expandedWidth : 58,
            height: 58,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF9FAFF), Color(0xFFF0ECFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(19),
              border: Border.all(color: const Color(0xFFBFD0FF), width: 1.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x263356C8),
                  blurRadius: 18,
                  offset: Offset(0, 7),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF315CE8), Color(0xFF6543D7)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: const Color(0xFFFFFFFF),
                          width: 1.5,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Transform.scale(
                        scale: 1.08,
                        alignment: Alignment.topCenter,
                        child: Image.asset(
                          'assets/images/assistant/loko_companion_v2.webp',
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          filterQuality: FilterQuality.high,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                    Positioned(
                      right: -1,
                      bottom: -1,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: const Color(0xFF31C77A),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.white, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_expanded) ...[
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      key: const Key('contextual-loko-label'),
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.fade,
                      softWrap: false,
                      style: labelStyle,
                    ),
                  ),
                  const SizedBox(width: 7),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
