import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';

String childName = '';
bool childIsBoy = true;
int childAge = 5;
bool hasProfile = false;
int arUnlocked = 0, enUnlocked = 0, numLevel = 1;
double ttsVolume = 1.0;

String get writeCmd => childIsBoy ? 'اكتب يا $childName' : 'اكتبي يا $childName';
String get sayCmd => childIsBoy ? 'قول يا $childName' : 'قولي يا $childName';
String get bravo => 'برافو يا $childName';
String get tryAgain => childIsBoy ? 'حاول تاني يا $childName' : 'حاولي تاني يا $childName';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final p = await SharedPreferences.getInstance();
  childName = p.getString('name') ?? '';
  childIsBoy = p.getBool('isBoy') ?? true;
  childAge = p.getInt('age') ?? 5;
  arUnlocked = p.getInt('arUnlocked') ?? 0;
  enUnlocked = p.getInt('enUnlocked') ?? 0;
  numLevel = p.getInt('numLevel') ?? 1;
  ttsVolume = p.getDouble('ttsVolume') ?? 1.0;
  hasProfile = childName.isNotEmpty;
  runApp(const AzzouzApp());
}

final tts = FlutterTts();
Future<void> speak(String text, String lang) async {
  await tts.stop();
  await tts.setLanguage(lang == 'ar' ? 'ar-SA' : lang);
  await tts.setVolume(ttsVolume);
  await tts.setPitch(1.1);
  await tts.setSpeechRate(0.42);
  await tts.speak(text);
}

class Item {
  final String letter, word, emoji;
  const Item(this.letter, this.word, this.emoji);
}

const arabic = <Item>[
  Item('أ','أسد','🦁'),Item('ب','بطة','🦆'),Item('ت','تفاح','🍎'),Item('ث','ثعلب','🦊'),
  Item('ج','جمل','🐪'),Item('ح','حصان','🐴'),Item('خ','خروف','🐑'),Item('د','دجاجة','🐔'),
  Item('ذ','ذئب','🐺'),Item('ر','أرنب','🐰'),Item('ز','زرافة','🦒'),Item('س','سمكة','🐠'),
  Item('ش','شمس','☀️'),Item('ص','صقر','🦅'),Item('ض','ضفدع','🐸'),Item('ط','طائرة','✈️'),
  Item('ظ','ظبي','🦌'),Item('ع','عنب','🍇'),Item('غ','غيمة','☁️'),Item('ف','فيل','🐘'),
  Item('ق','قمر','🌙'),Item('ك','كتاب','📖'),Item('ل','ليمون','🍋'),Item('م','موز','🍌'),
  Item('ن','نجمة','⭐'),Item('ه','هدية','🎁'),Item('و','وردة','🌹'),Item('ي','يد','✋'),
];

const arabicNames = ['الألف','الباء','التاء','الثاء','الجيم','الحاء','الخاء','الدال','الذال','الراء','الزاي','السين','الشين','الصاد','الضاد','الطاء','الظاء','العين','الغين','الفاء','القاف','الكاف','اللام','الميم','النون','الهاء','الواو','الياء'];

const english = <Item>[
  Item('A','Apple','🍎'),Item('B','Ball','⚽'),Item('C','Cat','🐱'),Item('D','Dog','🐶'),
  Item('E','Elephant','🐘'),Item('F','Fish','🐠'),Item('G','Grapes','🍇'),Item('H','Horse','🐴'),
  Item('I','Ice cream','🍦'),Item('J','Juice','🧃'),Item('K','Kite','🪁'),Item('L','Lion','🦁'),
  Item('M','Moon','🌙'),Item('N','Nose','👃'),Item('O','Orange','🍊'),Item('P','Penguin','🐧'),
  Item('Q','Queen','👸'),Item('R','Rabbit','🐰'),Item('S','Sun','☀️'),Item('T','Tiger','🐯'),
  Item('U','Umbrella','☂️'),Item('V','Violin','🎻'),Item('W','Whale','🐳'),Item('X','Xylophone','🎵'),
  Item('Y','Yo-yo','🪀'),Item('Z','Zebra','🦓'),
];

const colors = [Colors.red,Colors.orange,Colors.green,Colors.blue,Colors.purple,Colors.pink,Colors.teal];
const countEmojis = ['🍎','🍌','🍇','🐰','🐱','🦆','⭐','🍓','🐠','🌹'];

class AzzouzBoy extends StatefulWidget {
  final double size;
  const AzzouzBoy({super.key, this.size = 110});
  @override
  State<AzzouzBoy> createState() => _AzzouzBoyState();
}

class _AzzouzBoyState extends State<AzzouzBoy> with SingleTickerProviderStateMixin {
  late final AnimationController c;
  @override
  void initState() {
    super.initState();
    c = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
  }
  @override
  void dispose() { c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: c,
    builder: (_, __) {
      final v = c.value;
      return Transform.translate(
        offset: Offset((v - 0.5) * 56, -sin(v * pi) * 20),
        child: Transform.rotate(angle: (v - 0.5) * 0.22,
          child: Text('👦', style: TextStyle(fontSize: widget.size))),
      );
    },
  );
}

