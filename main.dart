import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const AzzouzApp());
final tts = FlutterTts();
Future<void> speak(String t) async {
  await tts.setLanguage('ar-SA');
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

class _AzzouzBoyState extends State<AzzouzBoy>
    with SingleTickerProviderStateMixin {
  late final AnimationController c;
  String? bubble;
  Timer? timer;
  Timer? frameTimer;
  bool frame = false;
  int phraseIndex = 0;
  final phrases = [
    'أهلاً بيك! أنا عزوز 👋',
    'يلا نلعب ونتعلم سوا!',
    'انت شاطر أوي ⭐',
    'دوس عليا تاني!',
    'أنا بحبك يا بطل ❤️',
    'ركز معايا وهتكسب!',
    'برافو عليك، كمل كده!',
  ];

  @override
  void initState() {
    super.initState();
    c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    if (widget.autoTalk) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _talk());
    }
  }

  void _talk() {
    final text = phrases[phraseIndex % phrases.length];
    phraseIndex++;
    speak(text.replaceAll(RegExp(r'[👋⭐❤️]'), ''));
    setState(() => bubble = text);
    frameTimer?.cancel();
    frameTimer = Timer.periodic(const Duration(milliseconds: 180), (_) {
      if (mounted) setState(() => frame = !frame);
    });
    timer?.cancel();
    timer = Timer(const Duration(seconds: 3), () {
      frameTimer?.cancel();
      if (mounted) {
        setState(() {
          bubble = null;
          frame = false;
        });
      }
    });
  }

  @override
  void dispose() {
    c.dispose();
    timer?.cancel();
    frameTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _talk,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: c,
            builder: (_, child) {
              final t = c.value;
              return Transform.translate(
                offset: Offset(0, -10 * t),
                child: Transform.rotate(
                  angle: (t - 0.5) * 0.08,
                  child: Transform.scale(
                      scale: bubble != null ? 1 + 0.05 * t : 1, child: child),
                ),
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(widget.size / 3),
              child: Image.asset(
                frame ? 'assets/azzouz2.png' : 'assets/azzouz.png',
                width: widget.size,
                height: widget.size,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Text('👦',
                    style: TextStyle(fontSize: widget.size * 0.8)),
              ),
            ),
          ),
          if (bubble != null)
            Positioned(
              top: -52,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.deepPurple, width: 2),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 6)
                  ],
                ),
                child: Text(bubble!,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.bold)),
              ),
            ),
        ],
      ),
    );
  }
}

void celebrate(BuildContext context, String name) {
  speak('برافو يا $name');
  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
      builder: (_) => Fireworks(name: name, onDone: () => entry.remove()));
  overlay.insert(entry);
}

class Fireworks extends StatefulWidget {
  final String name;
  final VoidCallback onDone;
  const Fireworks({super.key, required this.name, required this.onDone});
  @override
  State<Fireworks> createState() => _FireworksState();
}

class _FireworksState extends State<Fireworks>
    with SingleTickerProviderStateMixin {
  late final AnimationController c;
  @override
  void initState() {
    super.initState();
    c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1900))
      ..forward().whenComplete(widget.onDone);
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: AnimatedBuilder(
          animation: c,
          builder: (_, __) => Stack(children: [
            Positioned.fill(
                child: CustomPaint(painter: _FirePainter(c.value))),
            Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
              const AzzouzBoy(size: 150),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30)),
                child: Text('🎉 برافو يا ${widget.name} 🎉',
                    style: const TextStyle(
                        fontSize: 30, fontWeight: FontWeight.bold)),
              ),
            ])),
          ]),
        ),
      );
}

