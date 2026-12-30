// Product names are mostly Latvian. These word stems let the search find the
// same food in Latvian, English and Russian: "chicken", "vista" and "курица"
// give the same products.
import 'nutrition.dart' show normalizeText;

/// One food per line: Latvian | English | Russian stems, without diacritics.
const _foods = '''
vist,calis,cala|chicken,poultry|куриц,курин,курочк,цыпл
titar|turkey|индейк,индюш
pil,pile|duck|утк,утин
cuk,cukgal|pork|свинин,свин
liellop,vers|beef,veal|говядин,говяж,телят
jer,jera|lamb,mutton|баранин,ягнен
gal,gala,galas|meat|мяс
malt,farss|mince,minced,ground|фарш
sken,skink,skinkis|ham|ветчин,окорок
bekon,speks,speka|bacon|бекон,сало
des,desa,desin,cisin,sardel|sausage,wiener,frankfurter|колбас,сосиск,сардельк
salami|salami|салями
pastet|pate|паштет
kotlet|cutlet,patty|котлет
steik|steak|стейк
ziv,zivs,zivju|fish|рыб
las,lasis,lasa|salmon|лосос,семг
forel|trout|форел
tunc,tuncis|tuna|тунец,тунц
silk|herring|сельд,селедк
skumbrij|mackerel|скумбри
sprot|sprat|шпрот,кильк
menc|cod|треск
garnel|shrimp,prawn|кревет
krab|crab,surimi|краб
ikr|caviar,roe|икр
ola,olas,olu|egg|яйц,яичн
omlet|omelette,omelet|омлет
pien,piens|milk|молок,молоч
siers,siera,sieri|cheese|сыр
sierin|curd snack,curd bar|сырок,сырк
biezpien|cottage cheese,curd,quark|творог,творож
jogurt|yogurt,yoghurt|йогурт
kefir|kefir|кефир
rugusp,rugpien|buttermilk,soured milk|простокваш
krejum|cream,sour cream|сливк,сметан,сливоч
sviest|butter|масло,сливочное масло
margarin|margarine|маргарин
saldejum|ice cream,gelato|морожен
majonez|mayonnaise,mayo|майонез
kecup|ketchup|кетчуп
sinep|mustard|горчиц
merc|sauce,dip|соус
ella,ellas|oil|масло
etik|vinegar|уксус
maiz,rupjmaiz,baltmaiz,saldskabmaiz|bread,loaf|хлеб
rudz|rye|ржан
kviesu,kviesi|wheat|пшенич
pilngraud|wholegrain,wholemeal|цельнозерн
baton|baguette,baton|батон,багет
maizit,bulcin|bun,roll|булк,булочк
grauzdin,tostermaiz,toster|toast,crouton|тост,сухарик,гренк
sausin|rusk|сухар
lavas|flatbread,lavash|лаваш
tortilj|tortilla,wrap|тортиль,лепешк
milti,miltu|flour|мук
smalkmaiz|pastry,pastries|выпечк,сдоб
kruasan|croissant|круассан
virtul|doughnut,donut|пончик,донат
klinger|pretzel,kringle|крендел
pirag,piradz,speka pirag|pie,pasty,patties|пирог,пирож
abolk,abolmaiz|apple cake,apple pie|шарлотк,яблочный пирог
kanelmaiz,kanela|cinnamon|кориц
magonmaiz,magon|poppy|мак,маков
ekler|eclair|эклер
biskvit|sponge,biscuit|бисквит
rulet|swiss roll,roulade,strudel|рулет
strudel|strudel|штрудел
keks,mafin|muffin,cupcake|кекс,маффин
kuk,kuka,kukas,kucin,tort|cake,gateau|торт,пирожн
vafel|waffle,wafer|вафл
cepum|cookie,biscuit|печень
prjanik,piparkuk|gingerbread|пряник
pankuk|pancake,crepe|блин,олад
siernik|syrniki,cheese pancake|сырник
krekeri,kreker|cracker|крекер
galet|crispbread,rice cake|хлебц,галет
bezes,bezej|meringue|безе,меренг
medus kuk,medus|honey|мед,медов
sokolad|chocolate|шоколад
konfek|candy,candies,sweets|конфет
batonin|bar|батончик
zelej,gumij|jelly,gummy|желе,мармелад
marmelad|marmalade|мармелад
zefir|marshmallow|зефир
halv|halva|халв
karamel|caramel,toffee|карамел
ievarijum,dzem|jam|варень,джем
cukur|sugar|сахар
sirup|syrup|сироп
kakao|cocoa|какао
vanil|vanilla|ванил
cips|crisps,chips|чипс
popkorn|popcorn|попкорн
riekst|nut,nuts|орех,ореш
zemesriekst|peanut|арахис
lazdu|hazelnut|фундук
valriekst|walnut|грецк
mandel|almond|миндал
indijas|cashew|кешью
pistaci|pistachio|фисташ
sekl|seed|семечк,семен
saulespuk|sunflower|подсолн
sezam|sesame|кунжут
rozin|raisin|изюм
dat,dateles|date,dates|финик
auz|oat,oats|овсян
parsl|flake,cereal|хлопья
musli,granol|muesli,granola|мюсли,гранол
putr|porridge|каша,каши
putraim|groats|круп
griki,griku|buckwheat|греч
risi,risu|rice|рис,рисов
manna|semolina|манн
prosa|millet|пшен
makaron,pasta,spageti|pasta,macaroni,noodle,spaghetti|макарон,паста,спагет
nudel|noodle|лапш
pelmen|dumpling,pelmeni|пельмен
varenik,klimp|vareniki,dumpling|вареник
kartupel|potato|картоф,картош
fri|fries|фри
burkan|carrot|морков
biete,bietes,biesu|beet,beetroot|свекл
kapost|cabbage|капуст
ziedkapost|cauliflower|цветная капуст
brokol|broccoli|брокк
gurk|cucumber,gherkin,pickle|огур
tomat|tomato|томат,помидор
paprik|pepper,paprika,capsicum|перец,паприк
sipol|onion|лук
kiplok|garlic|чеснок,чесноч
salat|salad,lettuce|салат
spinat|spinach|шпинат
kabac|courgette,zucchini,marrow|кабач,цукини
kirb|pumpkin|тыкв
baklazan|aubergine,eggplant|баклаж
kukuruz|corn,maize|кукуруз
zirn|pea,peas|горох,горош
pup,pupin|bean|фасол,боб
lecas,lecu|lentil|чечев
turku zirn,humus|chickpea,hummus|нут,хумус
soj|soy,soya|соев,соя
tofu|tofu|тофу
sen,sene,senes,sampinjon|mushroom|гриб,шампиньон
dill|dill|укроп
abol|apple|яблок,яблоч
bumbier|pear|груш
banan|banana|банан
apelsin|orange|апельсин
mandarin|mandarin,tangerine|мандарин
citron|lemon|лимон
greipfrut|grapefruit|грейпфрут
vinog|grape|виноград
zemen|strawberry,strawberries|клубни,земляни
aven|raspberry,raspberries|малин
mellen|blueberry,blueberries,bilberry|черник,голубик
dzerven|cranberry,cranberries|клюкв
bruklen|lingonberry|брусник
kirs,kirsu|cherry,cherries|вишн,черешн
upen|currant,blackcurrant|смородин
smiltserk|sea buckthorn|облепих
rabarber|rhubarb|ревен
plum|plum,prune|слив,чернослив
persik|peach|персик
aprikoz|apricot|абрикос,кураг
kivi|kiwi|киви
ananas|pineapple|ананас
mango|mango|манго
kokos|coconut|кокос
arbuz|watermelon|арбуз
melon|melon|дын
avokado|avocado|авокадо
oga,ogas,ogu|berry,berries|ягод
augl|fruit|фрукт
darzen|vegetable,veggie|овощ
sula,sulas|juice|сок
udens,mineraluden|water|вода,воды
limonad|lemonade,soda|лимонад
kola,cola|cola,coke|кола
dzerien|drink,beverage|напит
tej,teja|tea|чай
kafij|coffee|кофе
latte|latte|латте
cappuccino,kapucin|cappuccino|капучин
espresso|espresso|эспрессо
americano|americano|американо
fanta|fanta|фант
sprite|sprite|спрайт
pepsi|pepsi|пепси
kvas|kvass|квас
alus|beer|пиво
vins,vina|wine|вино
smutij|smoothie|смузи
proteina,proteins,olbaltum|protein|протеин,белок,белков
zup|soup|суп,борщ
bors|borscht|борщ
buljon|broth,stock|бульон
burger|burger,hamburger|бургер,гамбургер
cizburger,siera burger,cheeseburger|cheeseburger|чизбургер
big mac|big mac|биг мак,бигмак
whopper|whopper|воппер
mcchicken|mcchicken|макчикен
mcflurry|mcflurry|макфлурри
hotdog|hot dog,hotdog|хот-дог,хотдог
pica,pitsa|pizza|пицц
kebab|kebab,doner|кебаб,шаурм
sasl|shashlik,skewer|шашлык
suši,susi|sushi|суши,ролл
nageti,naget,nugget,mcnugget|nugget,mcnugget|наггетс
sviestmaiz|sandwich|бутерброд,сэндвич
sparnin|wing,chicken wing,hot wing|крыл,куриные крыл
fileja,filej|fillet,breast|филе,грудк
kruskal|cutlet meat,brisket|грудинк
kokteil|milkshake,shake,cocktail|коктейл
desert|dessert,pudding|десерт
puding|pudding|пудинг
barbekj,bbq|barbecue,bbq|барбекю
brokast|breakfast|завтрак
braunij,brownie|brownie|брауни
tiramisu|tiramisu|тирамису
piena kokteil,saldejuma kokteil|milkshake,milk shake|молочный коктейл
mcdonald|mcdonald|макдон,макдак
hesburger|hesburger|хесбург,гесбург
burger king|burger king|бургер кинг
kfc|kfc|кфс
selerij|celery,celeriac|сельдер
redis,redisi,redisu|radish|редис
racen|turnip|репа
kali|swede,rutabaga|брюкв
puravi,puravs|leek|порей
sipolloki|spring onion,scallion,chive|зеленый лук
spargel|asparagus|спарж
ingver|ginger|имбир
petersil|parsley|петрушк
rukol|rocket,arugula|руккол
lapu kapost|kale|кале
briseles|brussels,sprout|брюссел
kolrab|kohlrabi|кольраб
skabet,skabeti kapost|sauerkraut|квашен
marinet|pickled,marinated|маринован,солен
gailen|chanterelle|лисичк
batat|sweet potato|батат
biezen,biezeni|mashed,mash,puree|пюре
granatabol|pomegranate|гранат
hurma|persimmon|хурм
vige,viges|fig|инжир
papaij|papaya|папай
pomelo|pomelo|помело
laim|lime|лайм
nektarin|nectarine|нектарин
kazen|blackberry,blackberries|ежевик
janog|red currant,redcurrant|красная смородин
erkskog|gooseberry,gooseberries|крыжовник
grub|barley|перлов
bulgur|bulgur|булгур
kuskus|couscous|кускус
kvinoj|quinoa|киноа
pita|pita|пита
grauzdet|toasted,toast|тост,поджарен
kultenis|scrambled|болтун
mocarel|mozzarella|моцарел
linsekl|flax,flaxseed,linseed|льна
cia sekl|chia|чиа
oliv|olive|олив
raps|rapeseed,canola|рапс
varit|boiled,cooked|варен,отварн
cept,krasni cept|fried,baked,roasted,roast,grilled|жарен,запечен,печен
svaig|fresh,raw|свеж,сырой,сырая
saldet|frozen|заморож
kupinat|smoked|копчен
balts,balta,baltie,baltas,balto|white|белый,белая,белые,белое,белого,белой,белую,белых
baltmaiz,baltmaize,baltmaizi|white bread|белый хлеб
rupjmaiz,rupjmaize,rupjmaizi|rye bread,black bread|черный хлеб,ржаной хлеб
melna,melnais,melnie|black|черный,черная,черные,черное,черного,черной,черную,черных
sarkan|red|красн
zala,zalie,zalas|green|зелен
dzelten|yellow|желтый,желтая,желтые,желтое,желтого,желтой,желтых
bezglut|gluten free|без глютен,безглютен
bezlaktoz|lactose free|безлактоз
vegan,augu|vegan,plant|веган,растител
''';

