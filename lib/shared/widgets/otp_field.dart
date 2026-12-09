import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Kotak OTP terpisah untuk tiap digit. Ketukan di mana pun akan
/// memfokuskan input tersembunyi, jadi tempel kode 6 digit juga bekerja.
class OtpField extends StatefulWidget {
  const OtpField({
    super.key,
    this.length = 6,
    this.enabled = true,
    this.autofocus = true,
    this.onChanged,
    this.onCompleted,
  });

  final int length;
  final bool enabled;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;

  @override
  State<OtpField> createState() => _OtpFieldState();
}

class _OtpFieldState extends State<OtpField> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode();
    _controller.addListener(_handleChange);
    _focusNode.addListener(_rebuild);
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusNode.requestFocus();
      });
    }
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _handleChange() {
    if (!mounted) return;
    setState(() {});
    final text = _controller.text;
    widget.onChanged?.call(text);
    if (text.length == widget.length) {
      widget.onCompleted?.call(text);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = _controller.text;
    final activeIndex = text.length >= widget.length
        ? widget.length - 1
        : text.length;
    final focused = _focusNode.hasFocus;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.enabled ? () => _focusNode.requestFocus() : null,
      child: Stack(
        children: [
          Row(
            children: [
              for (var index = 0; index < widget.length; index++) ...[
                if (index > 0)
                  SizedBox(width: widget.length > 6 ? 6 : 8),
                Expanded(
                  child: Container(
                    key: ValueKey('otp-box-$index'),
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: index < text.length
                          ? scheme.primaryContainer.withValues(alpha: 0.55)
                          : scheme.surfaceContainerHigh.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: focused && index == activeIndex
                            ? scheme.primary
                            : scheme.outlineVariant,
                        width: focused && index == activeIndex ? 1.8 : 1.2,
                      ),
                    ),
                    child: Text(
                      index < text.length ? text[index] : '',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          Positioned.fill(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              enabled: widget.enabled,
              keyboardType: TextInputType.number,
              showCursor: false,
              enableInteractiveSelection: false,
              autofillHints: const [AutofillHints.oneTimeCode],
              style: const TextStyle(color: Colors.transparent, fontSize: 1),
              cursorColor: Colors.transparent,
              decoration: const InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                counterText: '',
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(widget.length),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
