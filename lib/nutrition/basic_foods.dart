// Common foods without a brand. The database keeps their Latvian names, like
// every product's; the names in the other languages are here.
import 'package:flutter/widgets.dart';

import '../common/messages.dart';

/// Latvian | English | Russian.
const _table = '''
Āboli|Apples|Яблоки
Bumbieri|Pears|Груши
Banāni|Bananas|Бананы
Apelsīni|Oranges|Апельсины
Mandarīni|Mandarins|Мандарины
Citroni|Lemons|Лимоны
Laimi|Limes|Лаймы
Greipfrūti|Grapefruit|Грейпфруты
Pomelo|Pomelo|Помело
Vīnogas|Grapes|Виноград
Zemenes|Strawberries|Клубника
Avenes|Raspberries|Малина
Mellenes un krūmmellenes|Blueberries|Черника и голубика
Kazenes|Blackberries|Ежевика
Dzērvenes|Cranberries|Клюква
Upenes|Blackcurrants|Чёрная смородина
Jāņogas|Red currants|Красная смородина
Ērkšķogas|Gooseberries|Крыжовник
Saldie ķirši|Sweet cherries|Черешня
Skābie ķirši|Sour cherries|Вишня
Plūmes|Plums|Сливы
Persiki|Peaches|Персики
Nektarīni|Nectarines|Нектарины
Aprikozes|Apricots|Абрикосы
Kivi|Kiwi|Киви
Ananass|Pineapple|Ананас
Mango|Mango|Манго
Arbūzs|Watermelon|Арбуз
Melone|Melon|Дыня
Avokado|Avocado|Авокадо
Granātāboli|Pomegranates|Гранаты
Hurmas|Persimmons|Хурма
Vīģes|Figs|Инжир
Papaija|Papaya|Папайя
Rabarberi|Rhubarb|Ревень
Selerijas kāti|Celery|Сельдерей черешковый
Selerijas sakne|Celeriac|Корень сельдерея
Burkāni|Carrots|Морковь
Burkāni, vārīti|Carrots, boiled|Морковь варёная
Kartupeļi, svaigi|Potatoes, raw|Картофель свежий
Kartupeļi, vārīti|Potatoes, boiled|Картофель варёный
Kartupeļi, krāsnī cepti|Potatoes, baked|Картофель запечённый
Kartupeļu biezenis|Mashed potatoes|Картофельное пюре
Frī kartupeļi|French fries|Картофель фри
Batātes, ceptas|Sweet potatoes, baked|Батат запечённый
Tomāti|Tomatoes|Помидоры
Ķirštomāti|Cherry tomatoes|Помидоры черри
Gurķi|Cucumbers|Огурцы
Marinēti gurķi|Pickled cucumbers|Маринованные огурцы
Paprika, sarkanā|Red pepper|Красный перец
Paprika, dzeltenā|Yellow pepper|Жёлтый перец
Paprika, zaļā|Green pepper|Зелёный перец
Sīpoli|Onions|Лук репчатый
Sīpolloki|Spring onions|Зелёный лук
Ķiploki|Garlic|Чеснок
Puravi|Leeks|Лук-порей
Baltie galviņkāposti|White cabbage|Белокочанная капуста
Sarkanie galviņkāposti|Red cabbage|Краснокочанная капуста
Skābēti kāposti|Sauerkraut|Квашеная капуста
Ziedkāposti|Cauliflower|Цветная капуста
Brokoļi|Broccoli|Брокколи
Brokoļi, vārīti|Broccoli, boiled|Брокколи варёная
Briseles kāposti|Brussels sprouts|Брюссельская капуста
Kolrābji|Kohlrabi|Кольраби
Lapu kāposti|Kale|Капуста кале
Bietes|Beetroot|Свёкла
Bietes, vārītas|Beetroot, boiled|Свёкла варёная
Kāļi|Swede|Брюква
Rāceņi|Turnips|Репа
Redīsi|Radishes|Редис
Kabači|Courgettes|Кабачки
Ķirbis|Pumpkin|Тыква
Baklažāni|Aubergines|Баклажаны
Spināti|Spinach|Шпинат
Lapu salāti|Lettuce|Листовой салат
Rukola|Rocket|Руккола
Šampinjoni|Button mushrooms|Шампиньоны
Gailenes|Chanterelles|Лисички
Zaļie zirnīši|Green peas|Зелёный горошек
Zaļie zirnīši, vārīti|Green peas, boiled|Зелёный горошек варёный
Kukurūza, vārīta|Sweetcorn, boiled|Кукуруза варёная
Zaļās pupiņas, vārītas|Green beans, boiled|Стручковая фасоль варёная
Sparģeļi, vārīti|Asparagus, boiled|Спаржа варёная
Ingvers|Ginger|Имбирь
Makaroni, vārīti|Pasta, boiled|Макароны варёные
Pilngraudu makaroni, vārīti|Wholegrain pasta, boiled|Цельнозерновые макароны варёные
Makaroni, nevārīti|Pasta, dry|Макароны сухие
Baltie rīsi, vārīti|White rice, boiled|Белый рис варёный
Brūnie rīsi, vārīti|Brown rice, boiled|Бурый рис варёный
Griķi, vārīti|Buckwheat, boiled|Гречка варёная
Auzu putra ar ūdeni|Oat porridge with water|Овсяная каша на воде
Auzu pārslas|Oat flakes|Овсяные хлопья
Grūbas, vārītas|Pearl barley, boiled|Перловка варёная
Prosa, vārīta|Millet, boiled|Пшено варёное
Bulgurs, vārīts|Bulgur, boiled|Булгур варёный
Kuskuss, vārīts|Couscous, cooked|Кускус варёный
Kvinoja, vārīta|Quinoa, boiled|Киноа варёная
Baltmaize|White bread|Белый хлеб
Baltmaize, grauzdēta|White bread, toasted|Белый хлеб, тост
Rupjmaize|Rye bread|Ржаной хлеб
Pilngraudu maize|Wholemeal bread|Цельнозерновой хлеб
Pitas maize|Pita bread|Пита
Maizītes|Bread rolls|Булочки
Burgeru un hotdogu maizītes|Burger and hot dog buns|Булочки для бургеров и хот-догов
Pankūkas|Pancakes|Блины
Olas|Eggs|Яйца
Olas, vārītas|Eggs, boiled|Яйца варёные
Olas, ceptas|Eggs, fried|Яйца жареные
Omlete|Omelette|Омлет
Olu kultenis|Scrambled eggs|Яичница-болтунья
Olas baltums|Egg white|Яичный белок
Olas dzeltenums|Egg yolk|Яичный желток
Pilnpiens|Whole milk|Цельное молоко
Mocarella|Mozzarella|Моцарелла
Tītara fileja, cepta|Turkey breast, roasted|Филе индейки запечённое
Bekons, cepts|Bacon, fried|Бекон жареный
Vistas fileja, cepta|Chicken breast, roasted|Куриное филе запечённое
Vistas fileja, svaiga|Chicken breast, raw|Куриное филе свежее
Vistas stilbiņi, cepti|Chicken drumsticks, roasted|Куриные голени запечённые
Vistas spārniņi, cepti|Chicken wings, roasted|Куриные крылья запечённые
Liellopa maltā gaļa, cepta|Minced beef, fried|Говяжий фарш жареный
Cūkgaļas maltā gaļa, cepta|Minced pork, fried|Свиной фарш жареный
Cūkgaļas karbonāde, cepta|Pork loin, roasted|Свиная корейка запечённая
Lasis, cepts|Salmon, baked|Лосось запечённый
Forele, cepta|Trout, baked|Форель запечённая
Menca, cepta|Cod, baked|Треска запечённая
Skumbrija, cepta|Mackerel, baked|Скумбрия запечённая
Siļķe, cepta|Herring, baked|Сельдь запечённая
Garneles, vārītas|Prawns, boiled|Креветки варёные
Valrieksti|Walnuts|Грецкие орехи
Mandeles|Almonds|Миндаль
Lazdu rieksti|Hazelnuts|Фундук
Indijas rieksti|Cashews|Кешью
Pistācijas|Pistachios|Фисташки
Zemesrieksti|Peanuts|Арахис
Saulespuķu sēklas|Sunflower seeds|Семечки подсолнечника
Ķirbju sēklas|Pumpkin seeds|Тыквенные семечки
Linsēklas|Flaxseed|Семена льна
Čia sēklas|Chia seeds|Семена чиа
Lēcas, vārītas|Lentils, boiled|Чечевица варёная
Pupiņas, vārītas|Kidney beans, boiled|Фасоль варёная
Turku zirņi, vārīti|Chickpeas, boiled|Нут варёный
Pelēkie un dzeltenie zirņi, vārīti|Dried peas, boiled|Сухой горох варёный
Humuss|Hummus|Хумус
Tofu|Tofu|Тофу
Olīveļļa|Olive oil|Оливковое масло
Saulespuķu eļļa|Sunflower oil|Подсолнечное масло
Rapšu eļļa|Rapeseed oil|Рапсовое масло
Sviests|Butter|Сливочное масло
Majonēze|Mayonnaise|Майонез
Hotdogs|Hot dog|Хот-дог
Hamburgers|Hamburger|Гамбургер
Siera pica|Cheese pizza|Пицца с сыром
Medus|Honey|Мёд
Cukurs|Sugar|Сахар
Kviešu milti|Wheat flour|Пшеничная мука
Melnā kafija|Black coffee|Чёрный кофе
Melnā tēja bez cukura|Black tea without sugar|Чёрный чай без сахара
Alus|Beer|Пиво
Sarkanvīns|Red wine|Красное вино
Baltvīns|White wine|Белое вино
Apelsīnu sula|Orange juice|Апельсиновый сок
Gaudas siers|Gouda cheese|Сыр гауда
Čedaras siers|Cheddar cheese|Сыр чеддер
Fetas siers|Feta cheese|Сыр фета
Parmezāna siers|Parmesan cheese|Сыр пармезан
Krēmsiers|Cream cheese|Сливочный сыр
Rikota|Ricotta|Рикотта
Graudainais biezpiens|Cottage cheese|Зернёный творог
Piens, 2%|Milk, 2%|Молоко 2%
Skābais krējums|Sour cream|Сметана
Jogurts bez piedevām|Plain yogurt|Натуральный йогурт
Grieķu jogurts bez piedevām|Plain Greek yogurt|Греческий йогурт
''';

final Map<String, List<String>> basicFoods = {
  for (final line in _table.trim().split('\n'))
    if (line.split('|') case [final lv, final en, final ru]) lv: [en, ru],
};

/// The name of a product or diary entry in the app's language. Anything that
/// isn't a common food is shown as written.
String foodName(BuildContext context, String name) {
  final names = basicFoods[name];
  return switch (context.l10n.localeName) {
    'en' => names?[0] ?? name,
    'ru' => names?[1] ?? name,
    _ => name,
  };
}