class AzzouzApp extends StatelessWidget {
  const AzzouzApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'عزوز',
    theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.orange),
    home: hasProfile ? const HomePage() : const RegisterPage(),
  );
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nameCtrl = TextEditingController();
  int age = 5;
  bool isBoy = true;

  Future<void> save() async {
    if (nameCtrl.text.trim().isEmpty) return;
    childName = nameCtrl.text.trim();
    childAge = age;
    childIsBoy = isBoy;
    hasProfile = true;
    final p = await SharedPreferences.getInstance();
    await p.setString('name', childName);
    await p.setBool('isBoy', isBoy);
    await p.setInt('age', age);
    speak('أهلا يا $childName، أنا عزوز، يلا نتعلم ونلعب', 'ar');
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage()));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFFFF6E5),
    body: SafeArea(child: SingleChildScrollView(child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(children: [
        const SizedBox(height: 20),
        const AzzouzBoy(size: 120),
        const Text('أنا عزوز 👦', style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
        const Text('اسمك إيه؟', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        TextField(controller: nameCtrl, textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 32),
          decoration: InputDecoration(hintText: 'اكتب اسمك هنا', filled: true, fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)))),
        const SizedBox(height: 24),
        const Text('عمرك كام سنة؟', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        Wrap(spacing: 10, children: [
          for (var a = 2; a <= 8; a++)
            ChoiceChip(label: Text('$a', style: const TextStyle(fontSize: 28)),
              selected: age == a, onSelected: (_) => setState(() => age = a)),
        ]),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (final boy in [true, false])
            Padding(padding: const EdgeInsets.all(8), child: ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(140, 120),
                backgroundColor: isBoy == boy ? Colors.orange : Colors.grey.shade300,
                foregroundColor: Colors.white),
              onPressed: () => setState(() => isBoy = boy),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(boy ? '👦' : '👧', style: const TextStyle(fontSize: 52)),
                Text(boy ? 'ولد' : 'بنت', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              ]))),
        ]),
        const SizedBox(height: 24),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white,
            minimumSize: const Size(260, 84)),
          onPressed: save,
          child: const Text('يلا نبدأ ▶️', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold))),
      ]),
    ))),
  );
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('الإعدادات ⚙️')),
    body: Padding(padding: const EdgeInsets.all(24), child: Column(children: [
      const AzzouzBoy(size: 90),
      const Text('مستوى الصوت 🔊', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
      Slider(value: ttsVolume, min: 0, max: 1, divisions: 10,
        label: '${(ttsVolume * 100).round()}%',
        onChanged: (v) async {
          setState(() => ttsVolume = v);
          final p = await SharedPreferences.getInstance();
          await p.setDouble('ttsVolume', v);
        }),
      Text('${(ttsVolume * 100).round()}%', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
      const SizedBox(height: 20),
      ElevatedButton.icon(
        style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white,
          minimumSize: const Size(280, 84)),
        onPressed: () => speak('أهلا يا $childName، أنا عزوز، الصوت شغال', 'ar'),
        icon: const Icon(Icons.volume_up, size: 36),
        label: const Text('جرّب الصوت', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold))),
      const SizedBox(height: 16),
      ElevatedButton.icon(
        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white,
          minimumSize: const Size(280, 84)),
        onPressed: () => speak('Hello $childName, I am Azzouz', 'en-US'),
        icon: const Icon(Icons.volume_up, size: 36),
        label: const Text('Test English', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold))),
    ])),
  );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    Widget btn(String text, String emoji, Color c, Widget page) => Padding(
      padding: const EdgeInsets.all(8),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: c, foregroundColor: Colors.white,
          minimumSize: const Size(150, 110), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28))),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(emoji, style: const TextStyle(fontSize: 40)),
          Text(text, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ]),
      ),
    );
    return Scaffold(
      backgroundColor: const Color(0xFFFFF6E5),
      body: SafeArea(child: SingleChildScrollView(child: Column(children: [
        Align(alignment: Alignment.centerRight, child: IconButton(
          icon: const Icon(Icons.settings, size: 44, color: Colors.deepOrange),
          onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const SettingsPage())))),
        const AzzouzBoy(size: 110),
        const Text('عزوز', style: TextStyle(fontSize: 54, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
        Text('أهلا يا $childName 👋', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Wrap(alignment: WrapAlignment.center, children: [
          btn('حروف عربي','أ ب',Colors.red,const LettersPage(isArabic: true)),
          btn('English','A B',Colors.blue,const LettersPage(isArabic: false)),
          btn('أرقام','🔢',Colors.green,const NumbersPage()),
          btn('وصّل حروف','🧩',Colors.purple,const ChooseLangPage(kind: 0)),
          btn('وصّل أرقام','🍎',Colors.pink,const NumberMatchPage()),
          btn('اكتب','✏️',Colors.teal,const ChooseLangPage(kind: 1)),
          btn('اختبار كتابة','🏆',Colors.orange,const ChooseLangPage(kind: 2)),
          btn('حساب','➕',Colors.brown,const MathPage()),
        ]),
        const SizedBox(height: 24),
      ]))),
    );
  }
}

