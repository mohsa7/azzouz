import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const AzzouzApp());
final tts = FlutterTts();
Future<void> speak(String t, {bool english = false}) async {
  await tts.setLanguage(english ? 'en-US' : 'ar-SA');
  await tts.setSpeechRate(0.45);
  await tts.setPitch(1.1);
  await tts.stop();
  await tts.speak(t);
}

class AzzouzApp extends StatelessWidget {
  const AzzouzApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'عزوز',
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepPurple),
        home: const StartPage(),
      );
}

class AzzouzBoy extends StatefulWidget {
  final double size;
  final bool autoTalk;
  const AzzouzBoy({super.key, this.size = 120, this.autoTalk = false});
  @override
  State<AzzouzBoy> createState() => _AzzouzBoyState();
}

class _AzzouzBoyState extends State<AzzouzBoy> with SingleTickerProviderStateMixin {
  late final AnimationController c;
  String? bubble;
  Timer? timer, frameTimer;
  bool frame = false;
  int phraseIndex = 0;
  final phrases = ['أهلاً بيك! أنا عزوز','يلا نلعب ونتعلم سوا!','انت شاطر أوي','دوس عليا تاني!','أنا بحبك يا بطل','ركز معايا وهتكسب!','برافو عليك، كمل كده!'];
  @override
  void initState() {
    super.initState();
    c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
    if (widget.autoTalk) WidgetsBinding.instance.addPostFrameCallback((_) => _talk());
  }
  void _talk() {
    final text = phrases[phraseIndex++ % phrases.length];
    speak(text);
    setState(() => bubble = text);
    frameTimer?.cancel();
    frameTimer = Timer.periodic(const Duration(milliseconds: 180), (_) { if (mounted) setState(() => frame = !frame); });
    timer?.cancel();
    timer = Timer(const Duration(seconds: 3), () { frameTimer?.cancel(); if (mounted) setState(() { bubble = null; frame = false; }); });
  }
  @override
  void dispose() { c.dispose(); timer?.cancel(); frameTimer?.cancel(); super.dispose(); }
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: _talk,
        child: SizedBox(
          width: widget.size + 40,
          height: widget.size + 60,
          child: Stack(clipBehavior: Clip.none, alignment: Alignment.bottomCenter, children: [
            AnimatedBuilder(
              animation: c,
              builder: (_, child) => Transform.translate(offset: Offset(0, -8 * c.value), child: child),
              child: Image.asset(frame ? 'assets/azzouz2.png' : 'assets/azzouz.png',
                  width: widget.size, height: widget.size, fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Text('👦', style: TextStyle(fontSize: widget.size * 0.8))),
            ),
            if (bubble != null)
              Positioned(top: 0, child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.deepPurple, width: 2)),
                child: Text(bubble!, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              )),
          ]),
        ),
      );
}

void celebrate(BuildContext context, String name) {
  speak('برافو يا $name');
  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(builder: (_) => Fireworks(name: name, onDone: () => entry.remove()));
  overlay.insert(entry);
}