class _FirePainter extends CustomPainter {
  final double t;
  _FirePainter(this.t);
  @override
  void paint(Canvas canvas, Size size) {
    final rnd = Random(7);
    final colors = [
      Colors.red, Colors.orange, Colors.yellow, Colors.green,
      Colors.blue, Colors.purple, Colors.pink
    ];
    for (int burst = 0; burst < 7; burst++) {
      final center = Offset(size.width * (0.15 + rnd.nextDouble() * 0.7),
          size.height * (0.15 + rnd.nextDouble() * 0.45));
      for (int i = 0; i < 28; i++) {
        final angle = i / 28 * 2 * pi;
        final dist = 130 * t;
        final p =
            center + Offset(cos(angle) * dist, sin(angle) * dist + 60 * t * t);
        canvas.drawCircle(
            p,
            5 * (1 - t) + 1,
            Paint()
              ..color =
                  colors[(burst + i) % colors.length].withOpacity(1 - t));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FirePainter old) => old.t != t;
}

class StartPage extends StatefulWidget {
  const StartPage({super.key});
  @override
  State<StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> {
  final nameCtrl = TextEditingController();
  int age = 4;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      nameCtrl.text = p.getString('name') ?? '';
      age = p.getInt('age') ?? 4;
    });
  }

  Future<void> _start() async {
    final name = nameCtrl.text.trim().isEmpty ? 'بطل' : nameCtrl.text.trim();
    final p = await SharedPreferences.getInstance();
    await p.setString('name', name);
    await p.setInt('age', age);
    if (!mounted) return;
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => HomePage(name: name, age: age)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFFFF3E0),
        body: SafeArea(
            child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const SizedBox(height: 40),
            const AzzouzBoy(size: 190, autoTalk: true),
            const SizedBox(height: 12),
            const Text('أهلاً بيك مع عزوز',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(
                controller: nameCtrl,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24),
                decoration: InputDecoration(
                    hintText: 'اسمك إيه؟',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20)))),
            const SizedBox(height: 16),
            const Text('عمرك كام؟', style: TextStyle(fontSize: 22)),
            Wrap(
                spacing: 10,
                children: [3, 4, 5, 6, 7, 8]
                    .map((a) => ChoiceChip(
                        label: Text('$a', style: const TextStyle(fontSize: 22)),
                        selected: age == a,
                        onSelected: (_) => setState(() => age = a)))
                    .toList()),
            const SizedBox(height: 24),
            FilledButton(
                onPressed: _start,
                style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 50, vertical: 16)),
                child:
                    const Text('يلا نلعب ▶', style: TextStyle(fontSize: 26))),
          ]),
        )),
      );
}

class HomePage extends StatelessWidget {
  final String name;
  final int age;
  const HomePage({super.key, required this.name, required this.age});
  @override
  Widget build(BuildContext context) {
    final items = [
      ('🔤', 'الحروف', Colors.pink, LettersPage(name: name, age: age)),
      ('🔢', 'الأرقام', Colors.blue, NumbersPage(name: name, age: age)),
      ('✏️', 'اكتب وارسم', Colors.green, FreeWritePage(name: name)),
      ('🧩', 'طابِق', Colors.orange, MatchPage(name: name)),
      ('➕', 'حساب', Colors.purple, MathPage(name: name, age: age)),
    ];
    return Scaffold(
      backgroundColor: const Color(0xFFE3F2FD),
      appBar: AppBar(title: Text('أهلاً يا $name 👋')),
      body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            const SizedBox(height: 30),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const AzzouzBoy(size: 90),
              const SizedBox(width: 14),
              Text('هنلعب إيه\nالنهارده يا $name؟',
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 18),
            Expanded(
                child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    children: items
                        .map((e) => Material(
                            color: e.$3,
                            borderRadius: BorderRadius.circular(28),
                            child: InkWell(
                                borderRadius: BorderRadius.circular(28),
                                onTap: () {
                                  speak(e.$2);
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) => e.$4));
                                },
                                child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(e.$1,
                                          style:
                                              const TextStyle(fontSize: 58)),
                                      Text(e.$2,
                                          style: const TextStyle(
                                              fontSize: 28,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold)),
                                    ]))))
                        .toList())),
          ])),
    );
  }
}

