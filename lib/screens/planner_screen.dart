import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/material.dart';

import '../models/hotel.dart';
import '../models/place.dart';
import '../theme.dart';
import 'place_details_screen.dart';

// لو ظهر خطأ "model not found" غيّر الاسم ده لاسم موديل متاح
// من صفحة الموديلات في وثائق Firebase AI Logic.
const _modelName = 'gemini-3.6-flash';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  final _controller = TextEditingController();
  bool _loading = false;
  String? _plan;
  String? _error;
  List<Place> _allPlaces = [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<String> _buildPrompt(String request) async {
    final db = FirebaseFirestore.instance;
    final hotelsSnap = await db.collection('hotels').get();
    final placesSnap = await db.collection('places').get();
    final hotels = hotelsSnap.docs.map(Hotel.fromDoc).toList();
    final places = placesSnap.docs.map(Place.fromDoc).toList();
    _allPlaces = places;

    final hotelsText = hotels
        .map((h) =>
            '- ${h.name} | ${h.city} | ${h.stars} نجوم | تقييم ${h.rating} | ${h.price} جنيه في الليلة')
        .join('\n');
    final placesText = places
        .map((p) => '- ${p.name} | ${p.city} | ${p.category}')
        .join('\n');

    return '''
أنت مرشد سياحي مصري ودود. اكتب بالعامية المصرية البسيطة.
اعمل خطة رحلة بناءً على طلب السائح، واختار فقط من الفنادق والأماكن المذكورة تحت.
ممنوع تذكر أي فندق أو مكان مش موجود في القوايم دي.

الفنادق المتاحة:
$hotelsText

الأماكن المتاحة:
$placesText

طلب السائح:
$request

قواعد الرد:
- ابدأ باختيار فندق واحد مناسب واذكر سعر الليلة وتقدير تكلفة الإقامة.
- بعدين خطة يوم بيوم، وكل يوم فيه مكان أو اتنين من الأماكن المتاحة بس.
- لو الميزانية أقل من المطلوب قول ده بصراحة واقترح البديل الأرخص.
- لو المدينة المطلوبة مش في القوايم قول إنها مش متاحة دلوقتي.
- خلي الرد قصير ومنظم، من غير رموز تنسيق زي النجوم أو الهاشتاج.
''';
  }

  Future<void> _generate() async {
    final request = _controller.text.trim();
    if (request.isEmpty) return;
    setState(() {
      _loading = true;
      _plan = null;
      _error = null;
    });
    try {
      final prompt = await _buildPrompt(request);
      final model = FirebaseAI.googleAI().generativeModel(model: _modelName);
      final response = await model.generateContent([Content.text(prompt)]);
      setState(() => _plan = response.text ?? 'مفيش رد، جرّب تاني');
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Widget> _storyButtons() {
    final mentioned =
        _allPlaces.where((p) => _plan!.contains(p.name)).toList();
    if (mentioned.isEmpty) return [];
    return [
      const SizedBox(height: 16),
      const Text(
        'اسمع حكايات الأماكن في خطتك',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      ...mentioned.map(
        (p) => Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: ListTile(
            leading: const Icon(Icons.headphones, color: kPrimary),
            title: Text(p.name),
            subtitle: Text(p.city),
            trailing: const Icon(Icons.play_circle_fill, color: kAccent),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PlaceDetailsScreen(place: p),
              ),
            ),
          ),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('خطط رحلتي')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'احكيلي عايز إيه بالعامية',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText:
                  'مثلًا: 3 أيام في الأقصر أنا ومراتي، ميزانية 8 آلاف، بنحب الهدوء',
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: _loading ? null : _generate,
            icon: _loading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.auto_awesome),
            label: Text(_loading ? 'بجهز الخطة...' : 'جهّز لي الخطة'),
          ),
          const SizedBox(height: 20),
          if (_plan != null)
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SelectableText(
                  _plan!,
                  style: const TextStyle(height: 1.8),
                ),
              ),
            ),
          if (_plan != null) ..._storyButtons(),
          if (_error != null)
            Text(
              'حصلت مشكلة:\n$_error',
              style: const TextStyle(color: Colors.red),
            ),
          if (_plan == null && _error == null && !_loading)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'الخطة هتتعمل من الفنادق والأماكن اللي في التطبيق بس.',
                style: TextStyle(color: kPrimary),
              ),
            ),
        ],
      ),
    );
  }
}