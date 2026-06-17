import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../theme/app_colors.dart';
import '../widgets/ui_components.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  List<Map<String, dynamic>> _projects = [];

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> saved = prefs.getStringList('saved_projects') ?? [];
    setState(() {
      _projects = saved.map((e) => jsonDecode(e) as Map<String, dynamic>).toList().reversed.toList();
    });
  }

  Future<void> _deleteProject(String id) async {
    HapticFeedback.mediumImpact();
    final prefs = await SharedPreferences.getInstance();
    _projects.removeWhere((p) => p['id'] == id);
    List<String> updated = _projects.map((e) => jsonEncode(e)).toList();
    await prefs.setStringList('saved_projects', updated.reversed.toList());
    setState(() {});
  }

  void _editProjectNameOuter(int index) {
    TextEditingController ctrl = TextEditingController(text: _projects[index]['name']);
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        title: Text(AppState.instance.tr('editName'), style: TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: ctrl,
          style: TextStyle(color: AppColors.textMain),
          decoration: InputDecoration(filled: true, fillColor: AppColors.inputBg, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c), 
            child: Text(AppState.instance.tr('cancel'), style: TextStyle(color: AppColors.textMuted))
          ),
          TextButton(
            onPressed: () async {
              if (ctrl.text.trim().isNotEmpty) {
                setState(() => _projects[index]['name'] = ctrl.text.trim());
                final prefs = await SharedPreferences.getInstance();
                List<String> updated = _projects.map((e) => jsonEncode(e)).toList();
                await prefs.setStringList('saved_projects', updated.reversed.toList());
              }
              if (mounted) Navigator.pop(c);
            }, 
            child: Text(AppState.instance.tr('save'), style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold))
          ),
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: Colors.transparent, elevation: 0,
            title: Text(AppState.instance.tr('projects'), style: TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold)),
            leading: IconButton(icon: Icon(Icons.arrow_back_ios, color: AppColors.textMain), onPressed: () => Navigator.pop(context)),
            actions: [
              IconButton(icon: Icon(Icons.language, color: AppColors.textMuted), onPressed: () => AppState.instance.toggleLanguage()),
              IconButton(icon: Icon(AppState.instance.isDarkMode ? Icons.light_mode : Icons.dark_mode, color: AppColors.textMuted), onPressed: () => AppState.instance.toggleTheme()),
              const SizedBox(width: 8),
            ],
          ),
          body: _projects.isEmpty 
            ? Center(child: Text(AppState.instance.tr('noProjects'), style: TextStyle(color: AppColors.textMuted, fontSize: 18)))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _projects.length,
                itemBuilder: (context, index) {
                  final proj = _projects[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.heavyImpact();
                        Navigator.pop(context, proj); // إرجاع لقطة المشروع بالكامل
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: UiComponents.buildCard(
                        child: Row(
                          children: [
                            Icon(Icons.precision_manufacturing, color: AppColors.primary, size: 40),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(proj['name'], style: TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold, fontSize: 16)),
                                  const SizedBox(height: 4),
                                  Text("الأوامر: ${proj['stats']?['total_commands'] ?? 'N/A'}", style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.grey), 
                              onPressed: () => _editProjectNameOuter(index), 
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Color(0xFFF43F5E)), 
                              onPressed: () => _deleteProject(proj['id']),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
        );
      }
    );
  }
}