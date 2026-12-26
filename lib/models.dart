class Vocab {
  final String de;
  final String ar;
  final String? exDe;
  final String? exAr;
  final String? audio;
  final String? exAudio;
  const Vocab({required this.de, required this.ar, this.exDe, this.exAr, this.audio, this.exAudio});

  factory Vocab.fromJson(Map<String, dynamic> j) => Vocab(
        de: j['de'] as String,
        ar: j['ar'] as String,
        exDe: j['ex_de'] as String?,
        exAr: j['ex_ar'] as String?,
        audio: j['audio'] as String?,
        exAudio: j['ex_audio'] as String?,
      );
}

class Sentence {
  final String de;
  final String ar;
  final String? audio;
  const Sentence({required this.de, required this.ar, this.audio});
  factory Sentence.fromJson(Map<String, dynamic> j) =>
      Sentence(de: j['de'] as String, ar: j['ar'] as String, audio: j['audio'] as String?);
}

class ExplainBlock {
  final String title;
  final String body;
  const ExplainBlock({required this.title, required this.body});
  factory ExplainBlock.fromJson(Map<String, dynamic> j) =>
      ExplainBlock(title: j['title'] as String, body: j['body'] as String);
}

class ReadingBlock {
  final String title;
  final String de;
  final String ar;
  final String? audio;
  final List<String> notes;
  const ReadingBlock({required this.title, required this.de, required this.ar, this.audio, this.notes = const []});
  factory ReadingBlock.fromJson(Map<String, dynamic> j) => ReadingBlock(
        title: (j['title'] ?? '') as String,
        de: j['de'] as String,
        ar: j['ar'] as String,
        audio: j['audio'] as String?,
        notes: ((j['notes'] ?? []) as List).map((e) => e.toString()).toList(),
      );
}

class WritingItem {
  final String prompt;
  final String answer;
  final String? hint;
  const WritingItem({required this.prompt, required this.answer, this.hint});
  factory WritingItem.fromJson(Map<String, dynamic> j) =>
      WritingItem(prompt: j['prompt'] as String, answer: j['answer'] as String, hint: j['hint'] as String?);
}

class QuizItem {
  final String type; // mcq | listen | write
  final String q;
  final List<String> options;
  final int answerIndex;
  final String? answerText;
  final String? audio;
  const QuizItem({required this.type, required this.q, this.options = const [], this.answerIndex = 0, this.answerText, this.audio});
  factory QuizItem.fromJson(Map<String, dynamic> j) => QuizItem(
        type: j['type'] as String,
        q: j['q'] as String,
        options: ((j['options'] ?? []) as List).map((e) => e.toString()).toList(),
        answerIndex: (j['a'] ?? 0) as int,
        answerText: j['answer'] as String?,
        audio: j['audio'] as String?,
      );
}

class Lesson {
  final String id;
  final String level;
  final int num;
  final String title;
  final String goal;
  final List<ExplainBlock> explain;
  final List<Vocab> vocab;
  final List<Sentence> sentences;
  final ReadingBlock? reading;
  final List<WritingItem> writing;
  final List<QuizItem> quiz;

  const Lesson({
    required this.id,
    required this.level,
    required this.num,
    required this.title,
    required this.goal,
    this.explain = const [],
    this.vocab = const [],
    this.sentences = const [],
    this.reading,
    this.writing = const [],
    this.quiz = const [],
  });

  factory Lesson.fromJson(Map<String, dynamic> j) => Lesson(
        id: j['id'] as String,
        level: (j['level'] ?? 'A1') as String,
        num: (j['num'] ?? 0) as int,
        title: j['title'] as String,
        goal: (j['goal'] ?? '') as String,
        explain: ((j['explain'] ?? []) as List).map((e) => ExplainBlock.fromJson(e as Map<String, dynamic>)).toList(),
        vocab: ((j['vocab'] ?? []) as List).map((e) => Vocab.fromJson(e as Map<String, dynamic>)).toList(),
        sentences: ((j['sentences'] ?? []) as List).map((e) => Sentence.fromJson(e as Map<String, dynamic>)).toList(),
        reading: j['reading'] == null ? null : ReadingBlock.fromJson(j['reading'] as Map<String, dynamic>),
        writing: ((j['writing'] ?? []) as List).map((e) => WritingItem.fromJson(e as Map<String, dynamic>)).toList(),
        quiz: ((j['quiz'] ?? []) as List).map((e) => QuizItem.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

class LessonMeta {
  final String id;
  final int num;
  final String title;
  final String goal;
  final String file;
  final bool available;
  const LessonMeta({required this.id, required this.num, required this.title, required this.goal, required this.file, this.available = true});
  factory LessonMeta.fromJson(Map<String, dynamic> j) => LessonMeta(
        id: j['id'] as String,
        num: (j['num'] ?? 0) as int,
        title: j['title'] as String,
        goal: (j['goal'] ?? '') as String,
        file: j['file'] as String,
        available: (j['available'] ?? true) as bool,
      );
}

class LevelMeta {
  final String code;
  final String title;
  final List<LessonMeta> lessons;
  const LevelMeta({required this.code, required this.title, required this.lessons});
  factory LevelMeta.fromJson(Map<String, dynamic> j) => LevelMeta(
        code: j['code'] as String,
        title: j['title'] as String,
        lessons: ((j['lessons'] ?? []) as List).map((e) => LessonMeta.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

class LanguageMeta {
  final String code;
  final String title;
  final String flag;
  final bool ready;
  final List<LevelMeta> levels;
  const LanguageMeta({required this.code, required this.title, this.flag = '', this.ready = true, required this.levels});
  factory LanguageMeta.fromJson(Map<String, dynamic> j) => LanguageMeta(
        code: j['code'] as String,
        title: j['title'] as String,
        flag: (j['flag'] ?? '') as String,
        ready: (j['ready'] ?? true) as bool,
        levels: ((j['levels'] ?? []) as List).map((e) => LevelMeta.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

class Manifest {
  final int version;
  final List<LanguageMeta> languages;
  const Manifest({required this.version, required this.languages});
  factory Manifest.fromJson(Map<String, dynamic> j) => Manifest(
        version: (j['version'] ?? 1) as int,
        languages: ((j['languages'] ?? []) as List).map((e) => LanguageMeta.fromJson(e as Map<String, dynamic>)).toList(),
      );
}