class ChooseLangPage extends StatelessWidget {
  final int kind;
  const ChooseLangPage({super.key, required this.kind});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(['وصّل الحرف باسمه','اكتب الحرف','اختبار الكتابة'][kind])),
    body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const AzzouzBoy(size: 90),
      const SizedBox(height: 16),
      for (final ar in [true, false])
        Padding(padding: const EdgeInsets.all(12), child: ElevatedButton(
          style: ElevatedButton.styleFrom(minimumSize: const Size(260, 100),
            backgroundColor: ar ? Colors.red : Colors.blue, foregroundColor: Colors.white),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) =>
            kind == 0 ? MatchPage(isArabic: ar)
            : kind == 1 ? LettersPage(isArabic: ar, trace: true)
            : GroupTestPage(isArabic: ar))),
          child: Text(ar ? 'عربي أ ب' : 'English A B',
            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold)),
        )),
    ])),
  );
}

class LettersPage extends StatefulWidget {
  final bool isArabic;
  final bool trace;
  const LettersPage({super.key, required this.isArabic, this.trace = false});
  @override
  State<LettersPage> createState() => _LettersPageState();
}

class _LettersPageState extends State<LettersPage> {
  @override
  Widget build(BuildContext context) {
    final items = widget.isArabic ? arabic : english;
    final unlocked = widget.isArabic ? arUnlocked : enUnlocked;
    return Scaffold(
      appBar: AppBar(title: Text(widget.trace ? 'اختار حرف واكتبه' : 'اختار حرف نتعلمه')),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, mainAxisSpacing: 12, crossAxisSpacing: 12),
        itemCount: items.length,
        itemBuilder: (_, i) {
          final it = items[i];
          final locked = !widget.trace && i > unlocked;
          return ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: locked ? Colors.grey.shade400 : colors[i % colors.length],
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
            onPressed: () async {
              if (locked) {
                speak('خلص الحرف اللي قبله الأول يا $childName', 'ar');
                return;
              }
              await Navigator.push(context, MaterialPageRoute(builder: (_) =>
                widget.trace
                  ? WritingPage(item: it, isArabic: widget.isArabic, mode: 0)
                  : LetterStagesPage(index: i, isArabic: widget.isArabic)));
              setState(() {});
            },
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(locked ? '🔒' : it.letter,
                style: const TextStyle(fontSize: 50, fontWeight: FontWeight.bold)),
              Text(it.emoji, style: const TextStyle(fontSize: 28)),
            ]),
          );
        },
      ),
    );
  }
}

class LetterStagesPage extends StatefulWidget {
  final int index;
  final bool isArabic;
  const LetterStagesPage({super.key, required this.index, required this.isArabic});
  @override
  State<LetterStagesPage> createState() => _LetterStagesPageState();
}

class _LetterStagesPageState extends State<LetterStagesPage> {
  int stage = 0, attempt = 0;
  bool done = false;
  List<Item> matchOptions = [];
  static const stageNames = ['شوف واسمع','انطق وسجّل صوتك','أشكال الحرف','امشي على الحرف','اكتب لوحدك','وصّل الحرف باسمه','اختبار الحرف'];

  Item get item => (widget.isArabic ? arabic : english)[widget.index];
  String get letterName => widget.isArabic ? arabicNames[widget.index] : item.letter;

  void sayLetter() {
    speak(widget.isArabic
      ? 'هذا حرف ${arabicNames[widget.index]}، ${item.word}'
      : 'This is letter ${item.letter}. ${item.word}', widget.isArabic ? 'ar' : 'en-US');
    setState(() => done = true);
  }

