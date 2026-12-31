import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/training/catalog_names.dart';
import 'package:mytrainer/training/exercise_words.dart';
import 'package:mytrainer/training/training.dart';
import 'package:mytrainer/voice/spoken_workout.dart';

/// The built-in list: the first 19 and those of the migration.
final _all = [
  for (final n in const [
    'Spiešana guļus', 'Hanteļu spiešana guļus slīpi', 'Vilkme pie krūtīm', 'Stieņa vilkme slīpumā', //
    'Vilkme ar taisnām kājām', 'Spiešana stāvus', 'Hanteļu spiešana sēdus', 'Hanteļu pacelšana sānis',
    'Bicepsa saliekšana ar stieni', 'Tricepsa iztaisnošana trosē', 'Pietupieni', 'Kāju spiešana',
    'Rumāņu vilkme',
  ])
    Exercise(n, n, MuscleGroup.chest, weighted: true),
  for (final n in const [
    'Izklupieni', 'Atspiešanās', 'Pievilkšanās', 'Kāju pacelšana karājoties', 'Burpiji', 'Planks', //
  ])
    Exercise(n, n, MuscleGroup.chest, weighted: false),
  for (final m in RegExp(r"^  \('(.+)', '(\w+)', (null|[\d.]+)\),?$", multiLine: true).allMatches(
      File('supabase/migrations/20261231000600_more_exercises.sql').readAsStringSync()))
    Exercise(m[1]!, m[1]!, MuscleGroup.values.singleWhere((g) => g.db == m[2]),
        weighted: m[3] != 'null', step: double.tryParse(m[3]!) ?? 2.5),
];

String read(String text) => writtenWorkout(text,
        weighted: (name) => exerciseFor(name, _all)?.weighted ?? true)
    .map((e) => '${exerciseFor(e.name, _all)?.name ?? '?${e.name}'}: ${e.sets.join(' ')}')
    .join(' | ');

