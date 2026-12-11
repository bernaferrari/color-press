import 'package:material_ui/material_ui.dart';

class const ExpandedSection({super.key, final bool? expand = false, final Widget? child}) extends StatefulWidget {
  @override
  _ExpandedSectionState createState() => _ExpandedSectionState();
}

class _ExpandedSectionState() extends State<ExpandedSection> with SingleTickerProviderStateMixin {
  late AnimationController expandController;
  late Animation<double> animation;

  @override
  void initState() {
    super.initState();
    prepareAnimations();
  }

  ///Setting up the animation
  void prepareAnimations() {
    expandController = AnimationController(vsync: this, duration: const Duration(milliseconds: 250));
    final Animation<double> curve = CurvedAnimation(parent: expandController, curve: Curves.easeInOut);
    animation = Tween<double>(begin: 0.0, end: 1.0).animate(curve)
      ..addListener(() {
        setState(() {});
      });

    if (widget.expand!) {
      expandController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(ExpandedSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.expand!) {
      expandController.forward();
    } else {
      expandController.reverse();
    }
  }

  @override
  void dispose() {
    super.dispose();
    expandController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizeTransition(alignment: Alignment.bottomCenter, sizeFactor: animation, child: widget.child);
  }
}
