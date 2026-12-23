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
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'عزوز',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
      ),
      home: const StartPage(),
    );
  }
}

class AzzouzBoy extends StatefulWidget {
  final double size;
  final bool autoTalk;
  const AzzouzBoy({
    super.key,
    this.size = 120,
    this.autoTalk = false,
  });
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
    'أهلاً بيك! أنا عزوز',
    'يلا نلعب ونتعلم سوا!',
    'انت شاطر أوي',
    'دوس عليا تاني!',
    'أنا بحبك يا بطل',
    'ركز معايا وهتكسب!',
    'برافو عليك، كمل كده!',
  ];

  @override
  void initState() {
    super.initState();
    c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    if (widget.autoTalk) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _talk());
    }
  }

  void _talk() {
    final text = phrases[phraseIndex % phrases.length];
    phraseIndex++;
    speak(text);
    setState(() => bubble = text);
    frameTimer?.cancel();
    frameTimer =
        Timer.periodic(const Duration(milliseconds: 180), (_) {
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
      child: SizedBox(
        width: widget.size + 40,
        height: widget.size + 60,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            AnimatedBuilder(
              animation: c,
              builder: (_, child) {
                return Transform.translate(
                  offset: Offset(0, -8 * c.value),
                  child: child,
                );
              },
              child: Image.asset(
                frame
                    ? 'assets/azzouz2.png'
                    : 'assets/azzouz.png',
                width: widget.size,
                height: widget.size,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Text(
                  '👦',
                  style:
                      TextStyle(fontSize: widget.size * 0.8),
                ),
              ),
            ),
            if (bubble != null)
              Positioned(
                top: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                        color: Colors.deepPurple, width: 2),
                  ),
                  child: Text(
                    bubble!,
                    style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
class StartPage extends StatefulWidget {
  const StartPage({super.key});
  @override
  State<StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> {
  final nameCtrl = TextEditingController();
  int age = 4;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final n = p.getString('name');
    final a = p.getInt('age');
    if (!mounted) return;
    if (n != null && a != null) {
      _go(n, a);
    } else {
      setState(() => loading = false);
    }
  }

  void _go(String n, int a) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomePage(name: n, age: a),
      ),
    );
  }

  Future<void> _start() async {
    final n = nameCtrl.text.trim();
    if (n.isEmpty) {
      speak('اكتب اسمك الأول يا بطل');
      return;
    }
    final p = await SharedPreferences.getInstance();
    await p.setString('name', n);
    await p.setInt('age', age);
    if (mounted) _go(n, age);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFB3E5FC), Color(0xFFFFF9C4)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const AzzouzBoy(size: 170, autoTalk: true),
                const Text(
                  'أهلاً بيك في عالم عزوز! 🎈',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: nameCtrl,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24),
                  decoration: InputDecoration(
                    hintText: 'اسمك ايه يا بطل؟',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'عندك كام سنة؟',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  children: [3, 4, 5, 6].map((a) {
                    return ChoiceChip(
                      label: Text(
                        '$a',
                        style: const TextStyle(fontSize: 22),
                      ),
                      selected: age == a,
                      onSelected: (_) {
                        setState(() => age = a);
                        speak('$a سنين');
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: _start,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 50,
                      vertical: 18,
                    ),
                  ),
                  child: const Text(
                    'يلا نبدأ ▶️',
                    style: TextStyle(fontSize: 26),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void nav(BuildContext context, Widget page) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => page),
  );
}

class HomePage extends StatelessWidget {
  final String name;
  final int age;
  const HomePage({
    super.key,
    required this.name,
    required this.age,
  });

  @override
  Widget build(BuildContext context) {
    final items = <List<Object>>[
      ['🔤', 'الحروف العربية', Colors.orange,
        LettersPage(name: name, age: age, english: false)],
      ['🔡', 'English Letters', Colors.blue,
        LettersPage(name: name, age: age, english: true)],
      ['🔢', 'الأرقام', Colors.green,
        NumbersPage(name: name, age: age)],
      ['🧮', 'الحساب', Colors.purple,
        MathPage(name: name, age: age)],
      ['✏️', 'الكتابة الحرة', Colors.pink,
        FreeWrite(name: name)],
      ['🎴', 'لعبة المطابقة', Colors.teal,
        MatchPage(name: name)],
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text('أهلاً $name 👋'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              final p =
                  await SharedPreferences.getInstance();
              await p.clear();
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const StartPage(),
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const AzzouzBoy(size: 130, autoTalk: true),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              padding: const EdgeInsets.all(16),
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              children: items.map((e) {
                return InkWell(
                  onTap: () {
                    speak(e[1] as String,
                        english: e[1] == 'English Letters');
                    nav(context, e[3] as Widget);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: (e[2] as Color).withOpacity(0.18),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: e[2] as Color,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        Text(
                          e[0] as String,
                          style:
                              const TextStyle(fontSize: 54),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          e[1] as String,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
const arabicLetters = [
  ['ا', 'ألف', 'أسد', '🦁'], ['ب', 'باء', 'بطة', '🦆'],
  ['ت', 'تاء', 'تفاح', '🍎'], ['ث', 'ثاء', 'ثعلب', '🦊'],
  ['ج', 'جيم', 'جمل', '🐪'], ['ح', 'حاء', 'حصان', '🐴'],
  ['خ', 'خاء', 'خروف', '🐑'], ['د', 'دال', 'دجاجة', '🐔'],
  ['ذ', 'ذال', 'ذئب', '🐺'], ['ر', 'راء', 'أرنب', '🐰'],
  ['ز', 'زاي', 'زرافة', '🦒'], ['س', 'سين', 'سمكة', '🐟'],
  ['ش', 'شين', 'شمس', '☀️'], ['ص', 'صاد', 'صقر', '🦅'],
  ['ض', 'ضاد', 'ضفدع', '🐸'], ['ط', 'طاء', 'طائرة', '✈️'],
  ['ظ', 'ظاء', 'ظبي', '🦌'], ['ع', 'عين', 'عنب', '🍇'],
  ['غ', 'غين', 'غيمة', '☁️'], ['ف', 'فاء', 'فيل', '🐘'],
  ['ق', 'قاف', 'قمر', '🌙'], ['ك', 'كاف', 'كتاب', '📚'],
  ['ل', 'لام', 'ليمون', '🍋'], ['م', 'ميم', 'موز', '🍌'],
  ['ن', 'نون', 'نجمة', '⭐'], ['هـ', 'هاء', 'هدية', '🎁'],
  ['و', 'واو', 'وردة', '🌹'], ['ي', 'ياء', 'يد', '✋'],
];

const englishLetters = [
  ['A', 'Apple', '🍎'], ['B', 'Ball', '⚽'],
  ['C', 'Cat', '🐱'], ['D', 'Dog', '🐶'],
  ['E', 'Elephant', '🐘'], ['F', 'Fish', '🐟'],
  ['G', 'Grapes', '🍇'], ['H', 'Horse', '🐴'],
  ['I', 'Ice cream', '🍦'], ['J', 'Juice', '🧃'],
  ['K', 'Kite', '🪁'], ['L', 'Lion', '🦁'],
  ['M', 'Moon', '🌙'], ['N', 'Nose', '👃'],
  ['O', 'Orange', '🍊'], ['P', 'Penguin', '🐧'],
  ['Q', 'Queen', '👸'], ['R', 'Rabbit', '🐰'],
  ['S', 'Sun', '☀️'], ['T', 'Tiger', '🐯'],
  ['U', 'Umbrella', '☂️'], ['V', 'Violin', '🎻'],
  ['W', 'Whale', '🐳'], ['X', 'Box', '📦'],
  ['Y', 'Yo-yo', '🪀'], ['Z', 'Zebra', '🦓'],
];

class LettersPage extends StatelessWidget {
  final String name;
  final int age;
  final bool english;
  const LettersPage({
    super.key,
    required this.name,
    required this.age,
    required this.english,
  });

  @override
  Widget build(BuildContext context) {
    final data = english
        ? englishLetters
            .map((e) => [e[0], e[0], e[1], e[2]])
            .toList()
        : arabicLetters;
    return Scaffold(
      appBar: AppBar(
        title: Text(english ? 'English Letters' : 'الحروف'),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(14),
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
        ),
        itemCount: data.length,
        itemBuilder: (_, i) {
          return FilledButton.tonal(
            onPressed: () {
              nav(
                context,
                LetterPage(
                  name: name,
                  age: age,
                  index: i,
                  english: english,
                ),
              );
            },
            child: Text(
              data[i][0],
              style: const TextStyle(fontSize: 30),
            ),
          );
        },
      ),
    );
  }
}

class LetterPage extends StatefulWidget {
  final String name;
  final int age;
  final int index;
  final bool english;
  const LetterPage({
    super.key,
    required this.name,
    required this.age,
    required this.index,
    required this.english,
  });
  @override
  State<LetterPage> createState() => _LetterPageState();
}

class _LetterPageState extends State<LetterPage> {
  late int i = widget.index;
  bool showWrite = false;

  List<String> get d {
    if (widget.english) {
      final e = englishLetters[i];
      return [e[0], e[0], e[1], e[2]];
    }
    return arabicLetters[i];
  }

  int get len =>
      widget.english ? englishLetters.length : 28;

  void _say() {
    if (widget.english) {
      speak('${d[0]}. ${d[0]} for ${d[2]}',
          english: true);
    } else {
      speak('حرف ${d[1]}. ${d[1]}. ${d[2]}');
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _say());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(d[0])),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              d[0],
              style: const TextStyle(
                fontSize: 130,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            Text(d[3], style: const TextStyle(fontSize: 80)),
            Text(
              widget.english ? d[2] : '${d[1]} : ${d[2]}',
              style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  iconSize: 44,
                  onPressed: i > 0
                      ? () {
                          setState(() {
                            i--;
                            showWrite = false;
                          });
                          _say();
                        }
                      : null,
                  icon: const Icon(Icons.arrow_back),
                ),
                FilledButton(
                  onPressed: _say,
                  child: const Text(
                    '🔊 اسمع',
                    style: TextStyle(fontSize: 22),
                  ),
                ),
                IconButton(
                  iconSize: 44,
                  onPressed: i < len - 1
                      ? () {
                          setState(() {
                            i++;
                            showWrite = false;
                          });
                          _say();
                        }
                      : null,
                  icon: const Icon(Icons.arrow_forward),
                ),
              ],
            ),
            const SizedBox(height: 14),
            FilledButton.tonal(
              onPressed: () {
                nav(
                  context,
                  BoxGame(
                    name: widget.name,
                    index: i,
                    english: widget.english,
                  ),
                );
              },
              child: const Text(
                '🎁 لعبة الصناديق',
                style: TextStyle(fontSize: 22),
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.tonal(
              onPressed: () {
                setState(() => showWrite = !showWrite);
              },
              child: const Text(
                '✏️ اكتب الحرف',
                style: TextStyle(fontSize: 22),
              ),
            ),
            if (showWrite) ...[
              const SizedBox(height: 14),
              WritingCanvas(
                target: d[0],
                age: widget.age,
                english: widget.english,
                onSuccess: () {
                  speak('برافو يا ${widget.name}');
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
class BoxGame extends StatefulWidget {
  final String name;
  final int index;
  final bool english;
  const BoxGame({
    super.key,
    required this.name,
    required this.index,
    required this.english,
  });
  @override
  State<BoxGame> createState() => _BoxGameState();
}

class _BoxGameState extends State<BoxGame> {
  late List<int> options;
  int? opened;
  bool won = false;
  final rnd = Random();

  int get len => widget.english ? 26 : 28;

  String letterOf(int i) {
    return widget.english
        ? englishLetters[i][0]
        : arabicLetters[i][0];
  }

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    final set = <int>{widget.index};
    while (set.length < 4) {
      set.add(rnd.nextInt(len));
    }
    options = set.toList()..shuffle();
    opened = null;
    won = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      speak(
        'فين حرف ${letterOf(widget.index)} يا ${widget.name}؟',
        english: widget.english,
      );
    });
  }

  void _tap(int i) {
    if (won) return;
    setState(() => opened = i);
    if (options[i] == widget.index) {
      setState(() => won = true);
      speak('برافو يا ${widget.name}! لقيته');
    } else {
      speak('لا، دور تاني يا بطل');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('لعبة الصناديق 🎁')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              'فين حرف ${letterOf(widget.index)} ؟',
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: List.generate(4, (i) {
                  final isOpen = opened == i || won;
                  return InkWell(
                    onTap: () => _tap(i),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isOpen
                            ? Colors.amber.shade100
                            : Colors.deepPurple.shade100,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.deepPurple,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          isOpen
                              ? letterOf(options[i])
                              : '🎁',
                          style: const TextStyle(fontSize: 64),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            if (won)
              FilledButton(
                onPressed: () => setState(_newRound),
                child: const Text(
                  'العب تاني 🔁',
                  style: TextStyle(fontSize: 24),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

const numberNames = [
  'صفر', 'واحد', 'اتنين', 'تلاتة', 'أربعة', 'خمسة',
  'ستة', 'سبعة', 'تمانية', 'تسعة', 'عشرة',
];

class NumbersPage extends StatelessWidget {
  final String name;
  final int age;
  const NumbersPage({
    super.key,
    required this.name,
    required this.age,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الأرقام 🔢')),
      body: GridView.builder(
        padding: const EdgeInsets.all(14),
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemCount: 11,
        itemBuilder: (_, i) {
          return FilledButton.tonal(
            onPressed: () {
              nav(
                context,
                NumberPage(name: name, age: age, number: i),
              );
            },
            child: Text(
              '$i',
              style: const TextStyle(fontSize: 36),
            ),
          );
        },
      ),
    );
  }
}

class NumberPage extends StatefulWidget {
  final String name;
  final int age;
  final int number;
  const NumberPage({
    super.key,
    required this.name,
    required this.age,
    required this.number,
  });
  @override
  State<NumberPage> createState() => _NumberPageState();
}

class _NumberPageState extends State<NumberPage> {
  late int n = widget.number;
  bool showWrite = false;

  void _say() {
    speak('رقم ${numberNames[n]}. $n');
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _say());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$n')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              '$n',
              style: const TextStyle(
                fontSize: 120,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            Text(
              numberNames[n],
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              children: List.generate(
                n == 0 ? 1 : n,
                (_) => Text(
                  n == 0 ? '🚫' : '⭐',
                  style: const TextStyle(fontSize: 44),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  iconSize: 44,
                  onPressed: n > 0
                      ? () {
                          setState(() {
                            n--;
                            showWrite = false;
                          });
                          _say();
                        }
                      : null,
                  icon: const Icon(Icons.arrow_back),
                ),
                FilledButton(
                  onPressed: _say,
                  child: const Text(
                    '🔊 اسمع',
                    style: TextStyle(fontSize: 22),
                  ),
                ),
                IconButton(
                  iconSize: 44,
                  onPressed: n < 10
                      ? () {
                          setState(() {
                            n++;
                            showWrite = false;
                          });
                          _say();
                        }
                      : null,
                  icon: const Icon(Icons.arrow_forward),
                ),
              ],
            ),
            const SizedBox(height: 14),
            FilledButton.tonal(
              onPressed: () {
                setState(() => showWrite = !showWrite);
              },
              child: const Text(
                '✏️ اكتب الرقم',
                style: TextStyle(fontSize: 22),
              ),
            ),
            if (showWrite) ...[
              const SizedBox(height: 14),
              WritingCanvas(
                target: '$n',
                age: widget.age,
                onSuccess: () {
                  speak('برافو يا ${widget.name}');
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
class MathPage extends StatefulWidget {
  final String name;
  final int age;
  const MathPage({
    super.key,
    required this.name,
    required this.age,
  });
  @override
  State<MathPage> createState() => _MathPageState();
}

class _MathPageState extends State<MathPage> {
  final rnd = Random();
  int a = 1;
  int b = 1;
  bool plus = true;
  List<int> options = [];
  int score = 0;
  int? wrong;

  int get maxN => widget.age <= 4 ? 5 : 10;
  int get answer => plus ? a + b : a - b;

  @override
  void initState() {
    super.initState();
    _newQ();
  }

  void _newQ() {
    plus = widget.age >= 5 && rnd.nextBool();
    a = 1 + rnd.nextInt(maxN);
    b = 1 + rnd.nextInt(maxN);
    if (!plus && b > a) {
      final t = a;
      a = b;
      b = t;
    }
    final set = <int>{answer};
    while (set.length < 3) {
      final v = answer + rnd.nextInt(5) - 2;
      if (v >= 0) set.add(v);
    }
    options = set.toList()..shuffle();
    wrong = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      speak('$a ${plus ? 'زائد' : 'ناقص'} $b يساوي كام؟');
    });
  }

  void _tap(int v) {
    if (v == answer) {
      setState(() => score++);
      speak('صح! برافو يا ${widget.name}');
      Future.delayed(
        const Duration(milliseconds: 900),
        () {
          if (mounted) setState(_newQ);
        },
      );
    } else {
      setState(() => wrong = v);
      speak('حاول تاني يا بطل');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('الحساب 🧮  ⭐ $score')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const AzzouzBoy(size: 110),
            Text(
              '$a ${plus ? '+' : '-'} $b = ؟',
              style: const TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                ...List.generate(
                  a,
                  (_) => const Text('🍎',
                      style: TextStyle(fontSize: 36)),
                ),
                Text(
                  plus ? ' ➕ ' : ' ➖ ',
                  style: const TextStyle(fontSize: 30),
                ),
                ...List.generate(
                  b,
                  (_) => const Text('🍎',
                      style: TextStyle(fontSize: 36)),
                ),
              ],
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceEvenly,
              children: options.map((v) {
                return FilledButton(
                  onPressed: () => _tap(v),
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        wrong == v ? Colors.red : null,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 34,
                      vertical: 22,
                    ),
                  ),
                  child: Text(
                    '$v',
                    style: const TextStyle(fontSize: 34),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class FreeWrite extends StatelessWidget {
  final String name;
  const FreeWrite({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الكتابة الحرة ✏️')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'ارسم واكتب براحتك يا $name 🎨',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Expanded(child: WritingCanvas(target: '')),
          ],
        ),
      ),
    );
  }
}

class MatchPage extends StatefulWidget {
  final String name;
  const MatchPage({super.key, required this.name});
  @override
  State<MatchPage> createState() => _MatchPageState();
}

class _MatchPageState extends State<MatchPage> {
  final emojis = ['🦁', '🍎', '🐶', '⭐', '🚗', '🍌'];
  late List<String> cards;
  final opened = <int>{};
  final matched = <int>{};
  int? first;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  void _newGame() {
    cards = [...emojis, ...emojis]..shuffle();
    opened.clear();
    matched.clear();
    first = null;
    busy = false;
  }

  void _tap(int i) {
    if (busy ||
        opened.contains(i) ||
        matched.contains(i)) {
      return;
    }
    setState(() => opened.add(i));
    if (first == null) {
      first = i;
      return;
    }
    if (cards[first!] == cards[i]) {
      matched.addAll([first!, i]);
      first = null;
      speak('برافو! لقيت اتنين زي بعض');
      if (matched.length == cards.length) {
        Future.delayed(
          const Duration(milliseconds: 600),
          () {
            if (!mounted) return;
            nav(
              context,
              Fireworks(
                name: widget.name,
                onDone: () {
                  Navigator.pop(context);
                  setState(_newGame);
                },
              ),
            );
          },
        );
      }
    } else {
      busy = true;
      final f = first!;
      first = null;
      Future.delayed(
        const Duration(milliseconds: 900),
        () {
          if (!mounted) return;
          setState(() {
            opened.remove(f);
            opened.remove(i);
            busy = false;
          });
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('لعبة المطابقة 🎴')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemCount: cards.length,
        itemBuilder: (_, i) {
          final show =
              opened.contains(i) || matched.contains(i);
          return InkWell(
            onTap: () => _tap(i),
            child: Container(
              decoration: BoxDecoration(
                color: matched.contains(i)
                    ? Colors.green.shade100
                    : Colors.orange.shade100,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.orange,
                  width: 2,
                ),
              ),
              child: Center(
                child: Text(
                  show ? cards[i] : '❓',
                  style: const TextStyle(fontSize: 52),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
class WritingCanvas extends StatefulWidget {
  final String target;
  final int age;
  final bool english;
  final VoidCallback? onSuccess;
  const WritingCanvas({
    super.key,
    required this.target,
    this.age = 5,
    this.english = false,
    this.onSuccess,
  });
  @override
  State<WritingCanvas> createState() =>
      _WritingCanvasState();
}

class _WritingCanvasState extends State<WritingCanvas> {
  final strokes = <List<Offset>>[];
  Color color = Colors.deepPurple;
  double width = 10;
  String? msg;
  final colors = [
    Colors.deepPurple,
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.pink,
  ];

  double get need {
    if (widget.age <= 3) return 0.25;
    if (widget.age == 4) return 0.40;
    return 0.55;
  }

  Future<void> _check() async {
    if (widget.target.isEmpty || strokes.isEmpty) return;
    const size = Size(320, 320);
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec);
    final tp = TextPainter(
      text: TextSpan(
        text: widget.target,
        style: const TextStyle(
          fontSize: 240,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
      textDirection:
          widget.english ? TextDirection.ltr : TextDirection.rtl,
    )..layout();
    tp.paint(
      canvas,
      Offset(
        (size.width - tp.width) / 2,
        (size.height - tp.height) / 2,
      ),
    );
    final img = await rec
        .endRecording()
        .toImage(size.width.toInt(), size.height.toInt());
    final data =
        await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (data == null) return;
    final bytes = data.buffer.asUint8List();

    bool isInk(double x, double y) {
      final ix = x.round();
      final iy = y.round();
      if (ix < 0 || iy < 0 || ix >= 320 || iy >= 320) {
        return false;
      }
      return bytes[(iy * 320 + ix) * 4 + 3] > 40;
    }

    int total = 0;
    int hit = 0;
    for (final s in strokes) {
      for (final p in s) {
        total++;
        bool ok = false;
        for (int dx = -14; dx <= 14 && !ok; dx += 7) {
          for (int dy = -14; dy <= 14; dy += 7) {
            if (isInk(p.dx + dx, p.dy + dy)) {
              ok = true;
              break;
            }
          }
        }
        if (ok) hit++;
      }
    }
    final ratio = total == 0 ? 0 : hit / total;
    if (ratio >= need) {
      setState(() => msg = '🎉 برافو! كتبتها صح');
      widget.onSuccess?.call();
    } else {
      setState(() => msg = 'قربت! امشِ على الحرف نفسه 💪');
      speak('قربت يا بطل، امشي على الحرف نفسه');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 320,
          height: 320,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.deepPurple,
              width: 2,
            ),
          ),
          child: Stack(
            children: [
              if (widget.target.isNotEmpty)
                Center(
                  child: Text(
                    widget.target,
                    style: TextStyle(
                      fontSize: 240,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.withOpacity(0.25),
                    ),
                  ),
                ),
              GestureDetector(
                onPanStart: (d) {
                  setState(() {
                    strokes.add([d.localPosition]);
                  });
                },
                onPanUpdate: (d) {
                  setState(() {
                    strokes.last.add(d.localPosition);
                  });
                },
                onPanEnd: (_) => _check(),
                child: CustomPaint(
                  size: const Size(320, 320),
                  painter: _Painter(strokes, color, width),
                ),
              ),
            ],
          ),
        ),
        if (msg != null) ...[
          const SizedBox(height: 8),
          Text(
            msg!,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ...colors.map((c) {
              return Padding(
                padding: const EdgeInsets.all(4),
                child: InkWell(
                  onTap: () => setState(() => color = c),
                  child: CircleAvatar(
                    backgroundColor: c,
                    radius: color == c ? 18 : 14,
                  ),
                ),
              );
            }),
            IconButton(
              icon: const Icon(Icons.undo, size: 32),
              onPressed: () {
                setState(() {
                  if (strokes.isNotEmpty) {
                    strokes.removeLast();
                  }
                });
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete, size: 32),
              onPressed: () {
                setState(() {
                  strokes.clear();
                  msg = null;
                });
              },
            ),
          ],
        ),
        Slider(
          value: width,
          min: 4,
          max: 24,
          onChanged: (v) => setState(() => width = v),
        ),
      ],
    );
  }
}

class _Painter extends CustomPainter {
  final List<List<Offset>> strokes;
  final Color color;
  final double width;
  _Painter(this.strokes, this.color, this.width);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final s in strokes) {
      if (s.length == 1) {
        canvas.drawCircle(
          s.first,
          width / 2,
          Paint()..color = color,
        );
      } else {
        final path = Path()..moveTo(s.first.dx, s.first.dy);
        for (final p in s.skip(1)) {
          path.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Painter old) => true;
}

class Fireworks extends StatefulWidget {
  final String name;
  final VoidCallback onDone;
  const Fireworks({
    super.key,
    required this.name,
    required this.onDone,
  });
  @override
  State<Fireworks> createState() => _FireworksState();
}

class _FireworksState extends State<Fireworks>
    with SingleTickerProviderStateMixin {
  late final AnimationController c;
  final rnd = Random();
  late final List<List<double>> parts;

  @override
  void initState() {
    super.initState();
    parts = List.generate(90, (_) {
      return [
        rnd.nextDouble(),
        rnd.nextDouble(),
        rnd.nextDouble() * 6.28,
        0.3 + rnd.nextDouble(),
      ];
    });
    c = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..forward();
    speak('مبروك يا ${widget.name}! كسبت اللعبة');
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo.shade900,
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: c,
            builder: (_, __) {
              return CustomPaint(
                size: Size.infinite,
                painter: _FirePainter(parts, c.value),
              );
            },
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const AzzouzBoy(size: 150),
                Text(
                  '🎉 مبروك يا ${widget.name}! 🎉',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: widget.onDone,
                  child: const Text(
                    'العب تاني 🔁',
                    style: TextStyle(fontSize: 24),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FirePainter extends CustomPainter {
  final List<List<double>> parts;
  final double t;
  _FirePainter(this.parts, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final cols = [
      Colors.yellow,
      Colors.pink,
      Colors.cyan,
      Colors.green,
      Colors.orange,
    ];
    for (int i = 0; i < parts.length; i++) {
      final p = parts[i];
      final cx = p[0] * size.width;
      final cy = p[1] * size.height * 0.7;
      final r = t * 90 * p[3];
      final x = cx + cos(p[2]) * r;
      final y = cy + sin(p[2]) * r + t * t * 60;
      canvas.drawCircle(
        Offset(x, y),
        4 * (1 - t) + 1,
        Paint()
          ..color = cols[i % cols.length]
              .withOpacity(1 - t * 0.7),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FirePainter old) => true;
}
