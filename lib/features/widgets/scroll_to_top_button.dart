import 'package:material_ui/material_ui.dart';

class ScrollToTopButton extends StatefulWidget {
  final ScrollController scrollController;

  const ScrollToTopButton({super.key, required this.scrollController});

  @override
  State<ScrollToTopButton> createState() => _ScrollToTopButtonState();
}

class _ScrollToTopButtonState extends State<ScrollToTopButton> {
  bool _isVisible = false;

  @override
  void initState() {
    widget.scrollController.addListener(_checkScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _checkScroll();
      }
    });
    super.initState();
  }

  void _checkScroll() {
    bool shouldShow =
        widget.scrollController.hasClients &&
        widget.scrollController.position.maxScrollExtent > 0;
    if (shouldShow != _isVisible) {
      setState(() {
        _isVisible = shouldShow;
      });
    }
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_checkScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) return const SizedBox.shrink();
    return FloatingActionButton(
      onPressed: () {
        if (!widget.scrollController.hasClients) return;
        widget.scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      },
      backgroundColor: Colors.green,
      foregroundColor: Colors.white,
      child: const Icon(Icons.arrow_upward),
    );
  }
}
