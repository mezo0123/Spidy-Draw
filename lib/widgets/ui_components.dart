import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class UiComponents {
  static Widget buildCard({required Widget child}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg, 
        borderRadius: BorderRadius.circular(12), 
        boxShadow: AppState.instance.isDarkMode ? [] : [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: child,
    );
  }

  // تحويل جميع السلايدرز لحقول إدخال يدوية
  static Widget buildInput(String label, String initial, Function(String) onChanged, {bool isNumber = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
        const SizedBox(height: 6),
        SizedBox(
          height: 42,
          child: TextFormField(
            initialValue: initial, onChanged: onChanged, textAlign: TextAlign.center, textDirection: TextDirection.ltr,
            keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
            style: TextStyle(color: AppColors.textMain, fontSize: 14, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              filled: true, fillColor: AppColors.inputBg,
              contentPadding: const EdgeInsets.symmetric(horizontal: 10),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.cardBg)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.primary)),
            ),
          ),
        ),
      ],
    );
  }

  static Widget buildSolidBtn(String text, VoidCallback onTap, {bool isFullWidth = false, bool isLoading = false}) {
    Widget btn = InkWell(
      onTap: isLoading ? null : onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: isFullWidth ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
        child: Center(
          child: isLoading 
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        ),
      ),
    );
    return isFullWidth ? btn : Flexible(child: btn);
  }

  static Widget buildOutlinedBtn(String text, VoidCallback onTap) {
    return Flexible(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(border: Border.all(color: AppColors.primary, width: 1.5), borderRadius: BorderRadius.circular(10)),
          child: Center(child: Text(text, style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 14), textAlign: TextAlign.center)),
        ),
      ),
    );
  }

  static Widget buildStatGridCard(String title, String val, IconData icon) {
    return Container(
      decoration: BoxDecoration(color: AppColors.inputBg, borderRadius: BorderRadius.circular(10)),
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: AppColors.textMuted),
          const SizedBox(height: 6),
          Text(val, style: TextStyle(color: AppColors.textMain, fontSize: 16, fontWeight: FontWeight.w900), overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text(title, style: TextStyle(color: AppColors.textMuted, fontSize: 11), overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  // أنيميشن الروبوت الخاص بالتحميل
  static Widget buildRobotLoader(BuildContext context, String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: const Duration(seconds: 2),
            builder: (context, value, child) {
              return ShaderMask(
                shaderCallback: (rect) {
                  return LinearGradient(
                    begin: Alignment.bottomCenter, end: Alignment.topCenter,
                    colors: [AppColors.primary, AppColors.textMuted.withValues(alpha: 0.3)],
                    stops: [value, value],
                  ).createShader(rect);
                },
                child: const Icon(Icons.precision_manufacturing, size: 80, color: Colors.white),
              );
            },
            onEnd: () {},
          ),
          const SizedBox(height: 16),
          Text(msg, style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }
}