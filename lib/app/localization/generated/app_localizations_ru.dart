// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'StudyTrack';

  @override
  String get appSlogan => 'Порядок в мыслях. Порядок в жизни.';

  @override
  String get navHome => 'Главная';

  @override
  String get navJournal => 'Дневник';

  @override
  String get navNotes => 'Заметки';

  @override
  String get navTasks => 'Задачи';

  @override
  String get navGoals => 'Цели';

  @override
  String get menuTooltip => 'Меню';

  @override
  String get menuAnalytics => 'Аналитика';

  @override
  String get menuSettings => 'Настройки';

  @override
  String get placeholderTitle => 'Скоро здесь';

  @override
  String get placeholderHome => 'Здесь появится обзор вашего дня.';

  @override
  String get placeholderJournal => 'Здесь появятся ваши записи дневника.';

  @override
  String get placeholderTasks => 'Здесь появятся задачи, напоминания и планы.';

  @override
  String get placeholderGoals => 'Здесь появятся ваши цели и достижения.';

  @override
  String get placeholderAnalytics =>
      'Здесь появится ваша личная аналитика. Вы сами выбираете, что отслеживать.';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsLanguageSection => 'Язык';

  @override
  String get settingsThemeSection => 'Тема';

  @override
  String get languageSystem => 'Как в системе';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'English';

  @override
  String get themeSystem => 'Как в системе';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get actionUndo => 'Отменить';

  @override
  String get actionCancel => 'Отмена';

  @override
  String get actionSave => 'Сохранить';

  @override
  String get actionDelete => 'Удалить';

  @override
  String get actionRetry => 'Повторить';

  @override
  String get genericError => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get notesSearchHint => 'Поиск по заметкам';

  @override
  String get notesSearchClear => 'Очистить поиск';

  @override
  String get notesFilterTooltip => 'Фильтры и сортировка';

  @override
  String get notesFilterTitle => 'Фильтры';

  @override
  String get notesSortSection => 'Сортировка';

  @override
  String get notesSortUpdated => 'По изменению';

  @override
  String get notesSortCreated => 'По дате создания';

  @override
  String get notesCategorySection => 'Категория';

  @override
  String get notesTagSection => 'Теги';

  @override
  String get notesFilterAll => 'Все';

  @override
  String get notesClearFilters => 'Сбросить фильтры';

  @override
  String get notesManageCategories => 'Управление категориями';

  @override
  String get notesEmptyTitle => 'Пока нет заметок';

  @override
  String get notesEmptyMessage => 'Запишите мысль за пару касаний.';

  @override
  String get notesNewAction => 'Новая заметка';

  @override
  String get notesNoResultsTitle => 'Ничего не найдено';

  @override
  String get notesNoResultsMessage =>
      'Попробуйте другое слово или сбросьте фильтры.';

  @override
  String get notesLoadError => 'Не удалось загрузить заметки.';

  @override
  String get noteUntitled => 'Без названия';

  @override
  String get notePin => 'Закрепить заметку';

  @override
  String get noteUnpin => 'Открепить заметку';

  @override
  String get noteDelete => 'Удалить заметку';

  @override
  String get noteDeleted => 'Заметка удалена';

  @override
  String get noteTitleHint => 'Заголовок';

  @override
  String get noteContentHint => 'Начните писать…';

  @override
  String get noteCategoryNone => 'Без категории';

  @override
  String get noteTagHint => 'Добавить тег';

  @override
  String get noteNotFound => 'Заметка недоступна';

  @override
  String get noteNotFoundMessage => 'Возможно, она была удалена.';

  @override
  String get noteSaveError => 'Не удалось сохранить заметку';

  @override
  String get categorySheetTitle => 'Категории';

  @override
  String get categoryNewHint => 'Новая категория';

  @override
  String get categoryAdd => 'Добавить категорию';

  @override
  String get categoryRename => 'Переименовать категорию';

  @override
  String get categoryDeleteTooltip => 'Удалить категорию';

  @override
  String get categoryDeleteTitle => 'Удалить категорию?';

  @override
  String categoryDeleteBody(String name) {
    return '«$name» будет удалена. Заметки останутся, они просто потеряют эту категорию.';
  }

  @override
  String get actionDone => 'Готово';

  @override
  String get categoryNone => 'Без категории';

  @override
  String get tasksTabActive => 'Активные';

  @override
  String get tasksTabDone => 'Сделано';

  @override
  String get tasksTabCancelled => 'Отменены';

  @override
  String get tasksSectionOverdue => 'Ранее';

  @override
  String get tasksSectionToday => 'Сегодня';

  @override
  String get tasksSectionUpcoming => 'Впереди';

  @override
  String get tasksSectionNoDate => 'Без даты';

  @override
  String get tasksSectionDoneToday => 'Сделано сегодня';

  @override
  String get tasksMoveToToday => 'На сегодня';

  @override
  String get tasksAllCategories => 'Все';

  @override
  String get tasksManageCategories => 'Категории';

  @override
  String get tasksNewAction => 'Новая задача';

  @override
  String get tasksLoadError => 'Не удалось загрузить задачи.';

  @override
  String get tasksEmptyTitle => 'Пока нет задач';

  @override
  String get tasksEmptyMessage => 'Запишите, что хотите успеть.';

  @override
  String get tasksNoResultsTitle => 'В этой категории пусто';

  @override
  String get tasksNoResultsMessage =>
      'Выберите другую категорию или покажите все задачи.';

  @override
  String get tasksShowAll => 'Показать все';

  @override
  String get tasksDoneEmptyTitle => 'Пока ничего не выполнено';

  @override
  String get tasksDoneEmptyMessage =>
      'Выполненные задачи будут храниться здесь.';

  @override
  String get tasksCancelledEmptyTitle => 'Нет отменённых задач';

  @override
  String get tasksCancelledEmptyMessage =>
      'Здесь появятся задачи, от которых вы отказались.';

  @override
  String get taskDoneTooltip => 'Отметить выполненной';

  @override
  String get taskReopenTooltip => 'Вернуть в активные';

  @override
  String get taskCompleted => 'Задача выполнена';

  @override
  String get taskDeleted => 'Задача удалена';

  @override
  String get taskRepeatsSemantics => 'Повторяется';

  @override
  String get dueToday => 'Сегодня';

  @override
  String get dueTomorrow => 'Завтра';

  @override
  String get dueYesterday => 'Вчера';

  @override
  String get priorityLow => 'Низкий';

  @override
  String get priorityMedium => 'Средний';

  @override
  String get priorityHigh => 'Высокий';

  @override
  String get weekdayMon => 'Пн';

  @override
  String get weekdayTue => 'Вт';

  @override
  String get weekdayWed => 'Ср';

  @override
  String get weekdayThu => 'Чт';

  @override
  String get weekdayFri => 'Пт';

  @override
  String get weekdaySat => 'Сб';

  @override
  String get weekdaySun => 'Вс';

  @override
  String get repeatNone => 'Не повторять';

  @override
  String get repeatDaily => 'Каждый день';

  @override
  String get repeatWeekly => 'Каждую неделю';

  @override
  String get repeatMonthly => 'Каждый месяц';

  @override
  String get repeatWeekdays => 'По дням недели';

  @override
  String get repeatExplanation =>
      'Следующая задача появится, когда вы выполните эту.';

  @override
  String get taskEditorNewTitle => 'Новая задача';

  @override
  String get taskEditorEditTitle => 'Задача';

  @override
  String get taskMoreActions => 'Другие действия';

  @override
  String get taskTitleHint => 'Что нужно сделать?';

  @override
  String get taskDescriptionHint => 'Подробности (по желанию)';

  @override
  String get taskDueDateLabel => 'Дата';

  @override
  String get taskTimeLabel => 'Время';

  @override
  String get taskNotSet => 'Не задано';

  @override
  String get taskClearDate => 'Убрать дату';

  @override
  String get taskClearTime => 'Убрать время';

  @override
  String get taskRepeatLabel => 'Повтор';

  @override
  String get taskCategoryLabel => 'Категория';

  @override
  String get taskPriorityLabel => 'Приоритет';

  @override
  String get taskSubtasksLabel => 'Подзадачи';

  @override
  String get taskSubtaskHint => 'Подзадача';

  @override
  String get taskAddSubtask => 'Добавить подзадачу';

  @override
  String get taskRemoveSubtask => 'Убрать подзадачу';

  @override
  String get taskActionCancelTask => 'Отказаться от задачи';

  @override
  String get taskActionReopen => 'Вернуть в активные';

  @override
  String get taskActionDelete => 'Удалить задачу';

  @override
  String get taskSaveError => 'Не удалось сохранить задачу';

  @override
  String get taskNotFound => 'Эта задача недоступна';

  @override
  String get taskNotFoundMessage => 'Возможно, она удалена.';

  @override
  String get taskDiscardTitle => 'Отменить изменения?';

  @override
  String get taskDiscardBody => 'Изменения не сохранены.';

  @override
  String get taskKeepEditing => 'Продолжить';

  @override
  String get taskDiscard => 'Отменить';

  @override
  String get taskProblemNoTitle => 'Сначала введите название';

  @override
  String get taskProblemTimeWithoutDate => 'Укажите дату для этого времени';

  @override
  String get taskProblemRepeatWithoutDate => 'Повторяющейся задаче нужна дата';

  @override
  String get taskProblemRepeatWithoutDays =>
      'Выберите хотя бы один день недели';

  @override
  String taskCompletedNext(String date) {
    return 'Готово. Следующая: $date';
  }

  @override
  String taskSubtasksProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String taskCategoryDeleteBody(String name) {
    return '«$name» будет удалена. Задачи останутся, они просто потеряют эту категорию.';
  }

  @override
  String get remindersTitle => 'Напоминания';

  @override
  String get remindersNewAction => 'Новое напоминание';

  @override
  String get remindersLoadError => 'Не удалось загрузить напоминания.';

  @override
  String get remindersEmptyTitle => 'Пока нет напоминаний';

  @override
  String get remindersEmptyMessage =>
      'Добавьте напоминание или задайте его прямо в задаче.';

  @override
  String get remindersSectionUpcoming => 'Ближайшие';

  @override
  String get remindersSectionOff => 'Выключены или прошли';

  @override
  String get remindersPermNotifTitle => 'Уведомления выключены';

  @override
  String get remindersPermNotifBody =>
      'Без разрешения напоминания не появятся.';

  @override
  String get remindersPermNotifAction => 'Разрешить';

  @override
  String get remindersPermExactTitle => 'Точное время не разрешено';

  @override
  String get remindersPermExactBody =>
      'Напоминания могут опаздывать на несколько минут. Разрешите «Будильники и напоминания» для StudyTrack в настройках телефона.';

  @override
  String get remindersPermExactAction => 'Открыть настройки';

  @override
  String get remindersReliableTitle => 'Как сделать напоминания надёжнее';

  @override
  String get remindersReliableBody =>
      'Некоторые телефоны останавливают приложения в фоне. В настройках телефона разрешите StudyTrack работу без ограничений по батарее (на Samsung: Батарея → Ограничения в фоне → уберите StudyTrack из спящих приложений).';

  @override
  String get remindersTestAction => 'Проверить уведомление';

  @override
  String get remindersTestTitle => 'Проверка уведомления';

  @override
  String get remindersTestBody => 'Если вы это читаете, уведомления работают.';

  @override
  String get reminderOff => 'Выключено';

  @override
  String get reminderFinished => 'Прошло';

  @override
  String get reminderTaskClosed => 'Задача закрыта';

  @override
  String get reminderLinkedBadge => 'Задача';

  @override
  String get reminderEditorNewTitle => 'Новое напоминание';

  @override
  String get reminderEditorEditTitle => 'Напоминание';

  @override
  String get reminderTitleHint => 'О чём напомнить?';

  @override
  String get reminderEnabledLabel => 'Включено';

  @override
  String get reminderDelete => 'Удалить напоминание';

  @override
  String get reminderDeleteTitle => 'Удалить напоминание?';

  @override
  String get reminderDeleteBody =>
      'Оно будет удалено без возможности восстановления.';

  @override
  String get reminderSaveError => 'Не удалось сохранить напоминание';

  @override
  String get reminderNotFound => 'Это напоминание недоступно';

  @override
  String get reminderNotFoundMessage =>
      'Возможно, оно удалено или относится к задаче.';

  @override
  String get reminderProblemNoTitle => 'Укажите, о чём напомнить';

  @override
  String get taskRemindLabel => 'Напоминание';

  @override
  String get taskRemindNone => 'Без напоминания';

  @override
  String get taskRemindClear => 'Убрать напоминание';

  @override
  String get taskRemindAtDue => 'В срок';

  @override
  String get taskRemind10min => 'За 10 минут';

  @override
  String get taskRemind1hour => 'За час';

  @override
  String get taskRemind1day => 'За день';

  @override
  String get taskHasReminderSemantics => 'Есть напоминание';

  @override
  String reminderNext(String when) {
    return 'Следующее: $when';
  }

  @override
  String get plannerTitle => 'Планировщик';

  @override
  String get plannerModeDay => 'День';

  @override
  String get plannerModeWeek => 'Неделя';

  @override
  String get plannerModeMonth => 'Месяц';

  @override
  String get plannerPrevious => 'Назад';

  @override
  String get plannerNext => 'Вперёд';

  @override
  String get plannerNothingPlanned => 'На этот день ничего не запланировано.';

  @override
  String get plannerSectionTimed => 'По времени';

  @override
  String get plannerSectionUntimed => 'В течение дня';

  @override
  String get plannerSetTime => 'Время';

  @override
  String get plannerClearSlot => 'Убрать время';

  @override
  String get plannerOverlap => 'Пересекается с другой задачей';

  @override
  String get taskDurationLabel => 'Длительность';

  @override
  String plannerDayPlan(String day) {
    return 'План: $day';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String durationHours(int hours) {
    return '$hours ч';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String plannerTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count задачи',
      many: '$count задач',
      few: '$count задачи',
      one: '$count задача',
      zero: 'Нет задач',
    );
    return '$_temp0';
  }

  @override
  String get journalSearchHint => 'Поиск по дневнику';

  @override
  String get journalSearchClear => 'Очистить поиск';

  @override
  String get journalCalendarTooltip => 'Календарь';

  @override
  String get journalNewAction => 'Новая запись';

  @override
  String get journalNewFree => 'Свободная запись';

  @override
  String get journalNewFreeHint => 'Пишите всё, что на уме';

  @override
  String get journalNewStructured => 'Итоги дня';

  @override
  String get journalNewStructuredHint => 'Семь коротких вопросов о вашем дне';

  @override
  String get journalEmptyTitle => 'Записей пока нет';

  @override
  String get journalEmptyMessage =>
      'Напишите свободную запись или ответьте на несколько вопросов о дне.';

  @override
  String get journalNoResultsTitle => 'Ничего не найдено';

  @override
  String get journalNoResultsMessage => 'Попробуйте другие слова.';

  @override
  String get journalLoadError => 'Не удалось загрузить дневник.';

  @override
  String get journalEntryDeleted => 'Запись удалена';

  @override
  String get journalRestoreBlocked =>
      'Нельзя вернуть: на этот день уже есть итоги дня.';

  @override
  String get journalEditorNewFree => 'Новая запись';

  @override
  String get journalEditorNewStructured => 'Итоги дня';

  @override
  String get journalEditorEdit => 'Запись';

  @override
  String get journalTitleHint => 'Заголовок (необязательно)';

  @override
  String get journalBodyHint => 'О чём думаете?';

  @override
  String get journalDateLabel => 'Дата';

  @override
  String get journalTimeLabel => 'Время';

  @override
  String get journalDeleteTooltip => 'Удалить запись';

  @override
  String get journalStructuredExists =>
      'На этот день уже есть итоги дня. Выберите другую дату.';

  @override
  String get journalNotFound => 'Запись не найдена';

  @override
  String get journalNotFoundMessage => 'Возможно, она была удалена.';

  @override
  String get journalStructuredIntro =>
      'Отвечайте на что хотите. Любой вопрос можно пропустить.';

  @override
  String get journalQFeel => 'Как я себя чувствую?';

  @override
  String get journalQEnergy => 'Какой у меня уровень энергии?';

  @override
  String get journalQPlanToday => 'Что хочу сделать сегодня?';

  @override
  String get journalQNews => 'Что нового произошло?';

  @override
  String get journalQWentWell => 'Что получилось хорошо?';

  @override
  String get journalQProud => 'Чем горжусь?';

  @override
  String get journalQImprove => 'Что хочу улучшить?';

  @override
  String get journalScaleFeelLow => 'Плохо';

  @override
  String get journalScaleFeelHigh => 'Отлично';

  @override
  String get journalScaleEnergyLow => 'Нет сил';

  @override
  String get journalScaleEnergyHigh => 'Полно сил';

  @override
  String get journalScaleNoteHint => 'Заметка (необязательно)';

  @override
  String get journalAnswerHint => 'Можно пропустить';

  @override
  String journalMoodShort(int value) {
    return 'Настроение $value/5';
  }

  @override
  String journalEnergyShort(int value) {
    return 'Энергия $value/5';
  }

  @override
  String get journalCalendarTitle => 'Календарь дневника';

  @override
  String get journalCalendarToday => 'Сегодня';

  @override
  String get journalMonthPrev => 'Предыдущий месяц';

  @override
  String get journalMonthNext => 'Следующий месяц';

  @override
  String get journalCalendarNoEntries => 'В этот день записей нет';

  @override
  String get journalCalendarAdd => 'Добавить запись на этот день';

  @override
  String get letterNoticeTitle => 'Письмо себе';

  @override
  String get letterNoticeBody => 'Ваше письмо готово: можно прочитать.';

  @override
  String get menuLetters => 'Письмо себе';

  @override
  String get lettersEmptyTitle => 'Писем пока нет';

  @override
  String get lettersEmptyMessage =>
      'Напишите себе в будущее. Письмо останется закрытым до выбранного времени.';

  @override
  String get lettersWrite => 'Написать письмо';

  @override
  String get lettersSectionSealed => 'Ждут открытия';

  @override
  String get lettersSectionReady => 'Можно прочитать';

  @override
  String get lettersSectionRead => 'Прочитанные';

  @override
  String get lettersLoadError => 'Не удалось загрузить письма.';

  @override
  String letterOpensAt(String when) {
    return 'Откроется $when';
  }

  @override
  String get letterReadyHint => 'Нажмите, чтобы прочитать';

  @override
  String get letterWasRead => 'Прочитано';

  @override
  String get letterUntitled => 'Письмо без названия';

  @override
  String get letterComposeTitle => 'Новое письмо';

  @override
  String get letterBodyHint => 'Дорогой я...';

  @override
  String get letterOpenLabel => 'Откроется';

  @override
  String get letterPresetWeek => 'Через неделю';

  @override
  String get letterPresetMonth => 'Через месяц';

  @override
  String get letterPresetThreeMonths => 'Через 3 месяца';

  @override
  String get letterPresetYear => 'Через год';

  @override
  String get letterTimeInPast => 'Выберите время в будущем.';

  @override
  String get letterSeal => 'Запечатать письмо';

  @override
  String get letterSealTitle => 'Запечатать письмо?';

  @override
  String letterSealBody(String when) {
    return 'Прочитать его до $when будет нельзя. Удалить досрочно можно.';
  }

  @override
  String get letterSealDisclaimer =>
      'Это мягкая блокировка: письмо хранится на телефоне без шифрования, а время берётся с часов устройства.';

  @override
  String letterSealed(String when) {
    return 'Письмо запечатано. Откроется $when.';
  }

  @override
  String get letterLockedTitle => 'Письмо ещё закрыто';

  @override
  String letterLockedBody(String when) {
    return 'Оно откроется $when. До тех пор текст скрыт.';
  }

  @override
  String letterWritten(String when) {
    return 'Написано $when';
  }

  @override
  String get letterDeleteTitle => 'Удалить письмо?';

  @override
  String get letterDeleteBodySealed =>
      'Вы так и не узнаете, что в нём было. Это нельзя отменить.';

  @override
  String get letterDeleteBodyOpened => 'Письмо будет удалено навсегда.';

  @override
  String get letterDeleteTooltip => 'Удалить письмо';

  @override
  String get letterDeleted => 'Письмо удалено';

  @override
  String get letterNotFound => 'Письмо не найдено';

  @override
  String get goalsTabGoals => 'Цели';

  @override
  String get goalsTabAchievements => 'Достижения';

  @override
  String get goalNewAction => 'Новая цель';

  @override
  String get achievementNewAction => 'Новое достижение';

  @override
  String get goalsEmptyTitle => 'Целей пока нет';

  @override
  String get goalsEmptyMessage => 'Добавьте цель и разбейте её на этапы.';

  @override
  String get goalsEmptyFilteredTitle => 'Здесь целей нет';

  @override
  String get goalsEmptyFilteredMessage => 'Попробуйте другой статус.';

  @override
  String get goalsLoadError => 'Не удалось загрузить цели.';

  @override
  String get goalFilterAll => 'Все';

  @override
  String get goalStatusActive => 'Активна';

  @override
  String get goalStatusAchieved => 'Достигнута';

  @override
  String get goalStatusPaused => 'На паузе';

  @override
  String get goalStatusCancelled => 'Отменена';

  @override
  String get goalHorizonShort => 'Краткосрочная';

  @override
  String get goalHorizonMid => 'Среднесрочная';

  @override
  String get goalHorizonLong => 'Долгосрочная';

  @override
  String get goalSectionShort => 'Краткосрочные цели';

  @override
  String get goalSectionMid => 'Среднесрочные цели';

  @override
  String get goalSectionLong => 'Долгосрочные цели';

  @override
  String goalStepsProgress(int done, int total) {
    return 'Этапы: $done/$total';
  }

  @override
  String goalDeadlineDue(String date) {
    return 'Срок: $date';
  }

  @override
  String get goalOverdue => 'Просрочена';

  @override
  String get goalEditorNew => 'Новая цель';

  @override
  String get goalEditorEdit => 'Цель';

  @override
  String get goalTitleHint => 'Чего вы хотите достичь?';

  @override
  String get goalDescriptionHint => 'Описание (необязательно)';

  @override
  String get goalHorizonLabel => 'Горизонт';

  @override
  String get goalDeadlineLabel => 'Срок';

  @override
  String get goalNoDeadline => 'Без срока';

  @override
  String get goalClearDeadline => 'Убрать срок';

  @override
  String get goalStatusLabel => 'Статус';

  @override
  String get goalMilestonesTitle => 'Этапы';

  @override
  String get goalMilestoneAddHint => 'Добавить этап';

  @override
  String get goalMilestoneAdd => 'Добавить этап';

  @override
  String get goalMilestoneDelete => 'Удалить этап';

  @override
  String get goalProgressLabel => 'Прогресс';

  @override
  String get goalProgressManualHint => 'Этапов нет: задайте прогресс вручную.';

  @override
  String get goalProgressBySteps => 'Прогресс — доля выполненных этапов.';

  @override
  String get goalLinkedTasksTitle => 'Связанные задачи';

  @override
  String get goalLinkedTasksNote =>
      'Они показаны здесь, но на прогресс не влияют.';

  @override
  String get goalLinkTasks => 'Привязать задачи';

  @override
  String get goalLinkTasksEmpty => 'Нет открытых задач для привязки.';

  @override
  String get goalLinkTasksDone => 'Готово';

  @override
  String get goalUnlinkTask => 'Отвязать задачу';

  @override
  String get goalDeleted => 'Цель удалена';

  @override
  String get goalDeleteTooltip => 'Удалить цель';

  @override
  String get goalNotFound => 'Цель не найдена';

  @override
  String get goalNotFoundMessage => 'Возможно, она была удалена.';

  @override
  String get goalAchievedOffer => 'Цель достигнута! Добавить в достижения?';

  @override
  String get goalAddAchievement => 'Добавить';

  @override
  String get achievementAdded => 'Добавлено в достижения';

  @override
  String get achievementsFeedTitle => 'Что я уже сделал';

  @override
  String get achievementsEmptyTitle => 'Пока пусто';

  @override
  String get achievementsEmptyMessage =>
      'Добавьте достижение или выполните этап цели, и оно появится здесь.';

  @override
  String achievementMilestoneLine(String step) {
    return 'Этап выполнен: $step';
  }

  @override
  String get achievementEditorNew => 'Новое достижение';

  @override
  String get achievementEditorEdit => 'Достижение';

  @override
  String get achievementTitleHint => 'Что вы достигли?';

  @override
  String get achievementDescriptionHint => 'Описание (необязательно)';

  @override
  String get achievementNoteHint => 'Заметка для себя (необязательно)';

  @override
  String get achievementDateLabel => 'Дата';

  @override
  String get achievementDeleted => 'Достижение удалено';

  @override
  String get achievementDeleteTooltip => 'Удалить достижение';

  @override
  String get achievementNotFound => 'Достижение не найдено';

  @override
  String get achievementNotFoundMessage => 'Возможно, оно было удалено.';

  @override
  String get menuTrash => 'Корзина';

  @override
  String get trashLoadError => 'Не удалось загрузить корзину.';

  @override
  String get trashEmptyTitle => 'Корзина пуста';

  @override
  String trashEmptyMessage(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Удалённое хранится здесь $days дня, потом стирается.',
      many: 'Удалённое хранится здесь $days дней, потом стирается.',
      few: 'Удалённое хранится здесь $days дня, потом стирается.',
      one: 'Удалённое хранится здесь $days день, потом стирается.',
    );
    return '$_temp0';
  }

  @override
  String trashHint(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Записи стираются сами через $days дня после удаления.',
      many: 'Записи стираются сами через $days дней после удаления.',
      few: 'Записи стираются сами через $days дня после удаления.',
      one: 'Записи стираются сами через $days день после удаления.',
    );
    return '$_temp0';
  }

  @override
  String trashDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'осталось $days дня',
      many: 'осталось $days дней',
      few: 'осталось $days дня',
      one: 'остался $days день',
      zero: 'скоро сотрётся',
    );
    return '$_temp0';
  }

  @override
  String get trashUntitled => 'Без названия';

  @override
  String get trashKindNote => 'Заметка';

  @override
  String get trashKindTask => 'Задача';

  @override
  String get trashKindJournal => 'Запись дневника';

  @override
  String get trashKindGoal => 'Цель';

  @override
  String get trashKindAchievement => 'Достижение';

  @override
  String get trashRestore => 'Восстановить';

  @override
  String get trashDeleteForever => 'Удалить навсегда';

  @override
  String get trashEmptyAction => 'Очистить корзину';

  @override
  String get trashRestored => 'Восстановлено';

  @override
  String get trashNotFound => 'Этой записи уже нет.';

  @override
  String get trashDayTaken =>
      'На этот день уже есть структурированная запись. Сначала удалите или измените её.';

  @override
  String get trashParentDeleted => 'Сначала восстановите основную задачу.';

  @override
  String get trashDeletedForever => 'Удалено навсегда';

  @override
  String get trashEmptied => 'Корзина очищена';

  @override
  String get trashActionFailed => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get trashDeleteConfirmTitle => 'Удалить навсегда?';

  @override
  String get trashDeleteConfirmBody => 'Это нельзя отменить.';

  @override
  String get trashEmptyConfirmTitle => 'Очистить корзину?';

  @override
  String get trashEmptyConfirmBody =>
      'Всё, что лежит в корзине, будет стёрто навсегда. Это нельзя отменить.';

  @override
  String get analyticsLoadError => 'Не удалось загрузить аналитику.';

  @override
  String get analyticsEmptyTitle => 'Выберите, что хотите отслеживать';

  @override
  String get analyticsEmptyMessage =>
      'Выберите показатели, которые важны вам. Их можно менять в любой момент.';

  @override
  String get analyticsChooseTrackers => 'Выбрать показатели';

  @override
  String get analyticsWeeklyReview => 'Недельный обзор';

  @override
  String get analyticsManage => 'Показатели';

  @override
  String get trackersHint =>
      'Включите то, что хотите отслеживать. При выключении история сохраняется.';

  @override
  String get trackerNewAction => 'Новый показатель';

  @override
  String get trackerNewTitle => 'Новый показатель';

  @override
  String get trackerEditTitle => 'Изменить показатель';

  @override
  String get trackerNameLabel => 'Название';

  @override
  String get trackerNameRequired => 'Введите название.';

  @override
  String get trackerRangeInvalid => 'Минимум не должен быть больше максимума.';

  @override
  String get trackerScaleInvalid =>
      'Для шкалы нужны целые границы, от 2 до 10 делений, например 1 и 5.';

  @override
  String get trackerTypeNumber => 'Число';

  @override
  String get trackerTypeScale => 'Шкала';

  @override
  String get trackerTypeDuration => 'Длительность';

  @override
  String get trackerTypeBoolean => 'Да / нет';

  @override
  String trackerTypeFixed(String type) {
    return 'Тип: $type';
  }

  @override
  String get trackerUnitLabel => 'Единица (необязательно)';

  @override
  String get trackerMinLabel => 'Минимум';

  @override
  String get trackerMaxLabel => 'Максимум';

  @override
  String get trackerDeleteAction => 'Удалить показатель';

  @override
  String get trackerDeleteTitle => 'Удалить показатель?';

  @override
  String get trackerDeleteBody =>
      'Показатель и вся его история будут удалены. Это нельзя отменить.';

  @override
  String get trackerNotFound => 'Показатель не найден';

  @override
  String get trackerNotFoundMessage => 'Возможно, он был удалён.';

  @override
  String get trackerNameSleep => 'Сон';

  @override
  String get trackerNameMood => 'Настроение';

  @override
  String get trackerNameEnergy => 'Энергия';

  @override
  String get trackerNameWater => 'Вода';

  @override
  String get trackerNameActivity => 'Физическая активность';

  @override
  String get trackerNameSocialMedia => 'Время в соцсетях';

  @override
  String get trackerNameStudy => 'Учёба';

  @override
  String get unitHours => 'ч';

  @override
  String get unitGlasses => 'стак.';

  @override
  String get unitHoursShort => 'Часы';

  @override
  String get unitMinutesShort => 'Минуты';

  @override
  String get answerYes => 'Да';

  @override
  String get answerNo => 'Нет';

  @override
  String valueRange(String min, String max) {
    return 'От $min до $max';
  }

  @override
  String get analyticsValueInvalid => 'Введите допустимое значение.';

  @override
  String get analyticsSaveFailed => 'Не удалось сохранить. Попробуйте ещё раз.';

  @override
  String get analyticsDeleteEntry => 'Удалить запись';

  @override
  String get analyticsAddEntry => 'Добавить значение';

  @override
  String get analyticsEditEntry => 'Изменить значение';

  @override
  String get analyticsNoEntryToday => 'Сегодня не записано';

  @override
  String analyticsWeekAverage(String value) {
    return 'В среднем за 7 дней: $value';
  }

  @override
  String analyticsYesDays(int yes, int total) {
    return '«Да» в $yes из $total записанных дней';
  }

  @override
  String analyticsChartSemantics(String name) {
    return 'График: $name';
  }

  @override
  String analyticsSuggestion(String name, String value) {
    return 'Из дневника: $name — $value. Добавить?';
  }

  @override
  String get analyticsSuggestionConfirm => 'Добавить';

  @override
  String get periodWeek => 'Неделя';

  @override
  String get periodMonth => 'Месяц';

  @override
  String get periodPrevious => 'Предыдущий период';

  @override
  String get periodNext => 'Следующий период';

  @override
  String get analyticsHistory => 'История';

  @override
  String get analyticsAddOtherDay => 'За другой день';

  @override
  String get analyticsNoEntriesInPeriod => 'За этот период записей нет.';

  @override
  String get analyticsCompareNone =>
      'Для сравнения с прошлым периодом не хватает данных.';

  @override
  String get analyticsCompareSame => 'Примерно так же, как в прошлом периоде.';

  @override
  String analyticsCompareMore(String delta) {
    return 'Среднее на $delta больше, чем в прошлом периоде.';
  }

  @override
  String analyticsCompareLess(String delta) {
    return 'Среднее на $delta меньше, чем в прошлом периоде.';
  }

  @override
  String analyticsCompareYesMore(int n) {
    return 'Дней с «да» на $n больше, чем в прошлом периоде.';
  }

  @override
  String analyticsCompareYesLess(int n) {
    return 'Дней с «да» на $n меньше, чем в прошлом периоде.';
  }

  @override
  String get analyticsStatAverage => 'Среднее';

  @override
  String get analyticsStatMin => 'Минимум';

  @override
  String get analyticsStatMax => 'Максимум';

  @override
  String get analyticsStatEntries => 'Дней с записью';

  @override
  String get analyticsStatYesDays => 'Дней с «да»';

  @override
  String get reviewEmptyTitle => 'Пока ничего нет';

  @override
  String get reviewEmptyMessage =>
      'Здесь появятся записи за эту неделю, когда вы начнёте ими пользоваться.';

  @override
  String get reviewTrackersTitle => 'Показатели';

  @override
  String reviewTrackerAverage(String name, String value) {
    return '$name: в среднем $value';
  }

  @override
  String reviewTrackerDays(String name, int yes, int total) {
    return '$name: $yes из $total дн.';
  }

  @override
  String reviewTrackerNoData(String name) {
    return '$name: нет записей';
  }

  @override
  String reviewTasksTitle(int count) {
    return 'Выполнено задач: $count';
  }

  @override
  String reviewMilestonesTitle(int count) {
    return 'Выполнено этапов целей: $count';
  }

  @override
  String reviewMilestoneLine(String step, String goal) {
    return '$step — $goal';
  }

  @override
  String get reviewAchievementsTitle => 'Достижения';

  @override
  String get reviewProudTitle => 'Чем я горжусь';

  @override
  String get reviewImproveTitle => 'Что хочу улучшить';

  @override
  String reviewAndMore(int n) {
    return 'и ещё $n';
  }

  @override
  String get homeLoadError => 'Не удалось загрузить главный экран.';

  @override
  String get homeActionFailed => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get homeGreetingMorning => 'Доброе утро';

  @override
  String get homeGreetingAfternoon => 'Добрый день';

  @override
  String get homeGreetingEvening => 'Добрый вечер';

  @override
  String get homeGreetingNight => 'Доброй ночи';

  @override
  String homeGreetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get homeOnboardingTitle => 'С чего начнём?';

  @override
  String get homeOnboardingMessage =>
      'Выберите один небольшой шаг. Всё хранится только на вашем устройстве.';

  @override
  String get homeOnboardTask => 'Добавить задачу';

  @override
  String get homeOnboardTaskHint => 'Что-то, что вы собираетесь сделать';

  @override
  String get homeOnboardJournal => 'Записать в дневник';

  @override
  String get homeOnboardJournalHint => 'Пару слов о вашем дне';

  @override
  String get homeOnboardGoal => 'Поставить цель';

  @override
  String get homeOnboardGoalHint => 'Чего вы хотите достичь';

  @override
  String get homeTodayTitle => 'Сегодня';

  @override
  String homeTodayCount(int done, int total) {
    return '$done из $total';
  }

  @override
  String homeTodayMore(int n) {
    return 'ещё $n';
  }

  @override
  String get homeTodayEmpty => 'На сегодня ничего не запланировано.';

  @override
  String get homeTodayAllDone => 'Всё, что было на сегодня, сделано.';

  @override
  String get homeAddTask => 'Добавить задачу';

  @override
  String get homeTaskDone => 'Отметить выполненной';

  @override
  String get homeNextReminder => 'Ближайшее напоминание';

  @override
  String get homeQuickJournal => 'Запись в дневник';

  @override
  String get homeQuickNote => 'Заметка';

  @override
  String get homeQuickTask => 'Задача';

  @override
  String get homeQuickTracker => 'Показатель';

  @override
  String get homeStateTitle => 'Как вы сегодня?';

  @override
  String get homeMood => 'Настроение';

  @override
  String get homeEnergy => 'Энергия';

  @override
  String get homeGoalsTitle => 'Мои цели';

  @override
  String homeGoalPercent(int progress) {
    return '$progress%';
  }

  @override
  String get homeAchievementTitle => 'Недавнее достижение';

  @override
  String get settingsNameSection => 'Ваше имя';

  @override
  String get settingsNameHint => 'Необязательно';

  @override
  String get settingsNameHelp =>
      'Показывается в приветствии на главном экране.';

  @override
  String get settingsDataSection => 'Данные и приватность';

  @override
  String get dataExportTitle => 'Сохранить резервную копию';

  @override
  String get dataExportSubtitle =>
      'Файл можно отправить туда, куда вы выберете';

  @override
  String get dataRestoreTitle => 'Восстановить из копии';

  @override
  String get dataRestoreSubtitle => 'Заменит все данные на этом устройстве';

  @override
  String get dataDeleteTitle => 'Удалить все данные';

  @override
  String get dataDeleteSubtitle =>
      'Заметки, задачи, дневник, цели и всё остальное';

  @override
  String get dataExportWarnTitle => 'Берегите файл копии';

  @override
  String get dataExportWarnBody =>
      'В файле всё, что вы записали, включая дневник и письма себе, обычным текстом. Он не зашифрован: любой, у кого окажется файл, сможет его прочитать. Отправляйте его только туда, где ему доверяете.';

  @override
  String get dataContinue => 'Продолжить';

  @override
  String get dataCancel => 'Отмена';

  @override
  String get dataExportFailed => 'Не удалось создать копию.';

  @override
  String get dataRestoreConfirmTitle => 'Заменить текущие данные?';

  @override
  String dataRestoreConfirmBody(
    String date,
    int notes,
    int tasks,
    int journal,
    int letters,
    int goals,
  ) {
    return 'Копия от $date: заметок $notes, задач $tasks, записей дневника $journal, писем $letters, целей $goals. Всё, что сейчас на этом устройстве, будет заменено. Запечатанные письма останутся закрытыми до своего времени.';
  }

  @override
  String get dataRestoreReplace => 'Заменить';

  @override
  String get dataRestored => 'Данные восстановлены.';

  @override
  String get dataRestoreFailed =>
      'Не удалось восстановить. Ваши текущие данные не изменились.';

  @override
  String get dataProblemNotJson => 'Этот файл не похож на резервную копию.';

  @override
  String get dataProblemNotBackup => 'Это не резервная копия StudyTrack.';

  @override
  String get dataProblemUnsupported => 'У этой копии неизвестный формат.';

  @override
  String get dataProblemNewer =>
      'Копия сделана более новой версией приложения. Сначала обновите приложение.';

  @override
  String get dataProblemInvalid => 'Файл копии повреждён.';

  @override
  String get dataDeleteConfirm1Title => 'Удалить все данные?';

  @override
  String get dataDeleteConfirm1Body =>
      'Будут стёрты заметки, задачи, напоминания, дневник, письма, цели, достижения, показатели и корзина. Язык, тема и имя останутся.';

  @override
  String get dataDeleteConfirm2Title => 'Это нельзя отменить';

  @override
  String get dataDeleteConfirm2Body =>
      'Если резервной копии нет, данные пропадут навсегда. Удалить всё?';

  @override
  String get dataDeleteKeep => 'Оставить';

  @override
  String get dataDeleteAll => 'Удалить всё';

  @override
  String get dataDeleted => 'Все данные удалены.';

  @override
  String get notificationChannelName => 'Напоминания';

  @override
  String get notificationChannelDescription =>
      'Задачи, напоминания и письма себе';

  @override
  String get remindersWebNoteTitle => 'Напоминания работают внутри приложения';

  @override
  String get remindersWebNoteBody =>
      'В этой версии нельзя показывать всплывающие уведомления, когда приложение закрыто. Откройте приложение, чтобы увидеть, что нужно сделать.';

  @override
  String get remindersWinNoteTitle =>
      'Напоминания приходят, пока программа запущена';

  @override
  String get remindersWinNoteBody =>
      'Крестик в углу окна не выключает программу, а прячет её в значок у часов, и напоминания продолжают приходить. Чтобы закрыть совсем, нажмите на значок правой кнопкой и выберите «Выход».';

  @override
  String get trayTooltip => 'StudyTrack';

  @override
  String get trayOpen => 'Открыть StudyTrack';

  @override
  String get trayAutostart => 'Запускать вместе с Windows';

  @override
  String get trayQuit => 'Выход';
}
