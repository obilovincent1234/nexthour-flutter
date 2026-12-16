import 'package:flutter/material.dart';
import 'package:nexthour/common/route_paths.dart';

Future<void> showEbookPurchaseSuccessDialog(BuildContext context) {
  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (dialogCtx) {
      void confirm() {
        Navigator.of(dialogCtx).pop();
        if (Navigator.of(context)
            .canPop()) {
          Navigator.of(context).popUntil((route) {
            return route.settings.name == RoutePaths.ebookDetail ||
                route.isFirst;
          });
        }
      }

      // Block the mobile back button entirely — only OK can dismiss.
      return PopScope(
        canPop: false,
        onPopInvoked: (_) {},
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28.0),
          child: _SuccessCard(onOk: confirm),
        ),
      );
    },
  );
}

class _SuccessCard extends StatefulWidget {
  final VoidCallback onOk;
  const _SuccessCard({required this.onOk});

  @override
  State<_SuccessCard> createState() => _SuccessCardState();
}

class _SuccessCardState extends State<_SuccessCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 24.0,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(24.0, 28.0, 24.0, 20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScaleTransition(
            scale: _scale,
            child: Container(
              width: 88.0,
              height: 88.0,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.green.shade400,
                    Colors.green.shade700,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withValues(alpha: 0.35),
                    blurRadius: 18.0,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(Icons.check_rounded,
                  color: Colors.white, size: 56.0),
            ),
          ),
          const SizedBox(height: 18.0),
          Text(
            "Purchase Successful",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 19.0,
              fontWeight: FontWeight.w800,
              color: theme.textTheme.titleLarge?.color,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            "Your ebook has been added to your library.\n"
            "Tap OK to start reading.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.4,
              color: theme.hintColor,
            ),
          ),
          const SizedBox(height: 24.0),
          SizedBox(
            width: double.infinity,
            height: 46.0,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                elevation: 0,
              ),
              onPressed: widget.onOk,
              child: const Text(
                "OK",
                style: TextStyle(
                  fontSize: 15.0,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
