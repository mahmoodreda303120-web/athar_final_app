import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const AtharApp());

class AtharApp extends StatelessWidget {
  const AtharApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF1B5E20),
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        useMaterial3: true,
      ),
      home: const TasksMainScreen(),
    );
  }
}

class TasksMainScreen extends StatefulWidget {
  const TasksMainScreen({super.key});
  @override
  State<TasksMainScreen> createState() => _TasksMainScreenState();
}

class _TasksMainScreenState extends State<TasksMainScreen> {
  int _totalPoints = 0;
  double _progressValue = 0.0;

  Map<String, List<Map<String, dynamic>>> _taskSections = {
    '🌅 الورد الصباحي (الفجر - الضحى)': [
      {'title': 'صلاة الفجر في جماعة / وقتها', 'done': false, 'points': 50},
      {'title': 'أذكار الصباح كاملة بتدبر', 'done': false, 'points': 30},
      {'title': 'ورد التلاوة (جزء أو حزب)', 'done': false, 'points': 40},
      {'title': 'صلاة الضحى (صلاة الأوابين)', 'done': false, 'points': 20},
    ],
    '📖 التفقه والكتابة العلمية': [
      {'title': 'دراسة مسألة فقهية أو تفسير آية', 'done': false, 'points': 70},
      {'title': 'قراءة في السيرة أو التاريخ الإسلامي', 'done': false, 'points': 60},
      {'title': 'تدوين الفوائد في دفترك الخاص', 'done': false, 'points': 50},
      {'title': 'كتابة مقال أو خواطر إبداعية', 'done': false, 'points': 60},
    ],
    '📚 المذاكرة والتطوير (التركيز)': [
      {'title': 'جلسة مذاكرة عميقة (Focus Block)', 'done': false, 'points': 100},
      {'title': 'إنجاز التكليفات والواجبات', 'done': false, 'points': 60},
      {'title': 'تعلم مهارة تقنية أو لغة جديدة', 'done': false, 'points': 50},
    ],
    '🚫 جهاد النفس (اجتناب العادات السيئة)': [
      {'title': 'ترك التصفح اللانهائي (Scroll)', 'done': false, 'points': 60},
      {'title': 'تجنب السهر المفرط بلا فائدة', 'done': false, 'points': 50},
      {'title': 'حماية العين والقلب من المحتوى الهابط', 'done': false, 'points': 70},
      {'title': 'ترك الغيبة والنميمة واللغو', 'done': false, 'points': 40},
    ],
    '🌃 السكن الليلي (ما قبل النوم)': [
      {'title': 'صلاة العشاء في وقتها بـخشوع', 'done': false, 'points': 50},
      {'title': 'أذكار المساء والنوم كاملة', 'done': false, 'points': 40},
      {'title': 'صلاة الوتر (ختام اليوم)', 'done': false, 'points': 50},
      {'title': 'محاسبة النفس لمدة 5 دقائق', 'done': false, 'points': 30},
      {'title': 'الاستغفار بالأسحار', 'done': false, 'points': 40},
    ],
    '🏆 تحديات الهمة (بناء الشخصية)': [
      {'title': 'مشي أو رياضة (30 دقيقة)', 'done': false, 'points': 40},
      {'title': 'شرب الماء بانتظام (3 لتر)', 'done': false, 'points': 20},
      {'title': 'بر الوالدين أو فعل خير خفي', 'done': false, 'points': 50},
      {'title': 'النوم قبل الـ 11 مساءً', 'done': false, 'points': 50},
    ],
  };