const letters = [
  ('ا', 'أسد', '🦁'), ('ب', 'بطة', '🦆'), ('ت', 'تفاح', '🍎'),
  ('ث', 'ثعلب', '🦊'), ('ج', 'جمل', '🐪'), ('ح', 'حصان', '🐴'),
  ('خ', 'خروف', '🐑'), ('د', 'دجاجة', '🐔'), ('ذ', 'ذئب', '🐺'),
  ('ر', 'رمان', '🍎'), ('ز', 'زرافة', '🦒'), ('س', 'سمكة', '🐟'),
  ('ش', 'شمس', '☀️'), ('ص', 'صقر', '🦅'), ('ض', 'ضفدع', '🐸'),
  ('ط', 'طيارة', '✈️'), ('ظ', 'ظبي', '🦌'), ('ع', 'عنب', '🍇'),
  ('غ', 'غيمة', '☁️'), ('ف', 'فيل', '🐘'), ('ق', 'قمر', '🌙'),
  ('ك', 'كتاب', '📖'), ('ل', 'ليمون', '🍋'), ('م', 'موز', '🍌'),
  ('ن', 'نجمة', '⭐'), ('هـ', 'هدهد', '🐦'), ('و', 'وردة', '🌹'),
  ('ي', 'يد', '✋'),
];

class LettersPage extends StatelessWidget {
  final String name;
  final int age;
  const LettersPage({super.key, required this.name, required this.age});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('الحروف 🔤')),
        body: GridView.builder(
            padding: const EdgeInsets.all(14),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4, mainAxisSpacing: 10, crossAxisSpacing: 10),
            itemCount: letters.length,
            itemBuilder: (_, i) => Material(
                color: Colors.primaries[i % Colors.primaries.length].shade100,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                LetterPage(name: name, age: age, index: i))),
                    child: Center(
                        child: Text(letters[i].$1,
                            style: const TextStyle(
                                fontSize: 40, fontWeight: FontWeight.bold)))))),
      );
}

class LetterPage extends StatelessWidget {
  final String name;
  final int age;
  final int index;
  const LetterPage(
      {super.key, required this.name, required this.age, required this.index});
  @override
  Widget build(BuildContext context) {
    final l = letters[index];
    return Scaffold(
      appBar: AppBar(title: Text('حرف ${l.$1}')),
      body: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(children: [
            const SizedBox(height: 30),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const AzzouzBoy(size: 80),
              const SizedBox(width: 12),
              Text(l.$3, style: const TextStyle(fontSize: 80)),
            ]),
            Text('${l.$1} ... ${l.$2}',
                style:
                    const TextStyle(fontSize: 44, fontWeight: FontWeight.bold)),
            FilledButton.icon(
                onPressed: () => speak('حرف ${l.$1}، ${l.$2}'),
                icon: const Icon(Icons.volume_up),
                label: const Text('اسمع', style: TextStyle(fontSize: 22))),
            const SizedBox(height: 14),
            const Text('امشي بإصبعك على الحرف 👇',
                style: TextStyle(fontSize: 22)),
            const SizedBox(height: 8),
            WritingCanvas(
                target: l.$1,
                age: age,
                onSuccess: () => celebrate(context, name)),
            const SizedBox(height: 14),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              if (index > 0)
                FilledButton(
                    onPressed: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (_) => LetterPage(
                                name: name, age: age, index: index - 1))),
                    child: const Text('اللي قبله'))
              else
                const SizedBox(),
              if (index < letters.length - 1)
                FilledButton(
                    onPressed: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (_) => LetterPage(
                                name: name, age: age, index: index + 1))),
                    child: const Text('اللي بعده ▶')),
            ]),
          ])),
    );
  }
}

const numberWords = [
  'صفر', 'واحد', 'اتنين', 'تلاتة', 'أربعة', 'خمسة', 'ستة', 'سبعة',
  'تمانية', 'تسعة', 'عشرة', 'حداشر', 'اتناشر', 'تلتاشر', 'أربعتاشر',
  'خمستاشر', 'ستاشر', 'سبعتاشر', 'تمنتاشر', 'تسعتاشر', 'عشرين'
];

class NumbersPage extends StatelessWidget {
  final String name;
  final int age;
  const NumbersPage({super.key, required this.name, required this.age});
  @override
  Widget build(BuildContext context) {
    final maxN = age <= 4 ? 10 : 20;
    return Scaffold(
      appBar: AppBar(title: const Text('الأرقام 🔢')),
      body: GridView.builder(
          padding: const EdgeInsets.all(14),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4, mainAxisSpacing: 10, crossAxisSpacing: 10),
          itemCount: maxN + 1,
          itemBuilder: (_, i) => Material(
              color: Colors.blue.shade100,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              NumberPage(name: name, age: age, number: i))),
                  child: Center(
                      child: Text('$i',
                          style: const TextStyle(
                              fontSize: 40, fontWeight: FontWeight.bold)))))),
    );
  }
}

