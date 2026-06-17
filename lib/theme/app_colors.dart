import 'package:flutter/material.dart';

class AppState extends ChangeNotifier {
  static final AppState instance = AppState._();
  AppState._();

  bool isDarkMode = true;
  bool isArabic = true;
  
  // متغيرات شبكة الاتصال المركزية
  String serverIp = "";
  String robotIp = "http://192.168.4.1"; // القيمة الافتراضية للروبوت

  void toggleTheme() {
    isDarkMode = !isDarkMode;
    notifyListeners();
  }

  void toggleLanguage() {
    isArabic = !isArabic;
    notifyListeners();
  }

  void setNetworkSettings(String server, String robot) {
    serverIp = server;
    robotIp = robot;
    notifyListeners();
  }

  String tr(String key) {
    return isArabic ? _ar[key] ?? key : _en[key] ?? key;
  }

  static const Map<String, String> _ar = {
    'appName': 'Spidy Draw',
    'portal': 'بوابة الاتصال بالمنظومة',
    'ip': 'عنوان سيرفر اللاب توب (Python)',
    'ipHint': '192.168.4.2',
    'robotIpLabel': 'عنوان الروبوت (ESP Hotspot)',
    'connect': 'بدء الاتصال وحفظ الإعدادات',
    'connected': 'متصل',
    'processTab': 'المعالجة',
    'previewTab': 'المعاينة',
    'gcodeTab': 'G-Code',
    'uploadFile': 'رفع الصورة',
    'changeImg': 'تغيير',
    'preset': 'النمط (Preset)',
    'def': 'افتراضي',
    'threshold': 'عتبة الصورة',
    'simplify': 'تبسيط المسار',
    'minLen': 'أقل طول',
    'minArea': 'أقل مساحة',
    'width': 'العرض (W)',
    'height': 'الطول (H)',
    'px': 'الدقة (Px)',
    'invert': 'عكس الألوان',
    'validate': 'فحص المسارات',
    'processBtn': 'معالجة الصورة',
    'waitData': 'في انتظار البيانات...',
    'pathCount': 'عدد المسارات',
    'pointCount': 'عدد النقاط',
    'length': 'الطول الكلي',
    'rejected': 'المرفوض',
    'boundsX': 'حدود X',
    'boundsY': 'حدود Y',
    'margin': 'هامش الأمان',
    'maxCmd': 'أقصى أوامر',
    'genGcode': 'توليد الكود',
    'upEspOnly': 'رفع لـ ESP',
    'downGcode': 'تنزيل G-Code',
    'upRun': 'رفع وتشغيل الروبوت',
    'laser': 'جارِ المعالجة...',
    'ipReq': 'برجاء إدخال العناوين المطلوبة',
    'connSucc': 'تم حفظ الإعدادات والاتصال',
    'connFail': 'فشل الاتصال بالسيرفر',
    'imgReq': 'اختر صورة أولاً',
    'pathsOk': 'المسارات سليمة',
    'genSucc': 'تم توليد الكود بنجاح',
    'noGcode': 'لا يوجد كود',
    'downSucc': 'تم حفظ الملف في التحميلات',
    'genReq': 'عليك معالجة الصورة أولاً',
    'upReq': 'ولّد الكود أولاً',
    'totCmd': 'إجمالي الأوامر',
    'time': 'الوقت المقدر',
    'projects': 'مشاريعي',
    'saveProject': 'حفظ المشروع',
    'noProjects': 'لا توجد مشاريع محفوظة',
    'editName': 'تعديل اسم المشروع',
    'cancel': 'إلغاء',
    'save': 'حفظ',
    'movCmd': 'حركات الرسم',
    'drawCmd': 'أوامر التوجيه',
    'rapCmd': 'الحركة السريعة',
    'penDwn': 'القلم أسفل',
    'penUp': 'القلم أعلى',
  };

  static const Map<String, String> _en = {
    'appName': 'Spidy Draw',
    'portal': 'System Connection Gateway',
    'ip': 'Laptop Server IP (Python)',
    'ipHint': '192.168.4.2',
    'robotIpLabel': 'Robot IP (ESP Hotspot)',
    'connect': 'Connect & Save Settings',
    'connected': 'Connected',
    'processTab': 'Process',
    'previewTab': 'Preview',
    'gcodeTab': 'G-Code',
    'uploadFile': 'Upload Image',
    'changeImg': 'Change',
    'preset': 'Preset',
    'def': 'Default',
    'threshold': 'Threshold',
    'simplify': 'Simplify',
    'minLen': 'Min Path',
    'minArea': 'Min Area',
    'width': 'Width (W)',
    'height': 'Height (H)',
    'px': 'Resolution (Px)',
    'invert': 'Invert Colors',
    'validate': 'Validate Paths',
    'processBtn': 'Process Image',
    'waitData': 'Waiting for data...',
    'pathCount': 'Paths',
    'pointCount': 'Points',
    'length': 'Total Length',
    'rejected': 'Rejected',
    'boundsX': 'Bounds X',
    'boundsY': 'Bounds Y',
    'margin': 'Safe Margin',
    'maxCmd': 'Max Cmds',
    'genGcode': 'Generate Code',
    'upEspOnly': 'Upload',
    'downGcode': 'Download G-Code',
    'upRun': 'Upload & Run',
    'laser': 'Processing...',
    'ipReq': 'Please enter required IPs',
    'connSucc': 'Settings Saved & Connected',
    'connFail': 'Server Connection Failed',
    'imgReq': 'Select image first',
    'pathsOk': 'Paths Valid',
    'genSucc': 'Code Generated',
    'noGcode': 'No code',
    'downSucc': 'Saved to Downloads',
    'genReq': 'Process first',
    'upReq': 'Generate first',
    'totCmd': 'Commands',
    'time': 'Est. Time',
    'projects': 'My Projects',
    'saveProject': 'Save Project',
    'noProjects': 'No saved projects',
    'editName': 'Edit Project Name',
    'cancel': 'Cancel',
    'save': 'Save',
    'movCmd': 'Move Commands',
    'drawCmd': 'Draw Commands',
    'rapCmd': 'Rapid Moves',
    'penDwn': 'Pen Down',
    'penUp': 'Pen Up',
  };
}

class AppColors {
  static Color get bg => AppState.instance.isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
  static Color get cardBg => AppState.instance.isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFFFFFFF);
  static Color get primary => const Color(0xFF2563EB); // الملكي الفخم
  static Color get secondary => const Color(0xFFF59E0B); 
  static Color get textMain => AppState.instance.isDarkMode ? const Color(0xFFFFFFFF) : const Color(0xFF0F172A);
  static Color get textMuted => AppState.instance.isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
  static Color get canvasBg => AppState.instance.isDarkMode ? const Color(0xFF0B1120) : const Color(0xFFF1F5F9);
  static Color get canvasBorder => const Color(0xFF334155);
  static Color get startPoint => const Color(0xFF10B981);
  static Color get endPoint => const Color(0xFFF43F5E);
  static Color get inputBg => AppState.instance.isDarkMode ? const Color(0xFF020617) : const Color(0xFFE2E8F0);
  static Color get terminalBg => AppState.instance.isDarkMode ? const Color(0xFF000000) : const Color(0xFFD1D5DB);
  static Color get terminalText => AppState.instance.isDarkMode ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
}