  Future<void> next() async {
    if (stage < 6) {
      setState(() {
        stage++; done = stage == 2; attempt = 0;
        if (stage == 5) {
          final all = List<Item>.from(widget.isArabic ? arabic : english)
            ..removeWhere((e) => e.letter == item.letter)..shuffle();
          matchOptions = [item, all[0], all[1]]..shuffle();
        }
      });
      if (stage == 1) speak('$sayCmd حرف $letterName', 'ar');
      if (stage >= 3) speak('$writeCmd حرف $letterName', 'ar');
      return;
    }
    final p = await SharedPreferences.getInstance();
    if (widget.isArabic && widget.index >= arUnlocked) {
      arUnlocked = min(widget.index + 1, arabic.length - 1);
      await p.setInt('arUnlocked', arUnlocked);
    }
    if (!widget.isArabic && widget.index >= enUnlocked) {
      enUnlocked = min(widget.index + 1, english.length - 1);
      await p.setInt('enUnlocked', enUnlocked);
    }
    speak('$bravo، خلصت حرف $letterName وخدت نجمة', 'ar');
    if (!mounted) return;
    showDialog(context: context, builder: (_) => AlertDialog(
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const AzzouzBoy(size: 90),
        Text('🏆 $bravo 🏆', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.green)),
        Text('خلصت حرف ${item.letter} ⭐', style: const TextStyle(fontSize: 26)),
      ]),
      actions: [ElevatedButton(
        onPressed: () { Navigator.pop(context); Navigator.pop(context); },
        child: const Text('الحرف اللي بعده', style: TextStyle(fontSize: 22)))],
    ));
  }

  void writingDone(bool ok) {
    if (ok) {
      setState(() => done = true);
      speak(bravo, 'ar');
    } else {
      setState(() => attempt++);
      speak(tryAgain, 'ar');
    }
  }

  Widget stageBody() {
    final forms = widget.isArabic
      ? [item.letter, '${item.letter}ـ', 'ـ${item.letter}ـ', 'ـ${item.letter}']
      : [item.letter, item.letter.toLowerCase()];
    final formNames = widget.isArabic
      ? ['لوحده','أول الكلمة','وسط الكلمة','آخر الكلمة'] : ['كبير','صغير'];
    switch (stage) {
      case 0:
        return Column(children: [
          Text(item.letter, style: const TextStyle(fontSize: 150, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
          Text(item.emoji, style: const TextStyle(fontSize: 100)),
          Text(item.word, style: const TextStyle(fontSize: 52, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ElevatedButton.icon(onPressed: sayLetter,
            icon: const Icon(Icons.volume_up, size: 36),
            label: const Text('اسمع الحرف', style: TextStyle(fontSize: 28))),
        ]);
      case 1:
        return RecordStage(item: item, isArabic: widget.isArabic, letterName: letterName,
          onRecorded: () => setState(() => done = true));
      case 2:
        return Column(children: [
          Stack(alignment: Alignment.center, children: [
            Text(item.letter, style: const TextStyle(fontSize: 140, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
            const Positioned(top: 14, right: 4, child: CircleAvatar(radius: 17, backgroundColor: Colors.red,
              child: Text('1', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
            const Positioned(top: 64, left: 0, child: CircleAvatar(radius: 17, backgroundColor: Colors.green,
              child: Text('2', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
            const Positioned(bottom: 14, right: 18, child: CircleAvatar(radius: 17, backgroundColor: Colors.blue,
              child: Text('3', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
          ]),
          Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [
            for (var i = 0; i < forms.length; i++)
              Container(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(color: Colors.amber.shade100, borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.orange, width: 3)),
                child: Column(children: [
                  Text(forms[i], style: const TextStyle(fontSize: 52, fontWeight: FontWeight.bold)),
                  Text(formNames[i], style: const TextStyle(fontSize: 18)),
                ])),
          ]),
        ]);
      case 3:
      case 4:
      case 6:
        return SizedBox(height: MediaQuery.of(context).size.height * 0.58,
          child: WritingCanvas(key: ValueKey('$stage-$attempt'),
            faintLetter: stage == 3 ? item.letter : null, onDone: writingDone));
      case 5:
        return Column(children: [
          Text(item.letter, style: const TextStyle(fontSize: 110, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
          const Text('وصّل الحرف باسمه', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          for (final o in matchOptions)
            Padding(padding: const EdgeInsets.all(8), child: ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(280, 84),
                backgroundColor: done && o.letter == item.letter ? Colors.green : Colors.amber.shade200,
                foregroundColor: Colors.black),
              onPressed: () {
                if (o.letter == item.letter) {
                  setState(() => done = true);
                  speak('$bravo، ${item.word}', 'ar');
                } else {
                  speak(tryAgain, 'ar');
                }
              },
              child: Text('${o.emoji} ${o.word}', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold)))),
        ]);
      default:
        return const SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('حرف ${item.letter}  •  مرحلة ${stage + 1} من 7')),
    body: SingleChildScrollView(child: Column(children: [
      const SizedBox(height: 8),
      const AzzouzBoy(size: 64),
      Text(stageNames[stage], style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var i = 0; i < 7; i++)
          Padding(padding: const EdgeInsets.all(3),
            child: Icon(i < stage ? Icons.star : Icons.star_border,
              color: Colors.amber, size: 30)),
      ]),
      const SizedBox(height: 8),
      stageBody(),
      const SizedBox(height: 16),
      ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: done ? Colors.green : Colors.grey, foregroundColor: Colors.white,
          minimumSize: const Size(260, 80)),
        onPressed: done ? next : null,
        child: Text(stage == 6 ? 'خلصت الحرف 🏆' : 'المرحلة اللي بعدها ➡️',
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold))),
      const SizedBox(height: 24),
    ])),
  );
}

class RecordStage extends StatefulWidget {
  final Item item;
  final bool isArabic;
  final String letterName;
  final VoidCallback onRecorded;
  const RecordStage({super.key, required this.item, required this.isArabic, required this.letterName, required this.onRecorded});
  @override
  State<RecordStage> createState() => _RecordStageState();
}

class _RecordStageState extends State<RecordStage> {
  final recorder = AudioRecorder();
  final player = AudioPlayer();
  bool recording = false, hasRecording = false;
  String path = '';

  @override
  void initState() { super.initState(); initPath(); }

  Future<void> initPath() async {
    final dir = await getApplicationDocumentsDirectory();
    final key = widget.isArabic ? 'ar_${widget.item.letter}' : 'en_${widget.item.letter}';
    path = '${dir.path}/rec_$key.m4a';
    if (await File(path).exists()) {
      setState(() => hasRecording = true);
      widget.onRecorded();
    }
  }

  @override
  void dispose() { recorder.dispose(); player.dispose(); super.dispose(); }

  Future<void> toggleRecord() async {
    if (recording) {
      await recorder.stop();
      setState(() { recording = false; hasRecording = true; });
      speak('$bravo، اسمع صوتك', 'ar');
      widget.onRecorded();
    } else {
      if (await recorder.hasPermission()) {
        await recorder.start(const RecordConfig(), path: path);
        setState(() => recording = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(children: [
    Text(widget.item.letter, style: const TextStyle(fontSize: 120, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
    Text('${widget.item.emoji} ${widget.item.word}', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
    const SizedBox(height: 18),
    ElevatedButton.icon(
      onPressed: () => speak(widget.isArabic
        ? 'هذا حرف ${widget.letterName}، ${widget.item.word}'
        : 'This is letter ${widget.item.letter}. ${widget.item.word}',
        widget.isArabic ? 'ar' : 'en-US'),
      icon: const Icon(Icons.volume_up, size: 34),
      label: const Text('اسمع عزوز', style: TextStyle(fontSize: 26))),
    const SizedBox(height: 14),
    ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: recording ? Colors.red : Colors.purple, foregroundColor: Colors.white,
        minimumSize: const Size(280, 92)),
      onPressed: toggleRecord,
      icon: Icon(recording ? Icons.stop : Icons.mic, size: 40),
      label: Text(recording ? 'وقّف التسجيل' : '$sayCmd وسجّل 🎤',
        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold))),
    const SizedBox(height: 14),
    if (hasRecording && !recording)
      ElevatedButton.icon(
        style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white,
          minimumSize: const Size(280, 84)),
        onPressed: () => player.play(DeviceFileSource(path)),
        icon: const Icon(Icons.play_arrow, size: 38),
        label: const Text('اسمع صوتك 🔊', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold))),
  ]);
}

class NumbersPage extends StatefulWidget {
  const NumbersPage({super.key});
  @override
  State<NumbersPage> createState() => _NumbersPageState();
}

class _NumbersPageState extends State<NumbersPage> {
  int viewLevel = numLevel;
  @override
  Widget build(BuildContext context) {
    final start = (viewLevel - 1) * 10 + 1;
    return Scaffold(
      appBar: AppBar(title: Text('أرقام $start لـ ${start + 9}')),
      body: Column(children: [
        const SizedBox(height: 10),
        const AzzouzBoy(size: 64),
        Wrap(spacing: 8, alignment: WrapAlignment.center, children: [
          for (var l = 1; l <= 10; l++)
            ChoiceChip(
              label: Text(l <= numLevel ? '${(l - 1) * 10 + 1}-${l * 10}' : '🔒',
                style: const TextStyle(fontSize: 20)),
              selected: viewLevel == l,
              onSelected: l <= numLevel ? (_) => setState(() => viewLevel = l) : null),
        ]),
        const SizedBox(height: 12),
        Expanded(child: GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, mainAxisSpacing: 12, crossAxisSpacing: 12),
          itemCount: 10,
          itemBuilder: (_, i) {
            final n = start + i;
            return ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: colors[i % colors.length],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
              onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => NumberPage(n: n))),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('$n', style: const TextStyle(fontSize: 52, fontWeight: FontWeight.bold)),
                Text(countEmojis[i % countEmojis.length], style: const TextStyle(fontSize: 28)),
              ]),
            );
          },
        )),
        Padding(padding: const EdgeInsets.all(16), child: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white,
            minimumSize: const Size(320, 84)),
          onPressed: () async {
            await Navigator.push(context,
              MaterialPageRoute(builder: (_) => NumberQuizPage(level: viewLevel)));
            setState(() => viewLevel = numLevel);
          },
          child: Text(viewLevel < 10 ? 'اختبار المستوى وافتح اللي بعده 🏆' : 'اختبار المستوى 🏆',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)))),
      ]),
    );
  }
}