class NumberPage extends StatelessWidget {
  final String name;
  final int age;
  final int number;
  const NumberPage(
      {super.key, required this.name, required this.age, required this.number});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('رقم $number')),
        body: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(children: [
              const SizedBox(height: 30),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const AzzouzBoy(size: 80),
                const SizedBox(width: 16),
                Text('$number',
                    style: const TextStyle(
                        fontSize: 90, fontWeight: FontWeight.bold)),
              ]),
              Text(numberWords[number], style: const TextStyle(fontSize: 36)),
              Wrap(
                  alignment: WrapAlignment.center,
                  children: List.generate(number,
                      (_) => const Text('⭐', style: TextStyle(fontSize: 36)))),
              FilledButton.icon(
                  onPressed: () => speak(numberWords[number]),
                  icon: const Icon(Icons.volume_up),
                  label: const Text('اسمع', style: TextStyle(fontSize: 22))),
              const SizedBox(height: 12),
              const Text('امشي بإصبعك على الرقم 👇',
                  style: TextStyle(fontSize: 22)),
              const SizedBox(height: 8),
              WritingCanvas(
                  target: '$number',
                  age: age,
                  onSuccess: () => celebrate(context, name)),
            ])),
      );
}

class WritingCanvas extends StatefulWidget {
  final String? target;
  final int age;
  final VoidCallback? onSuccess;
  const WritingCanvas({super.key, this.target, this.age = 5, this.onSuccess});
  @override
  State<WritingCanvas> createState() => _WritingCanvasState();
}

class _WritingCanvasState extends State<WritingCanvas> {
  final List<Offset?> points = [];
  final List<bool> near = [];
  bool done = false;
  bool _isNear(Offset p, Size size) {
    if (widget.target == null) return true;
    final box = Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: size.width * 0.62,
        height: size.height * 0.78);
    return box.inflate(widget.age <= 4 ? 45 : 28).contains(p);
  }

  void _add(Offset p, Size size) {
    setState(() {
      points.add(p);
      near.add(_isNear(p, size));
    });
    if (done || widget.target == null) return;
    final good = near.where((e) => e).length;
    final need = widget.age <= 4 ? 25 : 55;
    if (good >= need && good / max(1, near.length) > 0.55) {
      done = true;
      widget.onSuccess?.call();
    }
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        Container(
            height: 320,
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.deepPurple, width: 3)),
            child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: LayoutBuilder(builder: (_, cons) {
                  final size = Size(cons.maxWidth, cons.maxHeight);
                  return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanStart: (d) => _add(d.localPosition, size),
                      onPanUpdate: (d) => _add(d.localPosition, size),
                      onPanEnd: (_) => setState(() {
                            points.add(null);
                            near.add(false);
                          }),
                      child: CustomPaint(
                          size: size,
                          painter: _WritePainter(points, near, widget.target,
                              widget.target == null)));
                }))),
        const SizedBox(height: 8),
        OutlinedButton.icon(
            onPressed: () => setState(() {
                  points.clear();
                  near.clear();
                  done = false;
                }),
            icon: const Icon(Icons.delete),
            label: const Text('امسح وابدأ تاني')),
      ]);
}