class Fireworks extends StatefulWidget {
  final String name; final VoidCallback onDone;
  const Fireworks({super.key, required this.name, required this.onDone});
  @override State<Fireworks> createState() => _FireworksState();
}
class _FireworksState extends State<Fireworks> with SingleTickerProviderStateMixin {
  late final AnimationController c;
  @override void initState() { super.initState(); c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900))..forward().whenComplete(widget.onDone); }
  @override void dispose() { c.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => IgnorePointer(child: AnimatedBuilder(animation: c, builder: (_, __) => Stack(children: [
        Positioned.fill(child: CustomPaint(painter: _FirePainter(c.value))),
        Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          const AzzouzBoy(size: 140),
          Container(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
              child: Text('🎉 برافو يا ${widget.name} 🎉', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold))),
        ])),
      ])));
}
class _FirePainter extends CustomPainter {
  final double t; _FirePainter(this.t);
  @override void paint(Canvas canvas, Size size) {
    final rnd = Random(7);
    final colors = [Colors.red, Colors.orange, Colors.yellow, Colors.green, Colors.blue, Colors.purple, Colors.pink];
    for (int burst = 0; burst < 7; burst++) {
      final center = Offset(size.width * (0.15 + rnd.nextDouble() * 0.7), size.height * (0.15 + rnd.nextDouble() * 0.45));
      for (int i = 0; i < 28; i++) {
        final angle = i / 28 * 2 * pi;
        final p = center + Offset(cos(angle) * 130 * t, sin(angle) * 130 * t + 60 * t * t);
        canvas.drawCircle(p, 5 * (1 - t) + 1, Paint()..color = colors[(burst + i) % colors.length].withOpacity(1 - t));
      }
    }
  }
  @override bool shouldRepaint(covariant _FirePainter old) => old.t != t;
}
class StartPage extends StatefulWidget { const StartPage({super.key}); @override State<StartPage> createState() => _StartPageState(); }
class _StartPageState extends State<StartPage> {
  final nameCtrl = TextEditingController(); int age = 4;
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async { final p = await SharedPreferences.getInstance(); setState(() { nameCtrl.text = p.getString('name') ?? ''; age = p.getInt('age') ?? 4; }); }
  Future<void> _start() async {
    final name = nameCtrl.text.trim().isEmpty ? 'بطل' : nameCtrl.text.trim();
    final p = await SharedPreferences.getInstance(); await p.setString('name', name); await p.setInt('age', age);
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage(name: name, age: age)));
  }
  @override Widget build(BuildContext context) => Scaffold(backgroundColor: const Color(0xFFFFF3E0), body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const AzzouzBoy(size: 170, autoTalk: true),
          const Text('أهلاً بيك مع عزوز', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          TextField(controller: nameCtrl, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24),
              decoration: InputDecoration(hintText: 'اسمك إيه؟', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)))),
          const SizedBox(height: 16),
          const Text('عمرك كام؟', style: TextStyle(fontSize: 22)),
          Wrap(spacing: 10, children: [3,4,5,6,7,8].map((a) => ChoiceChip(label: Text('$a', style: const TextStyle(fontSize: 22)), selected: age == a, onSelected: (_) => setState(() => age = a))).toList()),
          const SizedBox(height: 24),
          FilledButton(onPressed: _start, style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16)),
              child: const Text('يلا نلعب ▶', style: TextStyle(fontSize: 26))),
        ]))));
}

class HomePage extends StatelessWidget {
  final String name; final int age;
  const HomePage({super.key, required this.name, required this.age});
  @override Widget build(BuildContext context) {
    final items = <(String,String,Color,Widget)>[
      ('🔤','الحروف العربية',Colors.pink,LettersPage(name: name, age: age, english: false)),
      ('🔠','English',Colors.teal,LettersPage(name: name, age: age, english: true)),
      ('🔢','الأرقام',Colors.blue,NumbersPage(name: name, age: age)),
      ('✏️','اكتب وارسم',Colors.green,FreeWritePage(name: name)),
      ('🧩','طابِق',Colors.orange,MatchPage(name: name)),
      ('➕','حساب',Colors.purple,MathPage(name: name, age: age)),
    ];
    return Scaffold(backgroundColor: const Color(0xFFE3F2FD), appBar: AppBar(title: Text('أهلاً يا $name 👋')),
      body: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [const AzzouzBoy(size: 80), const SizedBox(width: 10),
          Text('هنلعب إيه\nالنهارده يا $name؟', style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold))]),
        const SizedBox(height: 12),
        Expanded(child: GridView.count(crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14,
          children: items.map((e) => Material(color: e.$3, borderRadius: BorderRadius.circular(28),
            child: InkWell(borderRadius: BorderRadius.circular(28),
              onTap: () { speak(e.$2, english: e.$2 == 'English'); Navigator.push(context, MaterialPageRoute(builder: (_) => e.$4)); },
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(e.$1, style: const TextStyle(fontSize: 52)),
                Text(e.$2, style: const TextStyle(fontSize: 25, color: Colors.white, fontWeight: FontWeight.bold)),
              ])))).toList())),
      ])));
  }
}

