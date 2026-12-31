// The built-in exercises and programs are stored in Latvian. Their names in the
// other languages are here; anything an administrator adds is shown as written.
import 'package:flutter/widgets.dart';

import '../common/messages.dart';

const _en = {
  'Spiešana guļus': 'Bench press',
  'Hanteļu spiešana guļus slīpi': 'Incline dumbbell press',
  'Atspiešanās': 'Push-up',
  'Vilkme pie krūtīm': 'Lat pulldown',
  'Stieņa vilkme slīpumā': 'Bent-over barbell row',
  'Pievilkšanās': 'Pull-up',
  'Vilkme ar taisnām kājām': 'Stiff-leg deadlift',
  'Spiešana stāvus': 'Overhead press',
  'Hanteļu spiešana sēdus': 'Seated dumbbell press',
  'Hanteļu pacelšana sānis': 'Dumbbell lateral raise',
  'Bicepsa saliekšana ar stieni': 'Barbell curl',
  'Tricepsa iztaisnošana trosē': 'Cable triceps pushdown',
  'Pietupieni': 'Squat',
  'Kāju spiešana': 'Leg press',
  'Rumāņu vilkme': 'Romanian deadlift',
  'Izklupieni': 'Lunge',
  'Kāju pacelšana karājoties': 'Hanging leg raise',
  'Burpiji': 'Burpee',
  'Planks': 'Plank',
  'Augšējā ķermeņa daļa': 'Upper body',
  'Spēka treniņš krūtīm, mugurai, pleciem un rokām.':
      'Strength training for the chest, back, shoulders and arms.',
  'Apakšējā ķermeņa daļa': 'Lower body',
  'Spēka treniņš kājām un vēdera muskuļiem.': 'Strength training for the legs and abs.',
  'Viss ķermenis iesācējiem': 'Full body for beginners',
  'Pamata vingrinājumi visām lielajām muskuļu grupām trīs reizes nedēļā.':
      'Basic exercises for all major muscle groups, three times a week.',
};

const _ru = {
  'Spiešana guļus': 'Жим лёжа',
  'Hanteļu spiešana guļus slīpi': 'Жим гантелей на наклонной скамье',
  'Atspiešanās': 'Отжимания',
  'Vilkme pie krūtīm': 'Тяга верхнего блока к груди',
  'Stieņa vilkme slīpumā': 'Тяга штанги в наклоне',
  'Pievilkšanās': 'Подтягивания',
  'Vilkme ar taisnām kājām': 'Тяга на прямых ногах',
  'Spiešana stāvus': 'Жим стоя',
  'Hanteļu spiešana sēdus': 'Жим гантелей сидя',
  'Hanteļu pacelšana sānis': 'Подъём гантелей в стороны',
  'Bicepsa saliekšana ar stieni': 'Сгибание рук со штангой',
  'Tricepsa iztaisnošana trosē': 'Разгибание рук на блоке',
  'Pietupieni': 'Приседания',
  'Kāju spiešana': 'Жим ногами',
  'Rumāņu vilkme': 'Румынская тяга',
  'Izklupieni': 'Выпады',
  'Kāju pacelšana karājoties': 'Подъём ног в висе',
  'Burpiji': 'Бёрпи',
  'Planks': 'Планка',
  'Augšējā ķermeņa daļa': 'Верхняя часть тела',
  'Spēka treniņš krūtīm, mugurai, pleciem un rokām.':
      'Силовая тренировка для груди, спины, плеч и рук.',
  'Apakšējā ķermeņa daļa': 'Нижняя часть тела',
  'Spēka treniņš kājām un vēdera muskuļiem.': 'Силовая тренировка для ног и пресса.',
  'Viss ķermenis iesācējiem': 'Всё тело для начинающих',
  'Pamata vingrinājumi visām lielajām muskuļu grupām trīs reizes nedēļā.':
      'Базовые упражнения для всех крупных групп мышц, три раза в неделю.',
};

/// The name or description of an exercise or program in the app's language.
String catalogText(BuildContext context, String latvian) => switch (context.l10n.localeName) {
      'en' => _en[latvian] ?? latvian,
      'ru' => _ru[latvian] ?? latvian,
      _ => latvian,
    };

/// The other languages' names of a built-in exercise or program.
Iterable<String> catalogNames(String latvian) => [?_en[latvian], ?_ru[latvian]];