class _WritePainter extends CustomPainter {
  final List<Offset?> points;
  final List<bool> near;
  final String? target;
  final bool free;
  _WritePainter(this.points, this.near, this.target, this.free);
  @override
  void paint(Canvas canvas, Size size) {
    if (target != null) {
      final tp = TextPainter(
          text: TextSpan(
              text: target,
              style: TextStyle(
                  fontSize: size.height * 0.72,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade300)),
          textDirection: TextDirection.rtl)
        ..layout();
      tp.paint(canvas,
          Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2));
    }
    for (int i = 0; i < points.length - 1; i++) {
      final a = points[i], b = points[i + 1];
      if (a == null || b == null) continue;
      canvas.drawLine(
          a,
          b,
          Paint()
            ..color = free
                ? Colors.deepPurple
                : (near[i] ? Colors.green : Colors.red)
            ..strokeWidth = 22
            ..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(covariant _WritePainter old) => true;
}

class FreeWritePage extends StatelessWidget {
  final String name;
  const FreeWritePage({super.key, required this.name});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('اكتب وارسم ✏️')),
        body: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(children: [
              const SizedBox(height: 30),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const AzzouzBoy(size: 80),
                const SizedBox(width: 12),
                Text('ارسم أي حاجة يا $name',
                    style: const TextStyle(fontSize: 24)),
              ]),
              const SizedBox(height: 14),
              const WritingCanvas(),
              const SizedBox(height: 14),
              FilledButton(
                  onPressed: () => celebrate(context, name),
                  child:
                      const Text('خلصت 🎉', style: TextStyle(fontSize: 24))),
            ])),
      );
}

class MatchPage extends StatefulWidget {
  final String name;
  const MatchPage({super.key, required this.name});
  @override
  State<MatchPage> createState() => _MatchPageState();
}

class _MatchPageState extends State<MatchPage> {
  late List<int> options;
  late int answer;
  final rnd = Random();
  @override
  void initState() {
    super.initState();
    _new();
  }

  void _new() {
    answer = rnd.nextInt(letters.length);
    options = {
      answer,
      rnd.nextInt(letters.length),
      rnd.nextInt(letters.length),
      rnd.nextInt(letters.length)
    }.toList();
    while (options.length < 4) {
      final x = rnd.nextInt(letters.length);
      if (!options.contains(x)) options.add(x);
    }
    options.shuffle();
  }

  @override
  Widget build(BuildContext context) {
    final l = letters[answer];
    return Scaffold(
      appBar: AppBar(title: const Text('طابِق 🧩')),
      body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            const SizedBox(height: 30),
            const AzzouzBoy(size: 100),
            Text(l.$3, style: const TextStyle(fontSize: 90)),
            Text('${l.$2} بتبدأ بحرف إيه؟',
                style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 20),
            GridView.count(
                shrinkWrap: true,
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                children: options
                    .map((i) => FilledButton(
                        onPressed: () {
                          if (i == answer) {
                            celebrate(context, widget.name);
                            Future.delayed(const Duration(seconds: 2), () {
                              if (mounted) setState(_new);
                            });
                          } else {
                            speak('حاول تاني يا ${widget.name}');
                          }
                        },
                        child: Text(letters[i].$1,
                            style: const TextStyle(fontSize: 54))))
                    .toList()),
          ])),
    );
  }
}

class MathPage extends StatefulWidget {
  final String name;
  final int age;
  const MathPage({super.key, required this.name, required this.age});
  @override
  State<MathPage> createState() => _MathPageState();
}

class _MathPageState extends State<MathPage> {
  final rnd = Random();
  late int a, b;
  late List<int> options;
  @override
  void initState() {
    super.initState();
    _new();
  }

  void _new() {
    final maxN = widget.age <= 4 ? 5 : 10;
    a = 1 + rnd.nextInt(maxN);
    b = 1 + rnd.nextInt(maxN);
    options = {a + b, a + b + 1, max(0, a + b - 1), a + b + 2}.toList()
      ..shuffle();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('حساب ➕')),
        body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              const SizedBox(height: 30),
              const AzzouzBoy(size: 100),
              Text('$a + $b = ؟',
                  style: const TextStyle(
                      fontSize: 56, fontWeight: FontWeight.bold)),
              Text('${'🍎' * a}  +  ${'🍎' * b}',
                  style: const TextStyle(fontSize: 30)),
              const SizedBox(height: 24),
              Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: options
                      .map((o) => FilledButton(
                          style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 34, vertical: 18)),
                          onPressed: () {
                            if (o == a + b) {
                              celebrate(context, widget.name);
                              Future.delayed(const Duration(seconds: 2), () {
                                if (mounted) setState(_new);
                              });
                            } else {
                              speak('حاول تاني يا ${widget.name}');
                            }
                          },
                          child: Text('$o',
                              style: const TextStyle(fontSize: 36))))
                      .toList()),
            ])),
      );
}