final List<List<String>> _concepts = [
  for (final line in _foods.trim().split('\n'))
    [
      for (final term in line.split(RegExp('[|,]')))
        normalizeText(term).replaceAll('-', ' ').trim(),
    ],
];

/// McDonald's is one word.
String _plain(String s) => normalizeText(s).replaceAll(RegExp("['’]"), '');

final _separators = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

/// The words of a search. Each holds what the user typed first and then the
/// same food in the other languages, the way find_products() expects them.
List<List<String>> searchWords(String query) {
  final typed =
      _plain(query).split(_separators).where((w) => w.isNotEmpty).take(8).toList();
  final words = <List<String>>[];
  for (var i = 0; i < typed.length; i++) {
    // "ice cream" and "cottage cheese" are one food.
    if (i + 1 < typed.length) {
      final pair = '${typed[i]} ${typed[i + 1]}';
      final both = _related(pair, pair: true);
      if (both.isNotEmpty) {
        words.add([pair, ...both]);
        i++;
        continue;
      }
    }
    words.add({typed[i], ..._related(typed[i]), ..._latin(typed[i])}.take(40).toList());
  }
  return words;
}

/// Brands keep their Latin name on the package: "сельга" is Selga.
List<String> _latin(String word) {
  const from = 'абвгдезийклмнопрстуфхцчшщыэюяж';
  const to = 'abvgdeziiklmnoprstufhccssieuaz';
  if (word.length < 4 || !from.contains(word[0])) return const [];
  return [
    [
      for (final c in word.split(''))
        if (from.contains(c)) to[from.indexOf(c)] else if (c != 'ь' && c != 'ъ') c,
    ].join()
  ];
}

List<String> _related(String word, {bool pair = false}) {
  bool same(String term) => word == term || word == '${term}s' || word == '${term}es';
  // An unfinished or inflected word counts from its third letter.
  bool close(String term) =>
      word.length >= 3 &&
      term.length >= 3 &&
      (word.startsWith(term) || term.startsWith(word)) &&
      term.contains(' ') == pair;
  var found = _concepts.where((c) => c.any(same)).toList();
  if (found.isEmpty) found = _concepts.where((c) => c.any(close)).toList();
  return {for (final c in found) ...c}.where((t) => t != word).take(39).toList();
}

/// Whether a product's text has every word, by the rules of find_products().
bool matchesWords(String text, List<List<String>> words) {
  final whole = ' ${_plain(text).split(_separators).join(' ')}';
  return words.isNotEmpty &&
      words.every((w) => whole.contains(w.first) || w.skip(1).any((t) => whole.contains(' $t')));
}
