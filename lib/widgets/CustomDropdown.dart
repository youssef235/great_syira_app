import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomDropdownFormField<T> extends StatelessWidget {
  final List<DropdownMenuItem<T>> items;
  final T? value;
  final void Function(T?) onChanged;
  final String? Function(T?)? validator;
  final String label;
  final IconData? prefixIcon;
  final Color? fillColor;
  final double borderRadius;

  const CustomDropdownFormField({
    Key? key,
    required this.items,
    required this.value,
    required this.onChanged,
    required this.label,
    this.validator,
    this.prefixIcon,
    this.fillColor,
    this.borderRadius = 12,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return DropdownButtonFormField<T>(
      value: value,
      items: items,
      onChanged: onChanged,
      validator: validator,
      dropdownColor: Colors.white,
      alignment: AlignmentDirectional.centerStart,
      icon: const Icon(Icons.keyboard_arrow_down),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.rubik(
      color: const Color(0xFF475569),
      fontSize: 14,
      fontWeight: FontWeight.w500,
    ),
        prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: const Color(0xFF475569)) : null,
        filled: true,
        fillColor: fillColor ?? Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
        ),
        floatingLabelStyle: GoogleFonts.rubik(
          color: const Color(0xFF3B82F6),
          fontWeight: FontWeight.w500,
        ),
      ),
      style: GoogleFonts.rubik(
        fontSize: 16,
        color: const Color(0xFF1E293B),
      ),
      menuMaxHeight: 300,
      borderRadius: BorderRadius.circular(borderRadius),
    );
  }
}
