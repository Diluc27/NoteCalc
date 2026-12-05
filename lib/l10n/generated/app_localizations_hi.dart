// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'NoteCalc';

  @override
  String get notes => 'नोट्स';

  @override
  String get search => 'खोजें';

  @override
  String get folders => 'फ़ोल्डर';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get trash => 'कचरा';

  @override
  String get newNote => 'नया नोट';

  @override
  String get newAction => 'नया';

  @override
  String get newFolder => 'नया फ़ोल्डर';

  @override
  String get all => 'सभी';

  @override
  String get allTags => 'सभी टैग';

  @override
  String get unfiled => 'बिना फ़ोल्डर';

  @override
  String get untitled => 'बिना शीर्षक';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get save => 'सहेजें';

  @override
  String get done => 'हो गया';

  @override
  String get close => 'बंद करें';

  @override
  String get edit => 'संपादित करें';

  @override
  String get delete => 'हटाएँ';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get closeSelection => 'चयन बंद करें';

  @override
  String get selectAll => 'सभी चुनें';

  @override
  String get moveToFolder => 'फ़ोल्डर में ले जाएँ';

  @override
  String get pin => 'पिन करें';

  @override
  String selectedCount(int count) {
    return '$count चयनित';
  }

  @override
  String notesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नोट',
      one: '1 नोट',
      zero: 'कोई नोट नहीं',
    );
    return '$_temp0';
  }

  @override
  String resultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count परिणाम',
      one: '1 परिणाम',
      zero: 'कोई परिणाम नहीं',
    );
    return '$_temp0';
  }

  @override
  String lineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पंक्तियाँ',
      one: '1 पंक्ति',
    );
    return '$_temp0';
  }

  @override
  String daysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'दिन',
      one: 'दिन',
    );
    return '$days $_temp0 बचे';
  }

  @override
  String get searchNotesHint => 'नोट्स खोजें।';

  @override
  String get recentSearches => 'हाल की खोजें';

  @override
  String get recentSearchesEmpty => 'आपकी हाल की खोजें यहाँ दिखाई देंगी।';

  @override
  String get noResultsTitle => 'कोई परिणाम नहीं मिला';

  @override
  String get noResultsBody => 'कोई दूसरा शब्द आज़माएँ या अपनी वर्तनी जाँचें।';

  @override
  String get clearSearch => 'खोज साफ़ करें';

  @override
  String searchAgainFor(String query) {
    return '$query के लिए फिर खोजें';
  }

  @override
  String get somethingWentWrongTitle => 'कुछ गलत हो गया';

  @override
  String get somethingWentWrongBody =>
      'आपके नोट्स सुरक्षित हैं। यह स्क्रीन बंद करें और फिर कोशिश करें।';

  @override
  String get databaseErrorMessage =>
      'आपके नोट्स लोड नहीं हो सके। आपके नोट्स सुरक्षित हैं, कृपया फिर कोशिश करें।';

  @override
  String get noFoldersTitle => 'अभी कोई फ़ोल्डर नहीं';

  @override
  String get noFoldersBody =>
      'व्यवस्थित रखने के लिए अपने नोट्स को फ़ोल्डरों में बाँटें।';

  @override
  String get createFirstFolder => 'पहला फ़ोल्डर बनाएँ';

  @override
  String get folderName => 'फ़ोल्डर का नाम';

  @override
  String get emoji => 'इमोजी';

  @override
  String get chooseEmoji => 'इमोजी चुनें';

  @override
  String get colour => 'रंग';

  @override
  String get createFolder => 'फ़ोल्डर बनाएँ';

  @override
  String get editFolder => 'फ़ोल्डर संपादित करें';

  @override
  String get deleteFolderTitle => 'फ़ोल्डर हटाएँ?';

  @override
  String deleteFolderBody(String name) {
    return '\"$name\" हटाएँ? इसे वापस नहीं पाया जा सकता।';
  }

  @override
  String deleteFolderWithNotesBody(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नोट',
      one: '1 नोट',
    );
    return '\"$name\" में $_temp0 हैं। उन्हें बिना फ़ोल्डर में ले जाया जाएगा।';
  }

  @override
  String get trashEmptyTitle => 'कचरा खाली है';

  @override
  String get trashEmptyBody =>
      'हटाए गए नोट्स यहाँ 30 दिन रहते हैं, फिर चले जाते हैं।';

  @override
  String get noteRestored => 'नोट बहाल हुआ';

  @override
  String get deleteForever => 'हमेशा के लिए हटाएँ';

  @override
  String get deleteForeverTitle => 'हमेशा के लिए हटाएँ?';

  @override
  String get deleteForeverBody => 'हटाने के बाद यह नोट वापस नहीं पाया जा सकता।';

  @override
  String get emptyTrash => 'कचरा खाली करें';

  @override
  String get emptyTrashTitle => 'कचरा खाली करें?';

  @override
  String get emptyTrashBody => 'कचरे का हर नोट हमेशा के लिए हट जाएगा।';

  @override
  String get trashEmptied => 'कचरा खाली हो गया';

  @override
  String get deletedToday => 'आज हटाया - जल्द हटेगा';

  @override
  String get restore => 'बहाल करें';

  @override
  String get appearance => 'रूप';

  @override
  String get theme => 'थीम';

  @override
  String get light => 'हल्का';

  @override
  String get dark => 'गहरा';

  @override
  String get system => 'सिस्टम';

  @override
  String get pureBlackDark => 'शुद्ध काला डार्क मोड';

  @override
  String get pureBlackDarkSubtitle => 'डार्क थीम में पूरी तरह काली पृष्ठभूमि';

  @override
  String get security => 'सुरक्षा';

  @override
  String get autoLockPrivateNotes => 'निजी नोट्स को अपने आप लॉक करें';

  @override
  String get autoLockPrivateNotesSubtitle =>
      'ऐप छोड़ने के बाद खुला लॉक्ड नोट बंद करें';

  @override
  String get notesSection => 'नोट्स';

  @override
  String get sortNotesBy => 'नोट्स कैसे क्रमबद्ध करें';

  @override
  String get sortDirection => 'क्रम की दिशा';

  @override
  String get defaultFolder => 'नए नोट्स का डिफ़ॉल्ट फ़ोल्डर';

  @override
  String get defaultFolderTitle => 'डिफ़ॉल्ट फ़ोल्डर';

  @override
  String get none => 'कोई नहीं';

  @override
  String get newNotesUnfiled => 'नए नोट्स बिना फ़ोल्डर में रहेंगे';

  @override
  String get formatting => 'फ़ॉर्मैटिंग';

  @override
  String get currency => 'मुद्रा चिह्न';

  @override
  String get numberGrouping => 'संख्या समूहन';

  @override
  String get indian => 'भारतीय';

  @override
  String get international => 'अंतरराष्ट्रीय';

  @override
  String get data => 'डेटा';

  @override
  String get backupRestore => 'बैकअप और बहाली';

  @override
  String get about => 'परिचय';

  @override
  String get version => 'संस्करण';

  @override
  String get offline => 'पूरी तरह ऑफ़लाइन काम करता है। खाता आवश्यक नहीं।';

  @override
  String get comingSoon => 'जल्द आ रहा है';

  @override
  String get immediately => 'तुरंत';

  @override
  String get after30Seconds => '30 सेकंड बाद';

  @override
  String get after2Minutes => '2 मिनट बाद';

  @override
  String get recommended => 'अनुशंसित';

  @override
  String get lastModified => 'अंतिम बदलाव';

  @override
  String get dateCreated => 'बनाने की तारीख';

  @override
  String get titleSort => 'शीर्षक';

  @override
  String get sortAscending => 'बढ़ता क्रम';

  @override
  String get sortDescending => 'घटता क्रम';

  @override
  String get lockImmediatelySubtitle => 'ऐप पृष्ठभूमि में जाते ही लॉक करें';

  @override
  String get total => 'कुल';

  @override
  String get amountCopied => 'राशि कॉपी हुई';

  @override
  String get totalCopied => 'कुल कॉपी हुआ';

  @override
  String get notePinned => 'नोट पिन हुआ';

  @override
  String get noteUnpinned => 'नोट अनपिन हुआ';

  @override
  String get noteDuplicated => 'नोट की प्रतिलिपि बनी';

  @override
  String get couldNotSaveChanges =>
      'बदलाव सहेजे नहीं जा सके। आपके नोट सुरक्षित हैं।';

  @override
  String get noteMoved => 'नोट ले जाया गया';

  @override
  String get noteLocked => 'नोट लॉक हुआ';

  @override
  String get noteUnlocked => 'नोट अनलॉक हुआ';

  @override
  String get noteMovedToTrash => 'नोट कचरे में गया';

  @override
  String get undo => 'पूर्ववत करें';

  @override
  String get addTag => 'टैग जोड़ें';

  @override
  String get tag => 'टैग';

  @override
  String get unpinNote => 'नोट अनपिन करें';

  @override
  String get pinNote => 'नोट पिन करें';

  @override
  String get duplicate => 'प्रतिलिपि';

  @override
  String get export => 'निर्यात';

  @override
  String get lock => 'लॉक करें';

  @override
  String get unlock => 'अनलॉक करें';

  @override
  String get moveToTrash => 'कचरे में ले जाएँ';

  @override
  String get thisNoteLocked => 'यह नोट लॉक है';

  @override
  String get lockedNoteBody =>
      'इसकी सामग्री देखने के लिए अपने डिवाइस बायोमेट्रिक्स या PIN से अनलॉक करें।';

  @override
  String get unlockDescription =>
      'इसकी सामग्री देखने के लिए डिवाइस बायोमेट्रिक्स या पिन से अनलॉक करें।';

  @override
  String get unlockAction => 'अनलॉक करें';

  @override
  String authenticationRequired(String action) {
    return 'इस नोट को $action करने के लिए प्रमाणीकरण आवश्यक है';
  }

  @override
  String get copyTotal => 'कुल कॉपी करें';

  @override
  String get coffeeHint => 'coffee 150.';

  @override
  String get backupAndRestore => 'बैकअप और बहाली';

  @override
  String get backup => 'बैकअप';

  @override
  String get backupDescription =>
      'हर नोट, फ़ोल्डर, टैग, कस्टम इमोजी और सेटिंग को एक JSON फ़ाइल में कॉपी करें। कचरे के नोट्स भी शामिल हैं।';

  @override
  String get backupWarning =>
      'बैकअप एन्क्रिप्टेड नहीं हैं। लॉक्ड नोट्स जैसे हैं वैसे ही सहेजे जाते हैं।';

  @override
  String get createBackup => 'बैकअप बनाएँ';

  @override
  String get restoreFromFile => 'फ़ाइल से बहाल करें';

  @override
  String get whatIsIncluded => 'क्या शामिल है';

  @override
  String get includedNotes => 'नोट्स, लॉक्ड नोट्स और कचरा सहित';

  @override
  String get includedFolders => 'फ़ोल्डर, टैग और नोट-टैग लिंक';

  @override
  String get includedSettings => 'कस्टम इमोजी और सभी ऐप सेटिंग्स';

  @override
  String get includedSchema => 'संगतता के लिए स्कीमा और ऐप संस्करण';

  @override
  String get restoreBackup => 'बैकअप बहाल करें';

  @override
  String restoreSummary(int notes, int folders, String date) {
    return 'इस फ़ाइल में $notes नोट और $folders फ़ोल्डर हैं, $date को निर्यात किए गए।';
  }

  @override
  String get mergeDescription =>
      'मर्ज आपके मौजूदा नोट्स रखता है और बैकअप जोड़ता है। रिप्लेस पहले सब कुछ हटाता है।';

  @override
  String get merge => 'मर्ज करें';

  @override
  String get replace => 'बदलें';

  @override
  String get restoring => 'बैकअप बहाल हो रहा है।';

  @override
  String get restoreComplete => 'बहाली पूरी';

  @override
  String restoredSummary(int notes, int folders) {
    return '$notes नोट और $folders फ़ोल्डर बहाल हुए।';
  }

  @override
  String backupReady(int notes, int folders) {
    return 'बैकअप तैयार: $notes नोट, $folders फ़ोल्डर।';
  }

  @override
  String get backupFailed => 'बैकअप विफल';

  @override
  String get couldNotOpenFile => 'फ़ाइल नहीं खुल सकी';

  @override
  String get cannotRestore => 'यह फ़ाइल बहाल नहीं हो सकती';

  @override
  String get restoreFailed => 'बहाली विफल';

  @override
  String get backupSubject => 'NoteCalc बैकअप';

  @override
  String get backupFileLabel => 'NoteCalc बैकअप';

  @override
  String get emojiDictionary => 'इमोजी शब्दकोश';

  @override
  String get tryIt => 'आज़माएँ';

  @override
  String get typeLineToPreview => 'पूर्वावलोकन के लिए एक पंक्ति लिखें';

  @override
  String get customEntries => 'कस्टम प्रविष्टियाँ';

  @override
  String get add => 'जोड़ें';

  @override
  String get noCustomEntries =>
      'अभी कोई कस्टम प्रविष्टि नहीं। किसी शब्द को अपनी इमोजी देने के लिए जोड़ें।';

  @override
  String get customOverride => 'कस्टम ओवरराइड';

  @override
  String get resetCustomEntries => 'कस्टम प्रविष्टियाँ रीसेट करें';

  @override
  String get builtInKeywords => 'अंतर्निहित शब्द';

  @override
  String get searchKeywordsHint => 'शब्द या इमोजी खोजें';

  @override
  String get customEntriesWin =>
      'कस्टम प्रविष्टियाँ हमेशा अंतर्निहित से प्राथमिकता लेती हैं।';

  @override
  String get newCustomEntry => 'नई कस्टम प्रविष्टि';

  @override
  String get editCustomEntry => 'कस्टम प्रविष्टि संपादित करें';

  @override
  String get deleteCustomEntryTitle => 'कस्टम प्रविष्टि हटाएँ?';

  @override
  String deleteCustomEntryBody(String keyword) {
    return '\"$keyword\" अंतर्निहित इमोजी पर लौटेगा, यदि कोई हो।';
  }

  @override
  String get customEntryDeleted => 'कस्टम प्रविष्टि हटी';

  @override
  String keywordExists(String keyword) {
    return 'शब्द \"$keyword\" पहले से मौजूद है';
  }

  @override
  String get customEntryAdded => 'कस्टम प्रविष्टि जोड़ी गई';

  @override
  String get customEntryUpdated => 'कस्टम प्रविष्टि अपडेट हुई';

  @override
  String get resetCustomEntriesTitle => 'कस्टम प्रविष्टियाँ रीसेट करें?';

  @override
  String get resetCustomEntriesBody =>
      'हर कस्टम शब्द मैपिंग हट जाएगी। अंतर्निहित रहेंगे।';

  @override
  String get reset => 'रीसेट';

  @override
  String get customEntriesReset => 'कस्टम प्रविष्टियाँ रीसेट हुईं';

  @override
  String get keywordHint => 'शब्द (जैसे chai)';

  @override
  String get addEntry => 'प्रविष्टि जोड़ें';

  @override
  String get overridden => 'ओवरराइड';

  @override
  String get exportNote => 'नोट निर्यात करें';

  @override
  String exportNoteSubtitle(String title) {
    return '\"$title\" की प्रतिलिपि साझा करें';
  }

  @override
  String get shareAsText => 'टेक्स्ट के रूप में साझा करें';

  @override
  String get shareAsTextSubtitle => 'इमोजी, टेक्स्ट और राशि कुल सहित';

  @override
  String get exportPdf => 'PDF के रूप में निर्यात करें';

  @override
  String get exportPdfSubtitle => 'ऐप फ़ॉन्ट सहित साफ़ तालिका';

  @override
  String get exportImage => 'छवि के रूप में निर्यात करें';

  @override
  String get exportImageSubtitle => '3x PNG के रूप में सहेजा गया थीम कार्ड';

  @override
  String get exportCsv => 'CSV के रूप में निर्यात करें';

  @override
  String get exportCsvSubtitle => 'प्रति पंक्ति एक पंक्ति और कुल पंक्ति';

  @override
  String exportFailed(String error) {
    return 'निर्यात विफल: $error';
  }

  @override
  String shareImageFailed(String error) {
    return 'छवि साझा नहीं हो सकी: $error';
  }

  @override
  String get preparing => 'तैयार हो रहा है।';

  @override
  String get shareImage => 'छवि साझा करें';

  @override
  String get madeWithNoteCalc => 'NoteCalc के साथ बनाया';

  @override
  String get setupScreenLock => 'स्क्रीन लॉक सेट करें';

  @override
  String get setupScreenLockBody =>
      'निजी नोट्स आपके डिवाइस बायोमेट्रिक्स या पिन, पैटर्न या पासकोड से सुरक्षित हैं। इस डिवाइस में अभी सुरक्षित स्क्रीन लॉक नहीं है।';

  @override
  String get setupScreenLockHint =>
      'सिस्टम सेटिंग्स में सेट करें, फिर कोशिश करें।';

  @override
  String get notNow => 'अभी नहीं';

  @override
  String get openSettings => 'सेटिंग्स खोलें';

  @override
  String get openDeviceSettingsMessage =>
      'अपनी डिवाइस सेटिंग्स खोलें और पिन, पैटर्न या पासवर्ड सेट करें।';

  @override
  String get justNow => 'अभी';

  @override
  String minutesAgo(int minutes) {
    return '$minutes मिनट पहले';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours घंटे पहले';
  }

  @override
  String get yesterday => 'कल';

  @override
  String daysAgo(int days) {
    return '$days दिन पहले';
  }

  @override
  String weeksAgo(int weeks) {
    return '$weeks सप्ताह पहले';
  }

  @override
  String emojiLabel(String emoji) {
    return 'इमोजी $emoji';
  }

  @override
  String amountLabel(String amount) {
    return 'राशि $amount';
  }

  @override
  String totalLabel(String total) {
    return 'कुल $total';
  }

  @override
  String get lockedNoteLabel => 'लॉक्ड नोट';

  @override
  String moreLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'पंक्तियाँ',
      one: 'पंक्ति',
    );
    return '+$count और $_temp0';
  }
}
