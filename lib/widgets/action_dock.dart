import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../services/haptics.dart';

/// The bottom dock: Hint (left), PHUTAS (centre) and Rewind (right).
/// In two-player mode Hint and Rewind are hidden and PHUTAS stays centred.
class ActionDock extends StatelessWidget {
  const ActionDock({
    super.key,
    required this.phutasReady,
    required this.onPhutas,
    this.showAssist = false,
    this.hintBadge = '1-2 ads',
    this.rewindBadge = '3 ads',
    this.onHint,
    this.onRewind,
  });

  final bool phutasReady;
  final VoidCallback onPhutas;

  /// Whether Hint / Rewind are shown (vs-AI only).
  final bool showAssist;
  final String hintBadge;
  final String rewindBadge;
  final VoidCallback? onHint;
  final VoidCallback? onRewind;

  @override
  Widget build(BuildContext context) {
    final tk = context.tokens;
    final phutas = DockPill(
      label: 'PHUTAS',
      icon: Icons.bolt_rounded,
      enabled: phutasReady,
      primary: true,
      onTap: onPhutas,
      semanticsLabel: phutasReady
          ? 'Phutas: warn that you threaten a line'
          : 'Phutas unavailable',
    );
    if (!showAssist) {
      return Center(child: SizedBox(width: 220, child: phutas));
    }
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: DockPill(
            label: 'Hint',
            icon: Icons.lightbulb_outline_rounded,
            badge: hintBadge,
            enabled: onHint != null,
            onTap: onHint ?? () {},
          ),
        ),
        SizedBox(width: tk.space1),
        Expanded(flex: 5, child: phutas),
        SizedBox(width: tk.space1),
        Expanded(
          flex: 3,
          child: DockPill(
            label: 'Rewind',
            icon: Icons.replay_rounded,
            badge: rewindBadge,
            enabled: onRewind != null,
            onTap: onRewind ?? () {},
          ),
        ),
      ],
    );
  }
}

/// Rounded pill button with a physical press-down scale and light haptics.
class DockPill extends StatefulWidget {
  const DockPill({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.badge,
    this.enabled = true,
    this.primary = false,
    this.semanticsLabel,
  });

  final String label;
  final IconData icon;
  final String? badge;
  final bool enabled;
  final bool primary;
  final VoidCallback onTap;
  final String? semanticsLabel;

  @override
  State<DockPill> createState() => _DockPillState();
}

class _DockPillState extends State<DockPill> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final tk = context.tokens;
    final on = widget.enabled;
    final fg = widget.primary && on ? tk.ink : tk.textPrimary;
    return Semantics(
      button: true,
      enabled: on,
      label: widget.semanticsLabel ?? widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: on ? (_) => setState(() => _down = true) : null,
        onTapCancel: on ? () => setState(() => _down = false) : null,
        onTapUp: on
            ? (_) {
                setState(() => _down = false);
                Haptics.light();
                widget.onTap();
              }
            : null,
        child: AnimatedScale(
          scale: _down ? 0.96 : 1,
          duration: tk.fast,
          curve: tk.emphasized,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(tk.radiusL),
              color: widget.primary && on ? tk.lime : tk.bgMid,
              border: Border.all(color: widget.primary && on ? tk.lime : tk.glassBorder),
            ),
            child: widget.primary ? _row(tk, on, fg) : _stack(tk, on, fg),
          ),
        ),
      ),
    );
  }

  Widget _row(NawTinTokens tk, bool on, Color fg) {
    final dim = tk.textMuted.withValues(alpha: 0.5);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(widget.icon, size: 22, color: on ? fg : dim),
        const SizedBox(width: 8),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              widget.label,
              maxLines: 1,
              style: tk.heading(NawTinTokens.scaleS, color: on ? fg : dim),
            ),
          ),
        ),
      ],
    );
  }

  /// Narrow assist pills stack icon, label and ad cost so nothing is squeezed.
  Widget _stack(NawTinTokens tk, bool on, Color fg) {
    final dim = tk.textMuted.withValues(alpha: 0.5);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(widget.icon, size: 20, color: on ? fg : dim),
        const SizedBox(height: 2),
        Text(
          widget.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: tk.heading(NawTinTokens.scaleXS + 1, color: on ? fg : dim),
        ),
        if (widget.badge != null)
          Text(
            widget.badge!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tk.body(NawTinTokens.scaleXS - 2, color: on ? tk.textMuted : dim),
          ),
      ],
    );
  }
}
