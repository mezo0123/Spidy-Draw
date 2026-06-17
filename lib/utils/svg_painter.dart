import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/app_colors.dart';

class SvgPathPainter extends CustomPainter {
  final List<dynamic> svgPaths; 
  final Map<String, dynamic>? bounds;
  SvgPathPainter(this.svgPaths, this.bounds);

  double _parse(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    if (val is String) return double.tryParse(val) ?? 0.0;
    return 0.0;
  }

  @override
  void paint(Canvas canvas, Size size) {
    double minX = _parse(bounds?['minX']);
    double maxX = _parse(bounds?['maxX'] ?? 100);
    double minY = _parse(bounds?['minY']);
    double maxY = _parse(bounds?['maxY'] ?? 100);
    
    double w = math.max(maxX - minX, 1.0);
    double h = math.max(maxY - minY, 1.0);
    double pad = 20.0;
    
    double scale = math.min((size.width - 2 * pad) / w, (size.height - 2 * pad) / h);
    double getX(double x) => pad + (x - minX) * scale;
    double getY(double y) => size.height - (pad + (y - minY) * scale); 

    final paint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 1.8 
      ..style = PaintingStyle.stroke;

    for (int pIdx = 0; pIdx < svgPaths.length; pIdx++) {
      var p = svgPaths[pIdx];
      String dStr = p['d'] ?? '';
      Iterable<Match> matches = RegExp(r'-?\d+(?:\.\d+)?(?:[eE][-+]?\d+)?').allMatches(dStr);
      List<double> nums = matches.map((m) => double.parse(m.group(0)!)).toList();
      
      List<Offset> pts = [];
      for (int i = 0; i < nums.length - 1; i += 2) {
        pts.add(Offset(getX(nums[i]), getY(nums[i+1])));
      }

      if (pts.isEmpty) continue;
      Path drawPath = Path()..moveTo(pts[0].dx, pts[0].dy);
      for (int i = 1; i < pts.length; i++) drawPath.lineTo(pts[i].dx, pts[i].dy);
      if (p['closed'] == true) drawPath.close();

      canvas.drawPath(drawPath, paint);
      canvas.drawCircle(pts.first, 3.2, Paint()..color = AppColors.startPoint); 
      canvas.drawCircle(pts.last, 3.2, Paint()..color = AppColors.endPoint); 
    }
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}