  // زيادة الرسائل التحفيزية (نصوص دينية وأبيات شعرية)
  final List<String> _wisdom = [
    "«وَأَن لَّيْسَ لِلْإِنسَانِ إِلَّا مَا سَعَىٰ»",
    "«فَإِذَا عَزَمْتَ فَتَوَكَّلْ عَلَى اللَّهِ»",
    "«وَالَّذِينَ جَاهَدُوا فِينَا لَنَهْدِيَنَّهُمْ سُبُلَنَا»",
    "بِقَدرِ الكَدِّ تُكتَسَبُ المَعالي .. وَمَن طَلَبَ العُلا سَهِرَ اللَّيالي",
    "وإذا كانتِ النُفوسُ كِباراً .. تَعِبَت في مُرادِها الأجسامُ",
    "على قَدْرِ أَهْلِ العَزْم تأتي العَزائِمُ .. وتأتي علَى قَدْرِ الكِرامِ المَكارِمُ",
    "لأَسْتَهْلِنَّ الصَّعْبَ أَوْ أُدْرِكَ المُنَى .. فَمَا انْقَادَتِ الآمَالُ إِلَّا لِصَابِرِ",
    "«احرص على ما ينفعك، واستعن بالله ولا تعجز»",
    "وَمَن يتهيب صُعُود الْجِبَال .. يعش أبد الدَّهْر بَين الحفر",
    "«يا يحيى خذ الكتاب بقوة»",
    "تعبٌ كلها الحياةُ فما أعجبُ .. إلا من راغبٍ في ازديادِ",
    "فارفع لنفسك بعد موتك ذكرها .. فالذكرُ للإنسان عُمرٌ ثاني",
    "«إن الله يحب إذا عمل أحدكم عملاً أن يتقنه»",
    "«والسابقون السابقون، أولئك المقربون»",
    "إذا غامَرْتَ في شَرَفٍ مَرُومِ .. فَلا تَقْنَعْ بما دُونَ النُّجُومِ",
  ];

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('tasks_state', json.encode(_taskSections));
    await prefs.setInt('total_points', _totalPoints);
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _totalPoints = prefs.getInt('total_points') ?? 0;
      String? jsonState = prefs.getString('tasks_state');
      if (jsonState != null) {
        Map<String, dynamic> decoded = json.decode(jsonState);
        decoded.forEach((key, value) {
          if (_taskSections.containsKey(key)) {
            _taskSections[key] = List<Map<String, dynamic>>.from(value);
          }
        });
      }
      _calculateProgress();
    });
  }

  void _onTaskToggled(String section, int index, bool? val) {
    setState(() {
      _taskSections[section]![index]['done'] = val;
      if (val == true) {
        _totalPoints += _taskSections[section]![index]['points'] as int;
        _showInspiration();
      } else {
        _totalPoints -= _taskSections[section]![index]['points'] as int;
      }
      _calculateProgress();
      _saveData();
    });
  }

  void _calculateProgress() {
    int total = 0, done = 0;
    _taskSections.forEach((key, list) {
      total += list.length;
      done += list.where((task) => task['done'] == true).length;
    });
    _progressValue = total > 0 ? done / total : 0.0;
  }

  void _showInspiration() {
    final quote = _wisdom[Random().nextInt(_wisdom.length)];
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(quote, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, color: Colors.amber, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1B5E20),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 180, pinned: true, backgroundColor: const Color(0xFF1B5E20),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  padding: const EdgeInsets.only(top: 60, right: 20, left: 20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("أثَـر", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                          Text("$_totalPoints ن", style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 22)),
                        ],
                      ),
                      const SizedBox(height: 20),
                      LinearProgressIndicator(value: _progressValue, backgroundColor: Colors.white24, color: Colors.amber, minHeight: 8),
                      const SizedBox(height: 10),
                      Text("${(_progressValue * 100).toInt()}% اكتمل اليوم", style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  String sectionName = _taskSections.keys.elementAt(index);
                  return _buildSection(sectionName, _taskSections[sectionName]!);
                },
                childCount: _taskSections.length,
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _showInspiration,
          backgroundColor: const Color(0xFF1B5E20),
          child: const Icon(Icons.lightbulb, color: Colors.amber),
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Map<String, dynamic>> tasks) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 25, 16, 10),
          child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.greenAccent)),
        ),
        ...tasks.asMap().entries.map((entry) {
          int idx = entry.key;
          var task = entry.value;
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            color: task['done'] ? Colors.green.withOpacity(0.1) : const Color(0xFF1E1E1E),
            child: CheckboxListTile(
              title: Text(task['title'], style: TextStyle(decoration: task['done'] ? TextDecoration.lineThrough : null, color: task['done'] ? Colors.white54 : Colors.white)),
              subtitle: Text("+${task['points']} نقطة تميز", style: const TextStyle(color: Colors.amber, fontSize: 12)),
              value: task['done'],
              activeColor: Colors.green,
              onChanged: (val) => _onTaskToggled(title, idx, val),
            ),
          );
        }).toList(),
      ],
    );
  }
}