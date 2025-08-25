import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final bool obscureText;
  final String? Function(String?)? validator;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final TextStyle? textStyle;
  final double borderRadius;
  final Color? fillColor;
  final Widget? suffixIcon;
  final EdgeInsetsGeometry? padding;
  final String? errorText;
  final VoidCallback? onSuffixIconPressed;

  const CustomTextField({
    Key? key,
    required this.controller,
    required this.label,
    this.obscureText = false,
    this.validator,
    this.prefixIcon,
    this.keyboardType,
    this.textStyle,
    this.borderRadius = 16.0,
    this.fillColor,
    this.suffixIcon,
    this.padding,
    this.errorText,
    this.onSuffixIconPressed,
  }) : super(key: key);

  @override
  _CustomTextFieldState createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);
    if (widget.errorText != null) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant CustomTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorText != null && oldWidget.errorText == null) {
      _controller.forward();
    } else if (widget.errorText == null && oldWidget.errorText != null) {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Column(
      crossAxisAlignment: isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Padding(
          padding: widget.padding ?? const EdgeInsets.only(bottom: 8.0),
          child: TextFormField(
            controller: widget.controller,
            obscureText: widget.obscureText,
            validator: widget.validator,
            keyboardType: widget.keyboardType,
            textAlign: isArabic ? TextAlign.end : TextAlign.start,
            style: widget.textStyle ??
                GoogleFonts.rubik(
                  fontSize: 16,
                  color: const Color(0xFF1E293B),
                ),
            decoration: InputDecoration(
              labelText: widget.label,
              labelStyle: GoogleFonts.rubik(
                color: const Color(0xFF64748B),
                fontSize: 14,
              ),
              floatingLabelStyle: GoogleFonts.rubik(
                color: const Color(0xFF322C4E),
                fontWeight: FontWeight.w500,
              ),
              prefixIcon: widget.prefixIcon != null
                  ? Icon(widget.prefixIcon, color: const Color(0xFF322C4E))
                  : null,
              suffixIcon: widget.suffixIcon != null
                  ? IconButton(
                icon: widget.suffixIcon!,
                onPressed: widget.onSuffixIconPressed,
              )
                  : null,
              filled: true,
              fillColor: widget.fillColor ?? const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                borderSide: const BorderSide(
                  color: Color(0xFF3B82F6),
                  width: 2,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                borderSide: BorderSide(
                  color: Colors.grey.shade300,
                  width: 1,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                borderSide: const BorderSide(
                  color: Colors.redAccent,
                  width: 1,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                borderSide: const BorderSide(
                  color: Colors.redAccent,
                  width: 2,
                ),
              ),
            ),
          ),
        ),
        FadeTransition(
          opacity: _fadeAnimation,
          child: widget.errorText != null
              ? Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Text(
              widget.errorText!,
              style: GoogleFonts.rubik(
                color: Colors.redAccent,
                fontSize: 12,
              ),
            ),
          )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}