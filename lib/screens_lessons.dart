import 'package:flutter/material.dart';
import 'models.dart';
import 'screens_lesson.dart';
import 'store.dart';
import 'widgets.dart';

class LessonsScreen extends StatelessWidget {
  const LessonsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('المنهج')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            if (s.language?.ready == false)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SectionCard(
                  child: Text('مسار ${s.language!.title} لسه مقفول وهيفتح بعد الفرنساوي.', style: const TextStyle(fontSize: 13, height: 1.7)),
                ),
              ),
            for (final lv in s.levels.where((lv) => lv.lessons.isNotEmpty)) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(lv.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              ),
              for (final m in lv.lessons)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _LessonRow(meta: m, done: s.completedLessons.contains(m.id), unlocked: s.isUnlocked(m)),
                ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  final LessonMeta meta;
  final bool done;
  final bool unlocked;
  const _LessonRow({required this.meta, required this.done, required this.unlocked});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: done ? kGreen : const Color(0xFFEDE9DF),
              shape: BoxShape.circle,
            ),
            child: done
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
                : Text('${meta.num}', style: const TextStyle(fontWeight: FontWeight.w800, color: kInk)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meta.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, height: 1.4)),
                const SizedBox(height: 2),
                Text(meta.goal, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Colors.black54, height: 1.5)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (unlocked)
            TextButton(
              onPressed: () => openLesson(context, meta),
              child: Text(done ? 'راجع' : 'افتح', style: const TextStyle(fontWeight: FontWeight.w700)),
            )
          else
            const Icon(Icons.lock_outline_rounded, color: Colors.black26),
        ],
      ),
    );
  }
}