const letters = [
  ('ا','ألف','أسد','🦁'),('ب','باء','بطة','🦆'),('ت','تاء','تفاح','🍎'),('ث','ثاء','ثعلب','🦊'),
  ('ج','جيم','جمل','🐪'),('ح','حاء','حصان','🐴'),('خ','خاء','خروف','🐑'),('د','دال','دجاجة','🐔'),
  ('ذ','ذال','ذئب','🐺'),('ر','راء','رمان','🍎'),('ز','زاي','زرافة','🦒'),('س','سين','سمكة','🐟'),
  ('ش','شين','شمس','☀️'),('ص','صاد','صقر','🦅'),('ض','ضاد','ضفدع','🐸'),('ط','طاء','طيارة','✈️'),
  ('ظ','ظاء','ظبي','🦌'),('ع','عين','عنب','🍇'),('غ','غين','غيمة','☁️'),('ف','فاء','فيل','🐘'),
  ('ق','قاف','قمر','🌙'),('ك','كاف','كتاب','📖'),('ل','لام','ليمون','🍋'),('م','ميم','موز','🍌'),
  ('ن','نون','نجمة','⭐'),('هـ','هاء','هدهد','🐦'),('و','واو','وردة','🌹'),('ي','ياء','يد','✋'),
];
const enLetters = [
  ('A','A','Apple','🍎'),('B','B','Ball','⚽'),('C','C','Cat','🐱'),('D','D','Dog','🐶'),
  ('E','E','Elephant','🐘'),('F','F','Fish','🐟'),('G','G','Goat','🐐'),('H','H','Horse','🐴'),
  ('I','I','Ice cream','🍦'),('J','J','Juice','🧃'),('K','K','Kite','🪁'),('L','L','Lion','🦁'),
  ('M','M','Monkey','🐵'),('N','N','Nose','👃'),('O','O','Orange','🍊'),('P','P','Penguin','🐧'),
  ('Q','Q','Queen','👑'),('R','R','Rabbit','🐰'),('S','S','Sun','☀️'),('T','T','Tiger','🐯'),
  ('U','U','Umbrella','☂️'),('V','V','Violin','🎻'),('W','W','Whale','🐳'),('X','X','Box','📦'),
  ('Y','Y','Yo-yo','🪀'),('Z','Z','Zebra','🦓'),
];

class LettersPage extends StatelessWidget {
  final String name; final int age; final bool english;
  const LettersPage({super.key, required this.name, required this.age, required this.english});
  @override Widget build(BuildContext context) {
    final list = english ? enLetters : letters;
    return Scaffold(appBar: AppBar(title: Text(english ? 'English Letters 🔠' : 'الحروف العربية 🔤')),
      body: GridView.builder(padding: const EdgeInsets.all(14),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 10, crossAxisSpacing: 10),
        itemCount: list.length,
        itemBuilder: (_, i) => Material(color: Colors.primaries[i % Colors.primaries.length].shade100, borderRadius: BorderRadius.circular(20),
          child: InkWell(borderRadius: BorderRadius.circular(20),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LetterPage(name: name, age: age, index: i, english: english))),
            child: Center(child: Text(list[i].$1, style: const TextStyle(fontSize: 38, fontWeight: FontWeight.bold)))))));
  }
}

class LetterPage extends StatelessWidget {
  final String name; final int age
    const numberWords = ['صفر','واحد','اتنين','تلاتة','أربعة','خمسة','ستة','سبعة','تمانية','تسعة','عشرة','حداشر','اتناشر','تلتاشر','أربعتاشر','خمستاشر','ستاشر','سبعتاشر','تمنتاشر','تسعتاشر','عشرين'];

class NumbersPage extends StatelessWidget {
  final String name; final int age;
  const NumbersPage({super.key, required this.name, required this.age});
  @override Widget build(BuildContext context) {
    final maxN = age <= 4 ? 10 : 20;
    return Scaffold(appBar: AppBar(title: const Text('الأرقام 🔢')),
      body: GridView.builder(padding: const EdgeInsets.all(14),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 10, crossAxisSpacing: 10),
        itemCount: maxN + 1,
        itemBuilder: (_, i) => Material(color: Colors.blue.shade100, borderRadius: BorderRadius.circular(20),
          child: InkWell(borderRadius: BorderRadius.circular(20),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NumberPage(name: name, age: age, number: i))),
            child: Center(child: Text('$i', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)))))));
  }
}

class NumberPage extends StatelessWidget {
  final String name; final int age; final int number;
  const NumberPage({super.key, required this.name, required this.age, required this.number});
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text('رقم $number')),
      body: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [const AzzouzBoy(size: 70), const SizedBox(width: 12),
          Text('$number', style: const TextStyle(fontSize: 80, fontWeight: FontWeight.bold))]),
        Text(numberWords[number], style: const TextStyle(fontSize: 34)),
        Wrap(alignment: WrapAlignment.center, children: List.generate(number, (_) => const Text('⭐', style: TextStyle(fontSize: 32)))),
        FilledButton.icon(onPressed: () => speak(numberWords[number]), icon: const Icon(Icons.volume_up), label: const Text('اسمع', style: TextStyle(fontSize: 22))),
        const SizedBox(height: 8),
        const Text('امشي بإصبعك على الرقم 👇', style: TextStyle(fontSize: 21)),
        Expanded(child: WritingCanvas(key: ValueKey('n$number'), target: '$number', age: age, onSuccess: () => celebrate(context, name))),
      ])));
}

