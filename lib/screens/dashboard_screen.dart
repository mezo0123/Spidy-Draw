import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart'; 
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:io'; 
import '../theme/app_colors.dart';
import '../widgets/ui_components.dart';
import '../utils/svg_painter.dart';
import 'connection_screen.dart';
import 'projects_screen.dart';

class SpidyDashboardScreen extends StatefulWidget {
  final String serverIp; 
  const SpidyDashboardScreen({super.key, required this.serverIp});

  @override
  State<SpidyDashboardScreen> createState() => _SpidyDashboardScreenState();
}

class _SpidyDashboardScreenState extends State<SpidyDashboardScreen> {
  int _currentIndex = 0; 
  PlatformFile? _pickedFile;
  
  // تم تعيين اسم افتراضي محايد
  String _projectName = "مشروع جديد"; 

  // متغيرات المعالجة والإدخال الرقمي المباشر
  String _preset = "افتراضي"; 
  String _threshold = "127";
  String _simplify = "0.8";
  String _minlen = "1.0";
  String _minarea = "8";
  String _ww = "210";
  String _wh = "297";
  String _pw = "512";
  bool _invert = true;
  
  String _margin = "5";
  String _maxcmd = "8000";

  bool _isProcessing = false;
  String _loadingMessage = "";
  
  Map<String, dynamic>? _processStats;
  Map<String, dynamic>? _bounds;
  List<dynamic>? _svgPaths;
  Map<String, dynamic>? _gcodeStats;
  List<String> _gcodeLines = [];

  String get _pythonApi => "http://${widget.serverIp.trim()}:8080/api";

