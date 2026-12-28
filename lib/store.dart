import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

const String kRemoteBase = 'https://raw.githubusercontent.com/ehtewa/deutsch-app/main/content/';

class WordCard {
  int stage; // 0..4  -> intervals 1,3,7,30
  String due; // yyyy-mm-dd
  int seen;
  int wrong;
  String ar;
  String de;
  String? audio;
  WordCard({required this.stage, required this.due, this.seen = 0, this.wrong = 0, required this.ar, required this.de, this.audio});

  Map<String, dynamic> toJson() => {'stage': stage, 'due': due, 'seen': seen, 'wrong': wrong, 'ar': ar, 'de': de, 'audio': audio};
  factory WordCard.fromJson(Map<String, dynamic> j) => WordCard(
        stage: (j['stage'] ?? 0) as int,
        due: (j['due'] ?? '') as String,
        seen: (j['seen'] ?? 0) as int,
        wrong: (j['wrong'] ?? 0) as int,
        ar: (j['ar'] ?? '') as String,
        de: (j['de'] ?? '') as String,
        audio: j['audio'] as String?,
      );
}

class AppState extends ChangeNotifier {
  static final AppState instance = AppState._();
  AppState._();

  Manifest? manifest;
  final Map<String, Lesson> _lessons = {};
  final Map<String, WordCard> cards = {};
  final Set<String> completedLessons = {};
  final Set<String> quizPassed = {};
  final List<String> streakDays = [];
  String lang = 'de';
  String reminderTime = '20:00';
  bool reminderOn = true;
  String voiceSpeed = '1.0';
  String? remoteError;

