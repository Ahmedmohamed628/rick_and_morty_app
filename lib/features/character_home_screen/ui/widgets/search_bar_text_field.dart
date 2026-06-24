import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class SearchBarTextField extends StatelessWidget {
  final ValueChanged<String>? onChanged;
  final VoidCallback? onFilterTap;
  final TextEditingController? controller;

  const SearchBarTextField({
    super.key,
    this.onChanged,
    this.onFilterTap,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme
        .of(context)
        .brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? Theme
            .of(context)
            .cardTheme
            .color : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.04),
            // in darkMode we reduce the shadow opacity to make it look better
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: Theme
            .of(context)
            .textTheme
            .bodyMedium,
        decoration: InputDecoration(
          hintText: 'Search for characters...',
          hintStyle: TextStyle(color: Theme
              .of(context)
              .hintColor, fontSize: 14),
          // search icon
          prefixIcon: Icon(Icons.search_rounded, color: Theme
              .of(context)
              .hintColor, size: 22,),

          // filtering button
          suffixIcon: Padding(
            padding: const EdgeInsets.only(right: 6.0),
            child: IconButton(
              icon: Icon(Icons.tune_rounded, color: Theme
                  .of(context)
                  .primaryColor, size: 22,),
              onPressed: onFilterTap,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.transparent, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
                color: isDarkMode ? AppColors.primaryColor : Theme
                    .of(context)
                    .primaryColor, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}