class NumberPage extends StatelessWidget {
  final int n;
  const NumberPage({super.key, required this.n});
  @override
  Widget build(BuildContext context) {
    final emoji = countEmojis[n % countEmojis.length];
    return Scaffold(
      appBar: AppBar(title: Text('رقم $n')),
      body: SingleChildScrollView(child: Column(children: [
        const AzzouzBoy(size: 64),
        Text('$n', style: const TextStyle(fontSize: 130, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: [
            for (var i = 0; i < n; i++)
              Text(emoji, style: TextStyle(fontSize: n > 10 ? 28 : 44)),
          ])),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () => speak('هيا نعد يا $childName، هذا رقم $n', 'ar'),
          icon: const Icon(Icons.volume_up, size: 34),
          label: const Text('اسمع الرقم وعدّ', style: TextStyle(fontSize: 26))),
        const SizedBox(height: 14),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white,
            minimumSize: const Size(280, 84)),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
            appBar: AppBar(title: Text('$writeCmd رقم $n')),
            body: WritingCanvas(faintLetter: '$n')))),
          icon: const Icon(Icons.edit, size: 34),
          label: const Text('اكتب الرقم', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold))),
        const SizedBox(height: 24),
      ])),
    );
  }
}

class NumberQuizPage extends StatefulWidget {
  final int level;
  const NumberQuizPage({super.key, required this.level});
  @override
  State<NumberQuizPage> createState() => _NumberQuizPageState();
}

class _NumberQuizPageState extends State<NumberQuizPage> {
  late List<int> questions;
  List<int> options = [];
  int index = 0, score = 0;
  bool finished = false;

  @override
  void initState() {
    super.initState();
    final start = (widget.level - 1) * 10 + 1;
    questions = (List.generate(10, (i) => start + i)..shuffle()).take(5).toList();
    makeOptions();
  }

  void makeOptions() {
    final n = questions[index];
    options = <int>{n, n + 1, n > 1 ? n - 1 : n + 2}.toList()..shuffle();
  }

