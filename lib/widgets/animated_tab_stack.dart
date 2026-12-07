import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Bo'limlar orasida animatsiyali o'tish (Material 3 «shared axis X»):
/// eski bo'lim tez so'nib chetga suriladi, yangisi o'tish yo'nalishi
/// tomondan kichik siljish bilan paydo bo'ladi.
///
/// `IndexedStack` kabi barcha bo'limlar daraxtda qoladi — aylantirish
/// joyi va kiritilgan ma'lumotlar bo'lim almashganda yo'qolmaydi.
class AnimatedTabStack extends StatefulWidget {
  const AnimatedTabStack({
    super.key,
    required this.index,
    required this.children,
  });

  final int index;
  final List<Widget> children;

  @override
  State<AnimatedTabStack> createState() => _AnimatedTabStackState();
}

class _AnimatedTabStackState extends State<AnimatedTabStack>
    with SingleTickerProviderStateMixin {
  static const _slide = 0.06; // ekran kengligining ulushi

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Motion.medium,
    value: 1,
  );

  late int _previous = widget.index;

  // Eski bo'lim birinchi 35% vaqtda yo'qoladi, yangisi qolgan qismida
  // paydo bo'ladi — ikkalasi bir vaqtda ko'rinib, chalkashmaydi.
  late final Animation<double> _outFade = Tween(begin: 1.0, end: 0.0).animate(
    CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.35, curve: Curves.easeIn),
    ),
  );
  late final Animation<double> _inFade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.3, 1, curve: Curves.easeOut),
  );
  late final Animation<double> _move = CurvedAnimation(
    parent: _controller,
    curve: Motion.emphasized,
  );

  @override
  void didUpdateWidget(AnimatedTabStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _previous = oldWidget.index;
      _controller.duration = MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : Motion.medium;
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
    // O'ngdagi bo'limga o'tilsa kontent o'ngdan keladi, aks holda chapdan.
    final direction = widget.index > _previous ? 1.0 : -1.0;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final animating = _controller.isAnimating;
        return Stack(
          fit: StackFit.expand,
          children: [
            for (var i = 0; i < widget.children.length; i++)
              _buildChild(i, animating, direction),
          ],
        );
      },
    );
  }

  Widget _buildChild(int i, bool animating, double direction) {
    final isCurrent = i == widget.index;
    final isLeaving = animating && i == _previous && !isCurrent;
    final visible = isCurrent || isLeaving;

    double opacity = 1;
    double dx = 0;
    if (isCurrent && animating) {
      opacity = _inFade.value;
      dx = direction * _slide * (1 - _move.value);
    } else if (isLeaving) {
      opacity = _outFade.value;
      dx = -direction * _slide * _move.value;
    }

    return Offstage(
      offstage: !visible,
      child: TickerMode(
        enabled: isCurrent,
        child: IgnorePointer(
          ignoring: !isCurrent,
          child: FractionalTranslation(
            translation: Offset(dx, 0),
            child: Opacity(
              opacity: opacity,
              // Har bo'limning holati o'z kaliti bilan saqlanadi.
              child: KeyedSubtree(
                key: ValueKey('tab-$i'),
                child: widget.children[i],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