  void _showSnack(String msg, {bool isError = false, bool isSuccess = false}) {
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
      backgroundColor: isError ? AppColors.secondary : (isSuccess ? const Color(0xFF10B981) : AppColors.primary),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      margin: const EdgeInsets.only(bottom: 70, left: 16, right: 16),
    ));
  }

  // دالة الاسترجاع الشامل والفتح المباشر في صفحة المعاينة
  void _loadFullProjectSnapshot(Map<String, dynamic> proj) {
    setState(() {
      _projectName = proj['name'];
      if (proj['settings'] != null) {
        _preset = proj['settings']['preset'] ?? "افتراضي";
        _threshold = proj['settings']['threshold'] ?? "127";
        _simplify = proj['settings']['simplify'] ?? "0.8";
        _minlen = proj['settings']['minlen'] ?? "1.0";
        _minarea = proj['settings']['minarea'] ?? "8";
        _ww = proj['settings']['ww'] ?? "210";
        _wh = proj['settings']['wh'] ?? "297";
        _pw = proj['settings']['pw'] ?? "512";
        _invert = proj['settings']['invert'] ?? true;
        _margin = proj['settings']['margin'] ?? "5";
        _maxcmd = proj['settings']['maxcmd'] ?? "8000";
      }
      _svgPaths = proj['svg_paths'];
      _bounds = proj['bounds'];
      _processStats = proj['process_stats'];
      _gcodeLines = List<String>.from(proj['gcode'] ?? []);
      _gcodeStats = proj['stats'];
      
      _currentIndex = 1; // الفتح المباشر على صفحة المعاينة
    });
    _showSnack("تمت استعادة لقطة المشروع بالكامل في تبويب المعاينة", isSuccess: true);
  }

  Future<void> _pickImage() async {
    HapticFeedback.selectionClick();
    FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['png', 'jpg', 'jpeg', 'svg']);
    if (result != null && result.files.single.path != null) {
      setState(() {
        _pickedFile = result.files.single;
        _projectName = "مشروع جديد - ${_pickedFile!.name}";
      });
    }
  }

  Future<void> processImage() async {
    if (_pickedFile == null || _pickedFile!.path == null) return _showSnack(AppState.instance.tr('imgReq'), isError: true);
    setState(() { _isProcessing = true; _loadingMessage = AppState.instance.tr('laser'); });
    HapticFeedback.lightImpact();
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$_pythonApi/process-image'));
      request.files.add(await http.MultipartFile.fromPath('image', _pickedFile!.path!));
      request.fields['preset'] = _preset == "افتراضي" ? "" : _preset; 
      request.fields['threshold_value'] = _threshold;
      request.fields['simplify_tolerance'] = _simplify;
      request.fields['min_path_length'] = _minlen;
      request.fields['min_area_px'] = _minarea;
      request.fields['workspace_width_mm'] = _ww;
      request.fields['workspace_height_mm'] = _wh;
      request.fields['processing_width_px'] = _pw;
      request.fields['invert'] = _invert.toString();

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      var data = jsonDecode(response.body);

      if (data['success'] == true) {
        setState(() { _processStats = data['data']; _bounds = data['data']['bounds']; });
        await loadPreview();
        HapticFeedback.heavyImpact();
        setState(() => _currentIndex = 1); 
      } else {
        _showSnack(data['error'], isError: true);
      }
    } catch (e) {
      _showSnack(AppState.instance.tr('connFail'), isError: true);
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> loadPreview() async {
    var response = await http.get(Uri.parse('$_pythonApi/preview'));
    var data = jsonDecode(response.body);
    if (data['success'] == true) setState(() { _svgPaths = data['data']['svg_paths']; _bounds = data['data']['bounds']; });
  }

  Future<void> validatePaths() async {
    HapticFeedback.lightImpact();
    try {
      var response = await http.get(Uri.parse('$_pythonApi/validate-paths'));
      var data = jsonDecode(response.body);
      if (data['success'] == true) {
        if (data['data']['has_issues'] ?? false) _showSnack(data['data']['issues'].join(' | '), isError: true);
        else _showSnack(AppState.instance.tr('pathsOk'), isSuccess: true);
      }
    } catch (e) { _showSnack(AppState.instance.tr('connFail'), isError: true); }
  }

  Future<void> genGcode() async {
    if (_processStats == null && _svgPaths == null) return _showSnack(AppState.instance.tr('genReq'), isError: true);
    setState(() { _isProcessing = true; _loadingMessage = AppState.instance.tr('genGcode'); });
    HapticFeedback.lightImpact();
    try {
      var response = await http.post(
        Uri.parse('$_pythonApi/generate-gcode'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"safe_margin": double.tryParse(_margin) ?? 5.0, "max_commands": int.tryParse(_maxcmd) ?? 8000, "optimize": true, "min_point_distance_mm": 0.25, "min_path_length": double.tryParse(_minlen) ?? 1.0}),
      );
      var data = jsonDecode(response.body);
      if (data['success'] == true) {
        setState(() { _gcodeLines = List<String>.from(data['data']['gcode']); _gcodeStats = data['data']['stats']; });
        HapticFeedback.heavyImpact();
        _showSnack(AppState.instance.tr('genSucc'), isSuccess: true);
      } else _showSnack(data['error'], isError: true);
    } catch (e) { _showSnack(AppState.instance.tr('connFail'), isError: true); } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _saveProjectToStorage() async {
    if (_gcodeLines.isEmpty && _svgPaths == null) return _showSnack(AppState.instance.tr('genReq'), isError: true);
    final prefs = await SharedPreferences.getInstance();
    List<String> projects = prefs.getStringList('saved_projects') ?? [];
    
    Map<String, dynamic> newProject = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'name': _projectName,
      'settings': {
        'preset': _preset, 'threshold': _threshold, 'simplify': _simplify, 'minlen': _minlen,
        'minarea': _minarea, 'ww': _ww, 'wh': _wh, 'pw': _pw, 'invert': _invert,
        'margin': _margin, 'maxcmd': _maxcmd
      },
      'svg_paths': _svgPaths,
      'bounds': _bounds,
      'process_stats': _processStats,
      'gcode': _gcodeLines,
      'stats': _gcodeStats,
      'date': DateTime.now().toString(),
    };
    
    projects.add(jsonEncode(newProject));
    await prefs.setStringList('saved_projects', projects);
    HapticFeedback.heavyImpact();
    _showSnack("تم حفظ المشروع بنجاح!", isSuccess: true);
  }

  Future<void> uploadToEsp(bool autoExecute) async {
    if (_gcodeLines.isEmpty) return _showSnack(AppState.instance.tr('upReq'), isError: true);
    // سحب عنوان الروبوت المركزي المحفوظ من شاشة التسجيل مباشرة
    String robotTargetUrl = AppState.instance.robotIp;
    
    setState(() { _isProcessing = true; _loadingMessage = "جاري الإرسال للروبوت..."; });
    HapticFeedback.lightImpact();
    try {
      var response = await http.post(
        Uri.parse('$_pythonApi/upload-to-esp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"esp_url": robotTargetUrl, "gcode": _gcodeLines, "auto_execute": autoExecute}),
      );
      var data = jsonDecode(response.body);
      if (data['success'] == true) {
         HapticFeedback.heavyImpact();
        _showSnack(data['message'] ?? 'Uploaded', isSuccess: true);
      } else _showSnack(data['error'], isError: true);
    } catch (e) { _showSnack(AppState.instance.tr('connFail'), isError: true); } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> downloadGcode() async {
    if (_gcodeLines.isEmpty) return _showSnack(AppState.instance.tr('noGcode'), isError: true);
    try {
      final dir = Directory('/storage/emulated/0/Download');
      if (!await dir.exists()) await dir.create(recursive: true);
      await File('${dir.path}/spidy_paths.gcode').writeAsString(_gcodeLines.join('\n'));
      HapticFeedback.heavyImpact();
      _showSnack(AppState.instance.tr('downSucc'), isSuccess: true);
    } catch (e) { _showSnack(AppState.instance.tr('connFail'), isError: true); }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: AppColors.bg, elevation: 0,
            bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(color: AppColors.canvasBorder, height: 1)),
            // اللوجو واسم التطبيق على اليمين فقط بدون اسم المشروع
            title: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(Icons.precision_manufacturing, color: AppColors.primary),
                const SizedBox(width: 8),
                Text("Spidy Draw", style: TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'Orbitron')),
              ],
            ),
            actions: [
              IconButton(icon: Icon(Icons.folder_special, color: AppColors.secondary), onPressed: () async {
                HapticFeedback.selectionClick();
                final selected = await Navigator.push(context, MaterialPageRoute(builder: (c) => const ProjectsScreen()));
                if (selected != null && selected is Map<String, dynamic>) {
                  _loadFullProjectSnapshot(selected);
                }
              }),
              IconButton(icon: Icon(Icons.language, color: AppColors.textMuted), onPressed: () => AppState.instance.toggleLanguage()),
              IconButton(icon: Icon(AppState.instance.isDarkMode ? Icons.light_mode : Icons.dark_mode, color: AppColors.textMuted), onPressed: () => AppState.instance.toggleTheme()),
              IconButton(icon: Icon(Icons.logout, color: AppColors.textMuted), onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const ConnectionScreen()))),
            ],
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: _isProcessing 
                  ? UiComponents.buildRobotLoader(context, _loadingMessage) 
                  : IndexedStack(index: _currentIndex, children: [_buildProcessTab(), _buildPreviewTab(), _buildGcodeTab()]),
            ),
          ),
          floatingActionButton: _currentIndex == 1 && !_isProcessing ? FloatingActionButton(
            backgroundColor: AppColors.primary,
            child: const Icon(Icons.print, color: Colors.white),
            onPressed: () {
              HapticFeedback.selectionClick();
              setState(() => _currentIndex = 2);
            },
          ) : null,
          bottomNavigationBar: BottomNavigationBar(
            backgroundColor: AppColors.cardBg,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.textMuted,
            currentIndex: _currentIndex,
            onTap: (index) {
              HapticFeedback.selectionClick();
              setState(() => _currentIndex = index);
            },
            items: [
              BottomNavigationBarItem(icon: const Icon(Icons.tune), label: AppState.instance.tr('processTab')),
              BottomNavigationBarItem(icon: const Icon(Icons.visibility), label: AppState.instance.tr('previewTab')),
              BottomNavigationBarItem(icon: const Icon(Icons.code), label: AppState.instance.tr('gcodeTab')),
            ],
          ),
        );
      }
    );
  }

  Widget _buildProcessTab() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: _pickImage,
            borderRadius: BorderRadius.circular(12),
            child: UiComponents.buildCard(
              child: Container(
                width: double.infinity, padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(border: Border.all(color: AppColors.textMuted.withValues(alpha: 0.4), style: BorderStyle.solid), borderRadius: BorderRadius.circular(10)),
                child: Row(
                  children: [
                    Icon(Icons.insert_drive_file, color: AppColors.textMuted),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_pickedFile?.name ?? AppState.instance.tr('uploadFile'), style: TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
                    Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: AppColors.inputBg, borderRadius: BorderRadius.circular(6)), child: Text(AppState.instance.tr('changeImg'), style: TextStyle(color: AppColors.primary, fontSize: 12))),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          UiComponents.buildCard(
            child: Wrap(
              spacing: 12, runSpacing: 16,
              children: [
                SizedBox(width: 140, child: UiComponents.buildInput(AppState.instance.tr('threshold'), _threshold, (v) => _threshold = v, isNumber: true)),
                SizedBox(width: 140, child: UiComponents.buildInput(AppState.instance.tr('simplify'), _simplify, (v) => _simplify = v, isNumber: true)),
                SizedBox(width: 140, child: UiComponents.buildInput(AppState.instance.tr('minLen'), _minlen, (v) => _minlen = v, isNumber: true)),
                SizedBox(width: 140, child: UiComponents.buildInput(AppState.instance.tr('minArea'), _minarea, (v) => _minarea = v, isNumber: true)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          UiComponents.buildCard(
            child: Wrap(
              spacing: 12, runSpacing: 12,
              children: [
                SizedBox(width: 100, child: UiComponents.buildInput(AppState.instance.tr('width'), _ww, (v) => _ww = v, isNumber: true)),
                SizedBox(width: 100, child: UiComponents.buildInput(AppState.instance.tr('height'), _wh, (v) => _wh = v, isNumber: true)),
                SizedBox(width: 100, child: UiComponents.buildInput(AppState.instance.tr('px'), _pw, (v) => _pw = v, isNumber: true)),
                SizedBox(
                  width: 120,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppState.instance.tr('invert'), style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                      Switch(value: _invert, activeColor: AppColors.primary, onChanged: (v) {
                        HapticFeedback.lightImpact();
                        setState(() => _invert = v);
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              UiComponents.buildOutlinedBtn(AppState.instance.tr('validate'), validatePaths),
              const SizedBox(width: 12),
              UiComponents.buildSolidBtn(AppState.instance.tr('processBtn'), processImage, isLoading: _isProcessing),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildPreviewTab() {
    return Column(
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(color: AppColors.canvasBg, border: Border.all(color: AppColors.canvasBorder, width: 1), borderRadius: BorderRadius.circular(12)),
            child: _svgPaths == null
              ? Center(child: Text(AppState.instance.tr('waitData'), style: TextStyle(color: AppColors.textMuted)))
              : ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: InteractiveViewer(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1.0,
                        child: CustomPaint(painter: SvgPathPainter(_svgPaths!, _bounds)),
                      ),
                    ),
                  ),
                ),
          ),
        ),
        if (_processStats != null) ...[
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 3, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 2.0, mainAxisSpacing: 12, crossAxisSpacing: 12,
            children: [
              UiComponents.buildStatGridCard(AppState.instance.tr('pathCount'), _processStats!['path_count'].toString(), Icons.route),
              UiComponents.buildStatGridCard(AppState.instance.tr('pointCount'), _processStats!['total_points'].toString(), Icons.scatter_plot),
              UiComponents.buildStatGridCard(AppState.instance.tr('length'), _processStats!['total_length_mm'].toString(), Icons.straighten),
              UiComponents.buildStatGridCard(AppState.instance.tr('rejected'), _processStats!['rejected_contours'].toString(), Icons.block),
              UiComponents.buildStatGridCard(AppState.instance.tr('boundsX'), "${_bounds?['minX']}→${_bounds?['maxX']}", Icons.swap_horiz),
              UiComponents.buildStatGridCard(AppState.instance.tr('boundsY'), "${_bounds?['minY']}→${_bounds?['maxY']}", Icons.swap_vert),
            ],
          )
        ]
      ],
    );
  }

  Widget _buildGcodeTab() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UiComponents.buildCard(
            child: Wrap(
              spacing: 12, runSpacing: 12,
              children: [
                SizedBox(width: 120, child: UiComponents.buildInput(AppState.instance.tr('margin'), _margin, (v) => _margin = v, isNumber: true)),
                SizedBox(width: 120, child: UiComponents.buildInput(AppState.instance.tr('maxCmd'), _maxcmd, (v) => _maxcmd = v, isNumber: true)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 12, runSpacing: 12,
            children: [
              UiComponents.buildOutlinedBtn(AppState.instance.tr('saveProject'), _saveProjectToStorage),
              UiComponents.buildOutlinedBtn(AppState.instance.tr('genGcode'), genGcode),
              UiComponents.buildOutlinedBtn(AppState.instance.tr('upEspOnly'), () => uploadToEsp(false)),
              UiComponents.buildOutlinedBtn(AppState.instance.tr('downGcode'), downloadGcode), 
              UiComponents.buildSolidBtn(AppState.instance.tr('upRun'), () => uploadToEsp(true)),
            ],
          ),
          if (_gcodeStats != null) ...[
            const SizedBox(height: 20),
            GridView.count(
              crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 3.0, mainAxisSpacing: 12, crossAxisSpacing: 12,
              children: [
                UiComponents.buildStatGridCard(AppState.instance.tr('totCmd'), _gcodeStats!['total_commands'].toString(), Icons.data_array),
                UiComponents.buildStatGridCard(AppState.instance.tr('movCmd'), _gcodeStats!['move_commands'].toString(), Icons.open_with),
                UiComponents.buildStatGridCard(AppState.instance.tr('drawCmd'), _gcodeStats!['draw_moves'].toString(), Icons.draw),
                UiComponents.buildStatGridCard(AppState.instance.tr('rapCmd'), _gcodeStats!['rapid_moves'].toString(), Icons.speed),
                UiComponents.buildStatGridCard(AppState.instance.tr('penDwn'), _gcodeStats!['pen_down_commands'].toString(), Icons.arrow_downward),
                UiComponents.buildStatGridCard(AppState.instance.tr('penUp'), _gcodeStats!['pen_up_commands'].toString(), Icons.arrow_upward),
                UiComponents.buildStatGridCard(AppState.instance.tr('time'), _gcodeStats!['estimated_time_sec'].toString(), Icons.timer),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              height: 250, padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.terminalBg, borderRadius: BorderRadius.circular(12)),
              child: SingleChildScrollView(
                child: Text(_gcodeLines.join('\n'), style: TextStyle(fontFamily: 'monospace', color: AppColors.terminalText, fontSize: 13), textDirection: TextDirection.ltr),
              ),
            )
          ]
        ],
      ),
    );
  }
}