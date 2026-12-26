import 'package:flutter/material.dart';
import 'audio.dart';
import 'models.dart';
import 'store.dart';
import 'widgets.dart';

Future<void> openLesson(BuildContext context, LessonMeta meta) async {
  await Navigator.push(context, MaterialPageRoute(builder: (_) => LessonScreen(meta: meta)));
}

class LessonScreen extends StatefulWidget {
  final LessonMeta meta;
  const LessonScreen({super.key, required this.meta});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  Lesson? lesson;
  int step = 0;

  static const List<String> stepNames = ['الشرح', 'الكلمات', 'الجمل', 'القراءة', 'الكتابة', 'الامتحان'];

  @override
  void initState() {
    super.initState();
    AppState.instance.lesson(widget.meta).then((l) {
      if (mounted) setState(() => lesson = l);
    });
  }

  @override
  void dispose() {
    AudioService.instance.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = lesson;
    return Scaffold(
      appBar: AppBar(
        title: Text('الدرس ${widget.meta.num}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(34),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
            child: Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (step + 1) / stepNames.length,
                      minHeight: 6,
                      backgroundColor: const Color(0xFFE6E2D8),
                      valueColor: const AlwaysStoppedAnimation(kGreen),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(stepNames[step], style: const TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
        ),
      ),
      body: l == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 120),
              children: _stepBody(l),
            ),
      bottomNavigationBar: l == null
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
                decoration: const BoxDecoration(color: kSand, border: Border(top: BorderSide(color: Color(0x11000000)))),
                child: Row(
                  children: [
                    if (step > 0)
                      OutlinedButton(
                        onPressed: () => setState(() => step -= 1),
                        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14)),
                        child: const Text('السابق'),
                      ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: kGreen,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          if (step < stepNames.length - 1) {
                            setState(() => step += 1);
                          } else {
                            Navigator.pop(context);
                          }
                        },
                        child: Text(step < stepNames.length - 1 ? 'التالي' : 'خلصت الدرس'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  List<Widget> _stepBody(Lesson l) {
    switch (step) {
      case 0:
        return [
          Text(l.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.5)),
          const SizedBox(height: 6),
          Text('الهدف: ${l.goal}', style: const TextStyle(fontSize: 13, color: Colors.black54, height: 1.6)),
          const SizedBox(height: 16),
          for (final b in l.explain)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: kGreen)),
                    const SizedBox(height: 8),
                    Text(b.body, style: const TextStyle(fontSize: 14, height: 1.9)),
                  ],
                ),
              ),
            ),
        ];
      case 1:
        return [
          const _StepTitle('الكلمات', 'دوس على الصوت واسمع، وكرر بصوت عالي.'),
          for (final v in l.vocab)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SectionCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PlayButton(path: v.audio, size: 38),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              DeText(v.de, size: 19, weight: FontWeight.w700),
                              const SizedBox(height: 3),
                              Text(v.ar, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (v.exDe != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          PlayButton(path: v.exAudio, size: 30, color: kGold),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                DeText(v.exDe!, size: 14, weight: FontWeight.w500),
                                if (v.exAr != null)
                                  Text(v.exAr!, style: const TextStyle(fontSize: 12, color: Colors.black54, height: 1.6)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ];
      case 2:
        return [
          const _StepTitle('الجمل', 'اسمع الجملة، كررها، وبعدين سجّل صوتك وقارن.'),
          for (final s in l.sentences)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DeText(s.de, size: 17),
                    const SizedBox(height: 4),
                    Text(s.ar, style: const TextStyle(fontSize: 13, color: Colors.black54, height: 1.6)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        PlayButton(path: s.audio),
                        const SizedBox(width: 8),
                        _RecorderButton(path: s.audio),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ];
      case 3:
        final r = l.reading;
        if (r == null) return [const Text('مفيش قراءة في الدرس ده.')];
        return [
          const _StepTitle('القراءة', 'اقرا النص، وبعدين اسمعه.'),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: kGreen)),
                const SizedBox(height: 10),
                DeText(r.de, size: 16, weight: FontWeight.w500),
                const SizedBox(height: 10),
                PlayButton(path: r.audio),
                const Divider(height: 26),
                Text(r.ar, style: const TextStyle(fontSize: 13, height: 1.9, color: Colors.black87)),
                for (final n in r.notes) ...[
                  const SizedBox(height: 8),
                  Text('• $n', style: const TextStyle(fontSize: 12, height: 1.8, color: Colors.black54)),
                ],
              ],
            ),
          ),
        ];
      case 4:
        return [
          const _StepTitle('الكتابة', 'اكتب الإجابة بالفرنساوي وبعدين اتأكد.'),
          for (var i = 0; i < l.writing.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _WritingCard(item: l.writing[i]),
            ),
        ];
      default:
        return [
          const _StepTitle('الامتحان', 'لازم تجيب ٧٠٪ على الأقل عشان الدرس يتحسب.'),
          _QuizView(
            lesson: l,
            onFinished: (correct, total) async {
              final passed = total > 0 && correct / total >= 0.7;
              await AppState.instance.completeLesson(l.id, passed: passed);
              if (mounted) {
                showSnack(context, passed ? 'تمام! الدرس اتحسب. ($correct من $total)' : 'محصلتش ٧٠٪. جرّب تاني بعد المراجعة. ($correct من $total)');
              }
            },
          ),
        ];
    }
  }
}