  Future<void> answer(int o) async {
    if (o == questions[index]) {
      score++;
      speak(bravo, 'ar');
    } else {
      speak(tryAgain, 'ar');
    }
    if (index == questions.length - 1) {
      if (score >= 4 && widget.level == numLevel && numLevel < 10) {
        numLevel++;
        final p = await SharedPreferences.getInstance();
        await p.setInt('numLevel', numLevel);
        speak('$bravo، فتحت أرقام جديدة', 'ar');
      }
      setState(() => finished = true);
    } else {
      setState(() { index++; makeOptions(); });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (finished) {
      return Scaffold(
        appBar: AppBar(title: const Text('نتيجة الاختبار')),
        body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const AzzouzBoy(size: 120),
          Text('🏆 $bravo 🏆', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.green)),
          Text('النتيجة: $score من ${questions.length}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          Text('⭐' * score, style: const TextStyle(fontSize: 30)),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white,
              minimumSize: const Size(240, 80)),
            onPressed: () => Navigator.pop(context),
            child: const Text('كمّل الأرقام', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold))),
        ])),
      );
    }
    final n = questions[index];
    final emoji = countEmojis[n % countEmojis.length];
    return Scaffold(
      appBar: AppBar(title: Text('عدّ واختار الرقم  •  ${index + 1} من ${questions.length}')),
      body: SingleChildScrollView(child: Column(children: [
        const AzzouzBoy(size: 64),
        const Text('دول كام؟', style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold)),
        Padding(padding: const EdgeInsets.all(20),
          child: Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < n; i++)
              Text(emoji, style: TextStyle(fontSize: n > 10 ? 30 : 52)),
          ])),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (final o in options)
            Padding(padding: const EdgeInsets.all(8), child: ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(96, 96),
                backgroundColor: Colors.blue, foregroundColor: Colors.white),
              onPressed: () => answer(o),
              child: Text('$o', style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold)))),
        ]),
      ])),
    );
  }
}

class NumberMatchPage extends StatefulWidget {
  const NumberMatchPage({super.key});
  @override
  State<NumberMatchPage> createState() => _NumberMatchPageState();
}

class _NumberMatchPageState extends State<NumberMatchPage> {
  late List<int> picks;
  late List<int> targets;
  final done = <int>{};

  @override
  void initState() { super.initState(); newRound(); }

  void newRound() {
    final max = numLevel * 10;
    final all = List.generate(max, (i) => i + 1)..shuffle();
    picks = all.take(3).toList();
    targets = List<int>.from(picks)..shuffle();
    done.clear();
  }

  @override
  Widget build(BuildContext context) {
    final finished = done.length == 3;
    return Scaffold(
      appBar: AppBar(title: const Text('وصّل الرقم بالفواكه والحيوانات')),
      body: Column(children: [
        if (finished)
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const AzzouzBoy(size: 64),
            Text('⭐ $bravo ⭐', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.green)),
          ])
        else
          Padding(padding: const EdgeInsets.all(16),
            child: Text('⭐' * done.length, style: const TextStyle(fontSize: 36))),
        Expanded(child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            for (var i = 0; i < picks.length; i++)
              done.contains(picks[i])
                ? const SizedBox(width: 110, height: 110,
                    child: Center(child: Text('✅', style: TextStyle(fontSize: 60))))
                : Draggable<int>(
                    data: picks[i],
                    feedback: Material(color: Colors.transparent,
                      child: Text('${picks[i]}',
                        style: const TextStyle(fontSize: 90, fontWeight: FontWeight.bold, color: Colors.deepOrange))),
                    childWhenDragging: const SizedBox(width: 110, height: 110),
                    child: Container(width: 110, height: 110, alignment: Alignment.center,
                      decoration: BoxDecoration(color: colors[i], borderRadius: BorderRadius.circular(28)),
                      child: Text('${picks[i]}',
                        style: const TextStyle(fontSize: 60, fontWeight: FontWeight.bold, color: Colors.white))),
                  ),
          ]),
          Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            for (final t in targets)
              DragTarget<int>(
                onAcceptWithDetails: (d) {
                  if (d.data == t) {
                    setState(() => done.add(t));
                    speak('$bravo، دول $t', 'ar');
                  } else {
                    speak('$tryAgain، عدّهم كويس', 'ar');
                  }
                },
                builder: (_, __, ___) => Container(width: 150, height: 130, alignment: Alignment.center,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: done.contains(t) ? Colors.green.shade100 : Colors.amber.shade100,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: Colors.orange, width: 4)),
                  child: Wrap(alignment: WrapAlignment.center, spacing: 2, children: [
                    for (var i = 0; i < t; i++)
                      Text(countEmojis[t % countEmojis.length],
                        style: TextStyle(fontSize: t > 4 ? 24 : 34)),
                  ])),
              ),
          ]),
        ])),
        if (finished)
          Padding(padding: const EdgeInsets.all(20), child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white,
              minimumSize: const Size(240, 80)),
            onPressed: () => setState(newRound),
            child: const Text('العب تاني ▶️', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)))),
      ]),
    );
  }
}

class WritingCanvas extends StatefulWidget {
  final String? faintLetter;
  final void Function(bool ok)? onDone;
  const WritingCanvas({super.key, this.faintLetter, this.onDone});
  @override
  State<WritingCanvas> createState() => _WritingCanvasState();
}

class _WritingCanvasState extends State<WritingCanvas> {
  final points = <Offset?>[];
  bool success = false;