void main() {
  test('exercises by their names and short names', () {
    for (final (said, name) in const [
      ('bench', 'Spiešana guļus'), ('Bench press', 'Spiešana guļus'), ('жим лёжа', 'Spiešana guļus'), //
      ('spiešana guļus', 'Spiešana guļus'), ('squats', 'Pietupieni'), ('pietupienus', 'Pietupieni'),
      ('приседания', 'Pietupieni'), ('pull-ups', 'Pievilkšanās'), ('pullups', 'Pievilkšanās'),
      ('push ups', 'Atspiešanās'), ('lat pulldown', 'Vilkme pie krūtīm'), ('rows', 'Stieņa vilkme slīpumā'),
      ('RDL', 'Rumāņu vilkme'), ('leg press', 'Kāju spiešana'), ('жим ногами', 'Kāju spiešana'),
      ('bicep curls', 'Bicepsa saliekšana ar stieni'), ('biceps', 'Bicepsa saliekšana ar stieni'),
      ('lateral raises', 'Hanteļu pacelšana sānis'), ('overhead press', 'Spiešana stāvus'),
      ('deadlift', 'Vilkme no zemes'), ('становая тяга', 'Vilkme no zemes'), ('dips', 'Atspiešanās uz līdztekām'),
      ('incline bench press', 'Stieņa spiešana guļus slīpi'), ('chin ups', 'Pievilkšanās ar apakšējo tvērienu'),
      ('dumbbell press', 'Hanteļu spiešana guļus'), ('front squats', 'Priekšējie pietupieni'),
      ('leg curls', 'Kāju saliekšana trenažierī'), ('leg extensions', 'Kāju iztaisnošana trenažierī'),
      ('calf raises', 'Ikru pacelšana stāvus'), ('hammer curls', 'Āmura saliekšana'), ('crunches', 'Vēdera prese'),
      ('hip thrusts', 'Gurnu pacelšana ar stieni'), ('lunges', 'Izklupieni'), ('skull crushers', 'Franču spiešana guļus'),
      ('shoulder press', 'Hanteļu spiešana sēdus'), ('cable rows', 'Horizontālā vilkme trosē'), ('plank', 'Planks'),
      ('farmers walk', 'Fermiera gājiens'), ('болгарские выпады', 'Bulgāru izklupieni'), ('отжимания на брусьях', 'Atspiešanās uz līdztekām'),
      ('отжимания', 'Atspiešanās'), ('подтягивания', 'Pievilkšanās'), ('kāju pacelšana', 'Kāju pacelšana karājoties'),
      ('incline dumbbell press', 'Hanteļu spiešana guļus slīpi'), ('тяга на прямых ногах', 'Vilkme ar taisnām kājām'),
    ]) {
      expect(exerciseFor(said, _all)?.name, name, reason: said);
    }
    for (final unclear in ['press', 'vilkme', 'yoga', '']) {
      expect(exerciseFor(unclear, _all), isNull, reason: unclear);
    }
  });

  test('every exercise has its names in all languages, and each finds only it', () {
    expect(_all.length, 19 + 80);
    for (final e in _all) {
      expect(catalogNames(e.name), hasLength(2), reason: e.name);
      for (final n in [e.name, ...otherNames(e.name)]) {
        expect(exerciseFor(n, _all)?.name, e.name, reason: n);
      }
    }
  });

  test('the server knows the same names of the exercises', () {
    final server = {
      for (final m in RegExp(r"^  '(.+?)': '(.+)',$", multiLine: true).allMatches(
          File('supabase/functions/_shared/exercise_names.ts').readAsStringSync()))
        m[1]!: m[2]!.replaceAll(r"\'", "'")
    };
    expect(server, {for (final e in _all) e.name: catalogNames(e.name).first});
  });

  test('a workout written in one go', () {
    for (final (text, want) in const [
      ('bench press 3x8 80 kg, squats 5x5 at 100',
        'Spiešana guļus: 80x8 80x8 80x8 | Pietupieni: 100x5 100x5 100x5 100x5 100x5'),
      ('Bench press 80x8, 80x8, 75x6\nPull-ups 10, 8, 6',
        'Spiešana guļus: 80x8 80x8 75x6 | Pievilkšanās: 0x10 0x8 0x6'),
      ('bench 80x8,80x7', 'Spiešana guļus: 80x8 80x7'),
      ('bench press 80kg 8,8,6', 'Spiešana guļus: 80x8 80x8 80x6'),
      ('bench press 80kg 8/8/6', 'Spiešana guļus: 80x8 80x8 80x6'),
      ('3 sets of bench press, 8 reps at 80 kg', 'Spiešana guļus: 80x8 80x8 80x8'),
      ('bench press 3 sets of 8 reps at 82.5 kg RPE 9', 'Spiešana guļus: 82.5x8@9 82.5x8@9 82.5x8@9'),
      ('spiešana guļus 3 sērijas pa 8 reizēm ar 80 kg', 'Spiešana guļus: 80x8 80x8 80x8'),
      ('pietupieni 100 kg 5 reizes un kāju spiešana 3x12 150 kg',
        'Pietupieni: 100x5 | Kāju spiešana: 150x12 150x12 150x12'),
      ('жим лёжа 3 подхода по 8 с весом 80 кг, приседания 100 на 5',
        'Spiešana guļus: 80x8 80x8 80x8 | Pietupieni: 100x5'),
      ('squat 3x5x100', 'Pietupieni: 100x5 100x5 100x5'),
      ('squat 100x5x3', 'Pietupieni: 100x5 100x5 100x5'),
      ('squat 100kgx5', 'Pietupieni: 100x5'),
      ('squat 3x5x100kg', 'Pietupieni: 100x5 100x5 100x5'),
      ('push ups 3x20', 'Atspiešanās: 0x20 0x20 0x20'),
      ('bench 80x8 squat 100x5', 'Spiešana guļus: 80x8 | Pietupieni: 100x5'),
      ('squats 3x8, 60 kg', 'Pietupieni: 60x8 60x8 60x8'),
      ('bench press eighty kilos eight reps', 'Spiešana guļus: 80x8'),
      // Missing or impossible values stay empty.
      ('bench press 3x8', 'Spiešana guļus: ?x8 ?x8 ?x8'),
      ('bench press 80 kg', 'Spiešana guļus: 80x?'),
      ('bench press 80.1 kg 8 reps', 'Spiešana guļus: ?x8'),
      ('deadlift 140x3', 'Vilkme no zemes: 140x3'),
      ('zercher squat 140x3', '?zercher squat: 140x3'),
      ('great workout today', ''), ('', ''),
    ]) {
      expect(read(text), want, reason: text);
    }
  });
}
