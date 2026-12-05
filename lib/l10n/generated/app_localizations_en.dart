// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'NoteCalc';

  @override
  String get notes => 'Notes';

  @override
  String get search => 'Search';

  @override
  String get folders => 'Folders';

  @override
  String get settings => 'Settings';

  @override
  String get trash => 'Trash';

  @override
  String get newNote => 'New note';

  @override
  String get newAction => 'New';

  @override
  String get newFolder => 'New folder';

  @override
  String get all => 'All';

  @override
  String get allTags => 'All tags';

  @override
  String get unfiled => 'Unfiled';

  @override
  String get untitled => 'Untitled';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get done => 'Done';

  @override
  String get close => 'Close';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get retry => 'Try again';

  @override
  String get closeSelection => 'Close selection';

  @override
  String get selectAll => 'Select all';

  @override
  String get moveToFolder => 'Move to folder';

  @override
  String get pin => 'Pin';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String notesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
      zero: 'No notes',
    );
    return '$_temp0';
  }

  @override
  String resultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String lineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines',
      one: '1 line',
    );
    return '$_temp0';
  }

  @override
  String daysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$days $_temp0 left';
  }

  @override
  String get searchNotesHint => 'Search notes.';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String get recentSearchesEmpty => 'Your recent searches will appear here.';

  @override
  String get noResultsTitle => 'No results found';

  @override
  String get noResultsBody => 'Try a different word, or check your spelling.';

  @override
  String get clearSearch => 'Clear search';

  @override
  String searchAgainFor(String query) {
    return 'Search again for $query';
  }

  @override
  String get somethingWentWrongTitle => 'Something went wrong';

  @override
  String get somethingWentWrongBody =>
      'Your notes are safe. Close this screen and try again.';

  @override
  String get databaseErrorMessage =>
      'Could not load your notes. Your notes are safe, please try again.';

  @override
  String get noFoldersTitle => 'No folders yet';

  @override
  String get noFoldersBody =>
      'Organise your notes into folders to keep things tidy.';

  @override
  String get createFirstFolder => 'Create first folder';

  @override
  String get folderName => 'Folder name';

  @override
  String get emoji => 'Emoji';

  @override
  String get chooseEmoji => 'Choose emoji';

  @override
  String get colour => 'Colour';

  @override
  String get createFolder => 'Create folder';

  @override
  String get editFolder => 'Edit folder';

  @override
  String get deleteFolderTitle => 'Delete folder?';

  @override
  String deleteFolderBody(String name) {
    return 'Delete \"$name\"? This cannot be undone.';
  }

  @override
  String deleteFolderWithNotesBody(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
    );
    return '\"$name\" has $_temp0. They will be moved to Unfiled.';
  }

  @override
  String get trashEmptyTitle => 'Trash is empty';

  @override
  String get trashEmptyBody =>
      'Deleted notes stay here for 30 days before they go away.';

  @override
  String get noteRestored => 'Note restored';

  @override
  String get deleteForever => 'Delete forever';

  @override
  String get deleteForeverTitle => 'Delete forever?';

  @override
  String get deleteForeverBody =>
      'This note cannot be recovered after it is deleted.';

  @override
  String get emptyTrash => 'Empty trash';

  @override
  String get emptyTrashTitle => 'Empty trash?';

  @override
  String get emptyTrashBody =>
      'Every note in the trash will be deleted forever.';

  @override
  String get trashEmptied => 'Trash emptied';

  @override
  String get deletedToday => 'Deleted today - purges soon';

  @override
  String get restore => 'Restore';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get system => 'System';

  @override
  String get pureBlackDark => 'Pure black dark mode';

  @override
  String get pureBlackDarkSubtitle =>
      'True-black background when dark theme is active';

  @override
  String get security => 'Security';

  @override
  String get autoLockPrivateNotes => 'Auto-lock private notes';

  @override
  String get autoLockPrivateNotesSubtitle =>
      'Close an open locked note after you leave the app';

  @override
  String get notesSection => 'Notes';

  @override
  String get sortNotesBy => 'Sort notes by';

  @override
  String get sortDirection => 'Sort direction';

  @override
  String get defaultFolder => 'Default folder for new notes';

  @override
  String get defaultFolderTitle => 'Default folder';

  @override
  String get none => 'None';

  @override
  String get newNotesUnfiled => 'New notes stay unfiled';

  @override
  String get formatting => 'Formatting';

  @override
  String get currency => 'Currency symbol';

  @override
  String get numberGrouping => 'Number grouping';

  @override
  String get indian => 'Indian';

  @override
  String get international => 'International';

  @override
  String get data => 'Data';

  @override
  String get backupRestore => 'Backup & restore';

  @override
  String get about => 'About';

  @override
  String get version => 'Version';

  @override
  String get offline => 'Works fully offline. No account required.';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get immediately => 'Immediately';

  @override
  String get after30Seconds => 'After 30 seconds';

  @override
  String get after2Minutes => 'After 2 minutes';

  @override
  String get recommended => 'Recommended';

  @override
  String get lastModified => 'Last modified';

  @override
  String get dateCreated => 'Date created';

  @override
  String get titleSort => 'Title';

  @override
  String get sortAscending => 'Ascending';

  @override
  String get sortDescending => 'Descending';

  @override
  String get lockImmediatelySubtitle =>
      'Lock as soon as the app is backgrounded';

  @override
  String get total => 'Total';

  @override
  String get amountCopied => 'Amount copied';

  @override
  String get totalCopied => 'Total copied';

  @override
  String get notePinned => 'Note pinned';

  @override
  String get noteUnpinned => 'Note unpinned';

  @override
  String get noteDuplicated => 'Note duplicated';

  @override
  String get couldNotSaveChanges =>
      'Could not save changes. Your notes are safe.';

  @override
  String get noteMoved => 'Note moved';

  @override
  String get noteLocked => 'Note locked';

  @override
  String get noteUnlocked => 'Note unlocked';

  @override
  String get noteMovedToTrash => 'Note moved to trash';

  @override
  String get undo => 'Undo';

  @override
  String get addTag => 'Add tag';

  @override
  String get tag => 'Tag';

  @override
  String get unpinNote => 'Unpin note';

  @override
  String get pinNote => 'Pin note';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get export => 'Export';

  @override
  String get lock => 'Lock';

  @override
  String get unlock => 'Unlock';

  @override
  String get moveToTrash => 'Move to trash';

  @override
  String get thisNoteLocked => 'This note is locked';

  @override
  String get lockedNoteBody =>
      'Unlock with your device biometrics or PIN to view its contents.';

  @override
  String get unlockDescription =>
      'Unlock with your device biometrics or PIN to view its contents.';

  @override
  String get unlockAction => 'Unlock';

  @override
  String authenticationRequired(String action) {
    return 'Authentication required to $action this note';
  }

  @override
  String get copyTotal => 'Copy total';

  @override
  String get coffeeHint => 'coffee 150.';

  @override
  String get backupAndRestore => 'Backup & restore';

  @override
  String get backup => 'Backup';

  @override
  String get backupDescription =>
      'Copy every note, folder, tag, custom emoji and setting into a single JSON file. Trashed notes are included.';

  @override
  String get backupWarning =>
      'Backups are not encrypted. Locked notes are stored as-is.';

  @override
  String get createBackup => 'Create backup';

  @override
  String get restoreFromFile => 'Restore from file';

  @override
  String get whatIsIncluded => 'What is included';

  @override
  String get includedNotes => 'Notes, including locked notes and the trash';

  @override
  String get includedFolders => 'Folders, tags and note-tag links';

  @override
  String get includedSettings => 'Custom emoji and all app settings';

  @override
  String get includedSchema =>
      'Schema version and app version, for compatibility';

  @override
  String get restoreBackup => 'Restore backup';

  @override
  String restoreSummary(int notes, int folders, String date) {
    return 'This file has $notes notes and $folders folders, exported $date.';
  }

  @override
  String get mergeDescription =>
      'Merge keeps your current notes and adds the backup. Replace deletes everything first.';

  @override
  String get merge => 'Merge';

  @override
  String get replace => 'Replace';

  @override
  String get restoring => 'Restoring backup.';

  @override
  String get restoreComplete => 'Restore complete';

  @override
  String restoredSummary(int notes, int folders) {
    return '$notes notes and $folders folders restored.';
  }

  @override
  String backupReady(int notes, int folders) {
    return 'Backup ready: $notes notes, $folders folders.';
  }

  @override
  String get backupFailed => 'Backup failed';

  @override
  String get couldNotOpenFile => 'Could not open the file';

  @override
  String get cannotRestore => 'Cannot restore this file';

  @override
  String get restoreFailed => 'Restore failed';

  @override
  String get backupSubject => 'NoteCalc backup';

  @override
  String get backupFileLabel => 'NoteCalc backup';

  @override
  String get emojiDictionary => 'Emoji dictionary';

  @override
  String get tryIt => 'Try it';

  @override
  String get typeLineToPreview => 'Type a line to preview it';

  @override
  String get customEntries => 'Custom entries';

  @override
  String get add => 'Add';

  @override
  String get noCustomEntries =>
      'No custom entries yet. Add a keyword to give it your own emoji.';

  @override
  String get customOverride => 'Custom override';

  @override
  String get resetCustomEntries => 'Reset custom entries';

  @override
  String get builtInKeywords => 'Built-in keywords';

  @override
  String get searchKeywordsHint => 'Search keywords or emoji';

  @override
  String get customEntriesWin => 'Custom entries always win over built-ins.';

  @override
  String get newCustomEntry => 'New custom entry';

  @override
  String get editCustomEntry => 'Edit custom entry';

  @override
  String get deleteCustomEntryTitle => 'Delete custom entry?';

  @override
  String deleteCustomEntryBody(String keyword) {
    return '\"$keyword\" will fall back to its built-in emoji, if it has one.';
  }

  @override
  String get customEntryDeleted => 'Custom entry deleted';

  @override
  String keywordExists(String keyword) {
    return 'Keyword \"$keyword\" already exists';
  }

  @override
  String get customEntryAdded => 'Custom entry added';

  @override
  String get customEntryUpdated => 'Custom entry updated';

  @override
  String get resetCustomEntriesTitle => 'Reset custom entries?';

  @override
  String get resetCustomEntriesBody =>
      'Every custom keyword mapping will be removed. Built-ins stay.';

  @override
  String get reset => 'Reset';

  @override
  String get customEntriesReset => 'Custom entries reset';

  @override
  String get keywordHint => 'Keyword (e.g. chai)';

  @override
  String get addEntry => 'Add entry';

  @override
  String get overridden => 'Overridden';

  @override
  String get exportNote => 'Export note';

  @override
  String exportNoteSubtitle(String title) {
    return 'Share a copy of \"$title\"';
  }

  @override
  String get shareAsText => 'Share as text';

  @override
  String get shareAsTextSubtitle => 'Emoji, text and amounts with the total';

  @override
  String get exportPdf => 'Export as PDF';

  @override
  String get exportPdfSubtitle => 'A clean table with the app fonts embedded';

  @override
  String get exportImage => 'Export as image';

  @override
  String get exportImageSubtitle => 'A themed card saved as a 3x PNG';

  @override
  String get exportCsv => 'Export as CSV';

  @override
  String get exportCsvSubtitle => 'One row per line plus a total row';

  @override
  String exportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String shareImageFailed(String error) {
    return 'Could not share the image: $error';
  }

  @override
  String get preparing => 'Preparing.';

  @override
  String get shareImage => 'Share image';

  @override
  String get madeWithNoteCalc => 'Made with NoteCalc';

  @override
  String get setupScreenLock => 'Set up a screen lock';

  @override
  String get setupScreenLockBody =>
      'Private notes are protected by your device biometrics or PIN, pattern or passcode. This device has no secure screen lock yet.';

  @override
  String get setupScreenLockHint =>
      'Set one up in system settings, then try again.';

  @override
  String get notNow => 'Not now';

  @override
  String get openSettings => 'Open settings';

  @override
  String get openDeviceSettingsMessage =>
      'Open your device settings and set a PIN, pattern or password.';

  @override
  String get justNow => 'just now';

  @override
  String minutesAgo(int minutes) {
    return '${minutes}m ago';
  }

  @override
  String hoursAgo(int hours) {
    return '${hours}h ago';
  }

  @override
  String get yesterday => 'Yesterday';

  @override
  String daysAgo(int days) {
    return '${days}d ago';
  }

  @override
  String weeksAgo(int weeks) {
    return '${weeks}w ago';
  }

  @override
  String emojiLabel(String emoji) {
    return 'Emoji $emoji';
  }

  @override
  String amountLabel(String amount) {
    return 'Amount $amount';
  }

  @override
  String totalLabel(String total) {
    return 'Total $total';
  }

  @override
  String get lockedNoteLabel => 'Locked note';

  @override
  String moreLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'lines',
      one: 'line',
    );
    return '+$count more $_temp0';
  }
}