  void check() {
    final size = MediaQuery.of(context).size;
    final cells = <String>{};
    var count = 0;
    for (final p in points) {
      if (p == null) continue;
      count++;
      cells.add('${(p.dx / size.width * 6).floor()}-${(p.dy / (size.height * 0.6) * 6).floor()}');
    }
    final ok = childAge <= 4
        ? count > 15 && cells.length >= 4
        : count > 50 && cells.length >= 12;
    if (widget.onDone != null) {
      widget.onDone!(ok);
    } else {
      setState(() => success = ok);
      speak(ok ? '$bravo، أحسنت' : '$tryAgain، امشي على الحرف كله', 'ar');
    }
  }

  @override
  Widget build(BuildContext context) => Column(children: [
    if (success)
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        const AzzouzBoy(size: 56),
        Text('⭐ $bravo ⭐', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.green)),
      ]),
    Expanded(child: LayoutBuilder(builder: (_, box) {
      final size = Size(box.maxWidth, box.maxHeight);
      final faint = widget.faintLetter ?? '';
      return GestureDetector(
        onPanUpdate: (d) => setState(() { points.add(d.localPosition); success = false; }),
        onPanEnd: (_) => points.add(null),
        child: Stack(children: [
          Positioned.fill(child: CustomPaint(painter: LinesPainter())),
          if (widget.faintLetter != null)
            Center(child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: FittedBox(fit: BoxFit.contain,
                child: Text(faint, maxLines: 1, softWrap: false,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontSize: faint.length > 1 ? size.shortestSide * 0.6 : size.shortestSide * 0.95,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.withValues(alpha: 0.22)))))),
          CustomPaint(size: size, painter: DrawPainter(points)),
        ]),
      );
    })),
    Padding(padding: const EdgeInsets.all(14), child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        ElevatedButton.icon(
          onPressed: () => setState(() { points.clear(); success = false; }),
          icon: const Icon(Icons.delete, size: 30),
          label: const Text('امسح', style: TextStyle(fontSize: 24))),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
          onPressed: check,
          icon: const Icon(Icons.check, size: 30),
          label: const Text('خلصت', style: TextStyle(fontSize: 24))),
      ])),
  ]);
}

class WritingPage extends StatefulWidget {
  final Item item;
  final bool isArabic;
  final int mode;
  const WritingPage({super.key, required this.item, required this.isArabic, required this.mode});
  @override
  State<WritingPage> createState() => _WritingPageState();
}

class _WritingPageState extends State<WritingPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      speak('$writeCmd حرف ${widget.item.letter}، ${widget.item.word}', 'ar');
    });
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('اكتب حرف ${widget.item.letter}')),
    body: Column(children: [
      Padding(padding: const EdgeInsets.all(10),
        child: Text('$writeCmd ${widget.item.emoji} ${widget.item.word}',
          style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold))),
      Expanded(child: WritingCanvas(faintLetter: widget.item.letter)),
    ]),
  );
}

class GroupTestPage extends StatefulWidget {
  final bool isArabic;
  const GroupTestPage({super.key, required this.isArabic});
  @override
  State<GroupTestPage> createState() => _GroupTestPageState();
}

class _GroupTestPageState extends State<GroupTestPage> {
  late List<Item> questions;
  int index = 0, score = 0, attempt = 0;
  bool finished = false;

  @override
  void initState() {
    super.initState();
    questions = (List<Item>.from(widget.isArabic ? arabic : english)..shuffle()).take(10).toList();
    WidgetsBinding.instance.addPostFrameCallback((_) => ask());
  }

  void ask() => speak('$writeCmd حرف ${questions[index].letter}', 'ar');

  void onDone(bool ok) {
    if (!ok) {
      speak(tryAgain, 'ar');
      setState(() => attempt++);
      return;
    }
    score++;
    speak(bravo, 'ar');
    if (index == questions.length - 1) {
      setState(() => finished = true);
      speak('$bravo، جبت $score من ${questions.length}', 'ar');
    } else {
      setState(() { index++; attempt = 0; });
      ask();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('اختبار الكتابة  •  ${index + 1} من ${questions.length}')),
    body: finished
      ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const AzzouzBoy(size: 120),
          Text('🏆 $bravo 🏆', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.green)),
          Text('النتيجة: $score من ${questions.length}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          Text('⭐' * score, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white,
              minimumSize: const Size(240, 80)),
            onPressed: () => Navigator.pop(context),
            child: const Text('رجوع للرئيسية', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold))),
        ]))
      : Column(children: [
          Padding(padding: const EdgeInsets.all(10), child: Row(
            mainAxisAlignment: MainAxisAlignment.center, children: [
              const AzzouzBoy(size: 52),
              Text('$writeCmd حرف «${questions[index].letter}»',
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              IconButton(onPressed: ask, icon: const Icon(Icons.volume_up, size: 36)),
            ])),
          Text('⭐ $score', style: const TextStyle(fontSize: 26)),
          Expanded(child: WritingCanvas(key: ValueKey('$index-$attempt'), onDone: onDone)),
        ]),
  );
}

class LinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.blue.shade200..strokeWidth = 3;
    for (var i = 1; i <= 3; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(16, y), Offset(size.width - 16, y), paint);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class DrawPainter extends CustomPainter {
  final List<Offset?> points;
  DrawPainter(this.points);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.deepPurple..strokeWidth = 36
      ..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round;
    for (var i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }
  @override
  bool shouldRepaint(covariant DrawPainter old) => true;
}