  SharedPreferences? _prefs;
  bool ready = false;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _loadLocal();
    await _loadManifest();
    _loadProgress();
    ready = true;
    notifyListeners();
    _syncRemote();
  }

  void _loadLocal() {
    final raw = _prefs?.getString('cards');
    if (raw != null) {
      try {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        m.forEach((k, v) => cards[k] = WordCard.fromJson(v as Map<String, dynamic>));
      } catch (_) {}
    }
  }

  void _loadProgress() {
    completedLessons
      ..clear()
      ..addAll((_prefs?.getStringList('completed') ?? []));
    quizPassed
      ..clear()
      ..addAll((_prefs?.getStringList('passed') ?? []));
    streakDays
      ..clear()
      ..addAll((_prefs?.getStringList('streak') ?? []));
    final firstLang = (manifest?.languages.isNotEmpty == true) ? manifest!.languages.first.code : 'de';
    final picked = _prefs?.getBool('langPicked') ?? false;
    lang = picked ? (_prefs?.getString('lang') ?? firstLang) : firstLang;
    reminderTime = _prefs?.getString('reminderTime') ?? '20:00';
    reminderOn = _prefs?.getBool('reminderOn') ?? true;
    voiceSpeed = _prefs?.getString('voiceSpeed') ?? '1.0';
  }

  Future<void> _saveProgress() async {
    await _prefs?.setString('cards', jsonEncode(cards.map((k, v) => MapEntry(k, v.toJson()))));
    await _prefs?.setStringList('completed', completedLessons.toList());
    await _prefs?.setStringList('passed', quizPassed.toList());
    await _prefs?.setStringList('streak', streakDays);
    notifyListeners();
  }

  Future<void> _loadManifest() async {
    final raw = await rootBundle.loadString('assets/content/manifest.json');
    manifest = Manifest.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<Lesson> lesson(LessonMeta meta) async {
    final cached = _lessons[meta.id];
    if (cached != null) return cached;
    Lesson? parsed;
    // downloaded copy first
    try {
      final dir = await getApplicationDocumentsDirectory();
      final f = File('${dir.path}/lessons/${meta.file}');
      if (await f.exists()) {
        parsed = Lesson.fromJson(jsonDecode(await f.readAsString()) as Map<String, dynamic>);
      }
    } catch (_) {}
    if (parsed == null) {
      final raw = await rootBundle.loadString('assets/content/${meta.file}');
      parsed = Lesson.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }
    _lessons[meta.id] = parsed;
    return parsed;
  }

  Future<void> _syncRemote() async {
    try {
      final resp = await http.get(Uri.parse('${kRemoteBase}manifest.json')).timeout(const Duration(seconds: 12));
      if (resp.statusCode != 200) return;
      final remote = Manifest.fromJson(jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>);
      final local = manifest;
      if (local == null || remote.version <= local.version) return;
      final dir = await getApplicationDocumentsDirectory();
      final ldir = Directory('${dir.path}/lessons');
      await ldir.create(recursive: true);
      for (final lg in remote.languages) {
        for (final level in lg.levels) {
        for (final l in level.lessons) {
          if (!l.available) continue;
          final f = File('${ldir.path}/${l.file}');
          if (await f.exists()) continue;
          final r = await http.get(Uri.parse('${kRemoteBase}${l.file}')).timeout(const Duration(seconds: 20));
          if (r.statusCode == 200) await f.writeAsBytes(r.bodyBytes);
        }
        }
      }
      manifest = remote;
      _lessons.clear();
      notifyListeners();
    } catch (e) {
      remoteError = e.toString();
    }
  }

  List<LanguageMeta> get languages => manifest?.languages ?? <LanguageMeta>[];

  LanguageMeta? get language {
    final ls = languages;
    for (final l in ls) {
      if (l.code == lang) return l;
    }
    return ls.isEmpty ? null : ls.first;
  }

  List<LevelMeta> get levels => language?.levels ?? <LevelMeta>[];

  Future<void> setLang(String code) async {
    lang = code;
    await _prefs?.setString('lang', code);
    await _prefs?.setBool('langPicked', true);
    notifyListeners();
  }

  List<LessonMeta> get allLessons {
    final out = <LessonMeta>[];
    for (final lv in levels) {
      out.addAll(lv.lessons.where((l) => l.available));
    }
    out.sort((a, b) => a.num.compareTo(b.num));
    return out;
  }

  LessonMeta? get nextLesson {
    for (final l in allLessons) {
      if (!completedLessons.contains(l.id)) return l;
    }
    return allLessons.isEmpty ? null : allLessons.last;
  }

  bool isUnlocked(LessonMeta m) {
    if (completedLessons.contains(m.id)) return true;
    final idx = allLessons.indexWhere((l) => l.id == m.id);
    if (idx <= 0) return true;
    return completedLessons.contains(allLessons[idx - 1].id);
  }

  int get wordsKnown => cards.values.where((c) => c.stage > 0).length;
  int get lessonsDone => completedLessons.length;
  int get totalLessons => allLessons.length;

  List<String> get dueKeys {
    final today = _today();
    return cards.entries.where((e) => e.value.stage > 0 && e.value.due.compareTo(today) <= 0).map((e) => e.key).toList();
  }

  String _today() {
    final d = DateTime.now();
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  static const List<int> intervals = [1, 3, 7, 30];

  Future<void> registerWord(Vocab v, {required bool correct}) async {
    final key = v.de;
    final card = cards[key] ?? WordCard(stage: 0, due: _today(), ar: v.ar, de: v.de);
    card.ar = v.ar;
    card.de = v.de;
    card.audio = v.audio;
    card.seen += 1;
    if (correct) {
      if (card.stage < intervals.length) card.stage += 1;
    } else {
      card.wrong += 1;
      card.stage = 1;
    }
    final days = intervals[(card.stage - 1).clamp(0, intervals.length - 1)];
    card.due = _datePlus(days);
    cards[key] = card;
    await _saveProgress();
  }

  String _datePlus(int days) {
    final d = DateTime.now().add(Duration(days: days));
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  Future<void> gradeCard(String key, bool known) async {
    final card = cards[key];
    if (card == null) return;
    if (known) {
      if (card.stage < intervals.length) card.stage += 1;
    } else {
      card.stage = 1;
      card.wrong += 1;
    }
    final days = intervals[(card.stage - 1).clamp(0, intervals.length - 1)];
    card.due = _datePlus(days);
    await _saveProgress();
  }

  Future<void> completeLesson(String id, {required bool passed}) async {
    if (passed) {
      completedLessons.add(id);
      quizPassed.add(id);
    }
    final today = _today();
    if (!streakDays.contains(today)) streakDays.add(today);
    await _saveProgress();
  }

  Future<void> setReminder(String time, bool on) async {
    reminderTime = time;
    reminderOn = on;
    await _prefs?.setString('reminderTime', time);
    await _prefs?.setBool('reminderOn', on);
    notifyListeners();
  }

  Future<void> setVoiceSpeed(String s) async {
    voiceSpeed = s;
    await _prefs?.setString('voiceSpeed', s);
    notifyListeners();
  }

  Future<void> resetAll() async {
    cards.clear();
    completedLessons.clear();
    quizPassed.clear();
    streakDays.clear();
    await _saveProgress();
  }

  int get streakCount {
    if (streakDays.isEmpty) return 0;
    final set = streakDays.toSet();
    int n = 0;
    var d = DateTime.now();
    for (var i = 0; i < 400; i++) {
      final k = '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      if (set.contains(k)) {
        n++;
        d = d.subtract(const Duration(days: 1));
      } else {
        if (i == 0) {
          d = d.subtract(const Duration(days: 1));
          continue;
        }
        break;
      }
    }
    return n;
  }
}
