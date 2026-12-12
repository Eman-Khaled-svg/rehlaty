import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../models/place.dart';
import '../theme.dart';

class PlaceDetailsScreen extends StatefulWidget {
  final Place place;
  const PlaceDetailsScreen({super.key, required this.place});

  @override
  State<PlaceDetailsScreen> createState() => _PlaceDetailsScreenState();
}

class _PlaceDetailsScreenState extends State<PlaceDetailsScreen> {
  final FlutterTts _tts = FlutterTts();
  bool _speaking = false;

  @override
  void initState() {
    super.initState();
    _setup();
  }

  Future<void> _setup() async {
    await _tts.setSpeechRate(0.45);
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _speaking = false);
    });
    _tts.setCancelHandler(() {
      if (mounted) setState(() => _speaking = false);
    });
    _tts.setErrorHandler((msg) {
      if (!mounted) return;
      setState(() => _speaking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تشغيل الصوت: $msg')),
      );
    });
  }

  // بيدوّر على صوت عربي متاح ويختاره (المصري لو موجود)
  Future<bool> _pickArabicVoice() async {
    try {
      final voices = await _tts.getVoices;
      if (voices is List) {
        final arabic = voices
            .whereType<Map>()
            .where((v) =>
                (v['locale'] ?? '').toString().toLowerCase().startsWith('ar'))
            .toList();
        if (arabic.isNotEmpty) {
          final chosen = arabic.firstWhere(
            (v) => (v['locale'] ?? '').toString().toUpperCase().contains('EG'),
            orElse: () => arabic.first,
          );
          await _tts.setVoice({
            'name': chosen['name'].toString(),
            'locale': chosen['locale'].toString(),
          });
          return true;
        }
      }
    } catch (_) {}
    return false;
  }

  Future<void> _toggle() async {
    if (_speaking) {
      await _tts.stop();
      setState(() => _speaking = false);
      return;
    }
    final found = await _pickArabicVoice();
    if (!found) {
      await _tts.setLanguage('ar');
    }
    // بتصلّح حالة "عالقة" بتحصل أحيانًا في Chrome
    await _tts.stop();
    setState(() => _speaking = true);
    await _tts.speak(widget.place.story);
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.place;
    return Scaffold(
      appBar: AppBar(title: Text(p.name)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(p.name,
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.place, size: 18, color: kPrimary),
              const SizedBox(width: 4),
              Text('${p.city} • ${p.category}'),
            ],
          ),
          const SizedBox(height: 16),
          Text(p.description, style: const TextStyle(height: 1.6)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _toggle,
            icon: Icon(_speaking ? Icons.stop : Icons.play_arrow),
            label: Text(_speaking ? 'إيقاف الحكاية' : 'اسمع الحكاية'),
          ),
          const SizedBox(height: 24),
          const Text('الحكاية',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(p.story, style: const TextStyle(height: 1.8)),
        ],
      ),
    );
  }
}