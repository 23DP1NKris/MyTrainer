// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'MyTrainer';

  @override
  String get email => 'Эл. почта';

  @override
  String get password => 'Пароль';

  @override
  String get passwordRepeat => 'Повторите пароль';

  @override
  String get username => 'Имя пользователя';

  @override
  String get signIn => 'Войти';

  @override
  String get signUp => 'Зарегистрироваться';

  @override
  String get createAccount => 'Создать аккаунт';

  @override
  String get noAccount => 'Нет аккаунта? Зарегистрируйтесь';

  @override
  String get haveAccount => 'Уже есть аккаунт? Войдите';

  @override
  String get forgotPassword => 'Забыли пароль?';

  @override
  String get resetPasswordTitle => 'Сброс пароля';

  @override
  String get resetPasswordIntro =>
      'Введите адрес эл. почты, и мы отправим ссылку для сброса пароля.';

  @override
  String get sendResetLink => 'Отправить ссылку';

  @override
  String get signUpCheckEmail =>
      'Аккаунт создан. Подтвердите адрес по ссылке из письма, а затем войдите.';

  @override
  String get cancel => 'Отмена';

  @override
  String get save => 'Сохранить';

  @override
  String get retry => 'Повторить';

  @override
  String get close => 'Закрыть';

  @override
  String get delete => 'Удалить';

  @override
  String get yes => 'Да';

  @override
  String get no => 'Нет';

  @override
  String get notSet => 'Не указано';

  @override
  String get profile => 'Профиль';

  @override
  String get editProfile => 'Изменить профиль';

  @override
  String get completeProfileTitle => 'Заполните профиль';

  @override
  String get completeProfileIntro =>
      'Эти данные нужны, чтобы рассчитать цели по питанию. Их можно изменить в любой момент.';

  @override
  String get personalData => 'Личные данные';

  @override
  String get gender => 'Пол';

  @override
  String get genderMale => 'Мужской';

  @override
  String get genderFemale => 'Женский';

  @override
  String get birthDate => 'Дата рождения';

  @override
  String ageYears(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years года',
      many: '$years лет',
      few: '$years года',
      one: '$years год',
    );
    return '$_temp0';
  }

  @override
  String get height => 'Рост';

  @override
  String get weight => 'Вес тела';

  @override
  String get activityLevel => 'Уровень физической активности';

  @override
  String get activityLow => 'Низкий';

  @override
  String get activityModerate => 'Умеренный';

  @override
  String get activityHigh => 'Высокий';

  @override
  String get activityVeryHigh => 'Очень высокий';

  @override
  String get weightGoal => 'Цель по весу';

  @override
  String get goalLose => 'Снизить вес';

  @override
  String get goalMaintain => 'Сохранить вес';

  @override
  String get goalGain => 'Набрать вес';

  @override
  String get workoutsPerWeek => 'Планируемых тренировок в неделю';

  @override
  String get leaderboardConsent => 'Участвовать в таблице результатов';

  @override
  String get leaderboardConsentHint =>
      'Другие увидят ваше имя пользователя и индекс дисциплины.';

  @override
  String get unitCm => 'см';

  @override
  String get unitKg => 'кг';

  @override
  String get nutritionGoals => 'Цели по питанию';

  @override
  String get nutritionGoalsNone =>
      'Цели будут рассчитаны после сохранения профиля.';

  @override
  String kcalValue(int value) {
    return '$value ккал';
  }

  @override
  String gramsValue(int value) {
    return '$value г';
  }

  @override
  String mlValue(int value) {
    return '$value мл';
  }

  @override
  String get energy => 'Калорийность';

  @override
  String get protein => 'Белки';

  @override
  String get carbs => 'Углеводы';

  @override
  String get fat => 'Жиры';

  @override
  String get water => 'Вода';

  @override
  String get settings => 'Настройки';

  @override
  String get language => 'Язык';

  @override
  String get languageLatvian => 'Latviešu';

  @override
  String get languageEnglish => 'English';

  @override
  String get account => 'Аккаунт';

  @override
  String get changePassword => 'Сменить пароль';

  @override
  String get currentPassword => 'Текущий пароль';

  @override
  String get newPassword => 'Новый пароль';

  @override
  String get signOut => 'Выйти';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountConfirm => 'Удалить аккаунт и все ваши данные?';

  @override
  String get deleteAccountWarning => 'Это действие нельзя отменить.';

  @override
  String get roleModerator => 'Модератор';

  @override
  String get roleAdmin => 'Администратор';

  @override
  String get profileSaved => 'Профиль сохранён.';

  @override
  String get profileSavedGoalsUpdated =>
      'Профиль сохранён. Цели по питанию пересчитаны.';

  @override
  String get passwordChanged => 'Пароль изменён.';

  @override
  String errField(String field, String rule) {
    return 'Поле «$field» заполнено неверно: $rule.';
  }

  @override
  String get ruleRequired => 'это поле обязательно';

  @override
  String get ruleEmail =>
      'адрес вида name@domain.com, без пробелов, до 100 символов';

  @override
  String get rulePassword =>
      '8–64 символа без пробелов, минимум одна заглавная буква, одна строчная буква и одна цифра';

  @override
  String get rulePasswordMatch => 'пароли должны совпадать';

  @override
  String get ruleUsername =>
      '3–20 символов: латинские или латышские буквы, цифры, точка и подчёркивание';

  @override
  String get ruleAge => 'возраст должен быть от 14 до 100 лет';

  @override
  String ruleIntRange(int min, int max) {
    return 'целое число от $min до $max';
  }

  @override
  String get ruleWeight =>
      'число от 30,0 до 300,0, не более одного знака после запятой';

  @override
  String get ruleCurrentPassword => 'пароль неверный';

  @override
  String get errTaken =>
      'Аккаунт с такой эл. почтой или именем пользователя уже существует.';

  @override
  String get errBadLogin => 'Неверная эл. почта или пароль.';

  @override
  String errBlocked(String reason) {
    return 'Ваш аккаунт заблокирован. Причина: $reason.';
  }

  @override
  String get errEmailNotConfirmed =>
      'Адрес эл. почты ещё не подтверждён. Откройте ссылку из письма.';

  @override
  String get errNoPermission => 'У вас нет прав на это действие.';

  @override
  String get errServer => 'Сервер не отвечает. Попробуйте позже.';

  @override
  String get msgResetSent =>
      'Если аккаунт с такой эл. почтой существует, на неё отправлена ссылка для сброса пароля.';

  @override
  String get errLoadProfile => 'Не удалось загрузить профиль.';

  @override
  String get navNutrition => 'Питание';

  @override
  String get navTraining => 'Тренинг';

  @override
  String get navProgress => 'Прогресс';

  @override
  String get navScan => 'Сфотографировать еду или сканировать штрихкод';

  @override
  String get offline => 'Нет связи. Данные сохраняются на телефоне.';

  @override
  String get today => 'Сегодня';

  @override
  String get yesterday => 'Вчера';

  @override
  String get previousDay => 'Предыдущий день';

  @override
  String get nextDay => 'Следующий день';

  @override
  String get kcalLeft => 'ккал осталось';

  @override
  String get kcalOver => 'ккал сверх цели';

  @override
  String eatenOfGoal(String eaten, String goal) {
    return '$eaten из $goal ккал';
  }

  @override
  String get targetZone => 'Целевая зона';

  @override
  String get inTargetZone => 'В целевой зоне';

  @override
  String get searchProducts => 'Найти продукт';

  @override
  String get scanBarcode => 'Сканировать штрихкод';

  @override
  String get mealBreakfast => 'Завтрак';

  @override
  String get mealLunch => 'Обед';

  @override
  String get mealDinner => 'Ужин';

  @override
  String get mealSnack => 'Перекусы';

  @override
  String get meal => 'Приём пищи';

  @override
  String addTo(String meal) {
    return 'Добавить: $meal';
  }

  @override
  String get addProduct => 'Добавить продукт';

  @override
  String get addWaterQuick => '+250 мл';

  @override
  String get addWaterCustom => 'Другое количество';

  @override
  String get waterEntries => 'Записи о воде';

  @override
  String get waterNone => 'За этот день вода ещё не записана.';

  @override
  String get amountMl => 'Количество, мл';

  @override
  String get add => 'Добавить';

  @override
  String get entryDeleted => 'Запись удалена.';

  @override
  String get undo => 'Отменить';

  @override
  String get edit => 'Изменить';

  @override
  String get portionsShort => 'порц.';

  @override
  String get recentProducts => 'Недавние';

  @override
  String get recentNone =>
      'Здесь появятся продукты, добавленные в дневник. Начните с поиска.';

  @override
  String get searchHint => 'Название или производитель';

  @override
  String get msgProductNotFound => 'Продукт не найден. Хотите добавить его?';

  @override
  String msgBarcodeNotFound(String code) {
    return 'Продукт со штрихкодом $code не найден. Добавьте его в базу.';
  }

  @override
  String get msgNeedsInternet => 'Для этого нужно подключение к интернету.';

  @override
  String get offlineResults =>
      'Нет интернета. Показаны продукты, которые использовались на этом телефоне.';

  @override
  String get allCategories => 'Все категории';

  @override
  String get catDairy => 'Молочные продукты';

  @override
  String get catMeatFish => 'Мясо и рыба';

  @override
  String get catGrains => 'Крупы и хлеб';

  @override
  String get catVegFruit => 'Овощи и фрукты';

  @override
  String get catDrinks => 'Напитки';

  @override
  String get catSweets => 'Сладости и снеки';

  @override
  String get catReady => 'Готовая еда';

  @override
  String get catOther => 'Другое';

  @override
  String get per100 => 'На 100 г';

  @override
  String get amount => 'Количество';

  @override
  String get unitG => 'г';

  @override
  String unitPortion(int grams) {
    return 'Порции ($grams г)';
  }

  @override
  String get addToDiary => 'Добавить в дневник';

  @override
  String get saveChanges => 'Сохранить изменения';

  @override
  String get ruleAmountG =>
      'от 1 до 5000 граммов, не более одного знака после запятой';

  @override
  String get ruleAmountPortion =>
      'от 0,5 до 20 порций, не более одного знака после запятой';

  @override
  String get pendingApproval => 'Ожидает проверки';

  @override
  String get newProduct => 'Новый продукт';

  @override
  String get productName => 'Название продукта';

  @override
  String get manufacturer => 'Производитель';

  @override
  String get barcode => 'Штрихкод';

  @override
  String get category => 'Категория';

  @override
  String get servingSize => 'Размер порции, г';

  @override
  String get energyKcal => 'Калорийность, ккал';

  @override
  String get optionalField => 'необязательно';

  @override
  String get nutritionPer100 => 'Пищевая ценность на 100 г';

  @override
  String get submitProduct => 'Отправить на проверку';

  @override
  String get newProductIntro =>
      'Вы можете использовать продукт сразу. Другие увидят его после проверки модератором.';

  @override
  String get errBarcode => 'Неверный штрихкод. Проверьте введённые цифры.';

  @override
  String get errMacroSum =>
      'Сумма белков, углеводов и жиров не может превышать 100 г.';

  @override
  String get msgProductSubmitted => 'Продукт отправлен модератору на проверку.';

  @override
  String ruleDecimal(String min, String max) {
    return 'число от $min до $max, не более одного знака после запятой';
  }

  @override
  String ruleLength(int min, int max) {
    return 'от $min до $max символов';
  }

  @override
  String get ruleProductText =>
      'допустимы буквы, цифры, пробелы и символы , . - % ( )';

  @override
  String get scanFood => 'Фото еды';

  @override
  String get scanTitleFood => 'Сфотографируйте еду сверху';

  @override
  String get scanTitleBarcode => 'Наведите на штрихкод';

  @override
  String get fromGallery => 'Выбрать из галереи';

  @override
  String get takePhoto => 'Сделать фото';

  @override
  String get enterBarcode => 'Ввести штрихкод';

  @override
  String get flash => 'Вспышка';

  @override
  String get cameraDenied =>
      'Нет доступа к камере. Разрешите его в настройках устройства.';

  @override
  String get openSettings => 'Открыть настройки';

  @override
  String get recognising => 'Распознаём еду…';

  @override
  String get recognitionTitle => 'Распознавание еды';

  @override
  String get recognisedFood => 'Распознанное блюдо';

  @override
  String aiConfidence(int percent) {
    return 'Уверенность ИИ: $percent %';
  }

  @override
  String get aiApproximate =>
      'Значения приблизительные. Их можно изменить перед сохранением.';

  @override
  String get aiLowConfidence =>
      'Уверенность оценки низкая. Проверьте и исправьте значения.';

  @override
  String get errNotRecognised =>
      'Не удалось распознать еду. Сделайте новое фото или добавьте продукт вручную.';

  @override
  String errAiLimit(String limit) {
    return 'Дневной лимит распознавания еды ($limit) исчерпан. Попробуйте завтра.';
  }

  @override
  String get errPhotoFormat =>
      'Формат фото не поддерживается, или файл больше 10 МБ.';

  @override
  String get aiNotReady => 'Распознавание еды на сервере ещё не включено.';

  @override
  String get editGoals => 'Изменить цели по питанию';

  @override
  String get waterGoal => 'Цель по воде, мл';

  @override
  String goalsFromMacros(String kcal) {
    return 'По белкам, углеводам и жирам: $kcal ккал';
  }

  @override
  String msgGoalsMismatch(String kcal) {
    return 'Калорийность белков, углеводов и жиров ($kcal ккал) отличается от дневной цели. Всё равно сохранить?';
  }

  @override
  String get msgSaved => 'Данные сохранены.';

  @override
  String get useCalculated => 'Взять рассчитанные значения';

  @override
  String get energyShort => 'Энергия, ккал';

  @override
  String get weekdaysShort => 'Пн,Вт,Ср,Чт,Пт,Сб,Вс';

  @override
  String get trainingTitle => 'Тренировки';

  @override
  String get workoutsThisWeek => 'На этой неделе';

  @override
  String workoutsOfPlan(int done, int plan) {
    return '$done из $plan тренировок';
  }

  @override
  String get startFreeWorkout => 'Начать свободную тренировку';

  @override
  String get freeWorkout => 'Свободная тренировка';

  @override
  String get continueWorkout => 'Продолжить тренировку';

  @override
  String get workoutInProgress => 'Идёт тренировка';

  @override
  String get programs => 'Программы';

  @override
  String get programsNone =>
      'Программы появятся, когда телефон подключится к серверу.';

  @override
  String get programsNoneFilter => 'Программ этого уровня пока нет.';

  @override
  String get allLevels => 'Все уровни';

  @override
  String get diffBeginner => 'Начальный';

  @override
  String get diffIntermediate => 'Средний';

  @override
  String get diffAdvanced => 'Продвинутый';

  @override
  String minutesShort(int n) {
    return '$n мин';
  }

  @override
  String exerciseCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n упражнения',
      many: '$n упражнений',
      few: '$n упражнения',
      one: '$n упражнение',
    );
    return '$_temp0';
  }

  @override
  String setCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n подхода',
      many: '$n подходов',
      few: '$n подхода',
      one: '$n подход',
    );
    return '$_temp0';
  }

  @override
  String get startWorkout => 'Начать тренировку';

  @override
  String get replaceWorkoutTitle => 'Другая тренировка не завершена';

  @override
  String get replaceWorkoutText =>
      'Если начать новую, незавершённая тренировка и все её подходы будут удалены.';

  @override
  String get discardAndStart => 'Удалить и начать новую';

  @override
  String get suggestion => 'Совет';

  @override
  String suggestionValue(String weight, int reps) {
    return '$weight кг × $reps';
  }

  @override
  String get noChange => 'без изменений';

  @override
  String get setNr => '№';

  @override
  String get weightKg => 'Вес, кг';

  @override
  String get reps => 'Повт.';

  @override
  String get rpe => 'RPE';

  @override
  String get rpeTitle => 'Насколько тяжёлым был подход?';

  @override
  String get rpeHint => '1 — очень легко, 10 — предельное усилие';

  @override
  String get rpeClear => 'Оставить пустым';

  @override
  String get done => 'Готово';

  @override
  String get addSet => 'Добавить подход';

  @override
  String get removeSet => 'Удалить подход';

  @override
  String get addExercise => 'Добавить упражнение';

  @override
  String get removeExercise => 'Убрать упражнение';

  @override
  String get restTimer => 'Отдых';

  @override
  String get restSkip => 'Пропустить';

  @override
  String get restDuration => 'Время отдыха';

  @override
  String get restOver => 'Отдых окончен';

  @override
  String get restOverText => 'Пора делать следующий подход.';

  @override
  String seconds(int n) {
    return '$n с';
  }

  @override
  String get finishWorkout => 'Завершить тренировку';

  @override
  String get discardWorkout => 'Удалить тренировку';

  @override
  String get discardWorkoutConfirm =>
      'Удалить эту тренировку и все её подходы?';

  @override
  String get errEmptyWorkout =>
      'В тренировке нет выполненных подходов, поэтому её нельзя сохранить.';

  @override
  String get workoutNotes => 'Заметки о тренировке';

  @override
  String get ruleSetWeight => 'от 0 до 500 кг с шагом 0,25';

  @override
  String get exercisesTitle => 'Упражнения';

  @override
  String get searchExercises => 'Найти упражнение';

  @override
  String get exerciseNotFound => 'Такого упражнения нет в каталоге.';

  @override
  String get allMuscles => 'Все группы';

  @override
  String get muscleChest => 'Грудь';

  @override
  String get muscleBack => 'Спина';

  @override
  String get muscleShoulders => 'Плечи';

  @override
  String get muscleArms => 'Руки';

  @override
  String get muscleLegs => 'Ноги';

  @override
  String get muscleCore => 'Пресс';

  @override
  String get muscleFullBody => 'Всё тело';

  @override
  String get bodyweight => 'Свой вес';

  @override
  String get weighted => 'С весом';

  @override
  String get workoutDone => 'Тренировка завершена';

  @override
  String get duration => 'Длительность';

  @override
  String get volume => 'Объём';

  @override
  String volumeKg(String kg) {
    return '$kg кг';
  }

  @override
  String get newRecords => 'Новые личные рекорды';

  @override
  String recordValue(String after, String before) {
    return '1ПМ $after кг, раньше $before кг';
  }

  @override
  String get nextTime => 'В следующий раз';

  @override
  String get backToTraining => 'Назад к тренировкам';

  @override
  String get history => 'История тренировок';

  @override
  String get historyAll => 'Вся история';

  @override
  String get historyNone => 'Завершённых тренировок пока нет.';

  @override
  String get historyLocked =>
      'Подходы можно менять в течение 7 дней после тренировки.';

  @override
  String get editSet => 'Изменить подход';

  @override
  String get noExercisesYet => 'Добавьте первое упражнение, чтобы начать.';

  @override
  String setsDoneOf(int done, int total) {
    return '$done / $total';
  }

  @override
  String get statistics => 'Статистика';

  @override
  String get leaderboard => 'Таблица';

  @override
  String get disciplineIndex => 'Индекс дисциплины';

  @override
  String get indexNutrition => 'Питание';

  @override
  String get indexTraining => 'Тренировки';

  @override
  String get indexWater => 'Вода';

  @override
  String get indexPeriod7 => 'Последние 7 дней';

  @override
  String get indexPeriod30 => 'Последние 30 дней';

  @override
  String get indexSoon =>
      'Индекс будет рассчитан, когда появятся записи хотя бы за 3 дня.';

  @override
  String get indexExplained =>
      '40 % питание, 40 % тренировки, 20 % вода. Рассчитывается каждую ночь.';

  @override
  String get indexNoChange => 'без изменений';

  @override
  String percentValue(int n) {
    return '$n %';
  }

  @override
  String get period7 => '7 дней';

  @override
  String get period30 => '30 дней';

  @override
  String get period90 => '90 дней';

  @override
  String get period12m => '12 месяцев';

  @override
  String get notEnoughData => 'Недостаточно данных для графика';

  @override
  String get enterWeight => 'Записать вес';

  @override
  String get weightHistory => 'Записи веса';

  @override
  String get weightNone => 'Вес ещё не записан.';

  @override
  String get weeklyVolume => 'Объём тренировок по неделям';

  @override
  String weekOf(String date) {
    return 'Неделя с $date';
  }

  @override
  String get oneRepMax => 'Расчётный максимальный вес (1ПМ)';

  @override
  String get exercise => 'Упражнение';

  @override
  String get averagePerDay => 'В среднем за день';

  @override
  String goalReachedDays(int n, int total) {
    return 'Цель достигнута: $n из $total дней';
  }

  @override
  String get averageNone => 'За этот период нет записей о питании.';

  @override
  String get averageOverDays =>
      'Среднее рассчитано только по дням с записями о питании.';

  @override
  String get you => 'Вы';

  @override
  String get leaderboardEmpty => 'В таблице результатов пока никого нет.';

  @override
  String savedTable(String date) {
    return 'Сохранённая таблица, $date';
  }

  @override
  String calculatedOn(String date) {
    return 'Рассчитано $date';
  }

  @override
  String get notListed => 'Вы видите свой индекс, а другие — нет.';

  @override
  String get reminders => 'Напоминания';

  @override
  String get newReminder => 'Новое напоминание';

  @override
  String get editReminder => 'Изменить напоминание';

  @override
  String get remindersNone =>
      'Напоминаний пока нет. Они работают и без интернета и не беспокоят, если цель достигнута.';

  @override
  String get remindersFull => 'Можно создать не более 10 напоминаний.';

  @override
  String get reminderType => 'Тип';

  @override
  String get remWorkout => 'Тренировка';

  @override
  String get remNutrition => 'Запись питания';

  @override
  String get remWater => 'Вода';

  @override
  String get reminderTime => 'Время';

  @override
  String get reminderFirstTime => 'Первое напоминание';

  @override
  String get weekdays => 'Дни недели';

  @override
  String get everyDay => 'Каждый день';

  @override
  String get interval => 'Повторять до 22:00 каждые';

  @override
  String hoursShort(int n) {
    return '$n ч';
  }

  @override
  String everyHours(int n) {
    return 'каждые $n ч';
  }

  @override
  String get ruleWeekday => 'выберите хотя бы один день';

  @override
  String get deleteReminder => 'Удалить напоминание';

  @override
  String get msgNotificationsOff =>
      'Уведомления выключены. Разрешите их в настройках устройства, чтобы получать напоминания.';

  @override
  String notifWater(String done, String goal) {
    return 'Пора выпить воды! Сегодня: $done из $goal мл.';
  }

  @override
  String notifWaterNoGoal(String done) {
    return 'Пора выпить воды! Сегодня: $done мл.';
  }

  @override
  String notifWorkout(int done, int plan) {
    return 'Пора на тренировку! На этой неделе: $done из $plan.';
  }

  @override
  String notifNutrition(String done, String goal) {
    return 'Запишите, что вы съели! Сегодня: $done из $goal ккал.';
  }

  @override
  String notifNutritionNoGoal(String done) {
    return 'Запишите, что вы съели! Сегодня: $done ккал.';
  }

  @override
  String get tagline => 'Питание и тренировки в одном месте';

  @override
  String get signInGoogle => 'Продолжить с Google';

  @override
  String get showPassword => 'Показать пароль';

  @override
  String get hidePassword => 'Скрыть пароль';

  @override
  String get errTooManyAttempts =>
      'Слишком много неудачных попыток. Попробуйте через 15 минут.';

  @override
  String get newPasswordTitle => 'Новый пароль';

  @override
  String get privacyAccept =>
      'Я ознакомлен(а) с политикой конфиденциальности и принимаю её.';

  @override
  String get privacyRead => 'Читать политику конфиденциальности';

  @override
  String get privacyRequired =>
      'Чтобы создать аккаунт, нужно принять политику конфиденциальности.';

  @override
  String get privacyTitle => 'Политика конфиденциальности';

  @override
  String get privacyWhatTitle => 'Какие данные мы храним';

  @override
  String get privacyWhat =>
      'Адрес эл. почты, имя пользователя, пол, дату рождения, рост, вес тела, уровень активности и цели, а также записи о питании, воде и тренировках и свои программы тренировок, которые вы вводите сами.';

  @override
  String get privacyWhyTitle => 'Зачем они нужны';

  @override
  String get privacyWhy =>
      'Чтобы рассчитывать цели по питанию, советы по весу на тренировках, статистику и индекс дисциплины. Мы не используем данные для рекламы и не продаём их.';

  @override
  String get privacyPhotosTitle => 'Фотографии еды';

  @override
  String get privacyPhotos =>
      'Фото отправляется сервису искусственного интеллекта Claude (компания Anthropic), только когда вы сами его делаете или выбираете. Перед отправкой мы удаляем из него местоположение и другие метаданные. На нашем сервере фото не хранятся; Anthropic обычно удаляет их в течение 30 дней. Если вы добавите заметку о еде, мы отправим и её.';

  @override
  String get privacyOthersTitle => 'Что видят другие';

  @override
  String get privacyOthers =>
      'В таблице результатов другие видят только имя пользователя и индекс дисциплины, и только с вашего согласия. Согласие можно отозвать в любой момент.';

  @override
  String get privacyWhereTitle => 'Где находятся данные';

  @override
  String get privacyWhere =>
      'Данные хранятся в облачной базе данных Supabase и на вашем телефоне. Они передаются в зашифрованном виде. Данные о продуктах мы получаем также из Open Food Facts; туда отправляется только штрихкод.';

  @override
  String get privacyRightsTitle => 'Ваши права';

  @override
  String get privacyRights =>
      'Данные можно посмотреть и исправить в приложении. При удалении аккаунта в профиле все ваши данные сразу удаляются с сервера. Вы также имеете право подать жалобу в Государственную инспекцию данных Латвии.';

  @override
  String get goalsPageHint =>
      'Прошедшие дни оцениваются по целям, которые действовали тогда.';

  @override
  String get notificationsTitle => 'Уведомления';

  @override
  String get notificationsNone =>
      'Уведомлений нет. Здесь будет видно, одобрены ли отправленные вами продукты.';

  @override
  String newCount(int n) {
    return 'новых: $n';
  }

  @override
  String get roleUser => 'Пользователь';

  @override
  String get moderation => 'Модерация';

  @override
  String get moderationNone => 'Нет продуктов, ожидающих проверки.';

  @override
  String submittedBy(String name, String date) {
    return 'Отправил(а) $name, $date';
  }

  @override
  String get deletedUser => 'удалённый пользователь';

  @override
  String get warnBarcode => 'Штрихкод уже есть в базе';

  @override
  String get warnDuplicate => 'Возможный дубликат';

  @override
  String get warnEnergy => 'Калорийность не соответствует составу';

  @override
  String get noWarnings => 'Замечаний нет';

  @override
  String get approve => 'Одобрить';

  @override
  String get reject => 'Отклонить';

  @override
  String get rejectionReason => 'Причина отказа';

  @override
  String get productApproved => 'Продукт одобрен.';

  @override
  String get productRejected => 'Продукт отклонён.';

  @override
  String get errBarcodeExists => 'Продукт с таким штрихкодом уже есть в базе.';

  @override
  String get approvedProducts => 'Одобренные продукты';

  @override
  String get pendingProducts => 'Ожидают проверки';

  @override
  String get deleteProduct => 'Удалить продукт';

  @override
  String get deleteProductConfirm =>
      'Удалить этот продукт из базы? Записи в дневниках пользователей сохранятся.';

  @override
  String get administration => 'Администрирование';

  @override
  String get users => 'Пользователи';

  @override
  String get searchUsers => 'Эл. почта или имя пользователя';

  @override
  String get usersNone => 'Таких пользователей не найдено.';

  @override
  String get role => 'Роль';

  @override
  String get status => 'Статус';

  @override
  String get statusActive => 'Активен';

  @override
  String get statusBlocked => 'Заблокирован';

  @override
  String registeredOn(String date) {
    return 'Регистрация: $date';
  }

  @override
  String get block => 'Заблокировать аккаунт';

  @override
  String get unblock => 'Разблокировать аккаунт';

  @override
  String get blockReason => 'Причина блокировки';

  @override
  String get blockReasonHint =>
      'Заблокированный пользователь увидит этот текст.';

  @override
  String get deleteUser => 'Удалить пользователя';

  @override
  String deleteUserConfirm(String name) {
    return 'Удалить пользователя $name и все данные аккаунта? Это действие нельзя отменить.';
  }

  @override
  String get errOwnRole => 'Нельзя снять с себя роль администратора.';

  @override
  String get errExerciseUsed =>
      'Упражнение входит в программы тренировок, поэтому его нельзя удалить.';

  @override
  String get errNameTaken => 'Это название уже используется.';

  @override
  String get newProgram => 'Новая программа';

  @override
  String get editProgram => 'Изменить программу';

  @override
  String get programName => 'Название программы';

  @override
  String get programDescription => 'Описание';

  @override
  String get programMinutes => 'Длительность, мин';

  @override
  String get difficulty => 'Сложность';

  @override
  String get programExercises => 'Упражнения программы';

  @override
  String get ruleProgramExercises =>
      'в программе должно быть от 1 до 15 упражнений';

  @override
  String get ruleRepsRange =>
      'минимум повторений не может быть больше максимума';

  @override
  String get setsCount => 'Подходы';

  @override
  String get repsFrom => 'Повторений от';

  @override
  String get repsTo => 'Повторений до';

  @override
  String get deleteProgram => 'Удалить программу';

  @override
  String get deleteProgramConfirm =>
      'Удалить эту программу? Завершённые тренировки сохранятся.';

  @override
  String get newExercise => 'Новое упражнение';

  @override
  String get editExercise => 'Изменить упражнение';

  @override
  String get exerciseName => 'Название упражнения';

  @override
  String get muscleGroup => 'Основная группа мышц';

  @override
  String get exerciseType => 'Тип';

  @override
  String get weightStep => 'Шаг увеличения веса, кг';

  @override
  String get deleteExercise => 'Удалить упражнение';

  @override
  String get deleteExerciseConfirm => 'Удалить это упражнение?';

  @override
  String get aiLimit => 'Бесплатный план: фото еды в день';

  @override
  String get aiLimitHint =>
      'Запросов ИИ на пользователя в день. 0 отключает функцию для бесплатного плана.';

  @override
  String get moveUp => 'Переместить вверх';

  @override
  String get moveDown => 'Переместить вниз';

  @override
  String version(String v) {
    return 'MyTrainer $v';
  }

  @override
  String get errExerciseInWorkouts =>
      'Упражнение есть в завершённых тренировках пользователей, поэтому его нельзя удалить.';

  @override
  String get privacyAgree => 'Принимаю';

  @override
  String get sourcesTitle => 'Лицензии и источники';

  @override
  String get sourcesProductsTitle => 'Данные о продуктах';

  @override
  String get sourcesProducts =>
      'Часть названий продуктов, данных о пищевой ценности и массе взята из интернет-магазинов Rimi и Barbora, а данные о фастфуде — с латвийских сайтов McDonald\'s, Burger King, Hesburger и KFC. Приложение не связано с этими компаниями, а данные могли устареть, поэтому проверяйте упаковку. Часть данных о продуктах взята из Open Food Facts (openfoodfacts.org). База данных доступна по лицензии Open Database License (ODbL), её содержимое — по Database Contents License. Пищевая ценность распространённых продуктов без марки взята из базы FoodData Central Министерства сельского хозяйства США, которая находится в общественном достоянии (CC0).';

  @override
  String get sourcesDesignTitle => 'Шрифт и иконки';

  @override
  String get sourcesDesign =>
      'Шрифт Sofia Sans, SIL Open Font License 1.1. Иконки Material Icons, Apache License 2.0.';

  @override
  String get sourcesCodeTitle => 'Программное обеспечение';

  @override
  String get sourcesCode =>
      'Приложение использует библиотеки с открытым кодом. Штрихкоды распознаёт Google ML Kit. Речь распознаёт речевая служба телефона через библиотеку speech_to_text (лицензия BSD 3-Clause).';

  @override
  String get sourcesAll => 'Тексты всех лицензий';

  @override
  String get fromOpenFoodFacts => 'Данные: Open Food Facts, ODbL';

  @override
  String get privacyContactTitle => 'Контакты';

  @override
  String privacyContact(String email) {
    return 'По вопросам о ваших данных и этой политике пишите на $email.';
  }

  @override
  String get languageRussian => 'Русский';

  @override
  String get unitKcal => 'ккал';

  @override
  String get unitMl => 'мл';

  @override
  String get kcalPer100 => 'ккал / 100 г';

  @override
  String get restChannel => 'Таймер отдыха';

  @override
  String notifApproved(String name) {
    return 'Ваш продукт «$name» одобрен.';
  }

  @override
  String notifRejected(String name, String reason) {
    return 'Ваш продукт «$name» отклонён. Причина: $reason';
  }

  @override
  String get kcalPerPortion => 'ккал за порцию';

  @override
  String unitPortionAbout(int grams) {
    return 'Порции (≈$grams г)';
  }

  @override
  String get weightEstimated =>
      'Производитель не указывает вес порции, поэтому граммы приблизительны. Пищевая ценность одной порции — от производителя.';

  @override
  String get photoNote => 'Заметка о еде (необязательно)';

  @override
  String get photoNoteHint => 'Напр., половина порции, жарено на масле';

  @override
  String get eatenPart => 'Сколько вы съели?';

  @override
  String get eatenAll => 'Всё';

  @override
  String get recognisedItems => 'Что на фото';

  @override
  String get productFound => 'Найдено в списке продуктов';

  @override
  String get productFoundHint => 'Эти значения точнее, чем оценка по фото.';

  @override
  String get notifOffer =>
      'Напоминать о приёмах пищи, воде и тренировках? Время можно изменить в любой момент.';

  @override
  String get notifBlocked =>
      'Напоминания настроены, но телефон их не показывает, потому что уведомления не разрешены.';

  @override
  String get notifTurnOn => 'Включить';

  @override
  String get notifAllow => 'Разрешить уведомления';

  @override
  String get notifNotNow => 'Не сейчас';

  @override
  String get remindersSuggested => 'Добавить рекомендуемые';

  @override
  String get notifTest => 'Отправить пробное уведомление';

  @override
  String get notifTestText => 'Уведомления работают.';

  @override
  String get notifAutostart =>
      'Если напоминания не приходят, когда приложение закрыто, разрешите MyTrainer автозапуск в настройках устройства. Это часто нужно на телефонах Xiaomi, Redmi и POCO.';

  @override
  String get voiceFood => 'Скажите, что вы съели';

  @override
  String get voiceFoodExample =>
      'Например: 200 граммов варёного риса и два варёных яйца';

  @override
  String get voiceSet => 'Голосом';

  @override
  String get voiceSetExample => 'Например: 80 килограммов, 8 раз';

  @override
  String get voiceSetUnclear => 'Не удалось понять вес и повторения.';

  @override
  String get voiceMarkDone => 'Выполнено';

  @override
  String get voiceListening => 'Слушаю…';

  @override
  String get voiceType => 'Нажмите на микрофон или введите текст';

  @override
  String get voiceSpeak => 'Говорить';

  @override
  String get voiceStop => 'Закончить';

  @override
  String get voiceContinue => 'Продолжить';

  @override
  String get voiceNote =>
      'Речь в текст превращает речевая служба телефона. Записи мы не получаем.';

  @override
  String get voiceNoPermission =>
      'Нет доступа к микрофону. Разрешите его в настройках устройства или введите текст.';

  @override
  String get voiceNoLanguage =>
      'Речевая служба телефона не поддерживает язык приложения. Можно ввести текст.';

  @override
  String get voiceNothing =>
      'Ничего не удалось расслышать. Повторите или введите текст.';

  @override
  String get voiceUnavailable =>
      'Распознавание речи на этом телефоне недоступно. Можно ввести текст.';

  @override
  String get voiceCheck => 'Проверьте перед сохранением';

  @override
  String get voiceHeard => 'Услышано:';

  @override
  String get voiceFromList => 'Список продуктов';

  @override
  String get voiceEstimate => 'Оценка ИИ';

  @override
  String get voiceChoose => 'Выберите продукт';

  @override
  String get voiceNoFood =>
      'В тексте не удалось найти еду. Скажите по-другому.';

  @override
  String get privacyVoiceTitle => 'Голос';

  @override
  String get privacyVoice =>
      'Когда вы нажимаете на микрофон, речь в текст превращает речевая служба вашего телефона, обычно Google, по своей политике конфиденциальности. Голосовые записи мы не получаем и не храним. Простые фразы о еде и тренировках приложение понимает само. Если не удаётся, мы отправляем текст фразы сервису искусственного интеллекта Claude (компания Anthropic), которая обычно удаляет его в течение 30 дней. То же происходит с тренировкой, описанной текстом.';

  @override
  String get logWorkout => 'Записать прошедшую тренировку';

  @override
  String get logText => 'Опишите тренировку';

  @override
  String get logTextExample =>
      'Например: жим лёжа 3x8 80 кг, приседания 5x5 100';

  @override
  String get logTextUnclear =>
      'Не удалось понять текст. Назовите или напишите упражнение и повторения ещё раз.';

  @override
  String get logRead => 'Прочитать текст';

  @override
  String get logChoose => 'Какое это было упражнение?';

  @override
  String get logUnknown => 'Сначала выберите упражнения для оставшихся строк.';

  @override
  String get logDuration => 'Время, мин';

  @override
  String get logSave => 'Сохранить тренировку';

  @override
  String get adLabel => 'Реклама';

  @override
  String get adSample => 'Образец места для рекламы';

  @override
  String get adRemove => 'Убрать рекламу';

  @override
  String get premiumPerMonth => 'в месяц';

  @override
  String get premiumTeaser =>
      'Анализ тренировок, больше фото еды и без рекламы';

  @override
  String premiumUntil(String date) {
    return 'Premium до $date';
  }

  @override
  String get planFree => 'Бесплатно';

  @override
  String get planPhotos => 'Фото еды в день с ИИ';

  @override
  String get planSearch => 'Поиск, штрихкоды и дневник';

  @override
  String get planTraining => 'Тренировки, готовые и свои программы, голос';

  @override
  String get premiumDemo =>
      'Демонстрация: без оплаты и карты. Включается на один месяц и сама не продлевается.';

  @override
  String get premiumStart => 'Попробовать Premium (демо)';

  @override
  String get premiumStarted => 'Premium включён.';

  @override
  String get premiumEnded => 'Premium выключен.';

  @override
  String get privacyPremiumTitle => 'Premium и реклама';

  @override
  String get privacyPremium =>
      'В бесплатной версии показаны образцы мест для рекламы. Рекламных сетей в приложении нет, и данные им не отправляются. Premium сейчас демонстрационный: платёжных данных мы не запрашиваем и храним только начало и конец плана.';

  @override
  String get planAds => 'Реклама';

  @override
  String get subManage => 'Управление подпиской';

  @override
  String get subPlan => 'Ваш план';

  @override
  String get subSince => 'Начало';

  @override
  String get subUntil => 'Действует до';

  @override
  String get subRenewal => 'Продление';

  @override
  String get subRenewalOff => 'Не продлевается';

  @override
  String get subPayment => 'Оплата';

  @override
  String get subPaymentDemo => 'Демонстрация, без оплаты';

  @override
  String get subPhotosToday => 'Фото еды сегодня';

  @override
  String get subCompare => 'Сравнить планы';

  @override
  String get subSeePremium => 'Посмотреть Premium';

  @override
  String get subCancel => 'Отменить подписку';

  @override
  String get subCancelConfirm =>
      'Отменить Premium? Это демонстрация, поэтому план закончится сразу.';

  @override
  String get ownPrograms => 'Мои программы';

  @override
  String get ownProgramsNone =>
      'Составьте свою тренировку: выберите упражнения, подходы и повторения.';

  @override
  String get ownProgramAdd => 'Создать программу';

  @override
  String get ownProgramsFull => 'Можно хранить до 30 своих программ.';

  @override
  String get readyPrograms => 'Готовые программы';

  @override
  String get discard => 'Не сохранять';

  @override
  String get discardChanges => 'Закрыть без сохранения изменений?';

  @override
  String get removeSetShort => 'Убрать';

  @override
  String get showRpe => 'Показывать RPE (усилие)';

  @override
  String get anaTitle => 'Анализ тренировок';

  @override
  String get anaTeaser =>
      'Узнайте, какие группы мышц отстают и в каких упражнениях вы становитесь сильнее.';

  @override
  String get anaSample => 'Пример';

  @override
  String get anaMuscles => 'Подходы в неделю';

  @override
  String get anaMusclesHint =>
      'В среднем за последние 4 недели. Отметка показывает 4 недели до этого.';

  @override
  String anaLeast(String muscle) {
    return 'Меньше всего нагрузки: $muscle';
  }

  @override
  String get anaGains => 'Изменение силы за 90 дней';

  @override
  String get anaGainsHint =>
      'Расчётный максимальный вес (1ПМ) в первый и последний день тренировок.';

  @override
  String get anaRecords => 'Лучшие подходы';

  @override
  String get anaNone => 'Анализ появится после первых записанных тренировок.';

  @override
  String premiumPerDay(String price) {
    return 'Примерно $price в день';
  }

  @override
  String get planAdsYes => 'Есть';

  @override
  String get planAdsNo => 'Нет';

  @override
  String get planIncluded => 'Включено';

  @override
  String get planNotIncluded => 'Не включено';

  @override
  String get voiceAsking => 'Уточняю с помощью ИИ…';

  @override
  String get ovTitle => 'Прогрессия нагрузки';

  @override
  String get ovTeaser =>
      'Вес, подходы и повторения на следующие четыре тренировки по вашим результатам.';

  @override
  String get ovHint =>
      'Так будет, если выполнить все подходы. После каждой тренировки план рассчитывается заново.';

  @override
  String get ovUp => 'Пора увеличить вес.';

  @override
  String get ovGrow =>
      'Продолжайте: сначала больше повторений, затем больше веса.';

  @override
  String get ovStalled =>
      'Три тренировки сила не растёт. Добавьте один подход.';

  @override
  String get ovStalledKeep =>
      'Три тренировки сила не растёт. Сохраняйте вес, пока не получатся все повторения.';

  @override
  String get ovLighter =>
      'Дважды не хватило повторений. Уменьшите вес и наращивайте заново.';

  @override
  String get ovNone => 'План появится после первой тренировки с весом.';

  @override
  String ovStep(int n) {
    return 'Тренировка $n';
  }

  @override
  String quickAdd(String name) {
    return 'Добавить снова: $name';
  }

  @override
  String quickAdded(String name) {
    return 'Добавлено: $name';
  }

  @override
  String oftenAt(String meal) {
    return '$meal: чаще всего';
  }

  @override
  String get sameAsYesterday => 'Как вчера';

  @override
  String get sameAsDayBefore => 'Как днём раньше';

  @override
  String get setDeleted => 'Подход удалён.';

  @override
  String get exerciseDeleted => 'Упражнение убрано.';

  @override
  String get workoutDeleted => 'Тренировка удалена.';

  @override
  String get deleteWorkout => 'Удалить тренировку';

  @override
  String get recapLast => 'Прошлая неделя';

  @override
  String get recapThis => 'Эта неделя';

  @override
  String get recapWorkouts => 'Тренировки';

  @override
  String get recapKcal => 'Ккал в день';

  @override
  String get recapOnTarget => 'Дни в цели';

  @override
  String get recapBest => 'Лучший подход';

  @override
  String get recapRecord => 'Новый рекорд';

  @override
  String get firstFood => 'Запишите первое блюдо';

  @override
  String get firstFoodText =>
      'Найдите его в списке, назовите голосом или сфотографируйте.';

  @override
  String get firstWorkout => 'Начните с готовой программы';

  @override
  String get firstWorkoutText => 'Упражнения и подходы уже подобраны.';

  @override
  String get firstWorkoutAction => 'Открыть программу';

  @override
  String get firstProgress => 'Здесь будет виден ваш прогресс';

  @override
  String get firstProgressText =>
      'Начните с веса. График появится после второй записи.';

  @override
  String get introTitle => 'Знакомство с приложением';

  @override
  String get introSkip => 'Пропустить';

  @override
  String get introNext => 'Далее';

  @override
  String get introStart => 'Начать';

  @override
  String get introFood => 'Скажите, что вы съели';

  @override
  String get introFoodText =>
      'Или сфотографируйте, или отсканируйте. Калории посчитает приложение.';

  @override
  String get introTraining => 'Каждый раз чуть больше';

  @override
  String get introTrainingText =>
      'Приложение подскажет вес для следующей тренировки.';

  @override
  String get introProgress => 'Следите за прогрессом';

  @override
  String get introProgressText =>
      'Вес, сила и питание в одном месте, даже без интернета.';
}
