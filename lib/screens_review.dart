import 'package:flutter/material.dart';
import 'audio.dart';
import 'store.dart';
import 'widgets.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});
  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late List<String> keys;
  int i = 0;
  bool revealed = false;

  @override
  void initState() {
    super.initState();
    keys = AppState.instance.dueKeys;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    if (keys.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('المراجعة')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('مفيش كلمات مستحقة دلوقتي. خلص درس جديد والكلمات هتيجي هنا في وقتها.',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 14, height: 1.8, color: Colors.black54)),
          ),
        ),
      );
    }
    if (i >= keys.length) {
      return Scaffold(
        appBar: AppBar(title: const Text('المراجعة')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_rounded, size: 52, color: kGreen),
                const SizedBox(height: 12),
                Text('خلصت مراجعة ${keys.length} كلمة', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                const Text('الكلمات اللي عرفتها هترجعلك بعد وقت أطول.', style: TextStyle(fontSize: 13, color: Colors.black54)),
                const SizedBox(height: 20),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: kGreen),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('تمام'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final key = keys[i];
    final card = s.cards[key]!;
    return Scaffold(
      appBar: AppBar(title: Text('المراجعة ${i + 1} / ${keys.length}')),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SectionCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PlayButton(path: card.audio, size: 54),
                      const SizedBox(height: 16),
                      DeText(card.de, size: 26, weight: FontWeight.w800, align: TextAlign.center),
                      const SizedBox(height: 16),
                      if (revealed)
                        Text(card.ar, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kGreen))
                      else
                        TextButton(
                          onPressed: () => setState(() => revealed = true),
                          child: const Text('إيه معناها؟'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (revealed)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                      onPressed: () async {
                        await s.gradeCard(key, false);
                        AudioService.instance.stop();
                        setState(() {
                          i += 1;
                          revealed = false;
                        });
                      },
                      child: const Text('غلطت'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: kGreen, padding: const EdgeInsets.symmetric(vertical: 14)),
                      onPressed: () async {
                        await s.gradeCard(key, true);
                        AudioService.instance.stop();
                        setState(() {
                          i += 1;
                          revealed = false;
                        });
                      },
                      child: const Text('عرفتها'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
