import 'package:flutter/material.dart';
class AnimatedCategorySelector extends StatefulWidget {
  final Function(String) onSelect;

  const AnimatedCategorySelector({super.key, required this.onSelect});

  @override
  State<AnimatedCategorySelector> createState() =>
      _AnimatedCategorySelectorState();
}

class _AnimatedCategorySelectorState extends State<AnimatedCategorySelector>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  final categories = ['Food', 'Travel', 'Shopping', 'Bills'];

  @override
  void initState() {
    controller =
    AnimationController(vsync: this, duration: Duration(milliseconds: 400))
      ..forward();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: CurvedAnimation(parent: controller, curve: Curves.easeOutBack),
      child: Wrap(
        spacing: 12,
        children: categories.map((e) {
          return ChoiceChip(
            label: Text(e),
            selected: false,
            onSelected: (_) => widget.onSelect(e),
          );
        }).toList(),
      ),
    );
  }
}