class MatchPage extends StatefulWidget {
  final bool isArabic;
  const MatchPage({super.key, required this.isArabic});
  @override
  State<MatchPage> createState() => _MatchPageState();
}

class _MatchPageState extends State<MatchPage> {
  late List<Item> picks;
  late List<Item> targets;
  final done = <String>{};

  @override
  void initState() { super.initState(); newRound(); }

  void newRound() {
    final all = List<Item>.from(widget.isArabic ? arabic : english)..shuffle();
    picks = all.take(3).toList();
    targets = List<Item>.from(picks)..shuffle();
    done.clear();
  }

  @override
  Widget build(BuildContext context) {
    final finished = done.length == 3;
    return Scaffold(
      appBar: AppBar(title: const Text('شد الحرف وحطه على اسمه')),
      body: Column(children: [
        if (finished)
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const AzzouzBoy(size: 64),
            Text('⭐ $bravo ⭐', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.green)),
          ])
        else
          Padding(padding: const EdgeInsets.all(16),
            child: Text('⭐' * done.length, style: const TextStyle(fontSize: 36))),
        Expanded(child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            for (var i = 0; i < picks.length; i++)
              done.contains(picks[i].letter)
                ? const SizedBox(width: 110, height: 110,
                    child: Center(child: Text('✅', style: TextStyle(fontSize: 60))))
                : Draggable<String>(
                    data: picks[i].letter,
                    feedback: Material(color: Colors.transparent,
                      child: Text(picks[i].letter,
                        style: const TextStyle(fontSize: 90, fontWeight: FontWeight.bold, color: Colors.deepOrange))),
                    childWhenDragging: const SizedBox(width: 110, height: 110),
                    child: Container(width: 110, height: 110, alignment: Alignment.center,
                      decoration: BoxDecoration(color: colors[i], borderRadius: BorderRadius.circular(28)),
                      child: Text(picks[i].letter,
                        style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold, color: Colors.white))),
                  ),
          ]),
          Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            for (final t in targets)
              DragTarget<String>(
                onAcceptWithDetails: (d) {
                  if (d.data == t.letter) {
                    setState(() => done.add(t.letter));
                    speak('$bravo، ${t.word}', 'ar');
                  } else {
                    speak(tryAgain, 'ar');
                  }
                },
                builder: (_, __, ___) => Container(width: 150, height: 130, alignment: Alignment.center,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: done.contains(t.letter) ? Colors.green.shade100 : Colors.amber.shade100,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: Colors.orange, width: 4)),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(t.emoji, style: const TextStyle(fontSize: 56)),
                    Text(t.word, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                  ])),
              ),
          ]),
        ])),
        if (finished)
          Padding(padding: const EdgeInsets.all(20), child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white,
              minimumSize: const Size(240, 80)),
            onPressed: () => setState(newRound),
            child: const Text('العب تاني ▶️', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)))),
      ]),
    );
  }
}

class MathPage extends StatefulWidget {
  const MathPage({super.key});
  @override
  State<MathPage> createState() => _MathPageState();
}

class _MathPageState extends State<MathPage> {
  final rnd = Random();
  int a = 2, b = 3, stars = 0;
  bool plus = true;
  String msg = '';
  List<int> options = [];

  int get answer => plus ? a + b : a - b;

  @override
  void initState() { super.initState(); makeOptions(); }

  void makeOptions() {
    options = <int>{answer, answer + 1, answer > 0 ? answer - 1 : answer + 2}.toList()..shuffle();
  }

  void newQ() {
    plus = rnd.nextBool();
    final max = numLevel * 10;
    a = rnd.nextInt(max) + 1;
    b = rnd.nextInt(max) + 1;
    if (!plus && b > a) { final t = a; a = b; b = t; }
    msg = '';
    makeOptions();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('حساب')),
      body: SingleChildScrollView(child: Column(children: [
        const SizedBox(height: 12),
        const AzzouzBoy(size: 70),
        Text('⭐' * stars, style: const TextStyle(fontSize: 30)),
        Text('$a ${plus ? '+' : '-'} $b = ؟',
          style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Wrap(alignment: WrapAlignment.center, spacing: 4, runSpacing: 4, children: [
            for (var i = 0; i < a; i++)
              Text(countEmojis[a % countEmojis.length],
                style: TextStyle(fontSize: a > 10 ? 24 : 36)),
          ])),
        if (!plus) Text('شيل منهم $b', style: const TextStyle(fontSize: 26)),
        if (plus)
          Padding(padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(alignment: WrapAlignment.center, spacing: 4, runSpacing: 4, children: [
              for (var i = 0; i < b; i++)
                Text(countEmojis[b % countEmojis.length],
                  style: TextStyle(fontSize: b > 10 ? 24 : 36)),
            ])),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (final o in options)
            Padding(padding: const EdgeInsets.all(8), child: ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(96, 96),
                backgroundColor: Colors.blue, foregroundColor: Colors.white),
              onPressed: () => setState(() {
                if (o == answer) { stars++; newQ(); msg = '⭐ $bravo ⭐'; speak(bravo, 'ar'); }
                else { msg = '$tryAgain 💪'; speak(tryAgain, 'ar'); }
              }),
              child: Text('$o', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)))),
        ]),
        Text(msg, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.green)),
        const SizedBox(height: 24),
      ])),
    );
}
