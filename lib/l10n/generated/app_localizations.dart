import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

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
    Locale('hi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'NoteCalc'**
  String get appTitle;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @folders.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get folders;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @trash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get trash;

  /// No description provided for @newNote.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get newNote;

  /// No description provided for @newAction.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newAction;

  /// No description provided for @newFolder.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get newFolder;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @allTags.
  ///
  /// In en, this message translates to:
  /// **'All tags'**
  String get allTags;

  /// No description provided for @unfiled.
  ///
  /// In en, this message translates to:
  /// **'Unfiled'**
  String get unfiled;

  /// No description provided for @untitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get untitled;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @closeSelection.
  ///
  /// In en, this message translates to:
  /// **'Close selection'**
  String get closeSelection;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @moveToFolder.
  ///
  /// In en, this message translates to:
  /// **'Move to folder'**
  String get moveToFolder;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pin;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @notesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No notes} =1{1 note} other{{count} notes}}'**
  String notesCount(int count);

  /// No description provided for @resultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No results} =1{1 result} other{{count} results}}'**
  String resultsCount(int count);

  /// No description provided for @lineCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line} other{{count} lines}}'**
  String lineCount(int count);

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days} {days, plural, =1{day} other{days}} left'**
  String daysLeft(int days);

  /// No description provided for @searchNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes.'**
  String get searchNotesHint;

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get recentSearches;

  /// No description provided for @recentSearchesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your recent searches will appear here.'**
  String get recentSearchesEmpty;

  /// No description provided for @noResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsTitle;

  /// No description provided for @noResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different word, or check your spelling.'**
  String get noResultsBody;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @searchAgainFor.
  ///
  /// In en, this message translates to:
  /// **'Search again for {query}'**
  String searchAgainFor(String query);

  /// No description provided for @somethingWentWrongTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrongTitle;

  /// No description provided for @somethingWentWrongBody.
  ///
  /// In en, this message translates to:
  /// **'Your notes are safe. Close this screen and try again.'**
  String get somethingWentWrongBody;

  /// No description provided for @databaseErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not load your notes. Your notes are safe, please try again.'**
  String get databaseErrorMessage;

  /// No description provided for @noFoldersTitle.
  ///
  /// In en, this message translates to:
  /// **'No folders yet'**
  String get noFoldersTitle;

  /// No description provided for @noFoldersBody.
  ///
  /// In en, this message translates to:
  /// **'Organise your notes into folders to keep things tidy.'**
  String get noFoldersBody;

  /// No description provided for @createFirstFolder.
  ///
  /// In en, this message translates to:
  /// **'Create first folder'**
  String get createFirstFolder;

  /// No description provided for @folderName.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get folderName;

  /// No description provided for @emoji.
  ///
  /// In en, this message translates to:
  /// **'Emoji'**
  String get emoji;

  /// No description provided for @chooseEmoji.
  ///
  /// In en, this message translates to:
  /// **'Choose emoji'**
  String get chooseEmoji;

  /// No description provided for @colour.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get colour;

  /// No description provided for @createFolder.
  ///
  /// In en, this message translates to:
  /// **'Create folder'**
  String get createFolder;

  /// No description provided for @editFolder.
  ///
  /// In en, this message translates to:
  /// **'Edit folder'**
  String get editFolder;

  /// No description provided for @deleteFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete folder?'**
  String get deleteFolderTitle;

  /// No description provided for @deleteFolderBody.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? This cannot be undone.'**
  String deleteFolderBody(String name);

  /// No description provided for @deleteFolderWithNotesBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" has {count, plural, =1{1 note} other{{count} notes}}. They will be moved to Unfiled.'**
  String deleteFolderWithNotesBody(String name, int count);

  /// No description provided for @trashEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Trash is empty'**
  String get trashEmptyTitle;

  /// No description provided for @trashEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Deleted notes stay here for 30 days before they go away.'**
  String get trashEmptyBody;

  /// No description provided for @noteRestored.
  ///
  /// In en, this message translates to:
  /// **'Note restored'**
  String get noteRestored;

  /// No description provided for @deleteForever.
  ///
  /// In en, this message translates to:
  /// **'Delete forever'**
  String get deleteForever;

  /// No description provided for @deleteForeverTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete forever?'**
  String get deleteForeverTitle;

  /// No description provided for @deleteForeverBody.
  ///
  /// In en, this message translates to:
  /// **'This note cannot be recovered after it is deleted.'**
  String get deleteForeverBody;

  /// No description provided for @emptyTrash.
  ///
  /// In en, this message translates to:
  /// **'Empty trash'**
  String get emptyTrash;

  /// No description provided for @emptyTrashTitle.
  ///
  /// In en, this message translates to:
  /// **'Empty trash?'**
  String get emptyTrashTitle;

  /// No description provided for @emptyTrashBody.
  ///
  /// In en, this message translates to:
  /// **'Every note in the trash will be deleted forever.'**
  String get emptyTrashBody;

  /// No description provided for @trashEmptied.
  ///
  /// In en, this message translates to:
  /// **'Trash emptied'**
  String get trashEmptied;

  /// No description provided for @deletedToday.
  ///
  /// In en, this message translates to:
  /// **'Deleted today - purges soon'**
  String get deletedToday;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @pureBlackDark.
  ///
  /// In en, this message translates to:
  /// **'Pure black dark mode'**
  String get pureBlackDark;

  /// No description provided for @pureBlackDarkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'True-black background when dark theme is active'**
  String get pureBlackDarkSubtitle;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @autoLockPrivateNotes.
  ///
  /// In en, this message translates to:
  /// **'Auto-lock private notes'**
  String get autoLockPrivateNotes;

  /// No description provided for @autoLockPrivateNotesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Close an open locked note after you leave the app'**
  String get autoLockPrivateNotesSubtitle;

  /// No description provided for @notesSection.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesSection;

  /// No description provided for @sortNotesBy.
  ///
  /// In en, this message translates to:
  /// **'Sort notes by'**
  String get sortNotesBy;

  /// No description provided for @sortDirection.
  ///
  /// In en, this message translates to:
  /// **'Sort direction'**
  String get sortDirection;

  /// No description provided for @defaultFolder.
  ///
  /// In en, this message translates to:
  /// **'Default folder for new notes'**
  String get defaultFolder;

  /// No description provided for @defaultFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Default folder'**
  String get defaultFolderTitle;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @newNotesUnfiled.
  ///
  /// In en, this message translates to:
  /// **'New notes stay unfiled'**
  String get newNotesUnfiled;

  /// No description provided for @formatting.
  ///
  /// In en, this message translates to:
  /// **'Formatting'**
  String get formatting;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency symbol'**
  String get currency;

  /// No description provided for @numberGrouping.
  ///
  /// In en, this message translates to:
  /// **'Number grouping'**
  String get numberGrouping;

  /// No description provided for @indian.
  ///
  /// In en, this message translates to:
  /// **'Indian'**
  String get indian;

  /// No description provided for @international.
  ///
  /// In en, this message translates to:
  /// **'International'**
  String get international;

  /// No description provided for @data.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get data;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get backupRestore;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Works fully offline. No account required.'**
  String get offline;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @immediately.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get immediately;

  /// No description provided for @after30Seconds.
  ///
  /// In en, this message translates to:
  /// **'After 30 seconds'**
  String get after30Seconds;

  /// No description provided for @after2Minutes.
  ///
  /// In en, this message translates to:
  /// **'After 2 minutes'**
  String get after2Minutes;

  /// No description provided for @recommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get recommended;

  /// No description provided for @lastModified.
  ///
  /// In en, this message translates to:
  /// **'Last modified'**
  String get lastModified;

  /// No description provided for @dateCreated.
  ///
  /// In en, this message translates to:
  /// **'Date created'**
  String get dateCreated;

  /// No description provided for @titleSort.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleSort;

  /// No description provided for @sortAscending.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get sortAscending;

  /// No description provided for @sortDescending.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get sortDescending;

  /// No description provided for @lockImmediatelySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Lock as soon as the app is backgrounded'**
  String get lockImmediatelySubtitle;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @amountCopied.
  ///
  /// In en, this message translates to:
  /// **'Amount copied'**
  String get amountCopied;

  /// No description provided for @totalCopied.
  ///
  /// In en, this message translates to:
  /// **'Total copied'**
  String get totalCopied;

  /// No description provided for @notePinned.
  ///
  /// In en, this message translates to:
  /// **'Note pinned'**
  String get notePinned;

  /// No description provided for @noteUnpinned.
  ///
  /// In en, this message translates to:
  /// **'Note unpinned'**
  String get noteUnpinned;

  /// No description provided for @noteDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Note duplicated'**
  String get noteDuplicated;

  /// No description provided for @couldNotSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Could not save changes. Your notes are safe.'**
  String get couldNotSaveChanges;

  /// No description provided for @noteMoved.
  ///
  /// In en, this message translates to:
  /// **'Note moved'**
  String get noteMoved;

  /// No description provided for @noteLocked.
  ///
  /// In en, this message translates to:
  /// **'Note locked'**
  String get noteLocked;

  /// No description provided for @noteUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Note unlocked'**
  String get noteUnlocked;

  /// No description provided for @noteMovedToTrash.
  ///
  /// In en, this message translates to:
  /// **'Note moved to trash'**
  String get noteMovedToTrash;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @addTag.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get addTag;

  /// No description provided for @tag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get tag;

  /// No description provided for @unpinNote.
  ///
  /// In en, this message translates to:
  /// **'Unpin note'**
  String get unpinNote;

  /// No description provided for @pinNote.
  ///
  /// In en, this message translates to:
  /// **'Pin note'**
  String get pinNote;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @lock.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get lock;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @moveToTrash.
  ///
  /// In en, this message translates to:
  /// **'Move to trash'**
  String get moveToTrash;

  /// No description provided for @thisNoteLocked.
  ///
  /// In en, this message translates to:
  /// **'This note is locked'**
  String get thisNoteLocked;

  /// No description provided for @lockedNoteBody.
  ///
  /// In en, this message translates to:
  /// **'Unlock with your device biometrics or PIN to view its contents.'**
  String get lockedNoteBody;

  /// No description provided for @unlockDescription.
  ///
  /// In en, this message translates to:
  /// **'Unlock with your device biometrics or PIN to view its contents.'**
  String get unlockDescription;

  /// No description provided for @unlockAction.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlockAction;

  /// No description provided for @authenticationRequired.
  ///
  /// In en, this message translates to:
  /// **'Authentication required to {action} this note'**
  String authenticationRequired(String action);

  /// No description provided for @copyTotal.
  ///
  /// In en, this message translates to:
  /// **'Copy total'**
  String get copyTotal;

  /// No description provided for @coffeeHint.
  ///
  /// In en, this message translates to:
  /// **'coffee 150.'**
  String get coffeeHint;

  /// No description provided for @backupAndRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get backupAndRestore;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @backupDescription.
  ///
  /// In en, this message translates to:
  /// **'Copy every note, folder, tag, custom emoji and setting into a single JSON file. Trashed notes are included.'**
  String get backupDescription;

  /// No description provided for @backupWarning.
  ///
  /// In en, this message translates to:
  /// **'Backups are not encrypted. Locked notes are stored as-is.'**
  String get backupWarning;

  /// No description provided for @createBackup.
  ///
  /// In en, this message translates to:
  /// **'Create backup'**
  String get createBackup;

  /// No description provided for @restoreFromFile.
  ///
  /// In en, this message translates to:
  /// **'Restore from file'**
  String get restoreFromFile;

  /// No description provided for @whatIsIncluded.
  ///
  /// In en, this message translates to:
  /// **'What is included'**
  String get whatIsIncluded;

  /// No description provided for @includedNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes, including locked notes and the trash'**
  String get includedNotes;

  /// No description provided for @includedFolders.
  ///
  /// In en, this message translates to:
  /// **'Folders, tags and note-tag links'**
  String get includedFolders;

  /// No description provided for @includedSettings.
  ///
  /// In en, this message translates to:
  /// **'Custom emoji and all app settings'**
  String get includedSettings;

  /// No description provided for @includedSchema.
  ///
  /// In en, this message translates to:
  /// **'Schema version and app version, for compatibility'**
  String get includedSchema;

  /// No description provided for @restoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get restoreBackup;

  /// No description provided for @restoreSummary.
  ///
  /// In en, this message translates to:
  /// **'This file has {notes} notes and {folders} folders, exported {date}.'**
  String restoreSummary(int notes, int folders, String date);

  /// No description provided for @mergeDescription.
  ///
  /// In en, this message translates to:
  /// **'Merge keeps your current notes and adds the backup. Replace deletes everything first.'**
  String get mergeDescription;

  /// No description provided for @merge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get merge;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @restoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring backup.'**
  String get restoring;

  /// No description provided for @restoreComplete.
  ///
  /// In en, this message translates to:
  /// **'Restore complete'**
  String get restoreComplete;

  /// No description provided for @restoredSummary.
  ///
  /// In en, this message translates to:
  /// **'{notes} notes and {folders} folders restored.'**
  String restoredSummary(int notes, int folders);

  /// No description provided for @backupReady.
  ///
  /// In en, this message translates to:
  /// **'Backup ready: {notes} notes, {folders} folders.'**
  String backupReady(int notes, int folders);

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed'**
  String get backupFailed;

  /// No description provided for @couldNotOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Could not open the file'**
  String get couldNotOpenFile;

  /// No description provided for @cannotRestore.
  ///
  /// In en, this message translates to:
  /// **'Cannot restore this file'**
  String get cannotRestore;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed'**
  String get restoreFailed;

  /// No description provided for @backupSubject.
  ///
  /// In en, this message translates to:
  /// **'NoteCalc backup'**
  String get backupSubject;

  /// No description provided for @backupFileLabel.
  ///
  /// In en, this message translates to:
  /// **'NoteCalc backup'**
  String get backupFileLabel;

  /// No description provided for @emojiDictionary.
  ///
  /// In en, this message translates to:
  /// **'Emoji dictionary'**
  String get emojiDictionary;

  /// No description provided for @tryIt.
  ///
  /// In en, this message translates to:
  /// **'Try it'**
  String get tryIt;

  /// No description provided for @typeLineToPreview.
  ///
  /// In en, this message translates to:
  /// **'Type a line to preview it'**
  String get typeLineToPreview;

  /// No description provided for @customEntries.
  ///
  /// In en, this message translates to:
  /// **'Custom entries'**
  String get customEntries;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @noCustomEntries.
  ///
  /// In en, this message translates to:
  /// **'No custom entries yet. Add a keyword to give it your own emoji.'**
  String get noCustomEntries;

  /// No description provided for @customOverride.
  ///
  /// In en, this message translates to:
  /// **'Custom override'**
  String get customOverride;

  /// No description provided for @resetCustomEntries.
  ///
  /// In en, this message translates to:
  /// **'Reset custom entries'**
  String get resetCustomEntries;

  /// No description provided for @builtInKeywords.
  ///
  /// In en, this message translates to:
  /// **'Built-in keywords'**
  String get builtInKeywords;

  /// No description provided for @searchKeywordsHint.
  ///
  /// In en, this message translates to:
  /// **'Search keywords or emoji'**
  String get searchKeywordsHint;

  /// No description provided for @customEntriesWin.
  ///
  /// In en, this message translates to:
  /// **'Custom entries always win over built-ins.'**
  String get customEntriesWin;

  /// No description provided for @newCustomEntry.
  ///
  /// In en, this message translates to:
  /// **'New custom entry'**
  String get newCustomEntry;

  /// No description provided for @editCustomEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit custom entry'**
  String get editCustomEntry;

  /// No description provided for @deleteCustomEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete custom entry?'**
  String get deleteCustomEntryTitle;

  /// No description provided for @deleteCustomEntryBody.
  ///
  /// In en, this message translates to:
  /// **'\"{keyword}\" will fall back to its built-in emoji, if it has one.'**
  String deleteCustomEntryBody(String keyword);

  /// No description provided for @customEntryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Custom entry deleted'**
  String get customEntryDeleted;

  /// No description provided for @keywordExists.
  ///
  /// In en, this message translates to:
  /// **'Keyword \"{keyword}\" already exists'**
  String keywordExists(String keyword);

  /// No description provided for @customEntryAdded.
  ///
  /// In en, this message translates to:
  /// **'Custom entry added'**
  String get customEntryAdded;

  /// No description provided for @customEntryUpdated.
  ///
  /// In en, this message translates to:
  /// **'Custom entry updated'**
  String get customEntryUpdated;

  /// No description provided for @resetCustomEntriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset custom entries?'**
  String get resetCustomEntriesTitle;

  /// No description provided for @resetCustomEntriesBody.
  ///
  /// In en, this message translates to:
  /// **'Every custom keyword mapping will be removed. Built-ins stay.'**
  String get resetCustomEntriesBody;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @customEntriesReset.
  ///
  /// In en, this message translates to:
  /// **'Custom entries reset'**
  String get customEntriesReset;

  /// No description provided for @keywordHint.
  ///
  /// In en, this message translates to:
  /// **'Keyword (e.g. chai)'**
  String get keywordHint;

  /// No description provided for @addEntry.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get addEntry;

  /// No description provided for @overridden.
  ///
  /// In en, this message translates to:
  /// **'Overridden'**
  String get overridden;

  /// No description provided for @exportNote.
  ///
  /// In en, this message translates to:
  /// **'Export note'**
  String get exportNote;

  /// No description provided for @exportNoteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share a copy of \"{title}\"'**
  String exportNoteSubtitle(String title);

  /// No description provided for @shareAsText.
  ///
  /// In en, this message translates to:
  /// **'Share as text'**
  String get shareAsText;

  /// No description provided for @shareAsTextSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Emoji, text and amounts with the total'**
  String get shareAsTextSubtitle;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export as PDF'**
  String get exportPdf;

  /// No description provided for @exportPdfSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A clean table with the app fonts embedded'**
  String get exportPdfSubtitle;

  /// No description provided for @exportImage.
  ///
  /// In en, this message translates to:
  /// **'Export as image'**
  String get exportImage;

  /// No description provided for @exportImageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A themed card saved as a 3x PNG'**
  String get exportImageSubtitle;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export as CSV'**
  String get exportCsv;

  /// No description provided for @exportCsvSubtitle.
  ///
  /// In en, this message translates to:
  /// **'One row per line plus a total row'**
  String get exportCsvSubtitle;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportFailed(String error);

  /// No description provided for @shareImageFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share the image: {error}'**
  String shareImageFailed(String error);

  /// No description provided for @preparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing.'**
  String get preparing;

  /// No description provided for @shareImage.
  ///
  /// In en, this message translates to:
  /// **'Share image'**
  String get shareImage;

  /// No description provided for @madeWithNoteCalc.
  ///
  /// In en, this message translates to:
  /// **'Made with NoteCalc'**
  String get madeWithNoteCalc;

  /// No description provided for @setupScreenLock.
  ///
  /// In en, this message translates to:
  /// **'Set up a screen lock'**
  String get setupScreenLock;

  /// No description provided for @setupScreenLockBody.
  ///
  /// In en, this message translates to:
  /// **'Private notes are protected by your device biometrics or PIN, pattern or passcode. This device has no secure screen lock yet.'**
  String get setupScreenLockBody;

  /// No description provided for @setupScreenLockHint.
  ///
  /// In en, this message translates to:
  /// **'Set one up in system settings, then try again.'**
  String get setupScreenLockHint;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @openDeviceSettingsMessage.
  ///
  /// In en, this message translates to:
  /// **'Open your device settings and set a PIN, pattern or password.'**
  String get openDeviceSettingsMessage;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m ago'**
  String minutesAgo(int minutes);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{hours}h ago'**
  String hoursAgo(int hours);

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days}d ago'**
  String daysAgo(int days);

  /// No description provided for @weeksAgo.
  ///
  /// In en, this message translates to:
  /// **'{weeks}w ago'**
  String weeksAgo(int weeks);

  /// No description provided for @emojiLabel.
  ///
  /// In en, this message translates to:
  /// **'Emoji {emoji}'**
  String emojiLabel(String emoji);

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount {amount}'**
  String amountLabel(String amount);

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total {total}'**
  String totalLabel(String total);

  /// No description provided for @lockedNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Locked note'**
  String get lockedNoteLabel;

  /// No description provided for @moreLines.
  ///
  /// In en, this message translates to:
  /// **'+{count} more {count, plural, =1{line} other{lines}}'**
  String moreLines(int count);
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
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
