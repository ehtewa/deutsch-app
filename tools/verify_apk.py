#!/usr/bin/env python3
"""بوابة تحقق: تتأكد إن كل اللي المنهج بيعلنه موجود فعلاً جوه الـAPK قبل النشر."""
import json, sys, zipfile

APK = sys.argv[1] if len(sys.argv) > 1 else 'build/app/outputs/flutter-apk/app-release.apk'
ROOT = 'assets/flutter_assets/assets/'
MANIFEST = ROOT + 'content/manifest.json'

z = zipfile.ZipFile(APK)
names = set(z.namelist())

if MANIFEST not in names:
    print('FAIL: manifest not in apk:', MANIFEST)
    sys.exit(1)

manifest = json.loads(z.read(MANIFEST))
print('manifest version:', manifest.get('version'))

problems = []
lesson_total = 0
audio_expected = 0
audio_found = 0

for lang in manifest['languages']:
    for level in lang['levels']:
        for lesson in level['lessons']:
            if not lesson.get('available'):
                continue
            lesson_total += 1
            path = ROOT + 'content/' + lesson['file']
            if path not in names:
                problems.append('missing lesson file: ' + lesson['file'])
                continue
            data = json.loads(z.read(path))
            refs = []
            for v in data['vocab']:
                refs += [v['audio'], v['ex_audio']]
            for s in data['sentences']:
                refs.append(s['audio'])
            if data.get('reading') and data['reading'].get('audio'):
                refs.append(data['reading']['audio'])
            for q in data['quiz']:
                if q.get('audio'):
                    refs.append(q['audio'])
            for r in refs:
                audio_expected += 1
                if ROOT + 'audio/' + r in names:
                    audio_found += 1
                else:
                    problems.append('missing audio %s in %s' % (r, lesson['file']))

# كل ملف صوت مذكور لازم يكون جوه الـAPK
apk_audio = len([n for n in names if '/audio/' in n])
print('lessons declared in manifest:', lesson_total)
print('audio files in apk:', apk_audio)
print('audio refs checked:', audio_expected, '| found:', audio_found)

if problems:
    print('FAIL: %d problems' % len(problems))
    for p in problems[:25]:
        print('  -', p)
    sys.exit(1)

if lesson_total == 0 or audio_found == 0:
    print('FAIL: empty content')
    sys.exit(1)

print('OK: every declared lesson and audio file is inside the apk')