/// Accepts answers typed without accents, in any case, and without punctuation.
String normalizeAnswer(String s) {
  var t = s.toLowerCase().trim();
  const map = {
    'à': 'a', 'â': 'a', 'ä': 'a', 'á': 'a', 'ã': 'a',
    'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
    'î': 'i', 'ï': 'i', 'í': 'i',
    'ô': 'o', 'ö': 'o', 'ó': 'o', 'õ': 'o',
    'ù': 'u', 'û': 'u', 'ü': 'u', 'ú': 'u',
    'ç': 'c', 'ñ': 'n', 'œ': 'oe', 'æ': 'ae', 'ß': 'ss',
  };
  final sb = StringBuffer();
  for (final ch in t.split('')) {
    sb.write(map[ch] ?? ch);
  }
  t = sb.toString();
  t = t.replaceAll(RegExp(r"[.,!?;:'\u2019]"), ' ');
  t = t.replaceAll(RegExp(r'\s+'), ' ').trim();
  return t;
}

class _StepTitle extends StatelessWidget {
  final String title;
  final String sub;
  const _StepTitle(this.title, this.sub);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(sub, style: const TextStyle(fontSize: 13, color: Colors.black54, height: 1.6)),
        ],
      ),
    );
  }
}

class _RecorderButton extends StatefulWidget {
  final String? path;
  const _RecorderButton({this.path});
  @override
  State<_RecorderButton> createState() => _RecorderButtonState();
}

class _RecorderButtonState extends State<_RecorderButton> {
  bool recording = false;
  String? last;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        OutlinedButton.icon(
          onPressed: () async {
            final a = AudioService.instance;
            if (!recording) {
              final ok = await a.startRecording();
              if (!mounted) return;
              if (!ok) {
                showSnack(context, 'محتاج إذن المايك');
                return;
              }
              setState(() => recording = true);
            } else {
              final p = await a.stopRecording();
              if (!mounted) return;
              setState(() {
                recording = false;
                last = p;
              });
            }
          },
          icon: Icon(recording ? Icons.stop_rounded : Icons.mic_none_rounded, size: 18),
          label: Text(recording ? 'وقف' : 'سجّل'),
        ),
        if (last != null) ...[
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: () => AudioService.instance.playFile(last),
            icon: const Icon(Icons.play_arrow_rounded, size: 18),
            label: const Text('صوتك'),
          ),
        ],
      ],
    );
  }
}

class _WritingCard extends StatefulWidget {
  final WritingItem item;
  const _WritingCard({required this.item});
  @override
  State<_WritingCard> createState() => _WritingCardState();
}

class _WritingCardState extends State<_WritingCard> {
  final ctrl = TextEditingController();
  bool? correct;

