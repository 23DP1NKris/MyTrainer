// Spoken text as numbers and words. Speech recognition writes "80" or
// "astoņdesmit" as it likes, in all three languages of the app.
import '../nutrition/nutrition.dart' show normalizeText;

const _latvianOnes = {
  'vien': 1, 'div': 2, 'cetr': 4, 'piec': 5, 'ses': 6, 'septin': 7, 'aston': 8, 'devin': 9, //
};
final _latvianOne = RegExp(
    '^(${_latvianOnes.keys.join('|')})(s|a|i|u|as|us|am|os|o|iem|em|ie)?\$');

final _numbers = <String, double>{
  for (final (i, w) in const [
    'nulle zero ноль', '- one один одна одно одну одного одной', '- two два две двух', //
    'tris triju trim three три трех', '- four четыре', '- five пять', '- six шесть',
    '- seven семь', '- eight восемь', '- nine девять', 'desmit ten десять',
    'vienpadsmit eleven одиннадцать', 'divpadsmit twelve двенадцать',
    'trispadsmit thirteen тринадцать', 'cetrpadsmit fourteen четырнадцать',
    'piecpadsmit fifteen пятнадцать', 'sespadsmit sixteen шестнадцать',
    'septinpadsmit seventeen семнадцать', 'astonpadsmit eighteen восемнадцать',
    'devinpadsmit nineteen девятнадцать',
  ].indexed)
    for (final x in w.split(' ')) x: i.toDouble(),
  for (final (i, w) in const [
    'divdesmit twenty двадцать', 'trisdesmit thirty тридцать', 'cetrdesmit forty сорок', //
    'piecdesmit fifty пятьдесят', 'sesdesmit sixty шестьдесят', 'septindesmit seventy семьдесят',
    'astondesmit eighty восемьдесят', 'devindesmit ninety девяносто',
  ].indexed)
    for (final x in w.split(' ')) x: (i + 2) * 10,
  for (final (i, w) in const [
    'simt simts simtu сто', 'divsimt двести', 'trissimt триста', 'cetrsimt четыреста', //
    'piecsimt пятьсот', 'sessimt шестьсот', 'septinsimt семьсот', 'astonsimt восемьсот',
    'devinsimt девятьсот',
  ].indexed)
    for (final x in w.split(' ')) x: (i + 1) * 100,
  for (final x in ['pusotrs', 'pusotra', 'pusotru', 'полтора', 'полторы']) x: 1.5,
  for (final x in _halves) x: 0.5,
}..remove('-');

const _halves = ['puse', 'pusi', 'half', 'половина', 'половину', 'половинка', 'половинку'];

/// One word that holds a half and the thing itself.
const _halfOf = {
  'puskilograms': 'kg', 'puskilogramu': 'kg', 'puskilo': 'kg', 'полкило': 'kg', //
  'полкилограмма': 'kg', 'puslitrs': 'l', 'puslitru': 'l', 'поллитра': 'l',
};

double? _number(String w) {
  final m = _latvianOne.firstMatch(w);
  return m != null ? _latvianOnes[m[1]]!.toDouble() : _numbers[w];
}

/// The parts of [text] in order: a [double] for each number, a lower-case
/// word without diacritics for the rest, and ',' where a new part begins.
List<Object> spokenParts(String text) {
  final raw = [
    for (final m in RegExp(r'\d+(?:[.,]\d+)?|½|%|×|\*|[\p{L}]+|[,.;!?]', unicode: true)
        .allMatches(normalizeText(text).replaceAll('\u00a0', ' ').replaceAll('ё', 'е')))
      m[0]!
  ];
  final out = <Object>[];
  // Whether the last number may still grow: "eighty" + "two".
  var open = false;
  for (var i = 0; i < raw.length; i++) {
    final w = raw[i];
    final last = out.lastOrNull;
    double? next() => i + 1 >= raw.length
        ? null
        : double.tryParse(raw[i + 1].replaceAll(',', '.')) ?? _number(raw[i + 1]);

    if (RegExp(r'^\d').hasMatch(w)) {
      // The share of fat belongs to the name: "milk 2%".
      if (i + 1 < raw.length &&
          (raw[i + 1] == '%' || RegExp('^(procent|percent|процент)').hasMatch(raw[i + 1]))) {
        out.add('$w%');
        i++;
      } else {
        out.add(double.parse(w.replaceAll(',', '.')));
      }
      open = false;
      continue;
    }
    if (_halfOf[w] case final unit?) {
      out
        ..add(0.5)
        ..add(unit);
      open = false;
      continue;
    }
    // "82 and a half", "82 ar pusi", "82 с половиной".
    if (last is double && const ['ar', 'un', 'and', 'с', 'и'].contains(w)) {
      final j = i + 1 < raw.length && raw[i + 1] == 'a' ? i + 2 : i + 1;
      if (j < raw.length && (_halves.contains(raw[j]) || raw[j] == 'половиной')) {
        out.last = last + 0.5;
        i = j;
        open = false;
        continue;
      }
    }
    // "82 point 5".
    if (last is double && const ['komats', 'point', 'точка', 'запятая'].contains(w)) {
      final part = next();
      if (part != null && part < 10) {
        out.last = last + part / 10;
        i++;
        open = false;
        continue;
      }
    }
    if (last is double && RegExp(r'^(hundred|simti|simtus|simtiem)$').hasMatch(w)) {
      out.last = last * 100;
      open = true;
      continue;
    }
    if (w == 'hundred') {
      out.add(100.0);
      open = true;
      continue;
    }
    final n = _number(w);
    if (n != null) {
      final grows = open &&
          last is double &&
          n >= 1 &&
          (last % 100 == 0 && n < 100 || last % 10 == 0 && last % 100 >= 20 && n < 10);
      if (grows) {
        out.last = last + n;
      } else {
        out.add(n);
      }
      open = n == n.roundToDouble();
      continue;
    }
    // "one hundred and fifty".
    if (open && w == 'and' && last is double && last >= 100 && (next() ?? 100) < 100) continue;
    open = false;
    if (const [',', '.', ';', '!', '?'].contains(w)) {
      if (out.isNotEmpty && last != ',') out.add(',');
    } else {
      out.add(w);
    }
  }
  if (out.lastOrNull == ',') out.removeLast();
  return out;
}

/// The same word with another ending: "baltmaizes" and "baltmaize", but not
/// "maizes" and "maizītes".
bool sameWord(String a, String b) {
  if (a == b || '${a}s' == b || '${b}s' == a) return true;
  var n = 0;
  while (n < a.length && n < b.length && a[n] == b[n]) {
    n++;
  }
  return n >= 3 && a.length - n <= 3 && b.length - n <= 3;
}
