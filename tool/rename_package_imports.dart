import 'dart:io';

void main() {
  final root = Directory.current;
  final dartFiles = <File>[];

  void collect(Directory dir) {
    for (final entity in dir.listSync(recursive: false, followLinks: false)) {
      if (entity is Directory) {
        final base = entity.path.split(Platform.pathSeparator).last;
        if (base == 'build' ||
            base == '.dart_tool' ||
            base == '.idea' ||
            base == '.git' ||
            base == 'ios' ||
            base == 'android' ||
            base == 'macos' ||
            base == 'linux' ||
            base == 'windows' ||
            base == 'web') {
          continue;
        }
        collect(entity);
        continue;
      }
      if (entity is File && entity.path.endsWith('.dart')) {
        dartFiles.add(entity);
      }
    }
  }

  for (final dirName in ['lib', 'test', 'integration_test', 'tool']) {
    final dir = Directory('${root.path}${Platform.pathSeparator}$dirName');
    if (dir.existsSync()) {
      collect(dir);
    }
  }

  var changedFiles = 0;
  var changedOccurrences = 0;

  for (final file in dartFiles) {
    final before = file.readAsStringSync();
    final after = before.replaceAll('package:jadeedi/', 'package:jadeedi/');
    if (before == after) continue;
    changedOccurrences += _countOccurrences(before, 'package:jadeedi/');
    file.writeAsStringSync(after);
    changedFiles++;
  }

  stdout.writeln('Updated $changedOccurrences imports across $changedFiles files.');
}

int _countOccurrences(String text, String needle) {
  var count = 0;
  var index = 0;
  while (true) {
    final found = text.indexOf(needle, index);
    if (found < 0) return count;
    count++;
    index = found + needle.length;
  }
}