  String _norm(String s) => normalizeAnswer(s);

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.item.prompt, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.7)),
          if (widget.item.hint != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(widget.item.hint!, style: const TextStyle(fontSize: 12, color: Colors.black45)),
            ),
          const SizedBox(height: 10),
          Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(
              controller: ctrl,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                hintText: 'Votre réponse',
                filled: true,
                fillColor: const Color(0xFFF4F2EC),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: kGreen),
                onPressed: () {
                  final ok = _norm(ctrl.text) == _norm(widget.item.answer);
                  setState(() => correct = ok);
                },
                child: const Text('اتأكد'),
              ),
              if (correct != null) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    correct! ? 'صح' : 'الصح: ${widget.item.answer}',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: correct! ? kGreen : Colors.red.shade700),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _QuizView extends StatefulWidget {
  final Lesson lesson;
  final void Function(int correct, int total) onFinished;
  const _QuizView({required this.lesson, required this.onFinished});
  @override
  State<_QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<_QuizView> {
  int index = 0;
  int correct = 0;
  int? picked;
  final ctrl = TextEditingController();
  bool answered = false;
  bool finished = false;

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  List<QuizItem> get items => widget.lesson.quiz;

  Future<void> _answer(bool ok, QuizItem q) async {
    setState(() {
      answered = true;
      picked = picked;
      if (ok) correct += 1;
    });
    final v = _vocabFor(q);
    if (v != null) await AppState.instance.registerWord(v, correct: ok);
  }

  Vocab? _vocabFor(QuizItem q) {
    final audio = q.audio;
    if (audio != null) {
      for (final v in widget.lesson.vocab) {
        if (v.audio == audio) return v;
      }
    }
    for (final v in widget.lesson.vocab) {
      if (q.q.contains(v.ar) || (q.answerText != null && q.answerText == v.de)) return v;
    }
    return null;
  }

  void _next() {
    if (index + 1 >= items.length) {
      setState(() => finished = true);
      widget.onFinished(correct, items.length);
    } else {
      setState(() {
        index += 1;
        picked = null;
        answered = false;
        ctrl.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const Text('مفيش أسئلة.');
    if (finished) {
      return SectionCard(
        child: Column(
          children: [
            const Icon(Icons.emoji_events_rounded, size: 42, color: kGold),
            const SizedBox(height: 8),
            Text('نتيجتك: $correct من ${items.length}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(correct / items.length >= 0.7 ? 'عدّيت الدرس. الكلمات اللي غلطت فيها رجعتلك في المراجعة.' : 'محتاج ٧٠٪. راجع الكلمات وجرب تاني.',
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Colors.black54, height: 1.6)),
          ],
        ),
      );
    }
    final q = items[index];
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('سؤال ${index + 1} من ${items.length}', style: const TextStyle(fontSize: 12, color: Colors.black45)),
          const SizedBox(height: 10),
          if (q.audio != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PlayButton(path: q.audio, size: 52),
            ),
          Text(q.q, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, height: 1.7)),
          const SizedBox(height: 12),
          if (q.type == 'write')
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: TextField(
                    controller: ctrl,
                    textDirection: TextDirection.ltr,
                    decoration: InputDecoration(
                      hintText: 'Écrivez en français',
                      filled: true,
                      fillColor: const Color(0xFFF4F2EC),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                if (!answered)
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: kGreen),
                    onPressed: () {
                      final ok = normalizeAnswer(ctrl.text) == normalizeAnswer(q.answerText ?? '');
                      _answer(ok, q);
                    },
                    child: const Text('اتأكد'),
                  )
                else
                  Text('الإجابة: ${q.answerText}', style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            )
          else
            for (var i = 0; i < q.options.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: answered
                      ? null
                      : () {
                          setState(() => picked = i);
                          _answer(i == q.answerIndex, q);
                        },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: answered
                          ? (i == q.answerIndex
                              ? kGreen.withValues(alpha: 0.12)
                              : (i == picked ? Colors.red.withValues(alpha: 0.08) : const Color(0xFFF4F2EC)))
                          : const Color(0xFFF4F2EC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: answered && i == q.answerIndex ? kGreen : Colors.transparent,
                      ),
                    ),
                    child: Text(q.options[i], style: const TextStyle(fontSize: 14, height: 1.5)),
                  ),
                ),
              ),
          if (answered)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: kInk),
                  onPressed: _next,
                  child: Text(index + 1 >= items.length ? 'شوف النتيجة' : 'السؤال اللي بعده'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
