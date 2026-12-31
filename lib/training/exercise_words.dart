// Finds the exercise that a few typed or spoken words mean, in any of the
// app's languages and in the short names people use at the gym.
import '../nutrition/nutrition.dart' show normalizeText;
import '../voice/spoken_words.dart';
import 'catalog_names.dart';
import 'training.dart';

const _short = <String, List<String>>{
  'Spiešana guļus': ['bench', 'barbell bench press', 'guļus', 'stieņa spiešana guļus', 'жим', 'жим штанги лёжа'],
  'Hanteļu spiešana guļus slīpi': ['incline bench press', 'incline press', 'slīpā spiešana', 'наклонный жим'],
  'Atspiešanās': ['pushup', 'press up', 'pumpēšanās'],
  'Vilkme pie krūtīm': ['pulldown', 'lat', 'augšējā bloka vilkme', 'верхний блок', 'вертикальная тяга'],
  'Stieņa vilkme slīpumā': ['row', 'barbell row', 'bent over row', 'stieņa vilkme'],
  'Pievilkšanās': ['pullup', 'chin up', 'chinup'],
  'Vilkme ar taisnām kājām': ['stiff legged deadlift', 'мёртвая тяга'],
  'Spiešana stāvus': ['ohp', 'military press', 'armijas spiešana', 'армейский жим'],
  'Hanteļu spiešana sēdus': ['shoulder press', 'dumbbell shoulder press', 'plecu spiešana'],
  'Hanteļu pacelšana sānis': ['lateral raise', 'side raise', 'махи в стороны', 'махи'],
  'Bicepsa saliekšana ar stieni': ['curl', 'bicep curl', 'biceps', 'biceps curl', 'bicepss', 'бицепс'],
  'Tricepsa iztaisnošana trosē': ['pushdown', 'triceps', 'tricep pushdown', 'tricepss', 'трицепс'],
  'Pietupieni': ['back squat', 'barbell squat', 'pietupieni ar stieni', 'присед', 'присед со штангой'],
  'Rumāņu vilkme': ['rdl'],
  'Kāju pacelšana karājoties': ['leg raise', 'kāju pacelšana', 'подъём ног'],
};

const _filler = {
  'ar', 'un', 'uz', 'pie', 'the', 'a', 'an', 'on', 'with', 'and', 'of', 'с', 'со', 'на', 'к', 'в', 'и', //
};

/// Alone these say too little: a "deadlift" isn't the Romanian one.
const _generic = {'deadlift', 'press', 'raise', 'vilkme', 'spiesana', 'pacelsana', 'тяга', 'подъем'};

List<String> _words(String s) => [
      for (final m in RegExp(r'\p{L}+', unicode: true)
          .allMatches(normalizeText(s).replaceAll('ё', 'е')))
        if (!_filler.contains(m[0]!)) m[0]!
    ];

/// Null when no exercise fits, or several fit equally well ("press").
Exercise? exerciseFor(String said, Iterable<Exercise> all) {
  final words = _words(said);
  if (words.isEmpty) return null;
  Exercise? best;
  var least = 1000;
  var tie = false;
  for (final e in all) {
    for (final name in [e.name, ...catalogNames(e.name), ...?_short[e.name]]) {
      final own = _words(name);
      if (!words.every((w) => own.any((o) => sameWord(w, o)))) continue;
      final extra = own.where((o) => !words.any((w) => sameWord(w, o))).length;
      if (extra < least) {
        least = extra;
        best = e;
        tie = false;
      } else if (extra == least && best?.id != e.id) {
        tie = true;
      }
    }
  }
  if (least > 0 && words.every((w) => _generic.any((g) => sameWord(w, g)))) return null;
  return tie ? null : best;
}
