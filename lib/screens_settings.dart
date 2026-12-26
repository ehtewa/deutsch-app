import 'package:flutter/material.dart';
import 'notif.dart';
import 'store.dart';
import 'widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('الإعدادات')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('التنبيه اليومي', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 6),
                  const Text('هيوصلك تنبيه كل يوم في الوقت اللي تختاره.', style: TextStyle(fontSize: 12, color: Colors.black54)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Switch(
                        value: s.reminderOn,
                        activeColor: kGreen,
                        onChanged: (v) async {
                          await s.setReminder(s.reminderTime, v);
                          await NotifService.instance.scheduleDaily(s.reminderTime, v);
                        },
                      ),
                      const SizedBox(width: 8),
                      Text(s.reminderTime, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      TextButton(
                        onPressed: () async {
                          final parts = s.reminderTime.split(':');
                          final t = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])),
                          );
                          if (t != null) {
                            final hh = t.hour.toString().padLeft(2, '0');
                            final mm = t.minute.toString().padLeft(2, '0');
                            await s.setReminder('$hh:$mm', true);
                            await NotifService.instance.scheduleDaily('$hh:$mm', true);
                          }
                        },
                        child: const Text('غيّر الوقت'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('سرعة الصوت', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 6),
                  const Text('كل صوت متسجل بنطق طبيعي. لو عايز نسخة أبطأ قولّي وأنا أضيفها.',
                      style: TextStyle(fontSize: 12, color: Colors.black54, height: 1.7)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('إعادة ضبط التقدم', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.red)),
                  const SizedBox(height: 6),
                  const Text('بيمسح الكلمات والدروس اللي خلصتها.', style: TextStyle(fontSize: 12, color: Colors.black54)),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (c) => AlertDialog(
                          title: const Text('متأكد؟'),
                          content: const Text('هيتمسح كل تقدمك في الأبلكيشن.'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('لا')),
                            TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('امسح')),
                          ],
                        ),
                      );
                      if (ok == true) await s.resetAll();
                    },
                    child: const Text('امسح التقدم'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Center(
              child: Text('تعلّم الألماني • النسخة 1.0.0', style: TextStyle(fontSize: 12, color: Colors.black38)),
            ),
          ],
        ),
      ),
    );
  }
}
