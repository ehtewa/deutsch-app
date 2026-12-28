import 'package:flutter/material.dart';
import 'models.dart';
import 'screens_lesson.dart';
import 'screens_lessons.dart';
import 'screens_review.dart';
import 'screens_settings.dart';
import 'store.dart';
import 'widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final next = s.nextLesson;
        final due = s.dueKeys.length;
        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('أهلاً يا أحمد', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: kInk)),
                          SizedBox(height: 2),
                          Text('درس النهاردة جاهز', style: TextStyle(fontSize: 14, color: Colors.black54)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'الإعدادات',
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
                      icon: const Icon(Icons.settings_outlined, color: kInk),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final l in s.languages)
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: ChoiceChip(
                          label: Text(l.ready ? l.title : '${l.title} (قريباً)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: l.code == s.lang ? Colors.white : kInk)),
                          selected: l.code == s.lang,
                          selectedColor: kGreen,
                          backgroundColor: Colors.white,
                          onSelected: (_) => s.setLang(l.code),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (s.language?.ready == false)
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('مسار ${s.language!.title} لسه مقفول', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 6),
                        const Text('شغّالين عليه وهينزل بعد الفرنساوي. الفرنساوي جاهز من فوق.', style: TextStyle(fontSize: 13, color: Colors.black54, height: 1.7)),
                      ],
                    ),
                  )
                else if (next != null)
                  SectionCard(
                    color: kGreen,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(20)),
                              child: Text('الدرس ${next.num} • ${s.completedLessons.contains(next.id) ? "خلصته" : "جاهز"}',
                                  style: const TextStyle(color: Colors.white, fontSize: 12)),
                            ),
                            const Spacer(),
                            const Icon(Icons.local_fire_department_rounded, color: kGold, size: 18),
                            const SizedBox(width: 4),
                            Text('${s.streakCount} يوم', style: const TextStyle(color: Colors.white, fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(next.title, style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800, height: 1.4)),
                        const SizedBox(height: 6),
                        Text(next.goal, style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13, height: 1.6)),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: kGreen,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () => openLesson(context, next),
                            child: const Text('ابدأ الدرس', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    StatTile(value: '${s.wordsKnown}', label: 'كلمة معاك', icon: Icons.translate_rounded),
                    const SizedBox(width: 10),
                    StatTile(value: '${s.lessonsDone}', label: 'درس خلصته', icon: Icons.check_circle_outline_rounded),
                    const SizedBox(width: 10),
                    StatTile(value: '$due', label: 'مراجعة مستحقة', icon: Icons.autorenew_rounded),
                  ],
                ),
                const SizedBox(height: 16),
                if (due > 0)
                  SectionCard(
                    child: Row(
                      children: [
                        const Icon(Icons.repeat_rounded, color: kGreen),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('عندك $due كلمة مستحقة للمراجعة', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                              const SizedBox(height: 2),
                              const Text('دقيقتين وهتفضل في دماغك', style: TextStyle(fontSize: 12, color: Colors.black54)),
                            ],
                          ),
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: kGreen, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReviewScreen())),
                          child: const Text('راجع'),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('المنهج', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          const Spacer(),
                          TextButton(
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LessonsScreen())),
                            child: const Text('كل الدروس'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      for (final lv in s.levels.where((lv) => lv.lessons.isNotEmpty))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: LevelBar(
                            label: lv.title,
                            done: lv.lessons.where((l) => s.completedLessons.contains(l.id)).length,
                            total: lv.lessons.where((l) => l.available).length,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
