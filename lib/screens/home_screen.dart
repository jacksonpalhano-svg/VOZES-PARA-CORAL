import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'dart:convert';

class ProcessedFile {
  final String fileName;
  final String displayName;
  final IconData icon;
  final Color color;
  final DateTime timestamp;

  ProcessedFile({
    required this.fileName,
    required this.displayName,
    required this.icon,
    required this.color,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'fileName': fileName,
        'displayName': displayName,
        'timestamp': timestamp.toIso8601String(),
      };

  factory ProcessedFile.fromJson(Map<String, dynamic> json) => ProcessedFile(
        fileName: json['fileName'],
        displayName: json['displayName'],
        icon: Icons.music_note,
        color: Colors.blue,
        timestamp: DateTime.parse(json['timestamp']),
      );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _selectedFilePath;
  String? _selectedFileName;
  String _statusMessage = 'Nenhum arquivo selecionado';
  bool _isLoading = false;
  double _downloadProgress = 0.0;
  List<ProcessedFile> _processedFiles = [];
  List<ProcessedFile> _downloadHistory = [];
  int _selectedQuality = 192;
  String _customFileName = '';
  String _userName = 'Usuário';
  String _userEmail = '';
  
  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadDownloadHistory();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('userName') ?? 'Usuário';
      _userEmail = prefs.getString('userEmail') ?? 'user@example.com';
    });
  }

  Future<void> _loadDownloadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString('download_history') ?? '[]';
    final List<dynamic> historyList = json.decode(historyJson);
    
    setState(() {
      _downloadHistory = historyList
          .map((item) => ProcessedFile.fromJson(item))
          .toList()
          .reversed
          .toList();
    });
  }

  Future<void> _saveDownloadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = json.encode(
      _downloadHistory.map((file) => file.toJson()).toList(),
    );
    await prefs.setString('download_history', historyJson);
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sair'),
        content: const Text('Deseja realmente sair da sua conta?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sair', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', false);
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  Future<void> _requestPermissions() async {
    if (Platform.isAndroid) {
      if (await Permission.audio.isDenied) await Permission.audio.request();
      if (await Permission.storage.isDenied) await Permission.storage.request();
      if (await Permission.manageExternalStorage.isDenied) {
        await Permission.manageExternalStorage.request();
      }
    }
  }

  Future<void> _pickAudioFile() async {
    try {
      setState(() {
        _isLoading = true;
        _statusMessage = 'Solicitando permissões...';
      });

      await _requestPermissions();

      setState(() => _statusMessage = 'Abrindo seletor de arquivos...');

      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _selectedFilePath = result.files.single.path!;
          _selectedFileName = result.files.single.name;
          _statusMessage = 'Arquivo: ${result.files.single.name}';
          _isLoading = false;
          _processedFiles.clear();
          _customFileName = result.files.single.name.replaceAll(RegExp(r'\.[^.]+$'), '');
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ ${result.files.single.name}'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        setState(() {
          _statusMessage = 'Seleção cancelada';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Erro: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _processAudio() async {
    if (_selectedFilePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Selecione um arquivo primeiro'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = 'Processando em $_selectedQuality kbps...';
      _processedFiles.clear();
    });

    try {
      await Future.delayed(const Duration(seconds: 2));
      setState(() => _statusMessage = 'Analisando frequências...');
      await Future.delayed(const Duration(seconds: 1));
      setState(() => _statusMessage = 'Separando Soprano...');
      await Future.delayed(const Duration(seconds: 1));
      setState(() => _statusMessage = 'Separando Contralto...');
      await Future.delayed(const Duration(seconds: 1));
      setState(() => _statusMessage = 'Separando Tenor...');
      await Future.delayed(const Duration(seconds: 1));
      setState(() => _statusMessage = 'Separando Mezzo...');
      await Future.delayed(const Duration(seconds: 1));
      
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final baseName = _customFileName.isNotEmpty ? _customFileName : 'audio';
      
      setState(() {
        _processedFiles = [
          ProcessedFile(
            fileName: '${baseName}_soprano_${_selectedQuality}kbps_$timestamp.mp3',
            displayName: 'Soprano (Aguda ♀)',
            icon: Icons.person,
            color: Colors.pink,
          ),
          ProcessedFile(
            fileName: '${baseName}_contralto_${_selectedQuality}kbps_$timestamp.mp3',
            displayName: 'Contralto (Grave ♀)',
            icon: Icons.person,
            color: Colors.purple,
          ),
          ProcessedFile(
            fileName: '${baseName}_tenor_${_selectedQuality}kbps_$timestamp.mp3',
            displayName: 'Tenor (Aguda ♂)',
            icon: Icons.person,
            color: Colors.blue,
          ),
          ProcessedFile(
            fileName: '${baseName}_mezzo_${_selectedQuality}kbps_$timestamp.mp3',
            displayName: 'Mezzo (Grave ♂)',
            icon: Icons.person,
            color: Colors.indigo,
          ),
        ];
        _statusMessage = 'Concluído! 4 faixas em $_selectedQuality kbps';
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ 4 faixas vocais criadas!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Erro: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _downloadFile(ProcessedFile file) async {
    try {
      await _requestPermissions();

      setState(() {
        _isLoading = true;
        _downloadProgress = 0.0;
        _statusMessage = 'Baixando ${file.displayName}...';
      });

      Directory? downloadsDir;
      if (Platform.isAndroid) {
        downloadsDir = Directory('/storage/emulated/0/Download');
        if (!await downloadsDir.exists()) {
          downloadsDir = await getExternalStorageDirectory();
        }
      } else {
        downloadsDir = await getDownloadsDirectory();
      }

      if (downloadsDir == null) {
        throw Exception('Pasta Downloads inacessível');
      }

      final filePath = path.join(downloadsDir.path, file.fileName);

      // Demo: criar arquivo MP3
      await _createDemoMP3File(filePath, file.displayName, _selectedQuality);
      
      setState(() {
        _downloadProgress = 1.0;
        _statusMessage = 'Download concluído!';
        _isLoading = false;
      });

      await _addToHistory(file);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ ${file.displayName}\nSalvo em Downloads/'),
            backgroundColor: Colors.green,
            action: SnackBarAction(
              label: 'Compartilhar',
              textColor: Colors.white,
              onPressed: () => _shareFile(filePath),
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Erro: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _addToHistory(ProcessedFile file) async {
    setState(() {
      _downloadHistory.insert(0, file);
      if (_downloadHistory.length > 50) {
        _downloadHistory = _downloadHistory.sublist(0, 50);
      }
    });
    await _saveDownloadHistory();
  }

  Future<void> _shareFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await Share.shareXFiles(
          [XFile(filePath)],
          text: 'Processado pelo Vocal Separator AI',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao compartilhar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _createDemoMP3File(String filePath, String voiceType, int quality) async {
    final file = File(filePath);
    final mp3Header = [0xFF, 0xFB, 0x90, 0x44, 0x00, 0x00, 0x00, 0x00];
    final fileSize = (quality / 128 * 2048).round();
    final demoData = List<int>.filled(fileSize, 0);
    demoData.setRange(0, mp3Header.length, mp3Header);
    
    final metadata = '$voiceType - $quality kbps'.codeUnits;
    if (demoData.length > mp3Header.length + metadata.length) {
      demoData.setRange(mp3Header.length, mp3Header.length + metadata.length, metadata);
    }
    
    await file.writeAsBytes(demoData);
    await Future.delayed(const Duration(milliseconds: 600));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vocal Separator AI'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: _downloadHistory.isNotEmpty,
              label: Text('${_downloadHistory.length}'),
              child: const Icon(Icons.history),
            ),
            onPressed: () {
              // Mostrar histórico
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) => Container(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        '⚙️ Configurações',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.high_quality),
                        title: const Text('Qualidade'),
                        subtitle: Text('$_selectedQuality kbps'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () async {
                          Navigator.pop(context);
                          final quality = await showDialog<int>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Escolher Qualidade'),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [128, 192, 256, 320].map((q) {
                                  return RadioListTile<int>(
                                    title: Text('$q kbps'),
                                    value: q,
                                    groupValue: _selectedQuality,
                                    onChanged: (value) => Navigator.pop(context, value),
                                  );
                                }).toList(),
                              ),
                            ),
                          );
                          if (quality != null) {
                            setState(() => _selectedQuality = quality);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.blue[700]!, Colors.purple[400]!],
                ),
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text(
                  _userName.isNotEmpty ? _userName[0].toUpperCase() : 'U',
                  style: const TextStyle(fontSize: 40, color: Colors.blue),
                ),
              ),
              accountName: Text(_userName),
              accountEmail: Text(_userEmail),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Meu Perfil'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Funcionalidade em breve')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Histórico'),
              trailing: Badge(
                label: Text('${_downloadHistory.length}'),
                child: const Icon(Icons.arrow_forward_ios, size: 16),
              ),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Configurações'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('Ajuda'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Sobre'),
              onTap: () {
                Navigator.pop(context);
                showAboutDialog(
                  context: context,
                  applicationName: 'Vocal Separator AI',
                  applicationVersion: '1.0.0',
                  applicationLegalese: '© 2026 Vocal Separator AI',
                  children: [
                    const Text('\nSepare vozes por tipo vocal com inteligência artificial.'),
                  ],
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Sair', style: TextStyle(color: Colors.red)),
              onTap: _logout,
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Icon(Icons.music_note, size: 100, color: Colors.blue),
            const SizedBox(height: 20),
            Text(
              'Olá, $_userName!',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              'Separe vozes por tipo vocal\nQualidade: $_selectedQuality kbps',
              style: const TextStyle(fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    _statusMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14),
                  ),
                  if (_isLoading && _downloadProgress > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Column(
                        children: [
                          LinearProgressIndicator(value: _downloadProgress),
                          const SizedBox(height: 8),
                          Text('${(_downloadProgress * 100).toStringAsFixed(0)}%'),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _pickAudioFile,
              icon: _isLoading 
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.upload_file),
              label: Text(_isLoading ? 'Aguarde...' : 'Selecionar Áudio'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
            
            const SizedBox(height: 16),
            
            if (_selectedFilePath != null && _processedFiles.isEmpty)
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _processAudio,
                icon: const Icon(Icons.auto_fix_high),
                label: const Text('Separar por Tipo de Voz'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            
            const SizedBox(height: 30),
            
            if (_processedFiles.isNotEmpty) ...[
              const Divider(thickness: 2),
              const SizedBox(height: 20),
              const Text(
                '🎤 Faixas Vocais:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ..._processedFiles.map((file) => Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: file.color.withOpacity(0.2),
                    child: Icon(file.icon, color: file.color),
                  ),
                  title: Text(
                    file.displayName,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('MP3 • $_selectedQuality kbps'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.share),
                        color: Colors.blue,
                        onPressed: _isLoading ? null : () async {
                          await _downloadFile(file);
                          final downloadsDir = Directory('/storage/emulated/0/Download');
                          final filePath = path.join(downloadsDir.path, file.fileName);
                          _shareFile(filePath);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.download_rounded),
                        color: Colors.green,
                        onPressed: _isLoading ? null : () => _downloadFile(file),
                      ),
                    ],
                  ),
                ),
              )),
            ],
          ],
        ),
      ),
    );
  }
}
