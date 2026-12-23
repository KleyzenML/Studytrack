import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// Application name
  ///
  /// In en, this message translates to:
  /// **'StudyTrack'**
  String get appTitle;

  /// Application slogan
  ///
  /// In en, this message translates to:
  /// **'Order in your mind. Order in your life.'**
  String get appSlogan;

  /// Bottom navigation label, keep it short
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navJournal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get navJournal;

  /// No description provided for @navNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get navNotes;

  /// No description provided for @navTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get navTasks;

  /// No description provided for @navGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get navGoals;

  /// No description provided for @menuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menuTooltip;

  /// No description provided for @menuAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get menuAnalytics;

  /// No description provided for @menuSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get menuSettings;

  /// Temporary text on screens that are not built yet
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get placeholderTitle;

  /// No description provided for @placeholderHome.
  ///
  /// In en, this message translates to:
  /// **'Your day at a glance will appear here.'**
  String get placeholderHome;

  /// No description provided for @placeholderJournal.
  ///
  /// In en, this message translates to:
  /// **'Your journal entries will appear here.'**
  String get placeholderJournal;

  /// No description provided for @placeholderTasks.
  ///
  /// In en, this message translates to:
  /// **'Your tasks, reminders and plans will appear here.'**
  String get placeholderTasks;

  /// No description provided for @placeholderGoals.
  ///
  /// In en, this message translates to:
  /// **'Your goals and achievements will appear here.'**
  String get placeholderGoals;

  /// No description provided for @placeholderAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Your personal analytics will appear here. You choose what to track.'**
  String get placeholderAnalytics;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageSection;

  /// No description provided for @settingsThemeSection.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeSection;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @languageRussian.
  ///
  /// In en, this message translates to:
  /// **'Русский'**
  String get languageRussian;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @actionUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get genericError;

  /// No description provided for @notesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes'**
  String get notesSearchHint;

  /// No description provided for @notesSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get notesSearchClear;

  /// No description provided for @notesFilterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Filters and sorting'**
  String get notesFilterTooltip;

  /// No description provided for @notesFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get notesFilterTitle;

  /// No description provided for @notesSortSection.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get notesSortSection;

  /// No description provided for @notesSortUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last edited'**
  String get notesSortUpdated;

  /// No description provided for @notesSortCreated.
  ///
  /// In en, this message translates to:
  /// **'Date created'**
  String get notesSortCreated;

  /// No description provided for @notesCategorySection.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get notesCategorySection;

  /// No description provided for @notesTagSection.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get notesTagSection;

  /// No description provided for @notesFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get notesFilterAll;

  /// No description provided for @notesClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get notesClearFilters;

  /// No description provided for @notesManageCategories.
  ///
  /// In en, this message translates to:
  /// **'Manage categories'**
  String get notesManageCategories;

  /// No description provided for @notesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get notesEmptyTitle;

  /// No description provided for @notesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Capture a thought in a couple of taps.'**
  String get notesEmptyMessage;

  /// No description provided for @notesNewAction.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get notesNewAction;

  /// No description provided for @notesNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get notesNoResultsTitle;

  /// No description provided for @notesNoResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'Try another word or clear the filters.'**
  String get notesNoResultsMessage;

  /// No description provided for @notesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your notes.'**
  String get notesLoadError;

  /// No description provided for @noteUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get noteUntitled;

  /// No description provided for @notePin.
  ///
  /// In en, this message translates to:
  /// **'Pin note'**
  String get notePin;

  /// No description provided for @noteUnpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin note'**
  String get noteUnpin;

  /// No description provided for @noteDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get noteDelete;

  /// No description provided for @noteDeleted.
  ///
  /// In en, this message translates to:
  /// **'Note deleted'**
  String get noteDeleted;

  /// No description provided for @noteTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get noteTitleHint;

  /// No description provided for @noteContentHint.
  ///
  /// In en, this message translates to:
  /// **'Start writing…'**
  String get noteContentHint;

  /// No description provided for @noteCategoryNone.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get noteCategoryNone;

  /// No description provided for @noteTagHint.
  ///
  /// In en, this message translates to:
  /// **'Add a tag'**
  String get noteTagHint;

  /// No description provided for @noteNotFound.
  ///
  /// In en, this message translates to:
  /// **'This note is not available'**
  String get noteNotFound;

  /// No description provided for @noteNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted.'**
  String get noteNotFoundMessage;

  /// No description provided for @noteSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the note'**
  String get noteSaveError;

  /// No description provided for @categorySheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categorySheetTitle;

  /// No description provided for @categoryNewHint.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get categoryNewHint;

  /// No description provided for @categoryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get categoryAdd;

  /// No description provided for @categoryRename.
  ///
  /// In en, this message translates to:
  /// **'Rename category'**
  String get categoryRename;

  /// No description provided for @categoryDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete category'**
  String get categoryDeleteTooltip;

  /// No description provided for @categoryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete category?'**
  String get categoryDeleteTitle;

  /// Confirmation text when deleting a note category
  ///
  /// In en, this message translates to:
  /// **'“{name}” will be removed. Your notes stay, they just lose this category.'**
  String categoryDeleteBody(String name);

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// No description provided for @categoryNone.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get categoryNone;

  /// No description provided for @tasksTabActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get tasksTabActive;

  /// No description provided for @tasksTabDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tasksTabDone;

  /// No description provided for @tasksTabCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get tasksTabCancelled;

  /// No description provided for @tasksSectionOverdue.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get tasksSectionOverdue;

  /// No description provided for @tasksSectionToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tasksSectionToday;

  /// No description provided for @tasksSectionUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get tasksSectionUpcoming;

  /// No description provided for @tasksSectionNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get tasksSectionNoDate;

  /// No description provided for @tasksSectionDoneToday.
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get tasksSectionDoneToday;

  /// No description provided for @tasksMoveToToday.
  ///
  /// In en, this message translates to:
  /// **'Move to today'**
  String get tasksMoveToToday;

  /// No description provided for @tasksAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tasksAllCategories;

  /// No description provided for @tasksManageCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get tasksManageCategories;

  /// No description provided for @tasksNewAction.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get tasksNewAction;

  /// No description provided for @tasksLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your tasks.'**
  String get tasksLoadError;

  /// No description provided for @tasksEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get tasksEmptyTitle;

  /// No description provided for @tasksEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Write down what you want to get done.'**
  String get tasksEmptyMessage;

  /// No description provided for @tasksNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this category'**
  String get tasksNoResultsTitle;

  /// No description provided for @tasksNoResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose another category or show all tasks.'**
  String get tasksNoResultsMessage;

  /// No description provided for @tasksShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get tasksShowAll;

  /// No description provided for @tasksDoneEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing completed yet'**
  String get tasksDoneEmptyTitle;

  /// No description provided for @tasksDoneEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Completed tasks will be kept here.'**
  String get tasksDoneEmptyMessage;

  /// No description provided for @tasksCancelledEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No cancelled tasks'**
  String get tasksCancelledEmptyTitle;

  /// No description provided for @tasksCancelledEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Tasks you decide not to do will appear here.'**
  String get tasksCancelledEmptyMessage;

  /// No description provided for @taskDoneTooltip.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get taskDoneTooltip;

  /// No description provided for @taskReopenTooltip.
  ///
  /// In en, this message translates to:
  /// **'Return to active'**
  String get taskReopenTooltip;

  /// No description provided for @taskCompleted.
  ///
  /// In en, this message translates to:
  /// **'Task completed'**
  String get taskCompleted;

  /// No description provided for @taskDeleted.
  ///
  /// In en, this message translates to:
  /// **'Task deleted'**
  String get taskDeleted;

  /// No description provided for @taskRepeatsSemantics.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get taskRepeatsSemantics;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dueToday;

  /// No description provided for @dueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dueTomorrow;

  /// No description provided for @dueYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dueYesterday;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @priorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @weekdayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekdayMon;

  /// No description provided for @weekdayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekdayTue;

  /// No description provided for @weekdayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdayWed;

  /// No description provided for @weekdayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekdayThu;

  /// No description provided for @weekdayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdayFri;

  /// No description provided for @weekdaySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekdaySat;

  /// No description provided for @weekdaySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get weekdaySun;

  /// No description provided for @repeatNone.
  ///
  /// In en, this message translates to:
  /// **'Does not repeat'**
  String get repeatNone;

  /// No description provided for @repeatDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get repeatDaily;

  /// No description provided for @repeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get repeatWeekly;

  /// No description provided for @repeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get repeatMonthly;

  /// No description provided for @repeatWeekdays.
  ///
  /// In en, this message translates to:
  /// **'On selected days'**
  String get repeatWeekdays;

  /// No description provided for @repeatExplanation.
  ///
  /// In en, this message translates to:
  /// **'The next task appears when you complete this one.'**
  String get repeatExplanation;

  /// No description provided for @taskEditorNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get taskEditorNewTitle;

  /// No description provided for @taskEditorEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get taskEditorEditTitle;

  /// No description provided for @taskMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get taskMoreActions;

  /// No description provided for @taskTitleHint.
  ///
  /// In en, this message translates to:
  /// **'What needs to be done?'**
  String get taskTitleHint;

  /// No description provided for @taskDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get taskDescriptionHint;

  /// No description provided for @taskDueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get taskDueDateLabel;

  /// No description provided for @taskTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get taskTimeLabel;

  /// No description provided for @taskNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get taskNotSet;

  /// No description provided for @taskClearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get taskClearDate;

  /// No description provided for @taskClearTime.
  ///
  /// In en, this message translates to:
  /// **'Clear time'**
  String get taskClearTime;

  /// No description provided for @taskRepeatLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get taskRepeatLabel;

  /// No description provided for @taskCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get taskCategoryLabel;

  /// No description provided for @taskPriorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get taskPriorityLabel;

  /// No description provided for @taskSubtasksLabel.
  ///
  /// In en, this message translates to:
  /// **'Subtasks'**
  String get taskSubtasksLabel;

  /// No description provided for @taskSubtaskHint.
  ///
  /// In en, this message translates to:
  /// **'Subtask'**
  String get taskSubtaskHint;

  /// No description provided for @taskAddSubtask.
  ///
  /// In en, this message translates to:
  /// **'Add subtask'**
  String get taskAddSubtask;

  /// No description provided for @taskRemoveSubtask.
  ///
  /// In en, this message translates to:
  /// **'Remove subtask'**
  String get taskRemoveSubtask;

  /// No description provided for @taskActionCancelTask.
  ///
  /// In en, this message translates to:
  /// **'Cancel task'**
  String get taskActionCancelTask;

  /// No description provided for @taskActionReopen.
  ///
  /// In en, this message translates to:
  /// **'Return to active'**
  String get taskActionReopen;

  /// No description provided for @taskActionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete task'**
  String get taskActionDelete;

  /// No description provided for @taskSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the task'**
  String get taskSaveError;

  /// No description provided for @taskNotFound.
  ///
  /// In en, this message translates to:
  /// **'This task is not available'**
  String get taskNotFound;

  /// No description provided for @taskNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted.'**
  String get taskNotFoundMessage;

  /// No description provided for @taskDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get taskDiscardTitle;

  /// No description provided for @taskDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'Your changes have not been saved.'**
  String get taskDiscardBody;

  /// No description provided for @taskKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get taskKeepEditing;

  /// No description provided for @taskDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get taskDiscard;

  /// No description provided for @taskProblemNoTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a title first'**
  String get taskProblemNoTitle;

  /// No description provided for @taskProblemTimeWithoutDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date for the time'**
  String get taskProblemTimeWithoutDate;

  /// No description provided for @taskProblemRepeatWithoutDate.
  ///
  /// In en, this message translates to:
  /// **'A repeating task needs a date'**
  String get taskProblemRepeatWithoutDate;

  /// No description provided for @taskProblemRepeatWithoutDays.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one day of the week'**
  String get taskProblemRepeatWithoutDays;

  /// No description provided for @taskCompletedNext.
  ///
  /// In en, this message translates to:
  /// **'Done. Next: {date}'**
  String taskCompletedNext(String date);

  /// No description provided for @taskSubtasksProgress.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total}'**
  String taskSubtasksProgress(int done, int total);

  /// No description provided for @taskCategoryDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'“{name}” will be removed. Your tasks stay, they just lose this category.'**
  String taskCategoryDeleteBody(String name);

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersTitle;

  /// No description provided for @remindersNewAction.
  ///
  /// In en, this message translates to:
  /// **'New reminder'**
  String get remindersNewAction;

  /// No description provided for @remindersLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load reminders.'**
  String get remindersLoadError;

  /// No description provided for @remindersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No reminders yet'**
  String get remindersEmptyTitle;

  /// No description provided for @remindersEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a reminder, or set one inside a task.'**
  String get remindersEmptyMessage;

  /// No description provided for @remindersSectionUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get remindersSectionUpcoming;

  /// No description provided for @remindersSectionOff.
  ///
  /// In en, this message translates to:
  /// **'Off or finished'**
  String get remindersSectionOff;

  /// No description provided for @remindersPermNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get remindersPermNotifTitle;

  /// No description provided for @remindersPermNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Without permission, reminders will not appear.'**
  String get remindersPermNotifBody;

  /// No description provided for @remindersPermNotifAction.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get remindersPermNotifAction;

  /// No description provided for @remindersPermExactTitle.
  ///
  /// In en, this message translates to:
  /// **'Exact timing is not allowed'**
  String get remindersPermExactTitle;

  /// No description provided for @remindersPermExactBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders may arrive a few minutes late. Allow “Alarms & reminders” for StudyTrack in system settings.'**
  String get remindersPermExactBody;

  /// No description provided for @remindersPermExactAction.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get remindersPermExactAction;

  /// No description provided for @remindersReliableTitle.
  ///
  /// In en, this message translates to:
  /// **'Make reminders more reliable'**
  String get remindersReliableTitle;

  /// No description provided for @remindersReliableBody.
  ///
  /// In en, this message translates to:
  /// **'Some phones stop apps in the background. In system settings, set StudyTrack battery usage to “Unrestricted” (on Samsung: Battery → Background usage limits → remove StudyTrack from sleeping apps).'**
  String get remindersReliableBody;

  /// No description provided for @remindersTestAction.
  ///
  /// In en, this message translates to:
  /// **'Send a test notification'**
  String get remindersTestAction;

  /// No description provided for @remindersTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Test notification'**
  String get remindersTestTitle;

  /// No description provided for @remindersTestBody.
  ///
  /// In en, this message translates to:
  /// **'If you can read this, notifications work.'**
  String get remindersTestBody;

  /// No description provided for @reminderOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get reminderOff;

  /// No description provided for @reminderFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get reminderFinished;

  /// No description provided for @reminderTaskClosed.
  ///
  /// In en, this message translates to:
  /// **'Task is closed'**
  String get reminderTaskClosed;

  /// No description provided for @reminderLinkedBadge.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get reminderLinkedBadge;

  /// No description provided for @reminderEditorNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New reminder'**
  String get reminderEditorNewTitle;

  /// No description provided for @reminderEditorEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminderEditorEditTitle;

  /// No description provided for @reminderTitleHint.
  ///
  /// In en, this message translates to:
  /// **'What to remind about?'**
  String get reminderTitleHint;

  /// No description provided for @reminderEnabledLabel.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get reminderEnabledLabel;

  /// No description provided for @reminderDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete reminder'**
  String get reminderDelete;

  /// No description provided for @reminderDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this reminder?'**
  String get reminderDeleteTitle;

  /// No description provided for @reminderDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It will be removed permanently.'**
  String get reminderDeleteBody;

  /// No description provided for @reminderSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the reminder'**
  String get reminderSaveError;

  /// No description provided for @reminderNotFound.
  ///
  /// In en, this message translates to:
  /// **'This reminder is not available'**
  String get reminderNotFound;

  /// No description provided for @reminderNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted, or it belongs to a task.'**
  String get reminderNotFoundMessage;

  /// No description provided for @reminderProblemNoTitle.
  ///
  /// In en, this message translates to:
  /// **'Say what to remind about'**
  String get reminderProblemNoTitle;

  /// No description provided for @taskRemindLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get taskRemindLabel;

  /// No description provided for @taskRemindNone.
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get taskRemindNone;

  /// No description provided for @taskRemindClear.
  ///
  /// In en, this message translates to:
  /// **'Remove reminder'**
  String get taskRemindClear;

  /// No description provided for @taskRemindAtDue.
  ///
  /// In en, this message translates to:
  /// **'At due time'**
  String get taskRemindAtDue;

  /// No description provided for @taskRemind10min.
  ///
  /// In en, this message translates to:
  /// **'10 min before'**
  String get taskRemind10min;

  /// No description provided for @taskRemind1hour.
  ///
  /// In en, this message translates to:
  /// **'1 hour before'**
  String get taskRemind1hour;

  /// No description provided for @taskRemind1day.
  ///
  /// In en, this message translates to:
  /// **'1 day before'**
  String get taskRemind1day;

  /// No description provided for @taskHasReminderSemantics.
  ///
  /// In en, this message translates to:
  /// **'Has a reminder'**
  String get taskHasReminderSemantics;

  /// No description provided for @reminderNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {when}'**
  String reminderNext(String when);

  /// No description provided for @plannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Planner'**
  String get plannerTitle;

  /// No description provided for @plannerModeDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get plannerModeDay;

  /// No description provided for @plannerModeWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get plannerModeWeek;

  /// No description provided for @plannerModeMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get plannerModeMonth;

  /// No description provided for @plannerPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get plannerPrevious;

  /// No description provided for @plannerNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get plannerNext;

  /// No description provided for @plannerNothingPlanned.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for this day.'**
  String get plannerNothingPlanned;

  /// No description provided for @plannerSectionTimed.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get plannerSectionTimed;

  /// No description provided for @plannerSectionUntimed.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get plannerSectionUntimed;

  /// No description provided for @plannerSetTime.
  ///
  /// In en, this message translates to:
  /// **'Set time'**
  String get plannerSetTime;

  /// No description provided for @plannerClearSlot.
  ///
  /// In en, this message translates to:
  /// **'Remove time'**
  String get plannerClearSlot;

  /// No description provided for @plannerOverlap.
  ///
  /// In en, this message translates to:
  /// **'Overlaps with another task'**
  String get plannerOverlap;

  /// No description provided for @taskDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get taskDurationLabel;

  /// No description provided for @plannerDayPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan: {day}'**
  String plannerDayPlan(String day);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String durationHours(int hours);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @plannerTaskCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No tasks} one{1 task} other{{count} tasks}}'**
  String plannerTaskCount(int count);

  /// No description provided for @journalSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search journal'**
  String get journalSearchHint;

  /// No description provided for @journalSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get journalSearchClear;

  /// No description provided for @journalCalendarTooltip.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get journalCalendarTooltip;

  /// No description provided for @journalNewAction.
  ///
  /// In en, this message translates to:
  /// **'New entry'**
  String get journalNewAction;

  /// No description provided for @journalNewFree.
  ///
  /// In en, this message translates to:
  /// **'Free entry'**
  String get journalNewFree;

  /// No description provided for @journalNewFreeHint.
  ///
  /// In en, this message translates to:
  /// **'Write anything on your mind'**
  String get journalNewFreeHint;

  /// No description provided for @journalNewStructured.
  ///
  /// In en, this message translates to:
  /// **'Daily check-in'**
  String get journalNewStructured;

  /// No description provided for @journalNewStructuredHint.
  ///
  /// In en, this message translates to:
  /// **'Seven short questions about your day'**
  String get journalNewStructuredHint;

  /// No description provided for @journalEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No entries yet'**
  String get journalEmptyTitle;

  /// No description provided for @journalEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Write a free entry or answer a few questions about your day.'**
  String get journalEmptyMessage;

  /// No description provided for @journalNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get journalNoResultsTitle;

  /// No description provided for @journalNoResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'Try different words.'**
  String get journalNoResultsMessage;

  /// No description provided for @journalLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the journal.'**
  String get journalLoadError;

  /// No description provided for @journalEntryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get journalEntryDeleted;

  /// No description provided for @journalRestoreBlocked.
  ///
  /// In en, this message translates to:
  /// **'Cannot restore: there is already a daily check-in for that day.'**
  String get journalRestoreBlocked;

  /// No description provided for @journalEditorNewFree.
  ///
  /// In en, this message translates to:
  /// **'New entry'**
  String get journalEditorNewFree;

  /// No description provided for @journalEditorNewStructured.
  ///
  /// In en, this message translates to:
  /// **'Daily check-in'**
  String get journalEditorNewStructured;

  /// No description provided for @journalEditorEdit.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get journalEditorEdit;

  /// No description provided for @journalTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get journalTitleHint;

  /// No description provided for @journalBodyHint.
  ///
  /// In en, this message translates to:
  /// **'What is on your mind?'**
  String get journalBodyHint;

  /// No description provided for @journalDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get journalDateLabel;

  /// No description provided for @journalTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get journalTimeLabel;

  /// No description provided for @journalDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get journalDeleteTooltip;

  /// No description provided for @journalStructuredExists.
  ///
  /// In en, this message translates to:
  /// **'There is already a daily check-in for this day. Pick another date.'**
  String get journalStructuredExists;

  /// No description provided for @journalNotFound.
  ///
  /// In en, this message translates to:
  /// **'Entry not found'**
  String get journalNotFound;

  /// No description provided for @journalNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted.'**
  String get journalNotFoundMessage;

  /// No description provided for @journalStructuredIntro.
  ///
  /// In en, this message translates to:
  /// **'Answer what you like. Any question can be skipped.'**
  String get journalStructuredIntro;

  /// No description provided for @journalQFeel.
  ///
  /// In en, this message translates to:
  /// **'How do I feel?'**
  String get journalQFeel;

  /// No description provided for @journalQEnergy.
  ///
  /// In en, this message translates to:
  /// **'What is my energy level?'**
  String get journalQEnergy;

  /// No description provided for @journalQPlanToday.
  ///
  /// In en, this message translates to:
  /// **'What do I want to do today?'**
  String get journalQPlanToday;

  /// No description provided for @journalQNews.
  ///
  /// In en, this message translates to:
  /// **'What is new?'**
  String get journalQNews;

  /// No description provided for @journalQWentWell.
  ///
  /// In en, this message translates to:
  /// **'What went well?'**
  String get journalQWentWell;

  /// No description provided for @journalQProud.
  ///
  /// In en, this message translates to:
  /// **'What am I proud of?'**
  String get journalQProud;

  /// No description provided for @journalQImprove.
  ///
  /// In en, this message translates to:
  /// **'What do I want to improve?'**
  String get journalQImprove;

  /// No description provided for @journalScaleFeelLow.
  ///
  /// In en, this message translates to:
  /// **'Bad'**
  String get journalScaleFeelLow;

  /// No description provided for @journalScaleFeelHigh.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get journalScaleFeelHigh;

  /// No description provided for @journalScaleEnergyLow.
  ///
  /// In en, this message translates to:
  /// **'No energy'**
  String get journalScaleEnergyLow;

  /// No description provided for @journalScaleEnergyHigh.
  ///
  /// In en, this message translates to:
  /// **'Full of energy'**
  String get journalScaleEnergyHigh;

  /// No description provided for @journalScaleNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note (optional)'**
  String get journalScaleNoteHint;

  /// No description provided for @journalAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'You can skip this'**
  String get journalAnswerHint;

  /// No description provided for @journalMoodShort.
  ///
  /// In en, this message translates to:
  /// **'Mood {value}/5'**
  String journalMoodShort(int value);

  /// No description provided for @journalEnergyShort.
  ///
  /// In en, this message translates to:
  /// **'Energy {value}/5'**
  String journalEnergyShort(int value);

  /// No description provided for @journalCalendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Journal calendar'**
  String get journalCalendarTitle;

  /// No description provided for @journalCalendarToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get journalCalendarToday;

  /// No description provided for @journalMonthPrev.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get journalMonthPrev;

  /// No description provided for @journalMonthNext.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get journalMonthNext;

  /// No description provided for @journalCalendarNoEntries.
  ///
  /// In en, this message translates to:
  /// **'No entries on this day'**
  String get journalCalendarNoEntries;

  /// No description provided for @journalCalendarAdd.
  ///
  /// In en, this message translates to:
  /// **'Add entry for this day'**
  String get journalCalendarAdd;

  /// No description provided for @letterNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Letter to myself'**
  String get letterNoticeTitle;

  /// No description provided for @letterNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'Your letter is ready to read.'**
  String get letterNoticeBody;

  /// No description provided for @menuLetters.
  ///
  /// In en, this message translates to:
  /// **'Letter to myself'**
  String get menuLetters;

  /// No description provided for @lettersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No letters yet'**
  String get lettersEmptyTitle;

  /// No description provided for @lettersEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Write to your future self. The letter stays sealed until the time you choose.'**
  String get lettersEmptyMessage;

  /// No description provided for @lettersWrite.
  ///
  /// In en, this message translates to:
  /// **'Write a letter'**
  String get lettersWrite;

  /// No description provided for @lettersSectionSealed.
  ///
  /// In en, this message translates to:
  /// **'Sealed'**
  String get lettersSectionSealed;

  /// No description provided for @lettersSectionReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to read'**
  String get lettersSectionReady;

  /// No description provided for @lettersSectionRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get lettersSectionRead;

  /// No description provided for @lettersLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load letters.'**
  String get lettersLoadError;

  /// No description provided for @letterOpensAt.
  ///
  /// In en, this message translates to:
  /// **'Opens {when}'**
  String letterOpensAt(String when);

  /// No description provided for @letterReadyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to read'**
  String get letterReadyHint;

  /// No description provided for @letterWasRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get letterWasRead;

  /// No description provided for @letterUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled letter'**
  String get letterUntitled;

  /// No description provided for @letterComposeTitle.
  ///
  /// In en, this message translates to:
  /// **'New letter'**
  String get letterComposeTitle;

  /// No description provided for @letterBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Dear me...'**
  String get letterBodyHint;

  /// No description provided for @letterOpenLabel.
  ///
  /// In en, this message translates to:
  /// **'Opens'**
  String get letterOpenLabel;

  /// No description provided for @letterPresetWeek.
  ///
  /// In en, this message translates to:
  /// **'In a week'**
  String get letterPresetWeek;

  /// No description provided for @letterPresetMonth.
  ///
  /// In en, this message translates to:
  /// **'In a month'**
  String get letterPresetMonth;

  /// No description provided for @letterPresetThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'In 3 months'**
  String get letterPresetThreeMonths;

  /// No description provided for @letterPresetYear.
  ///
  /// In en, this message translates to:
  /// **'In a year'**
  String get letterPresetYear;

  /// No description provided for @letterTimeInPast.
  ///
  /// In en, this message translates to:
  /// **'Pick a time in the future.'**
  String get letterTimeInPast;

  /// No description provided for @letterSeal.
  ///
  /// In en, this message translates to:
  /// **'Seal the letter'**
  String get letterSeal;

  /// No description provided for @letterSealTitle.
  ///
  /// In en, this message translates to:
  /// **'Seal this letter?'**
  String get letterSealTitle;

  /// No description provided for @letterSealBody.
  ///
  /// In en, this message translates to:
  /// **'You will not be able to read it until {when}. You can still delete it earlier.'**
  String letterSealBody(String when);

  /// No description provided for @letterSealDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This is a soft lock: the letter is stored on your phone unencrypted and the time comes from the device clock.'**
  String get letterSealDisclaimer;

  /// No description provided for @letterSealed.
  ///
  /// In en, this message translates to:
  /// **'Letter sealed. It opens {when}.'**
  String letterSealed(String when);

  /// No description provided for @letterLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Still sealed'**
  String get letterLockedTitle;

  /// No description provided for @letterLockedBody.
  ///
  /// In en, this message translates to:
  /// **'This letter opens {when}. Until then its text stays hidden.'**
  String letterLockedBody(String when);

  /// No description provided for @letterWritten.
  ///
  /// In en, this message translates to:
  /// **'Written {when}'**
  String letterWritten(String when);

  /// No description provided for @letterDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this letter?'**
  String get letterDeleteTitle;

  /// No description provided for @letterDeleteBodySealed.
  ///
  /// In en, this message translates to:
  /// **'You will never find out what it said. This cannot be undone.'**
  String get letterDeleteBodySealed;

  /// No description provided for @letterDeleteBodyOpened.
  ///
  /// In en, this message translates to:
  /// **'The letter will be deleted permanently.'**
  String get letterDeleteBodyOpened;

  /// No description provided for @letterDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete letter'**
  String get letterDeleteTooltip;

  /// No description provided for @letterDeleted.
  ///
  /// In en, this message translates to:
  /// **'Letter deleted'**
  String get letterDeleted;

  /// No description provided for @letterNotFound.
  ///
  /// In en, this message translates to:
  /// **'Letter not found'**
  String get letterNotFound;

  /// No description provided for @goalsTabGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goalsTabGoals;

  /// No description provided for @goalsTabAchievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get goalsTabAchievements;

  /// No description provided for @goalNewAction.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get goalNewAction;

  /// No description provided for @achievementNewAction.
  ///
  /// In en, this message translates to:
  /// **'New achievement'**
  String get achievementNewAction;

  /// No description provided for @goalsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No goals yet'**
  String get goalsEmptyTitle;

  /// No description provided for @goalsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a goal and break it into steps.'**
  String get goalsEmptyMessage;

  /// No description provided for @goalsEmptyFilteredTitle.
  ///
  /// In en, this message translates to:
  /// **'No goals here'**
  String get goalsEmptyFilteredTitle;

  /// No description provided for @goalsEmptyFilteredMessage.
  ///
  /// In en, this message translates to:
  /// **'Try another status filter.'**
  String get goalsEmptyFilteredMessage;

  /// No description provided for @goalsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load goals.'**
  String get goalsLoadError;

  /// No description provided for @goalFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get goalFilterAll;

  /// No description provided for @goalStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get goalStatusActive;

  /// No description provided for @goalStatusAchieved.
  ///
  /// In en, this message translates to:
  /// **'Achieved'**
  String get goalStatusAchieved;

  /// No description provided for @goalStatusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get goalStatusPaused;

  /// No description provided for @goalStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get goalStatusCancelled;

  /// No description provided for @goalHorizonShort.
  ///
  /// In en, this message translates to:
  /// **'Short-term'**
  String get goalHorizonShort;

  /// No description provided for @goalHorizonMid.
  ///
  /// In en, this message translates to:
  /// **'Mid-term'**
  String get goalHorizonMid;

  /// No description provided for @goalHorizonLong.
  ///
  /// In en, this message translates to:
  /// **'Long-term'**
  String get goalHorizonLong;

  /// No description provided for @goalSectionShort.
  ///
  /// In en, this message translates to:
  /// **'Short-term goals'**
  String get goalSectionShort;

  /// No description provided for @goalSectionMid.
  ///
  /// In en, this message translates to:
  /// **'Mid-term goals'**
  String get goalSectionMid;

  /// No description provided for @goalSectionLong.
  ///
  /// In en, this message translates to:
  /// **'Long-term goals'**
  String get goalSectionLong;

  /// No description provided for @goalStepsProgress.
  ///
  /// In en, this message translates to:
  /// **'Steps: {done}/{total}'**
  String goalStepsProgress(int done, int total);

  /// No description provided for @goalDeadlineDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String goalDeadlineDue(String date);

  /// No description provided for @goalOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get goalOverdue;

  /// No description provided for @goalEditorNew.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get goalEditorNew;

  /// No description provided for @goalEditorEdit.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goalEditorEdit;

  /// No description provided for @goalTitleHint.
  ///
  /// In en, this message translates to:
  /// **'What do you want to achieve?'**
  String get goalTitleHint;

  /// No description provided for @goalDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get goalDescriptionHint;

  /// No description provided for @goalHorizonLabel.
  ///
  /// In en, this message translates to:
  /// **'Horizon'**
  String get goalHorizonLabel;

  /// No description provided for @goalDeadlineLabel.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get goalDeadlineLabel;

  /// No description provided for @goalNoDeadline.
  ///
  /// In en, this message translates to:
  /// **'No deadline'**
  String get goalNoDeadline;

  /// No description provided for @goalClearDeadline.
  ///
  /// In en, this message translates to:
  /// **'Clear deadline'**
  String get goalClearDeadline;

  /// No description provided for @goalStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get goalStatusLabel;

  /// No description provided for @goalMilestonesTitle.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get goalMilestonesTitle;

  /// No description provided for @goalMilestoneAddHint.
  ///
  /// In en, this message translates to:
  /// **'Add a step'**
  String get goalMilestoneAddHint;

  /// No description provided for @goalMilestoneAdd.
  ///
  /// In en, this message translates to:
  /// **'Add step'**
  String get goalMilestoneAdd;

  /// No description provided for @goalMilestoneDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete step'**
  String get goalMilestoneDelete;

  /// No description provided for @goalProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get goalProgressLabel;

  /// No description provided for @goalProgressManualHint.
  ///
  /// In en, this message translates to:
  /// **'No steps yet: set progress by hand.'**
  String get goalProgressManualHint;

  /// No description provided for @goalProgressBySteps.
  ///
  /// In en, this message translates to:
  /// **'Progress is the share of completed steps.'**
  String get goalProgressBySteps;

  /// No description provided for @goalLinkedTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Linked tasks'**
  String get goalLinkedTasksTitle;

  /// No description provided for @goalLinkedTasksNote.
  ///
  /// In en, this message translates to:
  /// **'They are shown here but do not change progress.'**
  String get goalLinkedTasksNote;

  /// No description provided for @goalLinkTasks.
  ///
  /// In en, this message translates to:
  /// **'Link tasks'**
  String get goalLinkTasks;

  /// No description provided for @goalLinkTasksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No open tasks to link.'**
  String get goalLinkTasksEmpty;

  /// No description provided for @goalLinkTasksDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get goalLinkTasksDone;

  /// No description provided for @goalUnlinkTask.
  ///
  /// In en, this message translates to:
  /// **'Unlink task'**
  String get goalUnlinkTask;

  /// No description provided for @goalDeleted.
  ///
  /// In en, this message translates to:
  /// **'Goal deleted'**
  String get goalDeleted;

  /// No description provided for @goalDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete goal'**
  String get goalDeleteTooltip;

  /// No description provided for @goalNotFound.
  ///
  /// In en, this message translates to:
  /// **'Goal not found'**
  String get goalNotFound;

  /// No description provided for @goalNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted.'**
  String get goalNotFoundMessage;

  /// No description provided for @goalAchievedOffer.
  ///
  /// In en, this message translates to:
  /// **'Goal achieved! Add it to achievements?'**
  String get goalAchievedOffer;

  /// No description provided for @goalAddAchievement.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get goalAddAchievement;

  /// No description provided for @achievementAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to achievements'**
  String get achievementAdded;

  /// No description provided for @achievementsFeedTitle.
  ///
  /// In en, this message translates to:
  /// **'What I have already done'**
  String get achievementsFeedTitle;

  /// No description provided for @achievementsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get achievementsEmptyTitle;

  /// No description provided for @achievementsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add an achievement or complete a goal step, and it will appear here.'**
  String get achievementsEmptyMessage;

  /// No description provided for @achievementMilestoneLine.
  ///
  /// In en, this message translates to:
  /// **'Step done: {step}'**
  String achievementMilestoneLine(String step);

  /// No description provided for @achievementEditorNew.
  ///
  /// In en, this message translates to:
  /// **'New achievement'**
  String get achievementEditorNew;

  /// No description provided for @achievementEditorEdit.
  ///
  /// In en, this message translates to:
  /// **'Achievement'**
  String get achievementEditorEdit;

  /// No description provided for @achievementTitleHint.
  ///
  /// In en, this message translates to:
  /// **'What did you achieve?'**
  String get achievementTitleHint;

  /// No description provided for @achievementDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get achievementDescriptionHint;

  /// No description provided for @achievementNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Note to yourself (optional)'**
  String get achievementNoteHint;

  /// No description provided for @achievementDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get achievementDateLabel;

  /// No description provided for @achievementDeleted.
  ///
  /// In en, this message translates to:
  /// **'Achievement deleted'**
  String get achievementDeleted;

  /// No description provided for @achievementDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete achievement'**
  String get achievementDeleteTooltip;

  /// No description provided for @achievementNotFound.
  ///
  /// In en, this message translates to:
  /// **'Achievement not found'**
  String get achievementNotFound;

  /// No description provided for @achievementNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted.'**
  String get achievementNotFoundMessage;

  /// No description provided for @menuTrash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get menuTrash;

  /// No description provided for @trashLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the trash.'**
  String get trashLoadError;

  /// No description provided for @trashEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Trash is empty'**
  String get trashEmptyTitle;

  /// No description provided for @trashEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{Deleted items stay here for {days} day, then they are erased.} other{Deleted items stay here for {days} days, then they are erased.}}'**
  String trashEmptyMessage(int days);

  /// No description provided for @trashHint.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{Items are erased automatically {days} day after deletion.} other{Items are erased automatically {days} days after deletion.}}'**
  String trashHint(int days);

  /// No description provided for @trashDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{erased soon} one{{days} day left} other{{days} days left}}'**
  String trashDaysLeft(int days);

  /// No description provided for @trashUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get trashUntitled;

  /// No description provided for @trashKindNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get trashKindNote;

  /// No description provided for @trashKindTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get trashKindTask;

  /// No description provided for @trashKindJournal.
  ///
  /// In en, this message translates to:
  /// **'Journal entry'**
  String get trashKindJournal;

  /// No description provided for @trashKindGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get trashKindGoal;

  /// No description provided for @trashKindAchievement.
  ///
  /// In en, this message translates to:
  /// **'Achievement'**
  String get trashKindAchievement;

  /// No description provided for @trashRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get trashRestore;

  /// No description provided for @trashDeleteForever.
  ///
  /// In en, this message translates to:
  /// **'Delete forever'**
  String get trashDeleteForever;

  /// No description provided for @trashEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Empty trash'**
  String get trashEmptyAction;

  /// No description provided for @trashRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored'**
  String get trashRestored;

  /// No description provided for @trashNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item is already gone.'**
  String get trashNotFound;

  /// No description provided for @trashDayTaken.
  ///
  /// In en, this message translates to:
  /// **'There is already a structured entry for that day. Delete or edit it first.'**
  String get trashDayTaken;

  /// No description provided for @trashParentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Restore the main task first.'**
  String get trashParentDeleted;

  /// No description provided for @trashDeletedForever.
  ///
  /// In en, this message translates to:
  /// **'Deleted forever'**
  String get trashDeletedForever;

  /// No description provided for @trashEmptied.
  ///
  /// In en, this message translates to:
  /// **'Trash emptied'**
  String get trashEmptied;

  /// No description provided for @trashActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get trashActionFailed;

  /// No description provided for @trashDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete forever?'**
  String get trashDeleteConfirmTitle;

  /// No description provided for @trashDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get trashDeleteConfirmBody;

  /// No description provided for @trashEmptyConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Empty the trash?'**
  String get trashEmptyConfirmTitle;

  /// No description provided for @trashEmptyConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Everything in the trash will be erased forever. This cannot be undone.'**
  String get trashEmptyConfirmBody;

  /// No description provided for @analyticsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load analytics.'**
  String get analyticsLoadError;

  /// No description provided for @analyticsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose what you want to track'**
  String get analyticsEmptyTitle;

  /// No description provided for @analyticsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Pick the indicators that matter to you. You can change them at any time.'**
  String get analyticsEmptyMessage;

  /// No description provided for @analyticsChooseTrackers.
  ///
  /// In en, this message translates to:
  /// **'Choose indicators'**
  String get analyticsChooseTrackers;

  /// No description provided for @analyticsWeeklyReview.
  ///
  /// In en, this message translates to:
  /// **'Weekly review'**
  String get analyticsWeeklyReview;

  /// No description provided for @analyticsManage.
  ///
  /// In en, this message translates to:
  /// **'Indicators'**
  String get analyticsManage;

  /// No description provided for @trackersHint.
  ///
  /// In en, this message translates to:
  /// **'Turn on what you want to track. Turning one off keeps its history.'**
  String get trackersHint;

  /// No description provided for @trackerNewAction.
  ///
  /// In en, this message translates to:
  /// **'New indicator'**
  String get trackerNewAction;

  /// No description provided for @trackerNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New indicator'**
  String get trackerNewTitle;

  /// No description provided for @trackerEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit indicator'**
  String get trackerEditTitle;

  /// No description provided for @trackerNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get trackerNameLabel;

  /// No description provided for @trackerNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get trackerNameRequired;

  /// No description provided for @trackerRangeInvalid.
  ///
  /// In en, this message translates to:
  /// **'The minimum must not be greater than the maximum.'**
  String get trackerRangeInvalid;

  /// No description provided for @trackerScaleInvalid.
  ///
  /// In en, this message translates to:
  /// **'A scale needs whole-number limits with 2 to 10 steps, for example 1 and 5.'**
  String get trackerScaleInvalid;

  /// No description provided for @trackerTypeNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get trackerTypeNumber;

  /// No description provided for @trackerTypeScale.
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get trackerTypeScale;

  /// No description provided for @trackerTypeDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get trackerTypeDuration;

  /// No description provided for @trackerTypeBoolean.
  ///
  /// In en, this message translates to:
  /// **'Yes / no'**
  String get trackerTypeBoolean;

  /// No description provided for @trackerTypeFixed.
  ///
  /// In en, this message translates to:
  /// **'Type: {type}'**
  String trackerTypeFixed(String type);

  /// No description provided for @trackerUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit (optional)'**
  String get trackerUnitLabel;

  /// No description provided for @trackerMinLabel.
  ///
  /// In en, this message translates to:
  /// **'Minimum'**
  String get trackerMinLabel;

  /// No description provided for @trackerMaxLabel.
  ///
  /// In en, this message translates to:
  /// **'Maximum'**
  String get trackerMaxLabel;

  /// No description provided for @trackerDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete indicator'**
  String get trackerDeleteAction;

  /// No description provided for @trackerDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete indicator?'**
  String get trackerDeleteTitle;

  /// No description provided for @trackerDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The indicator and all its history will be deleted. This cannot be undone.'**
  String get trackerDeleteBody;

  /// No description provided for @trackerNotFound.
  ///
  /// In en, this message translates to:
  /// **'Indicator not found'**
  String get trackerNotFound;

  /// No description provided for @trackerNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted.'**
  String get trackerNotFoundMessage;

  /// No description provided for @trackerNameSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get trackerNameSleep;

  /// No description provided for @trackerNameMood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get trackerNameMood;

  /// No description provided for @trackerNameEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get trackerNameEnergy;

  /// No description provided for @trackerNameWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get trackerNameWater;

  /// No description provided for @trackerNameActivity.
  ///
  /// In en, this message translates to:
  /// **'Physical activity'**
  String get trackerNameActivity;

  /// No description provided for @trackerNameSocialMedia.
  ///
  /// In en, this message translates to:
  /// **'Social media time'**
  String get trackerNameSocialMedia;

  /// No description provided for @trackerNameStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get trackerNameStudy;

  /// No description provided for @unitHours.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get unitHours;

  /// No description provided for @unitGlasses.
  ///
  /// In en, this message translates to:
  /// **'glasses'**
  String get unitGlasses;

  /// No description provided for @unitHoursShort.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get unitHoursShort;

  /// No description provided for @unitMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get unitMinutesShort;

  /// No description provided for @answerYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get answerYes;

  /// No description provided for @answerNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get answerNo;

  /// No description provided for @valueRange.
  ///
  /// In en, this message translates to:
  /// **'From {min} to {max}'**
  String valueRange(String min, String max);

  /// No description provided for @analyticsValueInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid value.'**
  String get analyticsValueInvalid;

  /// No description provided for @analyticsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Please try again.'**
  String get analyticsSaveFailed;

  /// No description provided for @analyticsDeleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get analyticsDeleteEntry;

  /// No description provided for @analyticsAddEntry.
  ///
  /// In en, this message translates to:
  /// **'Add value'**
  String get analyticsAddEntry;

  /// No description provided for @analyticsEditEntry.
  ///
  /// In en, this message translates to:
  /// **'Change value'**
  String get analyticsEditEntry;

  /// No description provided for @analyticsNoEntryToday.
  ///
  /// In en, this message translates to:
  /// **'Not recorded today'**
  String get analyticsNoEntryToday;

  /// No description provided for @analyticsWeekAverage.
  ///
  /// In en, this message translates to:
  /// **'Average over 7 days: {value}'**
  String analyticsWeekAverage(String value);

  /// No description provided for @analyticsYesDays.
  ///
  /// In en, this message translates to:
  /// **'Yes on {yes} of {total} logged days'**
  String analyticsYesDays(int yes, int total);

  /// No description provided for @analyticsChartSemantics.
  ///
  /// In en, this message translates to:
  /// **'Chart: {name}'**
  String analyticsChartSemantics(String name);

  /// No description provided for @analyticsSuggestion.
  ///
  /// In en, this message translates to:
  /// **'From your journal: {name} {value}. Add it?'**
  String analyticsSuggestion(String name, String value);

  /// No description provided for @analyticsSuggestionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get analyticsSuggestionConfirm;

  /// No description provided for @periodWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get periodMonth;

  /// No description provided for @periodPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous period'**
  String get periodPrevious;

  /// No description provided for @periodNext.
  ///
  /// In en, this message translates to:
  /// **'Next period'**
  String get periodNext;

  /// No description provided for @analyticsHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get analyticsHistory;

  /// No description provided for @analyticsAddOtherDay.
  ///
  /// In en, this message translates to:
  /// **'Other day'**
  String get analyticsAddOtherDay;

  /// No description provided for @analyticsNoEntriesInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No entries in this period.'**
  String get analyticsNoEntriesInPeriod;

  /// No description provided for @analyticsCompareNone.
  ///
  /// In en, this message translates to:
  /// **'Not enough data to compare with the previous period.'**
  String get analyticsCompareNone;

  /// No description provided for @analyticsCompareSame.
  ///
  /// In en, this message translates to:
  /// **'About the same as in the previous period.'**
  String get analyticsCompareSame;

  /// No description provided for @analyticsCompareMore.
  ///
  /// In en, this message translates to:
  /// **'The average is {delta} higher than in the previous period.'**
  String analyticsCompareMore(String delta);

  /// No description provided for @analyticsCompareLess.
  ///
  /// In en, this message translates to:
  /// **'The average is {delta} lower than in the previous period.'**
  String analyticsCompareLess(String delta);

  /// No description provided for @analyticsCompareYesMore.
  ///
  /// In en, this message translates to:
  /// **'{n} more days with “yes” than in the previous period.'**
  String analyticsCompareYesMore(int n);

  /// No description provided for @analyticsCompareYesLess.
  ///
  /// In en, this message translates to:
  /// **'{n} fewer days with “yes” than in the previous period.'**
  String analyticsCompareYesLess(int n);

  /// No description provided for @analyticsStatAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get analyticsStatAverage;

  /// No description provided for @analyticsStatMin.
  ///
  /// In en, this message translates to:
  /// **'Minimum'**
  String get analyticsStatMin;

  /// No description provided for @analyticsStatMax.
  ///
  /// In en, this message translates to:
  /// **'Maximum'**
  String get analyticsStatMax;

  /// No description provided for @analyticsStatEntries.
  ///
  /// In en, this message translates to:
  /// **'Days logged'**
  String get analyticsStatEntries;

  /// No description provided for @analyticsStatYesDays.
  ///
  /// In en, this message translates to:
  /// **'Days with “yes”'**
  String get analyticsStatYesDays;

  /// No description provided for @reviewEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get reviewEmptyTitle;

  /// No description provided for @reviewEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Entries for this week will appear here as you use the app.'**
  String get reviewEmptyMessage;

  /// No description provided for @reviewTrackersTitle.
  ///
  /// In en, this message translates to:
  /// **'Indicators'**
  String get reviewTrackersTitle;

  /// No description provided for @reviewTrackerAverage.
  ///
  /// In en, this message translates to:
  /// **'{name}: average {value}'**
  String reviewTrackerAverage(String name, String value);

  /// No description provided for @reviewTrackerDays.
  ///
  /// In en, this message translates to:
  /// **'{name}: {yes} of {total} days'**
  String reviewTrackerDays(String name, int yes, int total);

  /// No description provided for @reviewTrackerNoData.
  ///
  /// In en, this message translates to:
  /// **'{name}: no entries'**
  String reviewTrackerNoData(String name);

  /// No description provided for @reviewTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasks completed: {count}'**
  String reviewTasksTitle(int count);

  /// No description provided for @reviewMilestonesTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal steps completed: {count}'**
  String reviewMilestonesTitle(int count);

  /// No description provided for @reviewMilestoneLine.
  ///
  /// In en, this message translates to:
  /// **'{step} — {goal}'**
  String reviewMilestoneLine(String step, String goal);

  /// No description provided for @reviewAchievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get reviewAchievementsTitle;

  /// No description provided for @reviewProudTitle.
  ///
  /// In en, this message translates to:
  /// **'What I am proud of'**
  String get reviewProudTitle;

  /// No description provided for @reviewImproveTitle.
  ///
  /// In en, this message translates to:
  /// **'What I want to improve'**
  String get reviewImproveTitle;

  /// No description provided for @reviewAndMore.
  ///
  /// In en, this message translates to:
  /// **'and {n} more'**
  String reviewAndMore(int n);

  /// No description provided for @homeLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the home screen.'**
  String get homeLoadError;

  /// No description provided for @homeActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get homeActionFailed;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get homeGreetingEvening;

  /// No description provided for @homeGreetingNight.
  ///
  /// In en, this message translates to:
  /// **'Good night'**
  String get homeGreetingNight;

  /// No description provided for @homeGreetingWithName.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String homeGreetingWithName(String greeting, String name);

  /// No description provided for @homeOnboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Where shall we start?'**
  String get homeOnboardingTitle;

  /// No description provided for @homeOnboardingMessage.
  ///
  /// In en, this message translates to:
  /// **'Pick one small step. Everything stays on your device.'**
  String get homeOnboardingMessage;

  /// No description provided for @homeOnboardTask.
  ///
  /// In en, this message translates to:
  /// **'Add a task'**
  String get homeOnboardTask;

  /// No description provided for @homeOnboardTaskHint.
  ///
  /// In en, this message translates to:
  /// **'Something you plan to do'**
  String get homeOnboardTaskHint;

  /// No description provided for @homeOnboardJournal.
  ///
  /// In en, this message translates to:
  /// **'Write in the journal'**
  String get homeOnboardJournal;

  /// No description provided for @homeOnboardJournalHint.
  ///
  /// In en, this message translates to:
  /// **'A few words about your day'**
  String get homeOnboardJournalHint;

  /// No description provided for @homeOnboardGoal.
  ///
  /// In en, this message translates to:
  /// **'Set a goal'**
  String get homeOnboardGoal;

  /// No description provided for @homeOnboardGoalHint.
  ///
  /// In en, this message translates to:
  /// **'Something you want to achieve'**
  String get homeOnboardGoalHint;

  /// No description provided for @homeTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeTodayTitle;

  /// No description provided for @homeTodayCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String homeTodayCount(int done, int total);

  /// No description provided for @homeTodayMore.
  ///
  /// In en, this message translates to:
  /// **'+ {n} more'**
  String homeTodayMore(int n);

  /// No description provided for @homeTodayEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for today.'**
  String get homeTodayEmpty;

  /// No description provided for @homeTodayAllDone.
  ///
  /// In en, this message translates to:
  /// **'Everything planned for today is done.'**
  String get homeTodayAllDone;

  /// No description provided for @homeAddTask.
  ///
  /// In en, this message translates to:
  /// **'Add a task'**
  String get homeAddTask;

  /// No description provided for @homeTaskDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get homeTaskDone;

  /// No description provided for @homeNextReminder.
  ///
  /// In en, this message translates to:
  /// **'Next reminder'**
  String get homeNextReminder;

  /// No description provided for @homeQuickJournal.
  ///
  /// In en, this message translates to:
  /// **'Journal entry'**
  String get homeQuickJournal;

  /// No description provided for @homeQuickNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get homeQuickNote;

  /// No description provided for @homeQuickTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get homeQuickTask;

  /// No description provided for @homeQuickTracker.
  ///
  /// In en, this message translates to:
  /// **'Indicator'**
  String get homeQuickTracker;

  /// No description provided for @homeStateTitle.
  ///
  /// In en, this message translates to:
  /// **'How are you today?'**
  String get homeStateTitle;

  /// No description provided for @homeMood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get homeMood;

  /// No description provided for @homeEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get homeEnergy;

  /// No description provided for @homeGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'My goals'**
  String get homeGoalsTitle;

  /// No description provided for @homeGoalPercent.
  ///
  /// In en, this message translates to:
  /// **'{progress}%'**
  String homeGoalPercent(int progress);

  /// No description provided for @homeAchievementTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent achievement'**
  String get homeAchievementTitle;

  /// No description provided for @settingsNameSection.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get settingsNameSection;

  /// No description provided for @settingsNameHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get settingsNameHint;

  /// No description provided for @settingsNameHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown in the greeting on the home screen.'**
  String get settingsNameHelp;

  /// No description provided for @settingsDataSection.
  ///
  /// In en, this message translates to:
  /// **'Data and privacy'**
  String get settingsDataSection;

  /// No description provided for @dataExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Save a backup'**
  String get dataExportTitle;

  /// No description provided for @dataExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send a file to a place you choose'**
  String get dataExportSubtitle;

  /// No description provided for @dataRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore from a backup'**
  String get dataRestoreTitle;

  /// No description provided for @dataRestoreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Replaces everything on this device'**
  String get dataRestoreSubtitle;

  /// No description provided for @dataDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all data'**
  String get dataDeleteTitle;

  /// No description provided for @dataDeleteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notes, tasks, journal, goals and the rest'**
  String get dataDeleteSubtitle;

  /// No description provided for @dataExportWarnTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep the backup file safe'**
  String get dataExportWarnTitle;

  /// No description provided for @dataExportWarnBody.
  ///
  /// In en, this message translates to:
  /// **'The file contains everything you wrote, including your journal and letters to yourself, as plain text. It is not encrypted. Anyone who gets the file can read it, so send it only to a place you trust.'**
  String get dataExportWarnBody;

  /// No description provided for @dataContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get dataContinue;

  /// No description provided for @dataCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get dataCancel;

  /// No description provided for @dataExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the backup.'**
  String get dataExportFailed;

  /// No description provided for @dataRestoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace current data?'**
  String get dataRestoreConfirmTitle;

  /// No description provided for @dataRestoreConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Backup from {date}: notes {notes}, tasks {tasks}, journal entries {journal}, letters {letters}, goals {goals}. Everything now on this device will be replaced. Sealed letters stay sealed until their time.'**
  String dataRestoreConfirmBody(
    String date,
    int notes,
    int tasks,
    int journal,
    int letters,
    int goals,
  );

  /// No description provided for @dataRestoreReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get dataRestoreReplace;

  /// No description provided for @dataRestored.
  ///
  /// In en, this message translates to:
  /// **'Data restored.'**
  String get dataRestored;

  /// No description provided for @dataRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore. Your current data was not changed.'**
  String get dataRestoreFailed;

  /// No description provided for @dataProblemNotJson.
  ///
  /// In en, this message translates to:
  /// **'This file is not a backup.'**
  String get dataProblemNotJson;

  /// No description provided for @dataProblemNotBackup.
  ///
  /// In en, this message translates to:
  /// **'This is not a StudyTrack backup.'**
  String get dataProblemNotBackup;

  /// No description provided for @dataProblemUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This backup has an unknown format.'**
  String get dataProblemUnsupported;

  /// No description provided for @dataProblemNewer.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of the app. Update the app first.'**
  String get dataProblemNewer;

  /// No description provided for @dataProblemInvalid.
  ///
  /// In en, this message translates to:
  /// **'The backup file is damaged.'**
  String get dataProblemInvalid;

  /// No description provided for @dataDeleteConfirm1Title.
  ///
  /// In en, this message translates to:
  /// **'Delete all data?'**
  String get dataDeleteConfirm1Title;

  /// No description provided for @dataDeleteConfirm1Body.
  ///
  /// In en, this message translates to:
  /// **'Notes, tasks, reminders, journal, letters, goals, achievements, indicators and the trash will be erased. Language, theme and name stay.'**
  String get dataDeleteConfirm1Body;

  /// No description provided for @dataDeleteConfirm2Title.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone'**
  String get dataDeleteConfirm2Title;

  /// No description provided for @dataDeleteConfirm2Body.
  ///
  /// In en, this message translates to:
  /// **'If you have no backup, the data will be gone for good. Delete everything?'**
  String get dataDeleteConfirm2Body;

  /// No description provided for @dataDeleteKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep data'**
  String get dataDeleteKeep;

  /// No description provided for @dataDeleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get dataDeleteAll;

  /// No description provided for @dataDeleted.
  ///
  /// In en, this message translates to:
  /// **'All data deleted.'**
  String get dataDeleted;

  /// No description provided for @notificationChannelName.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get notificationChannelName;

  /// No description provided for @notificationChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Tasks, reminders and letters to yourself'**
  String get notificationChannelDescription;

  /// No description provided for @remindersWebNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders work inside the app'**
  String get remindersWebNoteTitle;

  /// No description provided for @remindersWebNoteBody.
  ///
  /// In en, this message translates to:
  /// **'This version cannot show pop-up notifications while the app is closed. Open the app to see what is due.'**
  String get remindersWebNoteBody;

  /// No description provided for @remindersWinNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications arrive while the program is running'**
  String get remindersWinNoteTitle;

  /// No description provided for @remindersWinNoteBody.
  ///
  /// In en, this message translates to:
  /// **'The close button does not quit the program: it hides it in the tray icon near the clock, and reminders keep arriving. To quit completely, right-click the icon and choose Quit.'**
  String get remindersWinNoteBody;

  /// No description provided for @trayTooltip.
  ///
  /// In en, this message translates to:
  /// **'StudyTrack'**
  String get trayTooltip;

  /// No description provided for @trayOpen.
  ///
  /// In en, this message translates to:
  /// **'Open StudyTrack'**
  String get trayOpen;

  /// No description provided for @trayAutostart.
  ///
  /// In en, this message translates to:
  /// **'Start with Windows'**
  String get trayAutostart;

  /// No description provided for @trayQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get trayQuit;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
