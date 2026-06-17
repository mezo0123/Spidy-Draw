import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../theme/app_colors.dart';
import '../widgets/ui_components.dart';
import 'dashboard_screen.dart';

class ConnectionScreen extends StatefulWidget {
  const ConnectionScreen({super.key});

  @override
  State<ConnectionScreen> createState() => _ConnectionScreenState();
}

class _ConnectionScreenState extends State<ConnectionScreen> {
  final TextEditingController _serverController = TextEditingController();
  final TextEditingController _robotController = TextEditingController(text: "http://192.168.4.1");
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSavedIps();
  }

  Future<void> _loadSavedIps() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _serverController.text = prefs.getString('saved_server_ip') ?? "";
      _robotController.text = prefs.getString('saved_robot_ip') ?? "http://192.168.4.1";
    });
  }

  Future<void> _handleConnect() async {
    if (_serverController.text.trim().isEmpty || _robotController.text.trim().isEmpty) {
      _showSnack(AppState.instance.tr('ipReq'), isError: true);
      return;
    }

    setState(() => _isLoading = true);
    HapticFeedback.lightImpact();

    try {
      // عمل فحص Ping سريع على سيرفر البايثون للتأكد من ربط الشبكة
      final response = await http.get(Uri.parse('http://${_serverController.text.trim()}:8080/api/preview')).timeout(const Duration(seconds: 4));
      
      if (response.statusCode == 200 || response.statusCode == 404) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('saved_server_ip', _serverController.text.trim());
        await prefs.setString('saved_robot_ip', _robotController.text.trim());

        AppState.instance.setNetworkSettings(_serverController.text.trim(), _robotController.text.trim());

        HapticFeedback.heavyImpact();
        if (mounted) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => SpidyDashboardScreen(serverIp: _serverController.text.trim())));
        }
      } else {
        _showSnack(AppState.instance.tr('connFail'), isError: true);
      }
    } catch (e) {
      _showSnack(AppState.instance.tr('connFail'), isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
      backgroundColor: isError ? AppColors.secondary : AppColors.primary,
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: UiComponents.buildCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.precision_manufacturing, size: 64, color: AppColors.primary),
                const SizedBox(height: 16),
                Text(AppState.instance.tr('appName'), style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textMain, fontFamily: 'Orbitron'), textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(AppState.instance.tr('portal'), style: TextStyle(fontSize: 14, color: AppColors.textMuted), textAlign: TextAlign.center),
                const SizedBox(height: 24),
                
                UiComponents.buildInput(AppState.instance.tr('ip'), _serverController.text, (v) => _serverController.text = v),
                const SizedBox(height: 16),
                
                UiComponents.buildInput(AppState.instance.tr('robotIpLabel'), _robotController.text, (v) => _robotController.text = v),
                const SizedBox(height: 24),
                
                UiComponents.buildSolidBtn(AppState.instance.tr('connect'), _handleConnect, isFullWidth: true, isLoading: _isLoading),
              ],
            ),
          ),
        ),
      ),
    );
  }
}