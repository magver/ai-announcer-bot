import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Settings screen for app configuration
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isDarkMode = false;
  bool _notificationsEnabled = true;
  double _fontSize = 16.0;
  int _autoRefreshInterval = 30; // minutes

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('dark_mode') ?? false;
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _fontSize = prefs.getDouble('font_size') ?? 16.0;
      _autoRefreshInterval = prefs.getInt('auto_refresh_interval') ?? 30;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', _isDarkMode);
    await prefs.setBool('notifications_enabled', _notificationsEnabled);
    await prefs.setDouble('font_size', _fontSize);
    await prefs.setInt('auto_refresh_interval', _autoRefreshInterval);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
      ),
      body: ListView(
        children: [
          // Theme Section
          _buildSectionHeader('Оформление'),
          SwitchListTile(
            title: const Text('Тёмная тема'),
            subtitle: const Text('Использовать тёмное оформление'),
            value: _isDarkMode,
            onChanged: (value) {
              setState(() {
                _isDarkMode = value;
              });
              _saveSettings();
              _showThemeRestartDialog();
            },
            secondary: Icon(
              _isDarkMode ? Icons.dark_mode : Icons.light_mode,
            ),
          ),

          const Divider(),

          // Notifications Section
          _buildSectionHeader('Уведомления'),
          SwitchListTile(
            title: const Text('Push-уведомления'),
            subtitle: const Text('Получать уведомления о новых новостях'),
            value: _notificationsEnabled,
            onChanged: (value) {
              setState(() {
                _notificationsEnabled = value;
              });
              _saveSettings();
            },
            secondary: const Icon(Icons.notifications),
          ),

          ListTile(
            title: const Text('Интервал автообновления'),
            subtitle: Text('$_autoRefreshInterval мин'),
            leading: const Icon(Icons.refresh),
            onTap: () => _showAutoRefreshDialog(),
          ),

          const Divider(),

          // Display Section
          _buildSectionHeader('Отображение'),
          ListTile(
            title: const Text('Размер шрифта'),
            subtitle: Text('${_fontSize.toInt()} px'),
            leading: const Icon(Icons.text_fields),
            onTap: () => _showFontSizeDialog(),
          ),

          const Divider(),

          // About Section
          _buildSectionHeader('О приложении'),
          ListTile(
            title: const Text('Версия'),
            subtitle: const Text('1.0.0'),
            leading: const Icon(Icons.info_outline),
          ),
          ListTile(
            title: const Text('Источник новостей'),
            subtitle: const Text('gomel.media'),
            leading: const Icon(Icons.language),
            onTap: () {
              // Open website
            },
          ),
          ListTile(
            title: const Text('Очистить кэш'),
            leading: const Icon(Icons.delete_outline),
            onTap: () => _showClearCacheDialog(),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  void _showThemeRestartDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Требуется перезапуск'),
        content: const Text('Для применения темы необходимо перезапустить приложение'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showAutoRefreshDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Интервал автообновления'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Отключено'),
              onTap: () {
                setState(() => _autoRefreshInterval = 0);
                _saveSettings();
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('15 минут'),
              onTap: () {
                setState(() => _autoRefreshInterval = 15);
                _saveSettings();
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('30 минут'),
              onTap: () {
                setState(() => _autoRefreshInterval = 30);
                _saveSettings();
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('1 час'),
              onTap: () {
                setState(() => _autoRefreshInterval = 60);
                _saveSettings();
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showFontSizeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Размер шрифта'),
        content: Slider(
          value: _fontSize,
          min: 12,
          max: 24,
          divisions: 6,
          label: '${_fontSize.toInt()} px',
          onChanged: (value) {
            setState(() => _fontSize = value);
          },
          onChangeEnd: (value) => _saveSettings(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Готово'),
          ),
        ],
      ),
    );
  }

  void _showClearCacheDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Очистить кэш'),
        content: const Text('Это удалит все сохранённые новости. Продолжить?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              // Clear cache logic here
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Кэш очищен')),
              );
            },
            child: const Text('Очистить', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
