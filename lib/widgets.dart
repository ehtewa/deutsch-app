import 'package:flutter/material.dart';
import 'audio.dart';

const Color kInk = Color(0xFF15221F);
const Color kGreen = Color(0xFF1B4B43);
const Color kSand = Color(0xFFF7F5F0);
const Color kGold = Color(0xFFC9A227);

/// German text: always left to right inside an RTL app.
class DeText extends StatelessWidget {
  final String text;
  final double size;
  final FontWeight weight;
  final Color? color;
  final TextAlign align;
  const DeText(this.text, {super.key, this.size = 20, this.weight = FontWeight.w600, this.color, this.align = TextAlign.left});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text(
        text,
        textAlign: align,
        style: TextStyle(fontSize: size, fontWeight: weight, color: color ?? kInk, height: 1.5),
      ),
    );
  }
}

class PlayButton extends StatelessWidget {
  final String? path;
  final double size;
  final Color color;
  const PlayButton({super.key, required this.path, this.size = 40, this.color = kGreen});

  @override
  Widget build(BuildContext context) {
    final enabled = path != null && path!.isNotEmpty;
    return Semantics(
      label: 'شغّل الصوت',
      button: true,
      child: InkResponse(
        onTap: enabled ? () => AudioService.instance.play(path) : null,
        radius: size / 2 + 6,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: enabled ? color.withValues(alpha: 0.10) : Colors.black12,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.volume_up_rounded, size: size * 0.55, color: enabled ? color : Colors.black26),
        ),
      ),
    );
  }
}

class SectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  const SectionCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x11000000)),
        boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 12, offset: Offset(0, 4))],
      ),
      child: child,
    );
  }
}

class LevelBar extends StatelessWidget {
  final String label;
  final int done;
  final int total;
  const LevelBar({super.key, required this.label, required this.done, required this.total});

  @override
  Widget build(BuildContext context) {
    final p = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: kInk)),
            const Spacer(),
            Text('$done من $total', style: const TextStyle(fontSize: 13, color: Colors.black54)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: p,
            minHeight: 10,
            backgroundColor: const Color(0xFFE6E2D8),
            valueColor: const AlwaysStoppedAnimation(kGreen),
          ),
        ),
      ],
    );
  }
}

class StatTile extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  const StatTile({super.key, required this.value, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SectionCard(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: kGreen, size: 22),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kInk)),
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}

void showSnack(BuildContext context, String msg) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(msg),
    behavior: SnackBarBehavior.floating,
    backgroundColor: kInk,
  ));
}
