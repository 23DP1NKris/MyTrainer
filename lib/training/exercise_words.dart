// Finds the exercise that a few typed or spoken words mean, in any of the
// app's languages and in the short names people use at the gym.
import '../nutrition/nutrition.dart' show normalizeText;
import '../voice/spoken_words.dart';
import 'catalog_names.dart';
import 'training.dart';

const _short = <String, List<String>>{
  'Spiešana guļus': ['bench', 'barbell bench press', 'guļus', 'stieņa spiešana guļus', 'жим', 'жим штанги лёжа'],
  'Hanteļu spiešana guļus slīpi': ['incline dumbbell bench press'],
  'Atspiešanās': ['pushup', 'press up', 'pumpēšanās'],
  'Vilkme pie krūtīm': ['pulldown', 'lat', 'augšējā bloka vilkme', 'верхний блок', 'вертикальная тяга'],
  'Stieņa vilkme slīpumā': ['row', 'barbell row', 'bent over row', 'stieņa vilkme'],
  'Pievilkšanās': ['pullup'],
  'Vilkme ar taisnām kājām': ['stiff legged deadlift', 'мёртвая тяга'],
  'Spiešana stāvus': ['ohp', 'military press', 'armijas spiešana', 'армейский жим'],
  'Hanteļu spiešana sēdus': ['shoulder press', 'dumbbell shoulder press', 'plecu spiešana'],
  'Hanteļu pacelšana sānis': ['lateral raise', 'side raise', 'махи в стороны', 'махи'],
  'Bicepsa saliekšana ar stieni': ['curl', 'bicep curl', 'biceps', 'biceps curl', 'bicepss', 'бицепс'],
  'Tricepsa iztaisnošana trosē': ['pushdown', 'triceps', 'tricep pushdown', 'tricepss', 'трицепс'],
  'Pietupieni': ['back squat', 'barbell squat', 'pietupieni ar stieni', 'присед', 'присед со штангой'],
  'Rumāņu vilkme': ['rdl'],
  'Izklupieni': ['bodyweight lunge'],
  'Kāju pacelšana karājoties': ['leg raise', 'kāju pacelšana', 'подъём ног'],
  'Stieņa spiešana guļus slīpi': ['incline bench press', 'incline bench', 'incline press', 'slīpā spiešana', 'наклонный жим'],
  'Hanteļu spiešana guļus': ['dumbbell press', 'db bench', 'hanteļu spiešana', 'жим гантелей'],
  'Spiešana guļus ar galvu uz leju': ['decline bench', 'decline press'],
  'Spiešana no krūtīm trenažierī': ['chest press'],
  'Hanteļu izplešana guļus': ['fly', 'flye', 'chest fly', 'dumbbell flyes', 'разводка'],
  'Roku savešana trosēs': ['cable fly', 'crossover', 'кроссовер'],
  'Roku savešana trenažierī': ['machine fly', 'butterfly', 'бабочка'],
  'Atspiešanās uz līdztekām': ['dips', 'chest dip', 'līdztekas', 'брусья'],
  'Vilkme no zemes': ['conventional deadlift', 'nāves vilkme', 'становая'],
  'Sumo vilkme': ['становая тяга сумо'],
  'Hanteles vilkme ar vienu roku': ['dumbbell row', 'single arm row', 'hanteles vilkme', 'тяга гантели'],
  'Horizontālā vilkme trosē': ['cable row', 'seated row', 'горизонтальная тяга', 'нижний блок'],
  'T veida stieņa vilkme': ['t bar'],
  'Vilkme ar krūšu atbalstu': ['machine row', 'chest supported dumbbell row'],
  'Pievilkšanās ar apakšējo tvērienu': ['chin up', 'chinup'],
  'Vilkme ar taisnām rokām trosē': ['cable pullover'],
  'Muguras atliekšana': ['hyperextension', 'hiperekstenzija'],
  'Plecu celšana ar hantelēm': ['shrug', 'šragi', 'шраги'],
  'Horizontālā pievilkšanās': ['bodyweight row', 'australian pull up', 'австралийские подтягивания'],
  'Hanteļu pacelšana uz priekšu': ['front raise'],
  'Hanteļu izplešana slīpumā': ['rear delt', 'reverse fly', 'rear delt raise', 'задняя дельта'],
  'Vilkme pie sejas': ['facepull', 'лицевая тяга'],
  'Spiešana stāvus ar kāju palīdzību': ['швунг'],
  'Hanteļu saliekšana bicepsam': ['dumbbell bicep curl'],
  'Āmura saliekšana': ['hammer', 'молоток', 'молотки'],
  'Saliekšana uz Skota sola': ['скамья скотта'],
  'Bicepsa saliekšana trosē': ['cable bicep curl'],
  'Hanteļu saliekšana sēdus slīpi': ['incline curl'],
  'Franču spiešana guļus': ['skull crusher', 'skullcrusher', 'franču spiešana', 'французский жим'],
  'Tricepsa iztaisnošana virs galvas': ['overhead extension', 'tricep extension'],
  'Spiešana guļus šaurā tvērienā': ['close grip bench', 'узкий жим'],
  'Tricepsa atliekšana ar hanteli': ['kickback', 'tricep kickback'],
  'Atspiešanās no sola': ['обратные отжимания'],
  'Plaukstu saliekšana ar stieni': ['wrist curl'],
  'Priekšējie pietupieni': ['фронтальный присед'],
  'Pietupieni ar hanteli pie krūtīm': ['goblet', 'гоблет'],
  'Bulgāru izklupieni': ['bulgarian squat', 'split squat', 'bulgāru pietupieni'],
  'Haka pietupieni': ['гакк'],
  'Pietupieni bez svara': ['air squat'],
  'Izklupieni ar hantelēm': ['walking lunge', 'weighted lunge'],
  'Kāju iztaisnošana trenažierī': ['разгибание ног', 'kāju iztaisnošana'],
  'Kāju saliekšana trenažierī': ['hamstring curl', 'сгибание ног', 'kāju saliekšana'],
  'Gurnu pacelšana ar stieni': ['barbell hip thrust'],
  'Gurnu tiltiņš': ['hip bridge', 'tiltiņš', 'мостик', 'ягодичный мост'],
  'Ikru pacelšana stāvus': ['calf raise', 'ikri', 'икры', 'подъём на носки'],
  'Kāpšana uz paaugstinājuma': ['step up', 'зашагивания'],
  'Kāju atvešana trenažierī': ['abductor', 'разведение ног'],
  'Kāju savešana trenažierī': ['adductor', 'сведение ног'],
  'Kājas atvēziens atpakaļ trosē': ['glute kickback'],
  'Kāju saliekšana ceļos uz grīdas': ['nordic hamstring curl'],
  'Vēdera prese': ['abs', 'пресс'],
  'Piecelšanās sēdus': ['situp'],
  'Vēdera preses rullītis': ['ab wheel', 'ab rollout', 'rullītis'],
  'Velosipēds guļus': ['bicycle'],
  'Pretējās rokas un kājas nolaišana guļus': ['deadbug'],
  'Ķermeņa rotācija trosē': ['woodchop', 'woodchopper', 'дровосек'],
  'Svarbumbas vēziens': ['kb swing', 'swing'],
  'Stieņa uzņemšana uz krūtīm': ['clean', 'взятие на грудь'],
  'Stieņa raušana': ['raušana', 'рывок'],
  'Stieņa grūšana': ['grūšana', 'толчок'],
  'Pietupieni ar spiešanu virs galvas': ['трастер'],
  'Fermiera gājiens': ['farmer walk', 'farmers walk', 'farmer carry'],
  'Turku celšanās': ['get up'],
  'Bumbas sviešana pret grīdu': ['ball slam', 'slam ball'],
};

const _filler = {
  'ar', 'un', 'uz', 'pie', 'the', 'a', 'an', 'on', 'with', 'and', 'of', 'с', 'со', 'на', 'к', 'в', 'и', //
};

/// Alone these say too little.
const _generic = {'press', 'raise', 'vilkme', 'spiesana', 'pacelsana', 'тяга', 'подъем'};

/// Every other name of an exercise, for searching the catalogue.
Iterable<String> otherNames(String latvian) => [...catalogNames(latvian), ...?_short[latvian]];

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
    for (final name in [e.name, ...otherNames(e.name)]) {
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
