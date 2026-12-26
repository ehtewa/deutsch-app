import 'package:flutter/material.dart';
import 'models.dart';
import 'store.dart';
import 'widgets.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('تقدمي')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            Row(
              children: [
                StatTile(value: '${s.wordsKnown}', label: 'كلمة معاك', icon: Icons.translate_rounded),
                const SizedBox(width: 10),
                StatTile(value: '${s.lessonsDone}', label: 'درس خلصته', icon: Icons.menu_book_rounded),
                const SizedBox(width: 10),
                StatTile(value: '${s.streakCount}', label: 'يوم ورا بعض', icon: Icons.local_fire_department_rounded),
              ],
            ),
            const SizedBox(height: 16),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('المستويات', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 14),
                  for (final lv in s.levels.where((lv) => lv.lessons.isNotEmpty))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: LevelBar(
                        label: lv.title,
                        done: lv.lessons.where((l) => s.completedLessons.contains(l.id)).length,
                        total: lv.lessons.where((l) => l.available).length,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('الكلمات', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text('عندك ${s.cards.length} كلمة بدأت تتعلمها، منهم ${s.wordsKnown} عدّت مرحلة أولى.',
                      style: const TextStyle(fontSize: 13, color: Colors.black54, height: 1.8)),
                  const SizedBox(height: 8),
                  Text('مستحقة للمراجعة دلوقتي: ${s.dueKeys.length}', style: const TextStyle(fontSize: 13, height: 1.8)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
