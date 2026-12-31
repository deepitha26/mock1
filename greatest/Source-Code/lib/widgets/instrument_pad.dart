import 'package:material_ui/material_ui.dart';

import '../core/color_utils.dart';
import '../core/constants.dart';
import '../models/instrument.dart';

class InstrumentPad extends StatefulWidget {
  const InstrumentPad({
    super.key,
    required this.note,
    required this.onTap,
    this.highlighted = false,
  });

  final InstrumentNote note;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  State<InstrumentPad> createState() => _InstrumentPadState();
}

class _InstrumentPadState extends State<InstrumentPad> {
  bool _pressed = false;

  void _trigger() {
    setState(() => _pressed = true);
    widget.onTap();
    Future.delayed(const Duration(milliseconds: 160), () {
      if (mounted) setState(() => _pressed = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final base = colorFromHex(widget.note.colorHex);
    final active = _pressed || widget.highlighted;

    return AnimatedScale(
      scale: active ? 0.94 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutBack,
      child: Material(
        color: active ? base : base.withValues(alpha: 0.85),
        elevation: active ? 1 : 4,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: _trigger,
          child: Container(
            constraints: const BoxConstraints(
              minWidth: AppConstants.minPadSize,
              minHeight: AppConstants.minPadSize + 24,
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: active ? Colors.white : Colors.white.withValues(alpha: 0.35),
                width: active ? 3 : 2,
              ),
            ),
            child: Text(
              widget.note.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