class FreeWritePage extends StatelessWidget {
  final String name; const FreeWritePage({super.key, required this.name});
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('اكتب وارسم ✏️')),
      body: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        const AzzouzBoy(size: 80),
        const Text('ارسم أي حاجة تحبها 🎨', style: TextStyle(fontSize: 24)),
        const SizedBox(height: 10),
        const Expanded(child: WritingCanvas()),
      ])));
}

class MatchPage extends StatefulWidget { final String name; const MatchPage({super.key, required this.name}); @override State<MatchPage> createState() => _MatchPageState(); }
class _MatchPageState extends State<MatchPage> {
  late int target; late List<int> options;
  @override void initState() { super.initState(); _new(); }
  void _new() {
    final rnd = Random(); target = rnd.nextInt(letters.length);
    final set = <int>{target}; while (set.length < 4) set.add(rnd.nextInt(letters.length));
    options = set.toList()..shuffle();
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('طابِق 🧩')),
      body: Padding(padding: const EdgeInsets.all(20), child: Column(children: [
        Text(letters[target].$4, style: const TextStyle(fontSize: 100)),
        Text('دي ${letters[target].$3}، بتبدأ بحرف إيه؟', style: const TextStyle(fontSize: 26)),
        const SizedBox(height: 20),
        Wrap(spacing: 14, runSpacing: 14, alignment: WrapAlignment.center, children: options.map((i) => Material(
          color: Colors.orange.shade100, borderRadius: BorderRadius.circular(24),
          child: InkWell(borderRadius: BorderRadius.circular(24),
            onTap: () { if (i == target) { celebrate(context, widget.name); setState(_new); } else { speak('حاول تاني'); } },
            child: SizedBox(width: 90, height: 90, child: Center(child: Text(letters[i].$1, style: const TextStyle(fontSize: 50, fontWeight: FontWeight.bold))))),
        )).toList()),
      ])));
}

class MathPage extends StatefulWidget { final String name; final int age; const MathPage({super.key, required this.name, required this.age}); @override State<MathPage> createState() => _MathPageState(); }
class _MathPageState extends State<MathPage> {
  late int a, b; late List<int> options;
  @override void initState() { super.initState(); _new(); }
  void _new() {
    final rnd = Random(); final maxV = widget.age <= 4 ? 5 : 10;
    a = 1 + rnd.nextInt(maxV); b = 1 + rnd.nextInt(maxV);
    final set = <int>{a + b}; while (set.length < 3) set.add(2 + rnd.nextInt(maxV * 2));
    options = set.toList()..shuffle();
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('حساب ➕')),
      body: Padding(padding: const EdgeInsets.all(20), child: Column(children: [
        const AzzouzBoy(size: 90),
        Text('$a + $b = ؟', style: const TextStyle(fontSize: 54, fontWeight: FontWeight.bold)),
        Wrap(alignment: WrapAlignment.center, children: [
          ...List.generate(a, (_) => const Text('🍎', style: TextStyle(fontSize: 36))),
          const Text('➕', style: TextStyle(fontSize: 36)),
          ...List.generate(b, (_) => const Text('🍎', style: TextStyle(fontSize: 36))),
        ]),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: options.map((v) => FilledButton(
          onPressed: () { if (v == a + b) { celebrate(context, widget.name); setState(_new); } else { speak('حاول تاني'); } },
          style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 18)),
          child: Text('$v', style: const TextStyle(fontSize: 32)),
        )).toList()),
      ])));
}

class WritingCanvas extends StatefulWidget {
  final String? target; final int age; final bool english; final VoidCallback? onSuccess;
  const WritingCanvas({super.key, this.target, this.age = 5, this.english = false, this.onSuccess});
  @override State<WritingCanvas> createState() => _WritingCanvasState();
}
class _WritingCanvasState extends State<WritingCanvas> {
  final List<Offset?> points = []; final List<bool> near = [];
  bool done = false; List<int>? alpha; Size? maskSize;
  final Set<int> visited = {}; final Set<int> letterCells = {};
  static const cols = 14, rows = 14;

