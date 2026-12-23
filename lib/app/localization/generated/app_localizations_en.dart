// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'StudyTrack';

  @override
  String get appSlogan => 'Order in your mind. Order in your life.';

  @override
  String get navHome => 'Home';

  @override
  String get navJournal => 'Journal';

  @override
  String get navNotes => 'Notes';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navGoals => 'Goals';

  @override
  String get menuTooltip => 'Menu';

  @override
  String get menuAnalytics => 'Analytics';

  @override
  String get menuSettings => 'Settings';

  @override
  String get placeholderTitle => 'Coming soon';

  @override
  String get placeholderHome => 'Your day at a glance will appear here.';

  @override
  String get placeholderJournal => 'Your journal entries will appear here.';

  @override
  String get placeholderTasks =>
      'Your tasks, reminders and plans will appear here.';

  @override
  String get placeholderGoals =>
      'Your goals and achievements will appear here.';

  @override
  String get placeholderAnalytics =>
      'Your personal analytics will appear here. You choose what to track.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguageSection => 'Language';

  @override
  String get settingsThemeSection => 'Theme';

  @override
  String get languageSystem => 'System default';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'English';

  @override
  String get themeSystem => 'System default';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionRetry => 'Retry';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get notesSearchHint => 'Search notes';

  @override
  String get notesSearchClear => 'Clear search';

  @override
  String get notesFilterTooltip => 'Filters and sorting';

  @override
  String get notesFilterTitle => 'Filters';

  @override
  String get notesSortSection => 'Sort by';

  @override
  String get notesSortUpdated => 'Last edited';

  @override
  String get notesSortCreated => 'Date created';

  @override
  String get notesCategorySection => 'Category';

  @override
  String get notesTagSection => 'Tags';

  @override
  String get notesFilterAll => 'All';

  @override
  String get notesClearFilters => 'Clear filters';

  @override
  String get notesManageCategories => 'Manage categories';

  @override
  String get notesEmptyTitle => 'No notes yet';

  @override
  String get notesEmptyMessage => 'Capture a thought in a couple of taps.';

  @override
  String get notesNewAction => 'New note';

  @override
  String get notesNoResultsTitle => 'Nothing found';

  @override
  String get notesNoResultsMessage => 'Try another word or clear the filters.';

  @override
  String get notesLoadError => 'Could not load your notes.';

  @override
  String get noteUntitled => 'Untitled';

  @override
  String get notePin => 'Pin note';

  @override
  String get noteUnpin => 'Unpin note';

  @override
  String get noteDelete => 'Delete note';

  @override
  String get noteDeleted => 'Note deleted';

  @override
  String get noteTitleHint => 'Title';

  @override
  String get noteContentHint => 'Start writing…';

  @override
  String get noteCategoryNone => 'No category';

  @override
  String get noteTagHint => 'Add a tag';

  @override
  String get noteNotFound => 'This note is not available';

  @override
  String get noteNotFoundMessage => 'It may have been deleted.';

  @override
  String get noteSaveError => 'Could not save the note';

  @override
  String get categorySheetTitle => 'Categories';

  @override
  String get categoryNewHint => 'New category';

  @override
  String get categoryAdd => 'Add category';

  @override
  String get categoryRename => 'Rename category';

  @override
  String get categoryDeleteTooltip => 'Delete category';

  @override
  String get categoryDeleteTitle => 'Delete category?';

  @override
  String categoryDeleteBody(String name) {
    return '“$name” will be removed. Your notes stay, they just lose this category.';
  }

  @override
  String get actionDone => 'Done';

  @override
  String get categoryNone => 'No category';

  @override
  String get tasksTabActive => 'Active';

  @override
  String get tasksTabDone => 'Done';

  @override
  String get tasksTabCancelled => 'Cancelled';

  @override
  String get tasksSectionOverdue => 'Earlier';

  @override
  String get tasksSectionToday => 'Today';

  @override
  String get tasksSectionUpcoming => 'Upcoming';

  @override
  String get tasksSectionNoDate => 'No date';

  @override
  String get tasksSectionDoneToday => 'Done today';

  @override
  String get tasksMoveToToday => 'Move to today';

  @override
  String get tasksAllCategories => 'All';

  @override
  String get tasksManageCategories => 'Categories';

  @override
  String get tasksNewAction => 'New task';

  @override
  String get tasksLoadError => 'Could not load your tasks.';

  @override
  String get tasksEmptyTitle => 'No tasks yet';

  @override
  String get tasksEmptyMessage => 'Write down what you want to get done.';

  @override
  String get tasksNoResultsTitle => 'Nothing in this category';

  @override
  String get tasksNoResultsMessage =>
      'Choose another category or show all tasks.';

  @override
  String get tasksShowAll => 'Show all';

  @override
  String get tasksDoneEmptyTitle => 'Nothing completed yet';

  @override
  String get tasksDoneEmptyMessage => 'Completed tasks will be kept here.';

  @override
  String get tasksCancelledEmptyTitle => 'No cancelled tasks';

  @override
  String get tasksCancelledEmptyMessage =>
      'Tasks you decide not to do will appear here.';

  @override
  String get taskDoneTooltip => 'Mark as done';

  @override
  String get taskReopenTooltip => 'Return to active';

  @override
  String get taskCompleted => 'Task completed';

  @override
  String get taskDeleted => 'Task deleted';

  @override
  String get taskRepeatsSemantics => 'Repeats';

  @override
  String get dueToday => 'Today';

  @override
  String get dueTomorrow => 'Tomorrow';

  @override
  String get dueYesterday => 'Yesterday';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String get weekdayMon => 'Mon';

  @override
  String get weekdayTue => 'Tue';

  @override
  String get weekdayWed => 'Wed';

  @override
  String get weekdayThu => 'Thu';

  @override
  String get weekdayFri => 'Fri';

  @override
  String get weekdaySat => 'Sat';

  @override
  String get weekdaySun => 'Sun';

  @override
  String get repeatNone => 'Does not repeat';

  @override
  String get repeatDaily => 'Every day';

  @override
  String get repeatWeekly => 'Every week';

  @override
  String get repeatMonthly => 'Every month';

  @override
  String get repeatWeekdays => 'On selected days';

  @override
  String get repeatExplanation =>
      'The next task appears when you complete this one.';

  @override
  String get taskEditorNewTitle => 'New task';

  @override
  String get taskEditorEditTitle => 'Task';

  @override
  String get taskMoreActions => 'More actions';

  @override
  String get taskTitleHint => 'What needs to be done?';

  @override
  String get taskDescriptionHint => 'Details (optional)';

  @override
  String get taskDueDateLabel => 'Date';

  @override
  String get taskTimeLabel => 'Time';

  @override
  String get taskNotSet => 'Not set';

  @override
  String get taskClearDate => 'Clear date';

  @override
  String get taskClearTime => 'Clear time';

  @override
  String get taskRepeatLabel => 'Repeat';

  @override
  String get taskCategoryLabel => 'Category';

  @override
  String get taskPriorityLabel => 'Priority';

  @override
  String get taskSubtasksLabel => 'Subtasks';

  @override
  String get taskSubtaskHint => 'Subtask';

  @override
  String get taskAddSubtask => 'Add subtask';

  @override
  String get taskRemoveSubtask => 'Remove subtask';

  @override
  String get taskActionCancelTask => 'Cancel task';

  @override
  String get taskActionReopen => 'Return to active';

  @override
  String get taskActionDelete => 'Delete task';

  @override
  String get taskSaveError => 'Could not save the task';

  @override
  String get taskNotFound => 'This task is not available';

  @override
  String get taskNotFoundMessage => 'It may have been deleted.';

  @override
  String get taskDiscardTitle => 'Discard changes?';

  @override
  String get taskDiscardBody => 'Your changes have not been saved.';

  @override
  String get taskKeepEditing => 'Keep editing';

  @override
  String get taskDiscard => 'Discard';

  @override
  String get taskProblemNoTitle => 'Add a title first';

  @override
  String get taskProblemTimeWithoutDate => 'Choose a date for the time';

  @override
  String get taskProblemRepeatWithoutDate => 'A repeating task needs a date';

  @override
  String get taskProblemRepeatWithoutDays =>
      'Choose at least one day of the week';

  @override
  String taskCompletedNext(String date) {
    return 'Done. Next: $date';
  }

  @override
  String taskSubtasksProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String taskCategoryDeleteBody(String name) {
    return '“$name” will be removed. Your tasks stay, they just lose this category.';
  }

  @override
  String get remindersTitle => 'Reminders';

  @override
  String get remindersNewAction => 'New reminder';

  @override
  String get remindersLoadError => 'Could not load reminders.';

  @override
  String get remindersEmptyTitle => 'No reminders yet';

  @override
  String get remindersEmptyMessage =>
      'Add a reminder, or set one inside a task.';

  @override
  String get remindersSectionUpcoming => 'Upcoming';

  @override
  String get remindersSectionOff => 'Off or finished';

  @override
  String get remindersPermNotifTitle => 'Notifications are off';

  @override
  String get remindersPermNotifBody =>
      'Without permission, reminders will not appear.';

  @override
  String get remindersPermNotifAction => 'Allow';

  @override
  String get remindersPermExactTitle => 'Exact timing is not allowed';

  @override
  String get remindersPermExactBody =>
      'Reminders may arrive a few minutes late. Allow “Alarms & reminders” for StudyTrack in system settings.';

  @override
  String get remindersPermExactAction => 'Open settings';

  @override
  String get remindersReliableTitle => 'Make reminders more reliable';

  @override
  String get remindersReliableBody =>
      'Some phones stop apps in the background. In system settings, set StudyTrack battery usage to “Unrestricted” (on Samsung: Battery → Background usage limits → remove StudyTrack from sleeping apps).';

  @override
  String get remindersTestAction => 'Send a test notification';

  @override
  String get remindersTestTitle => 'Test notification';

  @override
  String get remindersTestBody => 'If you can read this, notifications work.';

  @override
  String get reminderOff => 'Off';

  @override
  String get reminderFinished => 'Finished';

  @override
  String get reminderTaskClosed => 'Task is closed';

  @override
  String get reminderLinkedBadge => 'Task';

  @override
  String get reminderEditorNewTitle => 'New reminder';

  @override
  String get reminderEditorEditTitle => 'Reminder';

  @override
  String get reminderTitleHint => 'What to remind about?';

  @override
  String get reminderEnabledLabel => 'Enabled';

  @override
  String get reminderDelete => 'Delete reminder';

  @override
  String get reminderDeleteTitle => 'Delete this reminder?';

  @override
  String get reminderDeleteBody => 'It will be removed permanently.';

  @override
  String get reminderSaveError => 'Could not save the reminder';

  @override
  String get reminderNotFound => 'This reminder is not available';

  @override
  String get reminderNotFoundMessage =>
      'It may have been deleted, or it belongs to a task.';

  @override
  String get reminderProblemNoTitle => 'Say what to remind about';

  @override
  String get taskRemindLabel => 'Reminder';

  @override
  String get taskRemindNone => 'No reminder';

  @override
  String get taskRemindClear => 'Remove reminder';

  @override
  String get taskRemindAtDue => 'At due time';

  @override
  String get taskRemind10min => '10 min before';

  @override
  String get taskRemind1hour => '1 hour before';

  @override
  String get taskRemind1day => '1 day before';

  @override
  String get taskHasReminderSemantics => 'Has a reminder';

  @override
  String reminderNext(String when) {
    return 'Next: $when';
  }

  @override
  String get plannerTitle => 'Planner';

  @override
  String get plannerModeDay => 'Day';

  @override
  String get plannerModeWeek => 'Week';

  @override
  String get plannerModeMonth => 'Month';

  @override
  String get plannerPrevious => 'Previous';

  @override
  String get plannerNext => 'Next';

  @override
  String get plannerNothingPlanned => 'Nothing planned for this day.';

  @override
  String get plannerSectionTimed => 'Scheduled';

  @override
  String get plannerSectionUntimed => 'Any time';

  @override
  String get plannerSetTime => 'Set time';

  @override
  String get plannerClearSlot => 'Remove time';

  @override
  String get plannerOverlap => 'Overlaps with another task';

  @override
  String get taskDurationLabel => 'Duration';

  @override
  String plannerDayPlan(String day) {
    return 'Plan: $day';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHours(int hours) {
    return '$hours h';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String plannerTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
      zero: 'No tasks',
    );
    return '$_temp0';
  }

  @override
  String get journalSearchHint => 'Search journal';

  @override
  String get journalSearchClear => 'Clear search';

  @override
  String get journalCalendarTooltip => 'Calendar';

  @override
  String get journalNewAction => 'New entry';

  @override
  String get journalNewFree => 'Free entry';

  @override
  String get journalNewFreeHint => 'Write anything on your mind';

  @override
  String get journalNewStructured => 'Daily check-in';

  @override
  String get journalNewStructuredHint => 'Seven short questions about your day';

  @override
  String get journalEmptyTitle => 'No entries yet';

  @override
  String get journalEmptyMessage =>
      'Write a free entry or answer a few questions about your day.';

  @override
  String get journalNoResultsTitle => 'Nothing found';

  @override
  String get journalNoResultsMessage => 'Try different words.';

  @override
  String get journalLoadError => 'Could not load the journal.';

  @override
  String get journalEntryDeleted => 'Entry deleted';

  @override
  String get journalRestoreBlocked =>
      'Cannot restore: there is already a daily check-in for that day.';

  @override
  String get journalEditorNewFree => 'New entry';

  @override
  String get journalEditorNewStructured => 'Daily check-in';

  @override
  String get journalEditorEdit => 'Entry';

  @override
  String get journalTitleHint => 'Title (optional)';

  @override
  String get journalBodyHint => 'What is on your mind?';

  @override
  String get journalDateLabel => 'Date';

  @override
  String get journalTimeLabel => 'Time';

  @override
  String get journalDeleteTooltip => 'Delete entry';

  @override
  String get journalStructuredExists =>
      'There is already a daily check-in for this day. Pick another date.';

  @override
  String get journalNotFound => 'Entry not found';

  @override
  String get journalNotFoundMessage => 'It may have been deleted.';

  @override
  String get journalStructuredIntro =>
      'Answer what you like. Any question can be skipped.';

  @override
  String get journalQFeel => 'How do I feel?';

  @override
  String get journalQEnergy => 'What is my energy level?';

  @override
  String get journalQPlanToday => 'What do I want to do today?';

  @override
  String get journalQNews => 'What is new?';

  @override
  String get journalQWentWell => 'What went well?';

  @override
  String get journalQProud => 'What am I proud of?';

  @override
  String get journalQImprove => 'What do I want to improve?';

  @override
  String get journalScaleFeelLow => 'Bad';

  @override
  String get journalScaleFeelHigh => 'Great';

  @override
  String get journalScaleEnergyLow => 'No energy';

  @override
  String get journalScaleEnergyHigh => 'Full of energy';

  @override
  String get journalScaleNoteHint => 'Add a note (optional)';

  @override
  String get journalAnswerHint => 'You can skip this';

  @override
  String journalMoodShort(int value) {
    return 'Mood $value/5';
  }

  @override
  String journalEnergyShort(int value) {
    return 'Energy $value/5';
  }

  @override
  String get journalCalendarTitle => 'Journal calendar';

  @override
  String get journalCalendarToday => 'Today';

  @override
  String get journalMonthPrev => 'Previous month';

  @override
  String get journalMonthNext => 'Next month';

  @override
  String get journalCalendarNoEntries => 'No entries on this day';

  @override
  String get journalCalendarAdd => 'Add entry for this day';

  @override
  String get letterNoticeTitle => 'Letter to myself';

  @override
  String get letterNoticeBody => 'Your letter is ready to read.';

  @override
  String get menuLetters => 'Letter to myself';

  @override
  String get lettersEmptyTitle => 'No letters yet';

  @override
  String get lettersEmptyMessage =>
      'Write to your future self. The letter stays sealed until the time you choose.';

  @override
  String get lettersWrite => 'Write a letter';

  @override
  String get lettersSectionSealed => 'Sealed';

  @override
  String get lettersSectionReady => 'Ready to read';

  @override
  String get lettersSectionRead => 'Read';

  @override
  String get lettersLoadError => 'Could not load letters.';

  @override
  String letterOpensAt(String when) {
    return 'Opens $when';
  }

  @override
  String get letterReadyHint => 'Tap to read';

  @override
  String get letterWasRead => 'Read';

  @override
  String get letterUntitled => 'Untitled letter';

  @override
  String get letterComposeTitle => 'New letter';

  @override
  String get letterBodyHint => 'Dear me...';

  @override
  String get letterOpenLabel => 'Opens';

  @override
  String get letterPresetWeek => 'In a week';

  @override
  String get letterPresetMonth => 'In a month';

  @override
  String get letterPresetThreeMonths => 'In 3 months';

  @override
  String get letterPresetYear => 'In a year';

  @override
  String get letterTimeInPast => 'Pick a time in the future.';

  @override
  String get letterSeal => 'Seal the letter';

  @override
  String get letterSealTitle => 'Seal this letter?';

  @override
  String letterSealBody(String when) {
    return 'You will not be able to read it until $when. You can still delete it earlier.';
  }

  @override
  String get letterSealDisclaimer =>
      'This is a soft lock: the letter is stored on your phone unencrypted and the time comes from the device clock.';

  @override
  String letterSealed(String when) {
    return 'Letter sealed. It opens $when.';
  }

  @override
  String get letterLockedTitle => 'Still sealed';

  @override
  String letterLockedBody(String when) {
    return 'This letter opens $when. Until then its text stays hidden.';
  }

  @override
  String letterWritten(String when) {
    return 'Written $when';
  }

  @override
  String get letterDeleteTitle => 'Delete this letter?';

  @override
  String get letterDeleteBodySealed =>
      'You will never find out what it said. This cannot be undone.';

  @override
  String get letterDeleteBodyOpened =>
      'The letter will be deleted permanently.';

  @override
  String get letterDeleteTooltip => 'Delete letter';

  @override
  String get letterDeleted => 'Letter deleted';

  @override
  String get letterNotFound => 'Letter not found';

  @override
  String get goalsTabGoals => 'Goals';

  @override
  String get goalsTabAchievements => 'Achievements';

  @override
  String get goalNewAction => 'New goal';

  @override
  String get achievementNewAction => 'New achievement';

  @override
  String get goalsEmptyTitle => 'No goals yet';

  @override
  String get goalsEmptyMessage => 'Add a goal and break it into steps.';

  @override
  String get goalsEmptyFilteredTitle => 'No goals here';

  @override
  String get goalsEmptyFilteredMessage => 'Try another status filter.';

  @override
  String get goalsLoadError => 'Could not load goals.';

  @override
  String get goalFilterAll => 'All';

  @override
  String get goalStatusActive => 'Active';

  @override
  String get goalStatusAchieved => 'Achieved';

  @override
  String get goalStatusPaused => 'Paused';

  @override
  String get goalStatusCancelled => 'Cancelled';

  @override
  String get goalHorizonShort => 'Short-term';

  @override
  String get goalHorizonMid => 'Mid-term';

  @override
  String get goalHorizonLong => 'Long-term';

  @override
  String get goalSectionShort => 'Short-term goals';

  @override
  String get goalSectionMid => 'Mid-term goals';

  @override
  String get goalSectionLong => 'Long-term goals';

  @override
  String goalStepsProgress(int done, int total) {
    return 'Steps: $done/$total';
  }

  @override
  String goalDeadlineDue(String date) {
    return 'Due $date';
  }

  @override
  String get goalOverdue => 'Overdue';

  @override
  String get goalEditorNew => 'New goal';

  @override
  String get goalEditorEdit => 'Goal';

  @override
  String get goalTitleHint => 'What do you want to achieve?';

  @override
  String get goalDescriptionHint => 'Description (optional)';

  @override
  String get goalHorizonLabel => 'Horizon';

  @override
  String get goalDeadlineLabel => 'Deadline';

  @override
  String get goalNoDeadline => 'No deadline';

  @override
  String get goalClearDeadline => 'Clear deadline';

  @override
  String get goalStatusLabel => 'Status';

  @override
  String get goalMilestonesTitle => 'Steps';

  @override
  String get goalMilestoneAddHint => 'Add a step';

  @override
  String get goalMilestoneAdd => 'Add step';

  @override
  String get goalMilestoneDelete => 'Delete step';

  @override
  String get goalProgressLabel => 'Progress';

  @override
  String get goalProgressManualHint => 'No steps yet: set progress by hand.';

  @override
  String get goalProgressBySteps => 'Progress is the share of completed steps.';

  @override
  String get goalLinkedTasksTitle => 'Linked tasks';

  @override
  String get goalLinkedTasksNote =>
      'They are shown here but do not change progress.';

  @override
  String get goalLinkTasks => 'Link tasks';

  @override
  String get goalLinkTasksEmpty => 'No open tasks to link.';

  @override
  String get goalLinkTasksDone => 'Done';

  @override
  String get goalUnlinkTask => 'Unlink task';

  @override
  String get goalDeleted => 'Goal deleted';

  @override
  String get goalDeleteTooltip => 'Delete goal';

  @override
  String get goalNotFound => 'Goal not found';

  @override
  String get goalNotFoundMessage => 'It may have been deleted.';

  @override
  String get goalAchievedOffer => 'Goal achieved! Add it to achievements?';

  @override
  String get goalAddAchievement => 'Add';

  @override
  String get achievementAdded => 'Added to achievements';

  @override
  String get achievementsFeedTitle => 'What I have already done';

  @override
  String get achievementsEmptyTitle => 'Nothing here yet';

  @override
  String get achievementsEmptyMessage =>
      'Add an achievement or complete a goal step, and it will appear here.';

  @override
  String achievementMilestoneLine(String step) {
    return 'Step done: $step';
  }

  @override
  String get achievementEditorNew => 'New achievement';

  @override
  String get achievementEditorEdit => 'Achievement';

  @override
  String get achievementTitleHint => 'What did you achieve?';

  @override
  String get achievementDescriptionHint => 'Description (optional)';

  @override
  String get achievementNoteHint => 'Note to yourself (optional)';

  @override
  String get achievementDateLabel => 'Date';

  @override
  String get achievementDeleted => 'Achievement deleted';

  @override
  String get achievementDeleteTooltip => 'Delete achievement';

  @override
  String get achievementNotFound => 'Achievement not found';

  @override
  String get achievementNotFoundMessage => 'It may have been deleted.';

  @override
  String get menuTrash => 'Trash';

  @override
  String get trashLoadError => 'Could not load the trash.';

  @override
  String get trashEmptyTitle => 'Trash is empty';

  @override
  String trashEmptyMessage(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Deleted items stay here for $days days, then they are erased.',
      one: 'Deleted items stay here for $days day, then they are erased.',
    );
    return '$_temp0';
  }

  @override
  String trashHint(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Items are erased automatically $days days after deletion.',
      one: 'Items are erased automatically $days day after deletion.',
    );
    return '$_temp0';
  }

  @override
  String trashDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '$days day left',
      zero: 'erased soon',
    );
    return '$_temp0';
  }

  @override
  String get trashUntitled => 'Untitled';

  @override
  String get trashKindNote => 'Note';

  @override
  String get trashKindTask => 'Task';

  @override
  String get trashKindJournal => 'Journal entry';

  @override
  String get trashKindGoal => 'Goal';

  @override
  String get trashKindAchievement => 'Achievement';

  @override
  String get trashRestore => 'Restore';

  @override
  String get trashDeleteForever => 'Delete forever';

  @override
  String get trashEmptyAction => 'Empty trash';

  @override
  String get trashRestored => 'Restored';

  @override
  String get trashNotFound => 'This item is already gone.';

  @override
  String get trashDayTaken =>
      'There is already a structured entry for that day. Delete or edit it first.';

  @override
  String get trashParentDeleted => 'Restore the main task first.';

  @override
  String get trashDeletedForever => 'Deleted forever';

  @override
  String get trashEmptied => 'Trash emptied';

  @override
  String get trashActionFailed => 'Something went wrong. Please try again.';

  @override
  String get trashDeleteConfirmTitle => 'Delete forever?';

  @override
  String get trashDeleteConfirmBody => 'This cannot be undone.';

  @override
  String get trashEmptyConfirmTitle => 'Empty the trash?';

  @override
  String get trashEmptyConfirmBody =>
      'Everything in the trash will be erased forever. This cannot be undone.';

  @override
  String get analyticsLoadError => 'Could not load analytics.';

  @override
  String get analyticsEmptyTitle => 'Choose what you want to track';

  @override
  String get analyticsEmptyMessage =>
      'Pick the indicators that matter to you. You can change them at any time.';

  @override
  String get analyticsChooseTrackers => 'Choose indicators';

  @override
  String get analyticsWeeklyReview => 'Weekly review';

  @override
  String get analyticsManage => 'Indicators';

  @override
  String get trackersHint =>
      'Turn on what you want to track. Turning one off keeps its history.';

  @override
  String get trackerNewAction => 'New indicator';

  @override
  String get trackerNewTitle => 'New indicator';

  @override
  String get trackerEditTitle => 'Edit indicator';

  @override
  String get trackerNameLabel => 'Name';

  @override
  String get trackerNameRequired => 'Enter a name.';

  @override
  String get trackerRangeInvalid =>
      'The minimum must not be greater than the maximum.';

  @override
  String get trackerScaleInvalid =>
      'A scale needs whole-number limits with 2 to 10 steps, for example 1 and 5.';

  @override
  String get trackerTypeNumber => 'Number';

  @override
  String get trackerTypeScale => 'Scale';

  @override
  String get trackerTypeDuration => 'Duration';

  @override
  String get trackerTypeBoolean => 'Yes / no';

  @override
  String trackerTypeFixed(String type) {
    return 'Type: $type';
  }

  @override
  String get trackerUnitLabel => 'Unit (optional)';

  @override
  String get trackerMinLabel => 'Minimum';

  @override
  String get trackerMaxLabel => 'Maximum';

  @override
  String get trackerDeleteAction => 'Delete indicator';

  @override
  String get trackerDeleteTitle => 'Delete indicator?';

  @override
  String get trackerDeleteBody =>
      'The indicator and all its history will be deleted. This cannot be undone.';

  @override
  String get trackerNotFound => 'Indicator not found';

  @override
  String get trackerNotFoundMessage => 'It may have been deleted.';

  @override
  String get trackerNameSleep => 'Sleep';

  @override
  String get trackerNameMood => 'Mood';

  @override
  String get trackerNameEnergy => 'Energy';

  @override
  String get trackerNameWater => 'Water';

  @override
  String get trackerNameActivity => 'Physical activity';

  @override
  String get trackerNameSocialMedia => 'Social media time';

  @override
  String get trackerNameStudy => 'Study';

  @override
  String get unitHours => 'h';

  @override
  String get unitGlasses => 'glasses';

  @override
  String get unitHoursShort => 'Hours';

  @override
  String get unitMinutesShort => 'Minutes';

  @override
  String get answerYes => 'Yes';

  @override
  String get answerNo => 'No';

  @override
  String valueRange(String min, String max) {
    return 'From $min to $max';
  }

  @override
  String get analyticsValueInvalid => 'Enter a valid value.';

  @override
  String get analyticsSaveFailed => 'Could not save. Please try again.';

  @override
  String get analyticsDeleteEntry => 'Delete entry';

  @override
  String get analyticsAddEntry => 'Add value';

  @override
  String get analyticsEditEntry => 'Change value';

  @override
  String get analyticsNoEntryToday => 'Not recorded today';

  @override
  String analyticsWeekAverage(String value) {
    return 'Average over 7 days: $value';
  }

  @override
  String analyticsYesDays(int yes, int total) {
    return 'Yes on $yes of $total logged days';
  }

  @override
  String analyticsChartSemantics(String name) {
    return 'Chart: $name';
  }

  @override
  String analyticsSuggestion(String name, String value) {
    return 'From your journal: $name $value. Add it?';
  }

  @override
  String get analyticsSuggestionConfirm => 'Add';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Month';

  @override
  String get periodPrevious => 'Previous period';

  @override
  String get periodNext => 'Next period';

  @override
  String get analyticsHistory => 'History';

  @override
  String get analyticsAddOtherDay => 'Other day';

  @override
  String get analyticsNoEntriesInPeriod => 'No entries in this period.';

  @override
  String get analyticsCompareNone =>
      'Not enough data to compare with the previous period.';

  @override
  String get analyticsCompareSame =>
      'About the same as in the previous period.';

  @override
  String analyticsCompareMore(String delta) {
    return 'The average is $delta higher than in the previous period.';
  }

  @override
  String analyticsCompareLess(String delta) {
    return 'The average is $delta lower than in the previous period.';
  }

  @override
  String analyticsCompareYesMore(int n) {
    return '$n more days with “yes” than in the previous period.';
  }

  @override
  String analyticsCompareYesLess(int n) {
    return '$n fewer days with “yes” than in the previous period.';
  }

  @override
  String get analyticsStatAverage => 'Average';

  @override
  String get analyticsStatMin => 'Minimum';

  @override
  String get analyticsStatMax => 'Maximum';

  @override
  String get analyticsStatEntries => 'Days logged';

  @override
  String get analyticsStatYesDays => 'Days with “yes”';

  @override
  String get reviewEmptyTitle => 'Nothing here yet';

  @override
  String get reviewEmptyMessage =>
      'Entries for this week will appear here as you use the app.';

  @override
  String get reviewTrackersTitle => 'Indicators';

  @override
  String reviewTrackerAverage(String name, String value) {
    return '$name: average $value';
  }

  @override
  String reviewTrackerDays(String name, int yes, int total) {
    return '$name: $yes of $total days';
  }

  @override
  String reviewTrackerNoData(String name) {
    return '$name: no entries';
  }

  @override
  String reviewTasksTitle(int count) {
    return 'Tasks completed: $count';
  }

  @override
  String reviewMilestonesTitle(int count) {
    return 'Goal steps completed: $count';
  }

  @override
  String reviewMilestoneLine(String step, String goal) {
    return '$step — $goal';
  }

  @override
  String get reviewAchievementsTitle => 'Achievements';

  @override
  String get reviewProudTitle => 'What I am proud of';

  @override
  String get reviewImproveTitle => 'What I want to improve';

  @override
  String reviewAndMore(int n) {
    return 'and $n more';
  }

  @override
  String get homeLoadError => 'Could not load the home screen.';

  @override
  String get homeActionFailed => 'Something went wrong. Please try again.';

  @override
  String get homeGreetingMorning => 'Good morning';

  @override
  String get homeGreetingAfternoon => 'Good afternoon';

  @override
  String get homeGreetingEvening => 'Good evening';

  @override
  String get homeGreetingNight => 'Good night';

  @override
  String homeGreetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get homeOnboardingTitle => 'Where shall we start?';

  @override
  String get homeOnboardingMessage =>
      'Pick one small step. Everything stays on your device.';

  @override
  String get homeOnboardTask => 'Add a task';

  @override
  String get homeOnboardTaskHint => 'Something you plan to do';

  @override
  String get homeOnboardJournal => 'Write in the journal';

  @override
  String get homeOnboardJournalHint => 'A few words about your day';

  @override
  String get homeOnboardGoal => 'Set a goal';

  @override
  String get homeOnboardGoalHint => 'Something you want to achieve';

  @override
  String get homeTodayTitle => 'Today';

  @override
  String homeTodayCount(int done, int total) {
    return '$done of $total';
  }

  @override
  String homeTodayMore(int n) {
    return '+ $n more';
  }

  @override
  String get homeTodayEmpty => 'Nothing planned for today.';

  @override
  String get homeTodayAllDone => 'Everything planned for today is done.';

  @override
  String get homeAddTask => 'Add a task';

  @override
  String get homeTaskDone => 'Mark as done';

  @override
  String get homeNextReminder => 'Next reminder';

  @override
  String get homeQuickJournal => 'Journal entry';

  @override
  String get homeQuickNote => 'Note';

  @override
  String get homeQuickTask => 'Task';

  @override
  String get homeQuickTracker => 'Indicator';

  @override
  String get homeStateTitle => 'How are you today?';

  @override
  String get homeMood => 'Mood';

  @override
  String get homeEnergy => 'Energy';

  @override
  String get homeGoalsTitle => 'My goals';

  @override
  String homeGoalPercent(int progress) {
    return '$progress%';
  }

  @override
  String get homeAchievementTitle => 'Recent achievement';

  @override
  String get settingsNameSection => 'Your name';

  @override
  String get settingsNameHint => 'Optional';

  @override
  String get settingsNameHelp => 'Shown in the greeting on the home screen.';

  @override
  String get settingsDataSection => 'Data and privacy';

  @override
  String get dataExportTitle => 'Save a backup';

  @override
  String get dataExportSubtitle => 'Send a file to a place you choose';

  @override
  String get dataRestoreTitle => 'Restore from a backup';

  @override
  String get dataRestoreSubtitle => 'Replaces everything on this device';

  @override
  String get dataDeleteTitle => 'Delete all data';

  @override
  String get dataDeleteSubtitle => 'Notes, tasks, journal, goals and the rest';

  @override
  String get dataExportWarnTitle => 'Keep the backup file safe';

  @override
  String get dataExportWarnBody =>
      'The file contains everything you wrote, including your journal and letters to yourself, as plain text. It is not encrypted. Anyone who gets the file can read it, so send it only to a place you trust.';

  @override
  String get dataContinue => 'Continue';

  @override
  String get dataCancel => 'Cancel';

  @override
  String get dataExportFailed => 'Could not create the backup.';

  @override
  String get dataRestoreConfirmTitle => 'Replace current data?';

  @override
  String dataRestoreConfirmBody(
    String date,
    int notes,
    int tasks,
    int journal,
    int letters,
    int goals,
  ) {
    return 'Backup from $date: notes $notes, tasks $tasks, journal entries $journal, letters $letters, goals $goals. Everything now on this device will be replaced. Sealed letters stay sealed until their time.';
  }

  @override
  String get dataRestoreReplace => 'Replace';

  @override
  String get dataRestored => 'Data restored.';

  @override
  String get dataRestoreFailed =>
      'Could not restore. Your current data was not changed.';

  @override
  String get dataProblemNotJson => 'This file is not a backup.';

  @override
  String get dataProblemNotBackup => 'This is not a StudyTrack backup.';

  @override
  String get dataProblemUnsupported => 'This backup has an unknown format.';

  @override
  String get dataProblemNewer =>
      'This backup was made by a newer version of the app. Update the app first.';

  @override
  String get dataProblemInvalid => 'The backup file is damaged.';

  @override
  String get dataDeleteConfirm1Title => 'Delete all data?';

  @override
  String get dataDeleteConfirm1Body =>
      'Notes, tasks, reminders, journal, letters, goals, achievements, indicators and the trash will be erased. Language, theme and name stay.';

  @override
  String get dataDeleteConfirm2Title => 'This cannot be undone';

  @override
  String get dataDeleteConfirm2Body =>
      'If you have no backup, the data will be gone for good. Delete everything?';

  @override
  String get dataDeleteKeep => 'Keep data';

  @override
  String get dataDeleteAll => 'Delete everything';

  @override
  String get dataDeleted => 'All data deleted.';

  @override
  String get notificationChannelName => 'Reminders';

  @override
  String get notificationChannelDescription =>
      'Tasks, reminders and letters to yourself';

  @override
  String get remindersWebNoteTitle => 'Reminders work inside the app';

  @override
  String get remindersWebNoteBody =>
      'This version cannot show pop-up notifications while the app is closed. Open the app to see what is due.';

  @override
  String get remindersWinNoteTitle =>
      'Notifications arrive while the program is running';

  @override
  String get remindersWinNoteBody =>
      'The close button does not quit the program: it hides it in the tray icon near the clock, and reminders keep arriving. To quit completely, right-click the icon and choose Quit.';

  @override
  String get trayTooltip => 'StudyTrack';

  @override
  String get trayOpen => 'Open StudyTrack';

  @override
  String get trayAutostart => 'Start with Windows';

  @override
  String get trayQuit => 'Quit';
}
