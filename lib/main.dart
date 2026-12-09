// ignore_for_file: deprecated_member_use
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xml/xml.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DocUnlockApp());
}

class DocUnlockApp extends StatefulWidget {
  const DocUnlockApp({super.key});

  @override
  State<DocUnlockApp> createState() => _DocUnlockAppState();
}

class _DocUnlockAppState extends State<DocUnlockApp> {
  ThemeMode _themeMode = ThemeMode.system;
  Locale _locale = const Locale('ar');

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _themeMode = prefs.getBool('dark_mode') == null
          ? ThemeMode.system
          : (prefs.getBool('dark_mode')! ? ThemeMode.dark : ThemeMode.light);
      _locale = Locale(prefs.getString('locale') ?? 'ar');
    });
  }

  Future<void> _toggleTheme(bool dark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', dark);
    setState(() => _themeMode = dark ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> _toggleLanguage() async {
    final next = _locale.languageCode == 'ar' ? 'en' : 'ar';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale', next);
    setState(() => _locale = Locale(next));
  }

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF1769E0);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DocUnlock',
      locale: _locale,
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),
        cardTheme: CardThemeData(elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          filled: true,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
        cardTheme: CardThemeData(elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          filled: true,
        ),
      ),
      home: HomePage(
        isDark: _themeMode == ThemeMode.dark,
        isArabic: _locale.languageCode == 'ar',
        onThemeChanged: _toggleTheme,
        onLanguageChanged: _toggleLanguage,
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.isDark, required this.isArabic, required this.onThemeChanged, required this.onLanguageChanged});
  final bool isDark;
  final bool isArabic;
  final ValueChanged<bool> onThemeChanged;
  final VoidCallback onLanguageChanged;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _secureStorage = FlutterSecureStorage();
  final _passwordController = TextEditingController();
  PlatformFile? _document;
  PlatformFile? _passwordFile;
  List<String> _passwordEntries = [];
  String? _status;
  bool _busy = false;

  String tr(String ar, String en) => widget.isArabic ? ar : en;

  Future<void> _pickDocument() async {
    final result = await FilePicker.platform.pickFiles(withData: true, type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'ppt', 'pptx', 'xls', 'xlsx']);
    if (result == null || result.files.isEmpty) return;
    setState(() { _document = result.files.first; _status = null; });
  }

  Future<void> _pickPasswordList() async {
    final result = await FilePicker.platform.pickFiles(withData: true, type: FileType.custom,
      allowedExtensions: ['txt', 'csv', 'docx', 'xlsx', 'xls']);
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    setState(() { _passwordFile = file; _passwordEntries = []; _status = null; _busy = true; });
    try {
      final bytes = file.bytes;
      if (bytes == null) throw Exception('تعذر قراءة الملف');
      final entries = await _extractEntries(file.name, bytes);
      if (!mounted) return;
      setState(() { _passwordEntries = entries; _status = tr('تم استيراد ${entries.length} سطرًا. لم يتم اختبارها تلقائيًا.', 'Imported ${entries.length} entries. They were not tested automatically.'); });
    } catch (e) {
      if (!mounted) return;
      setState(() => _status = tr('تعذر قراءة هذا النوع من الملفات: $e', 'Could not read this file type: $e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<List<String>> _extractEntries(String name, Uint8List bytes) async {
    final ext = name.toLowerCase().split('.').last;
    if (ext == 'txt' || ext == 'csv') {
      return utf8.decode(bytes, allowMalformed: true)
          .split(RegExp(r'[\r\n,;\t]+'))
          .map((e) => e.trim().replaceAll(RegExp(r'^"|"$'), ''))
          .where((e) => e.isNotEmpty).toSet().toList();
    }
    if (ext == 'docx') {
      final archive = ZipDecoder().decodeBytes(bytes);
      ArchiveFile? doc;
      for (final entry in archive.files) {
        if (entry.name == 'word/document.xml') { doc = entry; break; }
      }
      if (doc == null) throw Exception('ملف Word غير صالح');
      final xml = XmlDocument.parse(utf8.decode(doc.content as List<int>));
      return xml.findAllElements('t').map((e) => e.innerText.trim()).where((e) => e.isNotEmpty).toList();
    }
    if (ext == 'xlsx') {
      final workbook = Excel.decodeBytes(bytes);
      final values = <String>[];
      for (final sheet in workbook.tables.values) {
        for (final row in sheet.rows) {
          for (final cell in row) {
            final value = cell?.value?.toString().trim() ?? '';
            if (value.isNotEmpty) values.add(value);
          }
        }
      }
      return values.toSet().toList();
    }
    if (ext == 'xls') throw Exception('قراءة قوائم XLS القديمة غير متاحة في هذا الإصدار؛ احفظها بصيغة XLSX.');
    throw Exception('صيغة غير مدعومة لقائمة الكلمات');
  }

  Future<void> _saveKnownPassword() async {
    final password = _passwordController.text;
    if (_document == null || password.isEmpty) {
      setState(() => _status = tr('اختر المستند وأدخل كلمة المرور المعروفة أولاً.', 'Select a document and enter its known password first.'));
      return;
    }
    final key = 'docunlock_saved_${DateTime.now().microsecondsSinceEpoch}';
    final payload = jsonEncode({'file': _document!.name, 'password': password, 'savedAt': DateTime.now().toIso8601String()});
    await _secureStorage.write(key: key, value: payload);
    if (!mounted) return;
    _passwordController.clear();
    setState(() => _status = tr('تم حفظ بيانات الوصول محليًا في التخزين الآمن. استخدم كلمة المرور في التطبيق المناسب لفتح المستند.', 'Access details saved locally in secure storage. Use the password in a compatible app to open the document.'));
  }

  @override
  void dispose() { _passwordController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Directionality(
      textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('DocUnlock', style: TextStyle(fontWeight: FontWeight.bold)),
          actions: [
            IconButton(tooltip: tr('تغيير اللغة', 'Change language'), onPressed: widget.onLanguageChanged, icon: const Icon(Icons.translate)),
            IconButton(tooltip: tr('تغيير المظهر', 'Toggle theme'), onPressed: () => widget.onThemeChanged(!widget.isDark), icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode)),
          ],
        ),
        body: ListView(padding: const EdgeInsets.all(18), children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(gradient: LinearGradient(colors: [cs.primary, cs.primaryContainer]), borderRadius: BorderRadius.circular(24)),
            child: Row(children: [
              const Icon(Icons.lock_open_rounded, size: 52, color: Colors.white),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tr('إدارة الوصول إلى مستنداتك', 'Manage access to your documents'), style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(tr('محلي بالكامل • بدون إنترنت', 'Fully local • No internet required'), style: const TextStyle(color: Colors.white70)),
              ])),
            ]),
          ),
          const SizedBox(height: 22),
          _sectionTitle(tr('1. المستند المحمي', '1. Protected document')),
          _fileTile(icon: Icons.description_outlined, title: _document?.name ?? tr('اختر ملف PDF أو Office', 'Choose a PDF or Office file'), subtitle: tr('PDF, DOC, DOCX, PPT, PPTX, XLS, XLSX', 'PDF, DOC, DOCX, PPT, PPTX, XLS, XLSX'), onTap: _pickDocument),
          const SizedBox(height: 18),
          _sectionTitle(tr('2. قائمة كلمات المرور (اختياري)', '2. Password list (optional)')),
          _fileTile(icon: Icons.list_alt_rounded, title: _passwordFile?.name ?? tr('استيراد قائمة كلمات المرور', 'Import a password list'), subtitle: tr('TXT, CSV, DOCX, XLSX', 'TXT, CSV, DOCX, XLSX'), onTap: _busy ? null : _pickPasswordList),
          if (_busy) const Padding(padding: EdgeInsets.all(12), child: LinearProgressIndicator()),
          if (_passwordEntries.isNotEmpty) ...[
            const SizedBox(height: 8),
            Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('معاينة القائمة', 'List preview'), style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(tr('${_passwordEntries.length} عنصرًا مستوردًا', '${_passwordEntries.length} entries imported')),
              const SizedBox(height: 8),
              ..._passwordEntries.take(5).map((e) => Text('• ${'•' * e.length.clamp(3, 12).toInt()}')),
              if (_passwordEntries.length > 5) Text(tr('والمزيد...', 'And more...')),
            ]))),
          ],
          const SizedBox(height: 18),
          _sectionTitle(tr('3. كلمة المرور المعروفة', '3. Known password')),
          TextField(controller: _passwordController, obscureText: true, autocorrect: false, enableSuggestions: false,
            decoration: InputDecoration(prefixIcon: const Icon(Icons.key), hintText: tr('أدخل كلمة المرور التي تعرفها', 'Enter the password you know'))),
          const SizedBox(height: 12),
          FilledButton.icon(onPressed: _saveKnownPassword, icon: const Icon(Icons.save_outlined), label: Text(tr('حفظ بيانات الوصول بأمان', 'Save access details securely'))),
          if (_status != null) ...[
            const SizedBox(height: 14),
            Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: cs.secondaryContainer, borderRadius: BorderRadius.circular(14)), child: Text(_status!)),
          ],
          const SizedBox(height: 22),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const Icon(Icons.shield_outlined), const SizedBox(width: 8), Text(tr('الخصوصية والأمان', 'Privacy & security'), style: const TextStyle(fontWeight: FontWeight.bold))]),
            const SizedBox(height: 8),
            Text(tr('تتم معالجة ملفات قوائم الكلمات على الجهاز. لا يجرّب التطبيق كلمات المرور تلقائيًا؛ أدخل كلمة مرور تعرفها واحفظها بأمان، ثم استخدمها في تطبيق المستندات لفتح الملف.', 'Password-list files are processed on-device. The app does not automatically test password guesses; enter a password you already know, save it securely, then use it in your document app.')),
          ]))),
          const SizedBox(height: 16),
          Center(child: Text('DocUnlock • v1.0.0', style: Theme.of(context).textTheme.labelSmall)),
        ]),
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(padding: const EdgeInsets.only(bottom: 9), child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)));

  Widget _fileTile({required IconData icon, required String title, required String subtitle, required VoidCallback? onTap}) {
    return Card(child: ListTile(onTap: onTap, leading: CircleAvatar(child: Icon(icon)), title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis), subtitle: Text(subtitle), trailing: const Icon(Icons.upload_file_rounded)));
  }
}