  TextPainter _tp(Size size, Color color) => TextPainter(
      text: TextSpan(text: widget.target, style: TextStyle(fontSize: size.height * 0.7, fontWeight: FontWeight.bold, color: color)),
      textDirection: widget.english ? TextDirection.ltr : TextDirection.rtl)..layout();

  Future<void> _makeMask(Size size) async {
    if (widget.target == null || maskSize == size) return;
    maskSize = size;
    final rec = ui.PictureRecorder(); final canvas = Canvas(rec);
    final tp = _tp(size, Colors.black);
    tp.paint(canvas, Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2));
    final img = await rec.endRecording().toImage(size.width.toInt(), size.height.toInt());
    final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (!mounted || data == null) return;
    alpha = data.buffer.asUint8List(); letterCells.clear();
    for (int y = 0; y < size.height.toInt(); y += 4) {
      for (int x = 0; x < size.width.toInt(); x += 4) {
        if (_alphaAt(x, y, size) > 40) letterCells.add((y * rows ~/ size.height) * cols + (x * cols ~/ size.width));
      }
    }
    if (mounted) setState(() {});
  }
  int _alphaAt(int x, int y, Size size) {
    final a = alpha;
    if (a == null || x < 0 || y < 0 || x >= size.width || y >= size.height) return 0;
    return a[((y * size.width.toInt()) + x) * 4 + 3];
  }
  bool _isNear(Offset p, Size size) {
    if (widget.target == null) return true;
    if (alpha == null) return false;
    final r = widget.age <= 4 ? 36 : 26;
    for (int dy = -r; dy <= r; dy += 6) {
      for (int dx = -r; dx <= r; dx += 6) {
        if (_alphaAt((p.dx + dx).toInt(), (p.dy + dy).toInt(), size) > 40) return true;
      }
    }
    return false;
  }
  void _add(Offset p, Size size) {
    final ok = _isNear(p, size);
    setState(() {
      points.add(p); near.add(ok);
      if (ok) visited.add((p.dy * rows ~/ size.height) * cols + (p.dx * cols ~/ size.width));
    });
    if (done || widget.target == null || letterCells.isEmpty) return;
    final good = near.where((e) => e).length;
    final covered = visited.intersection(letterCells).length / letterCells.length;
    if (covered >= 0.5 && good / max(1, near.length) > 0.55) { done = true; widget.onSuccess?.call(); }
  }
  @override Widget build(BuildContext context) => Column(children: [
        Expanded(child: Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.deepPurple, width: 3)),
          child: ClipRRect(borderRadius: BorderRadius.circular(24), child: LayoutBuilder(builder: (_, cons) {
            final size = Size(cons.maxWidth, cons.maxHeight);
            WidgetsBinding.instance.addPostFrameCallback((_) => _makeMask(size));
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (d) => _add(d.localPosition, size),
              onPanUpdate: (d) => _add(d.localPosition, size),
              onPanEnd: (_) => setState(() { points.add(null); near.add(false); }),
              child: CustomPaint(size: size, painter: _WritePainter(points, near, widget.target, widget.english)),
            );
          })))),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => setState(() { points.clear(); near.clear(); visited.clear(); done = false; }),
          icon: const Icon(Icons.delete), label: const Text('امسح وابدأ تاني')),
      ]);
}
class _WritePainter extends CustomPainter {
  final List<Offset?> points; final List<bool> near; final String? target; final bool english;
  _WritePainter(this.points, this.near, this.target, this.english);
  @override void paint(Canvas canvas, Size size) {
    if (target != null) {
      final tp = TextPainter(
          text: TextSpan(text: target, style: TextStyle(fontSize: size.height * 0.7, fontWeight: FontWeight.bold, color: Colors.grey.shade300)),
          textDirection: english ? TextDirection.ltr : TextDirection.rtl)..layout();
      tp.paint(canvas, Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2));
    }
    for (int i = 0; i < points.length - 1; i++) {
      final a = points[i], b = points[i + 1];
      if (a == null || b == null) continue;
      canvas.drawLine(a, b, Paint()
        ..color = target == null ? Colors.deepPurple : (near[i] ? Colors.green : Colors.red)
        ..strokeWidth = 22 ..strokeCap = StrokeCap.round);
    }
  }
  @override bool shouldRepaint(covariant _WritePainter old) => true;
}
