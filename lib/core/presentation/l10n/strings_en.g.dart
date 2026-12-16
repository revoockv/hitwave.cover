///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'strings.g.dart';

// Path: <root>
typedef TranslationsEn = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	dynamic operator[](String key) => _meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations

	/// en: 'Hitwave Cover'
	String get appTitle => 'Hitwave Cover';

	late final Translations$backup$en backup = Translations$backup$en.internal(_root);
	late final Translations$common$en common = Translations$common$en.internal(_root);
	late final Translations$history$en history = Translations$history$en.internal(_root);
	late final Translations$practice$en practice = Translations$practice$en.internal(_root);
	late final Translations$recordings$en recordings = Translations$recordings$en.internal(_root);
	late final Translations$settings$en settings = Translations$settings$en.internal(_root);
	late final Translations$song$en song = Translations$song$en.internal(_root);
	late final Translations$sync$en sync = Translations$sync$en.internal(_root);
	late final Translations$tuner$en tuner = Translations$tuner$en.internal(_root);
	late final Translations$vocalEnhance$en vocalEnhance = Translations$vocalEnhance$en.internal(_root);
	late final Translations$enhance$en enhance = Translations$enhance$en.internal(_root);
}

// Path: backup
class Translations$backup$en {
	Translations$backup$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Choose a folder for the export'
	String get exportDialogTitle => 'Choose a folder for the export';

	late final Translations$backup$failure$en failure = Translations$backup$failure$en.internal(_root);

	/// en: 'From «{file}»'
	String fromFile({required Object file}) => 'From «${file}»';

	/// en: 'Import the ticked ({n})'
	String importChosen({required Object n}) => 'Import the ticked (${n})';

	/// en: 'From a file, also from Google Drive'
	String get importHint => 'From a file, also from Google Drive';

	/// en: 'Import finished: {list}'
	String importResult({required Object list}) => 'Import finished: ${list}';

	/// en: 'Include takes'
	String get includeRecordings => 'Include takes';

	/// en: 'Everything in this file is already here'
	String get nothingNew => 'Everything in this file is already here';

	/// en: 'Takes are kept only on this device; with them the file becomes a ZIP archive.'
	String get recordingsNote => 'Takes are kept only on this device; with them the file becomes a ZIP archive.';

	/// en: 'Only the ticked changes are made; the rest of this device stays as it is. What would replace or delete something here is not ticked at first.'
	String get reviewMessage => 'Only the ticked changes are made; the rest of this device stays as it is. What would replace or delete something here is not ticked at first.';

	/// en: 'Choose what to import'
	String get reviewTitle => 'Choose what to import';

	/// en: 'Share a backup'
	String get share => 'Share a backup';

	/// en: 'Save it to Google Drive or send it to another app'
	String get shareHint => 'Save it to Google Drive or send it to another app';

	/// en: 'The songs, practice and history will be shared as a file you can save to Google Drive or open on another device. Takes come only in a ZIP archive.'
	String get shareQuestion => 'The songs, practice and history will be shared as a file you can save to Google Drive or open on another device. Takes come only in a ZIP archive.';

	late final Translations$backup$songbook$en songbook = Translations$backup$songbook$en.internal(_root);
}

// Path: common
class Translations$common$en {
	Translations$common$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// en: 'Clear'
	String get clear => 'Clear';

	/// en: 'Delete'
	String get delete => 'Delete';

	/// en: 'Nothing found.'
	String get nothingFound => 'Nothing found.';

	/// en: 'Song deleted'
	String get songDeleted => 'Song deleted';
}

// Path: history
class Translations$history$en {
	Translations$history$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$history$failure$en failure = Translations$history$failure$en.internal(_root);
}

// Path: practice
class Translations$practice$en {
	Translations$practice$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'All statistics'
	String get allStats => 'All statistics';

	/// en: 'Could not clear the practice'
	String get clearFailed => 'Could not clear the practice';

	/// en: 'Covers'
	String get covers => 'Covers';

	/// en: 'Day streak'
	String get dayStreak => 'Day streak';

	/// en: '(one) {{n} day} (other) {{n} days}'
	String days({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} day',
		other: '${n} days',
	);

	/// en: 'Could not delete the practice'
	String get deleteFailed => 'Could not delete the practice';

	/// en: 'It will be removed from the statistics.'
	String get deleteMessage => 'It will be removed from the statistics.';

	/// en: '(one) {Also delete its take} (other) {Also delete its {n} takes}'
	String deleteTakes({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Also delete its take',
		other: 'Also delete its ${n} takes',
	);

	/// en: 'Delete this practice?'
	String get deleteTitle => 'Delete this practice?';

	/// en: 'All'
	String get filterAll => 'All';

	/// en: 'Practice only'
	String get filterPracticeOnly => 'Practice only';

	/// en: 'With takes'
	String get filterWithTakes => 'With takes';

	/// en: '{hours} h {minutes} min'
	String hoursMinutes({required Object hours, required Object minutes}) => '${hours} h ${minutes} min';

	/// en: 'Could not add the practice sessions'
	String get importFailed => 'Could not add the practice sessions';

	/// en: '< 1 min'
	String get lessThanMinute => '< 1 min';

	/// en: 'longest {value}'
	String longest({required Object value}) => 'longest ${value}';

	/// en: '{minutes} min'
	String minutes({required Object minutes}) => '${minutes} min';

	List<String> get monthNames => [
		'January',
		'February',
		'March',
		'April',
		'May',
		'June',
		'July',
		'August',
		'September',
		'October',
		'November',
		'December',
	];

	/// en: 'Next month'
	String get nextMonth => 'Next month';

	/// en: 'No practice this day.'
	String get noPracticeThisDay => 'No practice this day.';

	/// en: 'No practice yet. Open a song and press “Start”.'
	String get noPracticeYet => 'No practice yet. Open a song and press “Start”.';

	/// en: 'Previous month'
	String get previousMonth => 'Previous month';

	/// en: 'Could not save the practice'
	String get saveFailed => 'Could not save the practice';

	/// en: '(one) {{n} session} (other) {{n} sessions}'
	String sessions({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} session',
		other: '${n} sessions',
	);

	/// en: 'Streak'
	String get streak => 'Streak';

	/// en: 'Takes'
	String get takes => 'Takes';

	/// en: '(one) {{n} take} (other) {{n} takes}'
	String takesCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} take',
		other: '${n} takes',
	);

	/// en: 'This month'
	String get thisMonth => 'This month';

	/// en: 'This week'
	String get thisWeek => 'This week';

	/// en: 'Today'
	String get today => 'Today';

	/// en: 'Most practiced'
	String get topSongs => 'Most practiced';

	/// en: 'Total'
	String get total => 'Total';

	/// en: 'Week'
	String get week => 'Week';

	List<String> get weekdayLetters => [
		'M',
		'T',
		'W',
		'T',
		'F',
		'S',
		'S',
	];
	List<String> get weekdayNames => [
		'Mon',
		'Tue',
		'Wed',
		'Thu',
		'Fri',
		'Sat',
		'Sun',
	];
}

// Path: recordings
class Translations$recordings$en {
	Translations$recordings$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Caption copied — paste it (⌘V) as the caption of the file.'
	String get captionCopied => 'Caption copied — paste it (⌘V) as the caption of the file.';

	/// en: 'The original and the enhanced file will be deleted from the device.'
	String get deleteMessage => 'The original and the enhanced file will be deleted from the device.';

	/// en: 'Delete the take?'
	String get deleteTitle => 'Delete the take?';

	late final Translations$recordings$enhanceFailure$en enhanceFailure = Translations$recordings$enhanceFailure$en.internal(_root);

	/// en: 'Enhance'
	String get enhanceNow => 'Enhance';

	/// en: 'Enhanced'
	String get enhanced => 'Enhanced';

	/// en: 'Enhancing…'
	String get enhancing => 'Enhancing…';

	late final Translations$recordings$failure$en failure = Translations$recordings$failure$en.internal(_root);

	/// en: 'If headphones are plugged into the jack, the system may record from them. Choose the built-in microphone.'
	String get microphoneHint => 'If headphones are plugged into the jack, the system may record from them. Choose the built-in microphone.';

	/// en: 'Microphone'
	String get microphoneTitle => 'Microphone';

	/// en: 'No covers yet. Open a song, tick “Record” and press “Start”.'
	String get noCovers => 'No covers yet. Open a song, tick “Record” and press “Start”.';

	/// en: 'No takes yet. Tick “Record” and press “Start”.'
	String get noTakes => 'No takes yet. Tick “Record” and press “Start”.';

	/// en: 'Not enhanced'
	String get notEnhanced => 'Not enhanced';

	/// en: 'Original'
	String get original => 'Original';

	/// en: 'Pause'
	String get pause => 'Pause';

	/// en: 'Listen'
	String get play => 'Listen';

	/// en: 'Preparing MP3…'
	String get preparingMp3 => 'Preparing MP3…';

	/// en: 'Enhance again'
	String get retry => 'Enhance again';

	/// en: 'Share'
	String get share => 'Share';

	/// en: 'Show in folder'
	String get showInFolder => 'Show in folder';

	/// en: 'No sound — check the microphone'
	String get silent => 'No sound — check the microphone';

	/// en: 'System default'
	String get systemMicrophone => 'System default';

	/// en: 'Takes'
	String get title => 'Takes';
}

// Path: settings
class Translations$settings$en {
	Translations$settings$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Accent color'
	String get accentColor => 'Accent color';

	/// en: 'Clear'
	String get clear => 'Clear';

	/// en: 'Covers'
	String get clearCovers => 'Covers';

	/// en: 'Clear data'
	String get clearData => 'Clear data';

	/// en: 'Recently opened and played'
	String get clearHistory => 'Recently opened and played';

	/// en: 'Choose what to delete. This cannot be undone.'
	String get clearMessage => 'Choose what to delete. This cannot be undone.';

	/// en: 'Practice statistics'
	String get clearPractice => 'Practice statistics';

	/// en: 'Songs and their covers'
	String get clearSongs => 'Songs and their covers';

	/// en: 'Clear data?'
	String get clearTitle => 'Clear data?';

	/// en: 'Data cleared'
	String get cleared => 'Data cleared';

	late final Translations$settings$colors$en colors = Translations$settings$colors$en.internal(_root);

	/// en: 'Data'
	String get data => 'Data';

	/// en: 'Language'
	String get language => 'Language';

	/// en: 'Settings'
	String get open => 'Settings';

	/// en: 'Could not open the mail app'
	String get openMailFailed => 'Could not open the mail app';

	/// en: 'Could not open the project page'
	String get openProjectFailed => 'Could not open the project page';

	/// en: 'Project on GitHub'
	String get project => 'Project on GitHub';

	/// en: 'To learn more about the project or support it, visit its page'
	String get projectHint => 'To learn more about the project or support it, visit its page';

	/// en: 'Recording'
	String get recording => 'Recording';

	/// en: 'Could not save the settings'
	String get saveFailed => 'Could not save the settings';

	late final Translations$settings$storage$en storage = Translations$settings$storage$en.internal(_root);

	/// en: 'Support'
	String get support => 'Support';

	/// en: 'Theme'
	String get theme => 'Theme';

	late final Translations$settings$themes$en themes = Translations$settings$themes$en.internal(_root);

	/// en: 'Settings'
	String get title => 'Settings';

	/// en: 'Write to support'
	String get writeToSupport => 'Write to support';
}

// Path: song
class Translations$song$en {
	Translations$song$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Actions'
	String get actions => 'Actions';

	/// en: 'Add'
	String get add => 'Add';

	/// en: 'Add song'
	String get addSong => 'Add song';

	/// en: 'Album'
	String get album => 'Album';

	/// en: 'All'
	String get all => 'All';

	/// en: 'All artists'
	String get allArtists => 'All artists';

	/// en: 'Artist'
	String get artist => 'Artist';

	/// en: 'Search artist'
	String get artistSearch => 'Search artist';

	/// en: 'Practice'
	String get countPractice => 'Practice';

	/// en: 'Search covers by song'
	String get coverSearch => 'Search covers by song';

	/// en: 'Covers'
	String get coversTooltip => 'Covers';

	/// en: '“{name}” will be deleted forever.'
	String deleteMessage({required Object name}) => '“${name}” will be deleted forever.';

	/// en: 'Delete the song?'
	String get deleteTitle => 'Delete the song?';

	/// en: 'Edit'
	String get edit => 'Edit';

	/// en: 'Edit song'
	String get editSong => 'Edit song';

	/// en: 'Export finished'
	String get exportDone => 'Export finished';

	/// en: 'The songs, practice and history will be saved to a file. On import you choose what to take from it.'
	String get exportQuestion => 'The songs, practice and history will be saved to a file. On import you choose what to take from it.';

	/// en: 'Export'
	String get exportSongs => 'Export';

	late final Translations$song$failure$en failure = Translations$song$failure$en.internal(_root);

	/// en: 'Import'
	String get importSongs => 'Import';

	/// en: 'Lead-in'
	String get leadIn => 'Lead-in';

	/// en: 'Lyrics'
	String get lyrics => 'Lyrics';

	/// en: 'Microphone: {name}'
	String microphone({required Object name}) => 'Microphone: ${name}';

	/// en: 'My covers'
	String get myCovers => 'My covers';

	/// en: 'My songs'
	String get mySongs => 'My songs';

	/// en: 'New song'
	String get newSong => 'New song';

	/// en: 'Listen to your cover — it will show up here.'
	String get noRecentCovers => 'Listen to your cover — it will show up here.';

	/// en: 'Open a song — it will show up here.'
	String get noRecentSongs => 'Open a song — it will show up here.';

	/// en: 'Add your first song or import a backup.'
	String get noSongsMessage => 'Add your first song or import a backup.';

	/// en: 'No songs yet'
	String get noSongsTitle => 'No songs yet';

	/// en: 'Optional'
	String get optional => 'Optional';

	/// en: 'Another artist'
	String get otherArtist => 'Another artist';

	/// en: 'Pause'
	String get pause => 'Pause';

	/// en: 'Recently opened'
	String get recentlyOpened => 'Recently opened';

	/// en: 'Recently played covers'
	String get recentlyPlayed => 'Recently played covers';

	/// en: 'Record'
	String get record => 'Record';

	/// en: 'Fill in this field'
	String get required => 'Fill in this field';

	/// en: 'Save changes'
	String get saveChanges => 'Save changes';

	/// en: 'Search songs or artists'
	String get searchSongs => 'Search songs or artists';

	/// en: 'The take has no sound. Check the microphone (the microphone button on the panel).'
	String get silentTake => 'The take has no sound. Check the microphone (the microphone button on the panel).';

	/// en: 'Song title'
	String get songName => 'Song title';

	/// en: '(one) {{n} song} (other) {{n} songs}'
	String songsCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} song',
		other: '${n} songs',
	);

	late final Translations$song$sort$en sort = Translations$song$sort$en.internal(_root);

	/// en: 'Speed'
	String get speed => 'Speed';

	/// en: '{n} px/s'
	String speedValue({required Object n}) => '${n} px/s';

	/// en: 'Start'
	String get start => 'Start';

	/// en: 'Statistics'
	String get statistics => 'Statistics';

	/// en: 'Stop recording'
	String get stopRecording => 'Stop recording';

	/// en: 'Sync'
	String get sync => 'Sync';

	/// en: 'Covers'
	String get tabCovers => 'Covers';

	/// en: 'Home'
	String get tabHome => 'Home';

	/// en: 'Songs'
	String get tabSongs => 'Songs';

	/// en: 'Statistics'
	String get tabStatistics => 'Statistics';

	/// en: 'Take saved'
	String get takeSaved => 'Take saved';

	/// en: 'Trim silence'
	String get trimSilence => 'Trim silence';
}

// Path: sync
class Translations$sync$en {
	Translations$sync$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'All'
	String get all => 'All';

	/// en: 'Another device'
	String get anotherDevice => 'Another device';

	/// en: 'Sync the ticked ({n})'
	String applyChosen({required Object n}) => 'Sync the ticked (${n})';

	late final Translations$sync$badge$en badge = Translations$sync$badge$en.internal(_root);

	/// en: 'Code copied'
	String get codeCopied => 'Code copied';

	late final Translations$sync$codes$en codes = Translations$sync$codes$en.internal(_root);

	/// en: 'Connect'
	String get connect => 'Connect';

	/// en: 'Copy code'
	String get copyCode => 'Copy code';

	/// en: 'Cover of “{song}” from {date}'
	String coverTitle({required Object song, required Object date}) => 'Cover of “${song}” from ${date}';

	/// en: 'covers: {n}'
	String coversCount({required Object n}) => 'covers: ${n}';

	/// en: 'deleted: {n}'
	String deletedCount({required Object n}) => 'deleted: ${n}';

	/// en: 'Deleted here {date} at {time}'
	String deletedHereAt({required Object date, required Object time}) => 'Deleted here ${date} at ${time}';

	/// en: 'Deleted on the other device {date} at {time}'
	String deletedThereAt({required Object date, required Object time}) => 'Deleted on the other device ${date} at ${time}';

	/// en: 'Deleted on «{device}» {date} at {time}'
	String deletedThereAtDevice({required Object device, required Object date, required Object time}) => 'Deleted on «${device}» ${date} at ${time}';

	late final Translations$sync$difference$en difference = Translations$sync$difference$en.internal(_root);

	/// en: 'Differs: {list}'
	String differs({required Object list}) => 'Differs: ${list}';

	/// en: 'Done'
	String get done => 'Done';

	late final Translations$sync$failure$en failure = Translations$sync$failure$en.internal(_root);

	/// en: 'a song that is gone'
	String get goneSong => 'a song that is gone';

	/// en: 'Hide the list'
	String get hideList => 'Hide the list';

	/// en: 'Move songs, covers, practice and history between devices. Before anything changes, you see every change for both devices, additions and deletions, and tick the ones to make.'
	String get intro => 'Move songs, covers, practice and history between devices. Before anything changes, you see every change for both devices, additions and deletions, and tick the ones to make.';

	/// en: 'or paste the code from another device'
	String get orPaste => 'or paste the code from another device';

	late final Translations$sync$peer$en peer = Translations$sync$peer$en.internal(_root);

	/// en: '{device}: {step}'
	String peerStep({required Object device, required Object step}) => '${device}: ${step}';

	/// en: '{device} stopped syncing: {reason}'
	String peerStopped({required Object device, required Object reason}) => '${device} stopped syncing: ${reason}';

	/// en: 'On the other device open “Sync” → “Scan QR code”. Both devices must be on the same Wi‑Fi network.'
	String get qrHint => 'On the other device open “Sync” → “Scan QR code”. Both devices must be on the same Wi‑Fi network.';

	/// en: 'Added here'
	String get received => 'Added here';

	/// en: 'Was deleted on this device'
	String get restoredHere => 'Was deleted on this device';

	/// en: 'Was deleted on «{device}»'
	String restoredThere({required Object device}) => 'Was deleted on «${device}»';

	/// en: 'Only the ticked changes are made. The others stay as they are on both devices and are offered again the next time.'
	String get reviewMessage => 'Only the ticked changes are made. The others stay as they are on both devices and are offered again the next time.';

	/// en: 'Choose what to sync'
	String get reviewTitle => 'Choose what to sync';

	/// en: 'Scan QR code'
	String get scanQr => 'Scan QR code';

	/// en: 'Scan the QR code'
	String get scanTitle => 'Scan the QR code';

	/// en: 'Added to the other device'
	String get sent => 'Added to the other device';

	/// en: 'practice: {n}'
	String sessionsCount({required Object n}) => 'practice: ${n}';

	/// en: 'Show the list'
	String get showList => 'Show the list';

	/// en: 'Show QR code'
	String get showQr => 'Show QR code';

	/// en: 'Song «{song}»'
	String songItem({required Object song}) => 'Song «${song}»';

	/// en: 'songs: {n}'
	String songsCount({required Object n}) => 'songs: ${n}';

	late final Translations$sync$step$en step = Translations$sync$step$en.internal(_root);

	/// en: 'Synced'
	String get synced => 'Synced';

	/// en: 'Sync'
	String get title => 'Sync';

	/// en: 'From «{device}» to this device'
	String toHere({required Object device}) => 'From «${device}» to this device';

	/// en: 'From this device to «{device}»'
	String toThere({required Object device}) => 'From this device to «${device}»';

	/// en: 'Takes the {list} of «{device}»'
	String updateHere({required Object list, required Object device}) => 'Takes the ${list} of «${device}»';

	/// en: '«{device}» takes the {list} of this device'
	String updateThere({required Object device, required Object list}) => '«${device}» takes the ${list} of this device';

	/// en: 'updated: {n}'
	String updatedCount({required Object n}) => 'updated: ${n}';

	/// en: 'Waiting for the other device to scan the code…'
	String get waiting => 'Waiting for the other device to scan the code…';

	/// en: 'This code is for sync over Wi‑Fi, which the web version cannot do. On the other device, choose “The web version, or no Wi‑Fi”.'
	String get webCantConnect => 'This code is for sync over Wi‑Fi, which the web version cannot do. On the other device, choose “The web version, or no Wi‑Fi”.';

	/// en: 'with covers: {n}'
	String withCovers({required Object n}) => 'with covers: ${n}';
}

// Path: tuner
class Translations$tuner$en {
	Translations$tuner$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Tuner'
	String get title => 'Tuner';

	/// en: 'Tune the instrument'
	String get open => 'Tune the instrument';

	/// en: 'Play a string'
	String get playString => 'Play a string';

	/// en: 'In tune'
	String get inTune => 'In tune';

	/// en: 'Tune up'
	String get tuneUp => 'Tune up';

	/// en: 'Tune down'
	String get tuneDown => 'Tune down';

	/// en: '{value} Hz'
	String hertz({required Object value}) => '${value} Hz';

	/// en: '{value} cents'
	String cents({required Object value}) => '${value} cents';

	/// en: 'Try again'
	String get retry => 'Try again';

	late final Translations$tuner$instruments$en instruments = Translations$tuner$instruments$en.internal(_root);
	late final Translations$tuner$failure$en failure = Translations$tuner$failure$en.internal(_root);
}

// Path: vocalEnhance
class Translations$vocalEnhance$en {
	Translations$vocalEnhance$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$vocalEnhance$failure$en failure = Translations$vocalEnhance$failure$en.internal(_root);
}

// Path: enhance
class Translations$enhance$en {
	Translations$enhance$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Vocal enhancement'
	String get title => 'Vocal enhancement';

	/// en: 'Vocal enhancement'
	String get open => 'Vocal enhancement';

	/// en: 'How takes are cleaned and mastered; listen to a test clip'
	String get openHint => 'How takes are cleaned and mastered; listen to a test clip';

	/// en: 'Reset to default'
	String get reset => 'Reset to default';

	/// en: 'Back to the default settings'
	String get resetDone => 'Back to the default settings';

	/// en: 'New takes and “Enhance again” use these settings.'
	String get appliesHint => 'New takes and “Enhance again” use these settings.';

	/// en: 'Starting point'
	String get preset => 'Starting point';

	/// en: 'Choosing one starts again from its values.'
	String get presetHint => 'Choosing one starts again from its values.';

	late final Translations$enhance$presets$en presets = Translations$enhance$presets$en.internal(_root);

	/// en: 'Main'
	String get main => 'Main';

	/// en: 'changed'
	String get changed => 'changed';

	/// en: 'Advanced'
	String get advanced => 'Advanced';

	/// en: 'Every value of the chain, step by step'
	String get advancedHint => 'Every value of the chain, step by step';

	late final Translations$enhance$stages$en stages = Translations$enhance$stages$en.internal(_root);
	late final Translations$enhance$controls$en controls = Translations$enhance$controls$en.internal(_root);
	late final Translations$enhance$hints$en hints = Translations$enhance$hints$en.internal(_root);
	late final Translations$enhance$sample$en sample = Translations$enhance$sample$en.internal(_root);
}

// Path: backup.failure
class Translations$backup$failure$en {
	Translations$backup$failure$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Could not make the songbook'
	String get exportSongbook => 'Could not make the songbook';

	/// en: 'Could not export the songs'
	String get exportSongs => 'Could not export the songs';

	/// en: 'Could not import the songs'
	String get importSongs => 'Could not import the songs';

	/// en: 'There are no songs for a songbook yet'
	String get noSongs => 'There are no songs for a songbook yet';

	/// en: 'This file is not a backup of Hitwave Cover'
	String get notABackup => 'This file is not a backup of Hitwave Cover';

	/// en: 'Could not share the backup'
	String get shareBackup => 'Could not share the backup';
}

// Path: backup.songbook
class Translations$backup$songbook$en {
	Translations$backup$songbook$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Songbook (PDF)'
	String get open => 'Songbook (PDF)';

	/// en: 'Every song with its chords and tabs, each from a new page, after contents that link to them'
	String get hint => 'Every song with its chords and tabs, each from a new page, after contents that link to them';

	/// en: 'Songbook'
	String get title => 'Songbook';

	/// en: 'Contents'
	String get contents => 'Contents';

	/// en: 'Songs: {count} · {date}'
	String subtitle({required Object count, required Object date}) => 'Songs: ${count} · ${date}';

	/// en: 'The songbook is saved'
	String get done => 'The songbook is saved';

	/// en: 'Choose a folder for the songbook'
	String get dialogTitle => 'Choose a folder for the songbook';
}

// Path: history.failure
class Translations$history$failure$en {
	Translations$history$failure$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Could not clear the history'
	String get clear => 'Could not clear the history';

	/// en: 'Could not remember the history'
	String get save => 'Could not remember the history';
}

// Path: recordings.enhanceFailure
class Translations$recordings$enhanceFailure$en {
	Translations$recordings$enhanceFailure$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Could not enhance the take'
	String get failed => 'Could not enhance the take';

	/// en: 'The enhancement was interrupted — start it again'
	String get interrupted => 'The enhancement was interrupted — start it again';

	/// en: 'Sound enhancement is not available on this platform'
	String get unavailable => 'Sound enhancement is not available on this platform';
}

// Path: recordings.failure
class Translations$recordings$failure$en {
	Translations$recordings$failure$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Already recording'
	String get busy => 'Already recording';

	/// en: 'Could not delete the take'
	String get delete => 'Could not delete the take';

	/// en: 'The file of the take is missing'
	String get fileMissing => 'The file of the take is missing';

	/// en: 'Could not add the takes from the archive'
	String get importRecordings => 'Could not add the takes from the archive';

	/// en: 'Could not list the microphones'
	String get listMicrophones => 'Could not list the microphones';

	/// en: 'No access to the microphone. Allow it in the settings.'
	String get microphonePermission => 'No access to the microphone. Allow it in the settings.';

	/// en: 'Take not found'
	String get notFound => 'Take not found';

	/// en: 'Not recording'
	String get notRecording => 'Not recording';

	/// en: 'Could not play the take'
	String get play => 'Could not play the take';

	/// en: 'Could not save the take'
	String get save => 'Could not save the take';

	/// en: 'Could not remember the recording options'
	String get savePreferences => 'Could not remember the recording options';

	/// en: 'Could not share the take'
	String get share => 'Could not share the take';

	/// en: 'Could not open the folder'
	String get showInFolder => 'Could not open the folder';

	/// en: 'Could not start recording'
	String get start => 'Could not start recording';

	/// en: 'Could not prepare the test clip'
	String get enhanceSample => 'Could not prepare the test clip';

	/// en: 'Could not write the take as WAV for the older version of the app'
	String get writeWav => 'Could not write the take as WAV for the older version of the app';
}

// Path: settings.colors
class Translations$settings$colors$en {
	Translations$settings$colors$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Azure'
	String get azure => 'Azure';

	/// en: 'Blue'
	String get blue => 'Blue';

	/// en: 'Brown'
	String get brown => 'Brown';

	/// en: 'Coral'
	String get coral => 'Coral';

	/// en: 'Gold'
	String get gold => 'Gold';

	/// en: 'Green'
	String get green => 'Green';

	/// en: 'Indigo'
	String get indigo => 'Indigo';

	/// en: 'Lilac'
	String get lilac => 'Lilac';

	/// en: 'Olive'
	String get olive => 'Olive';

	/// en: 'Orange'
	String get orange => 'Orange';

	/// en: 'Pink'
	String get pink => 'Pink';

	/// en: 'Raspberry'
	String get raspberry => 'Raspberry';

	/// en: 'Red'
	String get red => 'Red';

	/// en: 'Teal'
	String get teal => 'Teal';

	/// en: 'Violet'
	String get violet => 'Violet';
}

// Path: settings.storage
class Translations$settings$storage$en {
	Translations$settings$storage$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Storage'
	String get title => 'Storage';

	/// en: '${used} of ${quota} used'
	String usedOf({required Object used, required Object quota}) => '\$${used} of \$${quota} used';

	/// en: '${used} of about ${quota} used'
	String usedOfAbout({required Object used, required Object quota}) => '\$${used} of about \$${quota} used';

	/// en: '${value} MB'
	String megabytes({required Object value}) => '\$${value} MB';

	/// en: '${value} GB'
	String gigabytes({required Object value}) => '\$${value} GB';

	/// en: 'Almost full: export a backup and delete old covers, or new takes may not be saved'
	String get nearlyFull => 'Almost full: export a backup and delete old covers, or new takes may not be saved';

	/// en: 'The browser may delete this data when the device runs out of space, so keep a backup'
	String get notKept => 'The browser may delete this data when the device runs out of space, so keep a backup';
}

// Path: settings.themes
class Translations$settings$themes$en {
	Translations$settings$themes$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Dark glass'
	String get glassDark => 'Dark glass';

	/// en: 'Light glass'
	String get glassLight => 'Light glass';

	/// en: 'Dark neumorphism'
	String get neumorphicDark => 'Dark neumorphism';

	/// en: 'Light neumorphism'
	String get neumorphicLight => 'Light neumorphism';
}

// Path: song.failure
class Translations$song$failure$en {
	Translations$song$failure$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Could not add the cover.'
	String get addCover => 'Could not add the cover.';

	/// en: 'Could not add the song.'
	String get addSong => 'Could not add the song.';

	/// en: 'Could not add the songs.'
	String get addSongs => 'Could not add the songs.';

	/// en: 'Could not delete the cover.'
	String get deleteCover => 'Could not delete the cover.';

	/// en: 'Could not delete the song.'
	String get deleteSong => 'Could not delete the song.';

	/// en: 'Could not update the cover.'
	String get updateCover => 'Could not update the cover.';

	/// en: 'Could not save the lead-in.'
	String get updateLeadIn => 'Could not save the lead-in.';

	/// en: 'Could not save the lyrics.'
	String get updateLyrics => 'Could not save the lyrics.';

	/// en: 'Could not update the song.'
	String get updateSong => 'Could not update the song.';

	/// en: 'Could not save the speed.'
	String get updateSpeed => 'Could not save the speed.';
}

// Path: song.sort
class Translations$song$sort$en {
	Translations$song$sort$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Artists'
	String get artists => 'Artists';

	/// en: 'Covers'
	String get covers => 'Covers';

	/// en: 'A–Z'
	String get name => 'A–Z';

	/// en: 'Recent'
	String get recent => 'Recent';
}

// Path: sync.badge
class Translations$sync$badge$en {
	Translations$sync$badge$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Add'
	String get add => 'Add';

	/// en: 'Bring back'
	String get restore => 'Bring back';

	/// en: 'Delete'
	String get delete => 'Delete';

	/// en: 'Change'
	String get update => 'Change';
}

// Path: sync.codes
class Translations$sync$codes$en {
	Translations$sync$codes$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Everything from the other device is already here'
	String get nothingNew => 'Everything from the other device is already here';

	/// en: 'Read {percent}%. Keep the camera on the codes.'
	String progress({required Object percent}) => 'Read ${percent}%. Keep the camera on the codes.';

	/// en: 'Point the camera at the QR code on the other device so that the whole code is visible.'
	String get receiveHint => 'Point the camera at the QR code on the other device so that the whole code is visible.';

	/// en: 'Show the codes'
	String get send => 'Show the codes';

	/// en: 'On the other device open “Sync” → “Scan QR code” and point its camera here. Keep this page open until it says that everything is read. Once through takes about {n} s.'
	String sendHint({required Object n}) => 'On the other device open “Sync” → “Scan QR code” and point its camera here. Keep this page open until it says that everything is read. Once through takes about ${n} s.';
}

// Path: sync.difference
class Translations$sync$difference$en {
	Translations$sync$difference$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'album'
	String get album => 'album';

	/// en: 'lyrics'
	String get lyrics => 'lyrics';
}

// Path: sync.failure
class Translations$sync$failure$en {
	Translations$sync$failure$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Syncing is already running'
	String get busy => 'Syncing is already running';

	/// en: 'Cancelled'
	String get cancelled => 'Cancelled';

	/// en: 'Could not connect to the device. Check that both are on the same Wi‑Fi network.'
	String get connect => 'Could not connect to the device. Check that both are on the same Wi‑Fi network.';

	/// en: 'Enter or scan the code'
	String get emptyCode => 'Enter or scan the code';

	/// en: 'Could not start syncing'
	String get host => 'Could not start syncing';

	/// en: 'Syncing was interrupted'
	String get interrupted => 'Syncing was interrupted';

	/// en: 'No network connection. Connect to Wi‑Fi.'
	String get noNetwork => 'No network connection. Connect to Wi‑Fi.';

	/// en: 'This is not a sync code of Hitwave Cover'
	String get notACode => 'This is not a sync code of Hitwave Cover';

	/// en: 'No sync is waiting for decisions'
	String get nothingWaits => 'No sync is waiting for decisions';

	/// en: 'The other device stopped syncing'
	String get peerStopped => 'The other device stopped syncing';

	/// en: 'There is too much data for QR codes. Use Export and Import.'
	String get tooBigForCodes => 'There is too much data for QR codes. Use Export and Import.';
}

// Path: sync.peer
class Translations$sync$peer$en {
	Translations$sync$peer$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'What is the other device?'
	String get title => 'What is the other device?';

	/// en: 'The app on the same Wi‑Fi'
	String get app => 'The app on the same Wi‑Fi';

	/// en: 'Android or a computer. Everything goes, covers too.'
	String get appHint => 'Android or a computer. Everything goes, covers too.';

	/// en: 'The web version, or no Wi‑Fi'
	String get codes => 'The web version, or no Wi‑Fi';

	/// en: 'An iPhone, a browser, or a device on another network. Songs, practice and history go; covers stay.'
	String get codesHint => 'An iPhone, a browser, or a device on another network. Songs, practice and history go; covers stay.';
}

// Path: sync.step
class Translations$sync$step$en {
	Translations$sync$step$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Applying the decisions…'
	String get applying => 'Applying the decisions…';

	/// en: 'is choosing what to do with the differences…'
	String get choosing => 'is choosing what to do with the differences…';

	/// en: 'Connecting…'
	String get connecting => 'Connecting…';

	/// en: 'Receiving covers {done} of {total}'
	String downloading({required Object done, required Object total}) => 'Receiving covers ${done} of ${total}';

	/// en: 'connected, exchanging data…'
	String get joined => 'connected, exchanging data…';

	/// en: 'Merging the data…'
	String get merging => 'Merging the data…';

	/// en: 'Getting the list of songs and covers…'
	String get reading => 'Getting the list of songs and covers…';

	/// en: 'Sending covers {done} of {total}'
	String uploading({required Object done, required Object total}) => 'Sending covers ${done} of ${total}';
}

// Path: tuner.instruments
class Translations$tuner$instruments$en {
	Translations$tuner$instruments$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Guitar'
	String get guitar => 'Guitar';

	/// en: 'Ukulele'
	String get ukulele => 'Ukulele';

	/// en: 'Bass'
	String get bass => 'Bass';

	/// en: 'Violin'
	String get violin => 'Violin';

	/// en: 'Chromatic'
	String get chromatic => 'Chromatic';
}

// Path: tuner.failure
class Translations$tuner$failure$en {
	Translations$tuner$failure$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Allow the microphone to use the tuner.'
	String get microphonePermission => 'Allow the microphone to use the tuner.';

	/// en: 'Could not open the microphone.'
	String get start => 'Could not open the microphone.';
}

// Path: vocalEnhance.failure
class Translations$vocalEnhance$failure$en {
	Translations$vocalEnhance$failure$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Could not measure the take'
	String get analyze => 'Could not measure the take';

	/// en: 'Could not enhance the take'
	String get enhance => 'Could not enhance the take';

	/// en: 'The silence at the start cannot be negative'
	String get negativeLeadIn => 'The silence at the start cannot be negative';

	/// en: 'The enhanced take must be a .flac or .wav file'
	String get notWav => 'The enhanced take must be a .flac or .wav file';

	/// en: 'The enhanced take must be a separate file'
	String get samePath => 'The enhanced take must be a separate file';

	/// en: 'Sound enhancement is not available on this platform'
	String get unavailable => 'Sound enhancement is not available on this platform';

	/// en: 'Could not save the enhancement settings'
	String get saveOptions => 'Could not save the enhancement settings';
}

// Path: enhance.presets
class Translations$enhance$presets$en {
	Translations$enhance$presets$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$enhance$presets$natural$en natural = Translations$enhance$presets$natural$en.internal(_root);
	late final Translations$enhance$presets$studio$en studio = Translations$enhance$presets$studio$en.internal(_root);
	late final Translations$enhance$presets$loudness$en loudness = Translations$enhance$presets$loudness$en.internal(_root);
	late final Translations$enhance$presets$classic$en classic = Translations$enhance$presets$classic$en.internal(_root);
}

// Path: enhance.stages
class Translations$enhance$stages$en {
	Translations$enhance$stages$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Cleanup'
	String get cleanup => 'Cleanup';

	/// en: 'Tone'
	String get tone => 'Tone';

	/// en: '“S” sounds'
	String get deEsser => '“S” sounds';

	/// en: 'Evenness'
	String get compressor => 'Evenness';

	/// en: 'Pauses'
	String get expander => 'Pauses';

	/// en: 'Stereo width'
	String get width => 'Stereo width';

	/// en: 'Loudness and limiter'
	String get loudness => 'Loudness and limiter';

	/// en: 'Silence trim'
	String get trim => 'Silence trim';
}

// Path: enhance.controls
class Translations$enhance$controls$en {
	Translations$enhance$controls$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Noise reduction'
	String get noiseReduction => 'Noise reduction';

	/// en: 'Clarity'
	String get clarity => 'Clarity';

	/// en: 'Brightness'
	String get brightness => 'Brightness';

	/// en: 'Boom'
	String get boom => 'Boom';

	/// en: 'Soften “s”'
	String get sibilance => 'Soften “s”';

	/// en: 'Evenness'
	String get evenness => 'Evenness';

	/// en: 'Loudness'
	String get loudness => 'Loudness';

	/// en: 'Rumble filter'
	String get highPass => 'Rumble filter';

	/// en: 'Noise sensitivity'
	String get noiseSensitivity => 'Noise sensitivity';

	/// en: 'Noise threshold softness'
	String get noiseTransition => 'Noise threshold softness';

	/// en: 'Tone balance: most boost'
	String get toneMaxBoost => 'Tone balance: most boost';

	/// en: 'Tone balance: most cut'
	String get toneMaxCut => 'Tone balance: most cut';

	/// en: 'Tone balance: no boost below'
	String get toneNoBoostBelow => 'Tone balance: no boost below';

	/// en: 'Boom frequency'
	String get boomFrequency => 'Boom frequency';

	/// en: 'Clarity frequency'
	String get clarityFrequency => 'Clarity frequency';

	/// en: 'Brightness frequency'
	String get brightnessFrequency => 'Brightness frequency';

	/// en: '“S” band from'
	String get deEssLow => '“S” band from';

	/// en: '“S” band to'
	String get deEssHigh => '“S” band to';

	/// en: '“S” sensitivity'
	String get deEssAboveVoice => '“S” sensitivity';

	/// en: '“S” attack'
	String get deEssAttack => '“S” attack';

	/// en: '“S” release'
	String get deEssRelease => '“S” release';

	/// en: 'Threshold'
	String get compressionThreshold => 'Threshold';

	/// en: 'Attack'
	String get compressionAttack => 'Attack';

	/// en: 'Release'
	String get compressionRelease => 'Release';

	/// en: 'Knee'
	String get compressionKnee => 'Knee';

	/// en: 'Pause quieting'
	String get expanderRatio => 'Pause quieting';

	/// en: 'Works below the voice by'
	String get expanderBelow => 'Works below the voice by';

	/// en: 'Strongest quieting'
	String get expanderFloor => 'Strongest quieting';

	/// en: 'Opening time'
	String get expanderOpen => 'Opening time';

	/// en: 'Closing time'
	String get expanderClose => 'Closing time';

	/// en: 'Width level'
	String get monoWidth => 'Width level';

	/// en: 'Width band from'
	String get monoWidthLow => 'Width band from';

	/// en: 'Width band to'
	String get monoWidthHigh => 'Width band to';

	/// en: 'Most gain for a quiet take'
	String get maxGain => 'Most gain for a quiet take';

	/// en: 'Peak ceiling'
	String get truePeak => 'Peak ceiling';

	/// en: 'Limiter release'
	String get limiterRelease => 'Limiter release';

	/// en: 'Limiter look-ahead'
	String get limiterLookahead => 'Limiter look-ahead';

	/// en: 'Most gain after the limiter'
	String get limiterMakeupMax => 'Most gain after the limiter';

	/// en: 'Silence kept around'
	String get trimPadding => 'Silence kept around';

	/// en: 'Sound above the noise by'
	String get trimAboveNoise => 'Sound above the noise by';

	/// en: 'Sound under the loudest by at most'
	String get trimBelowLoud => 'Sound under the loudest by at most';

	/// en: 'Silence under the loudest by at least'
	String get trimSilenceBelowLoud => 'Silence under the loudest by at least';

	/// en: 'Fade at the cut'
	String get trimFade => 'Fade at the cut';
}

// Path: enhance.hints
class Translations$enhance$hints$en {
	Translations$enhance$hints$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'How much the room noise between the notes is lowered.'
	String get noiseReduction => 'How much the room noise between the notes is lowered.';

	/// en: 'Makes the words stand out; too much sounds harsh.'
	String get clarity => 'Makes the words stand out; too much sounds harsh.';

	/// en: 'Adds air and sparkle at the top.'
	String get brightness => 'Adds air and sparkle at the top.';

	/// en: 'Lower it if the voice sounds boomy or muffled.'
	String get boom => 'Lower it if the voice sounds boomy or muffled.';

	/// en: 'Tames sharp “s” and “sh” sounds.'
	String get sibilance => 'Tames sharp “s” and “sh” sounds.';

	/// en: 'Brings the quiet and the loud parts closer together.'
	String get evenness => 'Brings the quiet and the loud parts closer together.';

	/// en: 'How loud the result is; −14 is the usual streaming level.'
	String get loudness => 'How loud the result is; −14 is the usual streaming level.';
}

// Path: enhance.sample
class Translations$enhance$sample$en {
	Translations$enhance$sample$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Test clip'
	String get title => 'Test clip';

	/// en: 'A short noisy voice: listen to it as it is and enhanced with the settings below.'
	String get hint => 'A short noisy voice: listen to it as it is and enhanced with the settings below.';

	/// en: 'Original'
	String get original => 'Original';

	/// en: 'Enhanced'
	String get enhanced => 'Enhanced';

	/// en: 'Stop'
	String get stop => 'Stop';

	/// en: 'Enhancing…'
	String get preparing => 'Enhancing…';
}

// Path: enhance.presets.natural
class Translations$enhance$presets$natural$en {
	Translations$enhance$presets$natural$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Natural'
	String get label => 'Natural';

	/// en: 'Clean and open: balances the tone, evens out only the peaks.'
	String get hint => 'Clean and open: balances the tone, evens out only the peaks.';
}

// Path: enhance.presets.studio
class Translations$enhance$presets$studio$en {
	Translations$enhance$presets$studio$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Studio'
	String get label => 'Studio';

	/// en: 'Closer and denser: less noise, softer “s”, more even, louder.'
	String get hint => 'Closer and denser: less noise, softer “s”, more even, louder.';
}

// Path: enhance.presets.loudness
class Translations$enhance$presets$loudness$en {
	Translations$enhance$presets$loudness$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Loudness only'
	String get label => 'Loudness only';

	/// en: 'No coloring: only the loudness, to compare with the raw take.'
	String get hint => 'No coloring: only the loudness, to compare with the raw take.';
}

// Path: enhance.presets.classic
class Translations$enhance$presets$classic$en {
	Translations$enhance$presets$classic$en.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Classic'
	String get label => 'Classic';

	/// en: 'The first sound of the app: fixed tone and a stronger compressor.'
	String get hint => 'The first sound of the app: fixed tone and a stronger compressor.';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'appTitle' => 'Hitwave Cover',
			'backup.exportDialogTitle' => 'Choose a folder for the export',
			'backup.failure.exportSongbook' => 'Could not make the songbook',
			'backup.failure.exportSongs' => 'Could not export the songs',
			'backup.failure.importSongs' => 'Could not import the songs',
			'backup.failure.noSongs' => 'There are no songs for a songbook yet',
			'backup.failure.notABackup' => 'This file is not a backup of Hitwave Cover',
			'backup.failure.shareBackup' => 'Could not share the backup',
			'backup.fromFile' => ({required Object file}) => 'From «${file}»',
			'backup.importChosen' => ({required Object n}) => 'Import the ticked (${n})',
			'backup.importHint' => 'From a file, also from Google Drive',
			'backup.importResult' => ({required Object list}) => 'Import finished: ${list}',
			'backup.includeRecordings' => 'Include takes',
			'backup.nothingNew' => 'Everything in this file is already here',
			'backup.recordingsNote' => 'Takes are kept only on this device; with them the file becomes a ZIP archive.',
			'backup.reviewMessage' => 'Only the ticked changes are made; the rest of this device stays as it is. What would replace or delete something here is not ticked at first.',
			'backup.reviewTitle' => 'Choose what to import',
			'backup.share' => 'Share a backup',
			'backup.shareHint' => 'Save it to Google Drive or send it to another app',
			'backup.shareQuestion' => 'The songs, practice and history will be shared as a file you can save to Google Drive or open on another device. Takes come only in a ZIP archive.',
			'backup.songbook.open' => 'Songbook (PDF)',
			'backup.songbook.hint' => 'Every song with its chords and tabs, each from a new page, after contents that link to them',
			'backup.songbook.title' => 'Songbook',
			'backup.songbook.contents' => 'Contents',
			'backup.songbook.subtitle' => ({required Object count, required Object date}) => 'Songs: ${count} · ${date}',
			'backup.songbook.done' => 'The songbook is saved',
			'backup.songbook.dialogTitle' => 'Choose a folder for the songbook',
			'common.cancel' => 'Cancel',
			'common.clear' => 'Clear',
			'common.delete' => 'Delete',
			'common.nothingFound' => 'Nothing found.',
			'common.songDeleted' => 'Song deleted',
			'history.failure.clear' => 'Could not clear the history',
			'history.failure.save' => 'Could not remember the history',
			'practice.allStats' => 'All statistics',
			'practice.clearFailed' => 'Could not clear the practice',
			'practice.covers' => 'Covers',
			'practice.dayStreak' => 'Day streak',
			'practice.days' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} day', other: '${n} days', ), 
			'practice.deleteFailed' => 'Could not delete the practice',
			'practice.deleteMessage' => 'It will be removed from the statistics.',
			'practice.deleteTakes' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Also delete its take', other: 'Also delete its ${n} takes', ), 
			'practice.deleteTitle' => 'Delete this practice?',
			'practice.filterAll' => 'All',
			'practice.filterPracticeOnly' => 'Practice only',
			'practice.filterWithTakes' => 'With takes',
			'practice.hoursMinutes' => ({required Object hours, required Object minutes}) => '${hours} h ${minutes} min',
			'practice.importFailed' => 'Could not add the practice sessions',
			'practice.lessThanMinute' => '< 1 min',
			'practice.longest' => ({required Object value}) => 'longest ${value}',
			'practice.minutes' => ({required Object minutes}) => '${minutes} min',
			'practice.monthNames.0' => 'January',
			'practice.monthNames.1' => 'February',
			'practice.monthNames.2' => 'March',
			'practice.monthNames.3' => 'April',
			'practice.monthNames.4' => 'May',
			'practice.monthNames.5' => 'June',
			'practice.monthNames.6' => 'July',
			'practice.monthNames.7' => 'August',
			'practice.monthNames.8' => 'September',
			'practice.monthNames.9' => 'October',
			'practice.monthNames.10' => 'November',
			'practice.monthNames.11' => 'December',
			'practice.nextMonth' => 'Next month',
			'practice.noPracticeThisDay' => 'No practice this day.',
			'practice.noPracticeYet' => 'No practice yet. Open a song and press “Start”.',
			'practice.previousMonth' => 'Previous month',
			'practice.saveFailed' => 'Could not save the practice',
			'practice.sessions' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} session', other: '${n} sessions', ), 
			'practice.streak' => 'Streak',
			'practice.takes' => 'Takes',
			'practice.takesCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} take', other: '${n} takes', ), 
			'practice.thisMonth' => 'This month',
			'practice.thisWeek' => 'This week',
			'practice.today' => 'Today',
			'practice.topSongs' => 'Most practiced',
			'practice.total' => 'Total',
			'practice.week' => 'Week',
			'practice.weekdayLetters.0' => 'M',
			'practice.weekdayLetters.1' => 'T',
			'practice.weekdayLetters.2' => 'W',
			'practice.weekdayLetters.3' => 'T',
			'practice.weekdayLetters.4' => 'F',
			'practice.weekdayLetters.5' => 'S',
			'practice.weekdayLetters.6' => 'S',
			'practice.weekdayNames.0' => 'Mon',
			'practice.weekdayNames.1' => 'Tue',
			'practice.weekdayNames.2' => 'Wed',
			'practice.weekdayNames.3' => 'Thu',
			'practice.weekdayNames.4' => 'Fri',
			'practice.weekdayNames.5' => 'Sat',
			'practice.weekdayNames.6' => 'Sun',
			'recordings.captionCopied' => 'Caption copied — paste it (⌘V) as the caption of the file.',
			'recordings.deleteMessage' => 'The original and the enhanced file will be deleted from the device.',
			'recordings.deleteTitle' => 'Delete the take?',
			'recordings.enhanceFailure.failed' => 'Could not enhance the take',
			'recordings.enhanceFailure.interrupted' => 'The enhancement was interrupted — start it again',
			'recordings.enhanceFailure.unavailable' => 'Sound enhancement is not available on this platform',
			'recordings.enhanceNow' => 'Enhance',
			'recordings.enhanced' => 'Enhanced',
			'recordings.enhancing' => 'Enhancing…',
			'recordings.failure.busy' => 'Already recording',
			'recordings.failure.delete' => 'Could not delete the take',
			'recordings.failure.fileMissing' => 'The file of the take is missing',
			'recordings.failure.importRecordings' => 'Could not add the takes from the archive',
			'recordings.failure.listMicrophones' => 'Could not list the microphones',
			'recordings.failure.microphonePermission' => 'No access to the microphone. Allow it in the settings.',
			'recordings.failure.notFound' => 'Take not found',
			'recordings.failure.notRecording' => 'Not recording',
			'recordings.failure.play' => 'Could not play the take',
			'recordings.failure.save' => 'Could not save the take',
			'recordings.failure.savePreferences' => 'Could not remember the recording options',
			'recordings.failure.share' => 'Could not share the take',
			'recordings.failure.showInFolder' => 'Could not open the folder',
			'recordings.failure.start' => 'Could not start recording',
			'recordings.failure.enhanceSample' => 'Could not prepare the test clip',
			'recordings.failure.writeWav' => 'Could not write the take as WAV for the older version of the app',
			'recordings.microphoneHint' => 'If headphones are plugged into the jack, the system may record from them. Choose the built-in microphone.',
			'recordings.microphoneTitle' => 'Microphone',
			'recordings.noCovers' => 'No covers yet. Open a song, tick “Record” and press “Start”.',
			'recordings.noTakes' => 'No takes yet. Tick “Record” and press “Start”.',
			'recordings.notEnhanced' => 'Not enhanced',
			'recordings.original' => 'Original',
			'recordings.pause' => 'Pause',
			'recordings.play' => 'Listen',
			'recordings.preparingMp3' => 'Preparing MP3…',
			'recordings.retry' => 'Enhance again',
			'recordings.share' => 'Share',
			'recordings.showInFolder' => 'Show in folder',
			'recordings.silent' => 'No sound — check the microphone',
			'recordings.systemMicrophone' => 'System default',
			'recordings.title' => 'Takes',
			'settings.accentColor' => 'Accent color',
			'settings.clear' => 'Clear',
			'settings.clearCovers' => 'Covers',
			'settings.clearData' => 'Clear data',
			'settings.clearHistory' => 'Recently opened and played',
			'settings.clearMessage' => 'Choose what to delete. This cannot be undone.',
			'settings.clearPractice' => 'Practice statistics',
			'settings.clearSongs' => 'Songs and their covers',
			'settings.clearTitle' => 'Clear data?',
			'settings.cleared' => 'Data cleared',
			'settings.colors.azure' => 'Azure',
			'settings.colors.blue' => 'Blue',
			'settings.colors.brown' => 'Brown',
			'settings.colors.coral' => 'Coral',
			'settings.colors.gold' => 'Gold',
			'settings.colors.green' => 'Green',
			'settings.colors.indigo' => 'Indigo',
			'settings.colors.lilac' => 'Lilac',
			'settings.colors.olive' => 'Olive',
			'settings.colors.orange' => 'Orange',
			'settings.colors.pink' => 'Pink',
			'settings.colors.raspberry' => 'Raspberry',
			'settings.colors.red' => 'Red',
			'settings.colors.teal' => 'Teal',
			'settings.colors.violet' => 'Violet',
			'settings.data' => 'Data',
			'settings.language' => 'Language',
			'settings.open' => 'Settings',
			'settings.openMailFailed' => 'Could not open the mail app',
			'settings.openProjectFailed' => 'Could not open the project page',
			'settings.project' => 'Project on GitHub',
			'settings.projectHint' => 'To learn more about the project or support it, visit its page',
			'settings.recording' => 'Recording',
			'settings.saveFailed' => 'Could not save the settings',
			'settings.storage.title' => 'Storage',
			'settings.storage.usedOf' => ({required Object used, required Object quota}) => '\$${used} of \$${quota} used',
			'settings.storage.usedOfAbout' => ({required Object used, required Object quota}) => '\$${used} of about \$${quota} used',
			'settings.storage.megabytes' => ({required Object value}) => '\$${value} MB',
			'settings.storage.gigabytes' => ({required Object value}) => '\$${value} GB',
			'settings.storage.nearlyFull' => 'Almost full: export a backup and delete old covers, or new takes may not be saved',
			'settings.storage.notKept' => 'The browser may delete this data when the device runs out of space, so keep a backup',
			'settings.support' => 'Support',
			'settings.theme' => 'Theme',
			'settings.themes.glassDark' => 'Dark glass',
			'settings.themes.glassLight' => 'Light glass',
			'settings.themes.neumorphicDark' => 'Dark neumorphism',
			'settings.themes.neumorphicLight' => 'Light neumorphism',
			'settings.title' => 'Settings',
			'settings.writeToSupport' => 'Write to support',
			'song.actions' => 'Actions',
			'song.add' => 'Add',
			'song.addSong' => 'Add song',
			'song.album' => 'Album',
			'song.all' => 'All',
			'song.allArtists' => 'All artists',
			'song.artist' => 'Artist',
			'song.artistSearch' => 'Search artist',
			'song.countPractice' => 'Practice',
			'song.coverSearch' => 'Search covers by song',
			'song.coversTooltip' => 'Covers',
			'song.deleteMessage' => ({required Object name}) => '“${name}” will be deleted forever.',
			'song.deleteTitle' => 'Delete the song?',
			'song.edit' => 'Edit',
			'song.editSong' => 'Edit song',
			'song.exportDone' => 'Export finished',
			'song.exportQuestion' => 'The songs, practice and history will be saved to a file. On import you choose what to take from it.',
			'song.exportSongs' => 'Export',
			'song.failure.addCover' => 'Could not add the cover.',
			'song.failure.addSong' => 'Could not add the song.',
			'song.failure.addSongs' => 'Could not add the songs.',
			'song.failure.deleteCover' => 'Could not delete the cover.',
			'song.failure.deleteSong' => 'Could not delete the song.',
			'song.failure.updateCover' => 'Could not update the cover.',
			'song.failure.updateLeadIn' => 'Could not save the lead-in.',
			'song.failure.updateLyrics' => 'Could not save the lyrics.',
			'song.failure.updateSong' => 'Could not update the song.',
			'song.failure.updateSpeed' => 'Could not save the speed.',
			'song.importSongs' => 'Import',
			'song.leadIn' => 'Lead-in',
			'song.lyrics' => 'Lyrics',
			'song.microphone' => ({required Object name}) => 'Microphone: ${name}',
			'song.myCovers' => 'My covers',
			'song.mySongs' => 'My songs',
			'song.newSong' => 'New song',
			'song.noRecentCovers' => 'Listen to your cover — it will show up here.',
			'song.noRecentSongs' => 'Open a song — it will show up here.',
			'song.noSongsMessage' => 'Add your first song or import a backup.',
			'song.noSongsTitle' => 'No songs yet',
			'song.optional' => 'Optional',
			'song.otherArtist' => 'Another artist',
			'song.pause' => 'Pause',
			'song.recentlyOpened' => 'Recently opened',
			'song.recentlyPlayed' => 'Recently played covers',
			'song.record' => 'Record',
			'song.required' => 'Fill in this field',
			'song.saveChanges' => 'Save changes',
			'song.searchSongs' => 'Search songs or artists',
			'song.silentTake' => 'The take has no sound. Check the microphone (the microphone button on the panel).',
			'song.songName' => 'Song title',
			'song.songsCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} song', other: '${n} songs', ), 
			'song.sort.artists' => 'Artists',
			'song.sort.covers' => 'Covers',
			'song.sort.name' => 'A–Z',
			'song.sort.recent' => 'Recent',
			'song.speed' => 'Speed',
			'song.speedValue' => ({required Object n}) => '${n} px/s',
			'song.start' => 'Start',
			'song.statistics' => 'Statistics',
			'song.stopRecording' => 'Stop recording',
			'song.sync' => 'Sync',
			'song.tabCovers' => 'Covers',
			'song.tabHome' => 'Home',
			'song.tabSongs' => 'Songs',
			'song.tabStatistics' => 'Statistics',
			'song.takeSaved' => 'Take saved',
			'song.trimSilence' => 'Trim silence',
			'sync.all' => 'All',
			'sync.anotherDevice' => 'Another device',
			'sync.applyChosen' => ({required Object n}) => 'Sync the ticked (${n})',
			'sync.badge.add' => 'Add',
			'sync.badge.restore' => 'Bring back',
			'sync.badge.delete' => 'Delete',
			'sync.badge.update' => 'Change',
			'sync.codeCopied' => 'Code copied',
			'sync.codes.nothingNew' => 'Everything from the other device is already here',
			'sync.codes.progress' => ({required Object percent}) => 'Read ${percent}%. Keep the camera on the codes.',
			'sync.codes.receiveHint' => 'Point the camera at the QR code on the other device so that the whole code is visible.',
			'sync.codes.send' => 'Show the codes',
			'sync.codes.sendHint' => ({required Object n}) => 'On the other device open “Sync” → “Scan QR code” and point its camera here. Keep this page open until it says that everything is read. Once through takes about ${n} s.',
			'sync.connect' => 'Connect',
			'sync.copyCode' => 'Copy code',
			'sync.coverTitle' => ({required Object song, required Object date}) => 'Cover of “${song}” from ${date}',
			'sync.coversCount' => ({required Object n}) => 'covers: ${n}',
			'sync.deletedCount' => ({required Object n}) => 'deleted: ${n}',
			'sync.deletedHereAt' => ({required Object date, required Object time}) => 'Deleted here ${date} at ${time}',
			'sync.deletedThereAt' => ({required Object date, required Object time}) => 'Deleted on the other device ${date} at ${time}',
			'sync.deletedThereAtDevice' => ({required Object device, required Object date, required Object time}) => 'Deleted on «${device}» ${date} at ${time}',
			'sync.difference.album' => 'album',
			'sync.difference.lyrics' => 'lyrics',
			'sync.differs' => ({required Object list}) => 'Differs: ${list}',
			'sync.done' => 'Done',
			'sync.failure.busy' => 'Syncing is already running',
			'sync.failure.cancelled' => 'Cancelled',
			'sync.failure.connect' => 'Could not connect to the device. Check that both are on the same Wi‑Fi network.',
			'sync.failure.emptyCode' => 'Enter or scan the code',
			'sync.failure.host' => 'Could not start syncing',
			'sync.failure.interrupted' => 'Syncing was interrupted',
			'sync.failure.noNetwork' => 'No network connection. Connect to Wi‑Fi.',
			'sync.failure.notACode' => 'This is not a sync code of Hitwave Cover',
			'sync.failure.nothingWaits' => 'No sync is waiting for decisions',
			'sync.failure.peerStopped' => 'The other device stopped syncing',
			'sync.failure.tooBigForCodes' => 'There is too much data for QR codes. Use Export and Import.',
			'sync.goneSong' => 'a song that is gone',
			'sync.hideList' => 'Hide the list',
			'sync.intro' => 'Move songs, covers, practice and history between devices. Before anything changes, you see every change for both devices, additions and deletions, and tick the ones to make.',
			'sync.orPaste' => 'or paste the code from another device',
			'sync.peer.title' => 'What is the other device?',
			'sync.peer.app' => 'The app on the same Wi‑Fi',
			'sync.peer.appHint' => 'Android or a computer. Everything goes, covers too.',
			'sync.peer.codes' => 'The web version, or no Wi‑Fi',
			'sync.peer.codesHint' => 'An iPhone, a browser, or a device on another network. Songs, practice and history go; covers stay.',
			'sync.peerStep' => ({required Object device, required Object step}) => '${device}: ${step}',
			'sync.peerStopped' => ({required Object device, required Object reason}) => '${device} stopped syncing: ${reason}',
			'sync.qrHint' => 'On the other device open “Sync” → “Scan QR code”. Both devices must be on the same Wi‑Fi network.',
			'sync.received' => 'Added here',
			'sync.restoredHere' => 'Was deleted on this device',
			'sync.restoredThere' => ({required Object device}) => 'Was deleted on «${device}»',
			'sync.reviewMessage' => 'Only the ticked changes are made. The others stay as they are on both devices and are offered again the next time.',
			'sync.reviewTitle' => 'Choose what to sync',
			'sync.scanQr' => 'Scan QR code',
			'sync.scanTitle' => 'Scan the QR code',
			'sync.sent' => 'Added to the other device',
			'sync.sessionsCount' => ({required Object n}) => 'practice: ${n}',
			'sync.showList' => 'Show the list',
			'sync.showQr' => 'Show QR code',
			'sync.songItem' => ({required Object song}) => 'Song «${song}»',
			'sync.songsCount' => ({required Object n}) => 'songs: ${n}',
			'sync.step.applying' => 'Applying the decisions…',
			'sync.step.choosing' => 'is choosing what to do with the differences…',
			'sync.step.connecting' => 'Connecting…',
			'sync.step.downloading' => ({required Object done, required Object total}) => 'Receiving covers ${done} of ${total}',
			'sync.step.joined' => 'connected, exchanging data…',
			'sync.step.merging' => 'Merging the data…',
			'sync.step.reading' => 'Getting the list of songs and covers…',
			'sync.step.uploading' => ({required Object done, required Object total}) => 'Sending covers ${done} of ${total}',
			'sync.synced' => 'Synced',
			'sync.title' => 'Sync',
			'sync.toHere' => ({required Object device}) => 'From «${device}» to this device',
			'sync.toThere' => ({required Object device}) => 'From this device to «${device}»',
			'sync.updateHere' => ({required Object list, required Object device}) => 'Takes the ${list} of «${device}»',
			'sync.updateThere' => ({required Object device, required Object list}) => '«${device}» takes the ${list} of this device',
			'sync.updatedCount' => ({required Object n}) => 'updated: ${n}',
			'sync.waiting' => 'Waiting for the other device to scan the code…',
			'sync.webCantConnect' => 'This code is for sync over Wi‑Fi, which the web version cannot do. On the other device, choose “The web version, or no Wi‑Fi”.',
			'sync.withCovers' => ({required Object n}) => 'with covers: ${n}',
			'tuner.title' => 'Tuner',
			'tuner.open' => 'Tune the instrument',
			'tuner.playString' => 'Play a string',
			'tuner.inTune' => 'In tune',
			'tuner.tuneUp' => 'Tune up',
			'tuner.tuneDown' => 'Tune down',
			'tuner.hertz' => ({required Object value}) => '${value} Hz',
			'tuner.cents' => ({required Object value}) => '${value} cents',
			'tuner.retry' => 'Try again',
			'tuner.instruments.guitar' => 'Guitar',
			'tuner.instruments.ukulele' => 'Ukulele',
			'tuner.instruments.bass' => 'Bass',
			'tuner.instruments.violin' => 'Violin',
			'tuner.instruments.chromatic' => 'Chromatic',
			'tuner.failure.microphonePermission' => 'Allow the microphone to use the tuner.',
			'tuner.failure.start' => 'Could not open the microphone.',
			'vocalEnhance.failure.analyze' => 'Could not measure the take',
			'vocalEnhance.failure.enhance' => 'Could not enhance the take',
			'vocalEnhance.failure.negativeLeadIn' => 'The silence at the start cannot be negative',
			'vocalEnhance.failure.notWav' => 'The enhanced take must be a .flac or .wav file',
			'vocalEnhance.failure.samePath' => 'The enhanced take must be a separate file',
			'vocalEnhance.failure.unavailable' => 'Sound enhancement is not available on this platform',
			'vocalEnhance.failure.saveOptions' => 'Could not save the enhancement settings',
			'enhance.title' => 'Vocal enhancement',
			'enhance.open' => 'Vocal enhancement',
			'enhance.openHint' => 'How takes are cleaned and mastered; listen to a test clip',
			'enhance.reset' => 'Reset to default',
			'enhance.resetDone' => 'Back to the default settings',
			'enhance.appliesHint' => 'New takes and “Enhance again” use these settings.',
			'enhance.preset' => 'Starting point',
			'enhance.presetHint' => 'Choosing one starts again from its values.',
			'enhance.presets.natural.label' => 'Natural',
			'enhance.presets.natural.hint' => 'Clean and open: balances the tone, evens out only the peaks.',
			'enhance.presets.studio.label' => 'Studio',
			'enhance.presets.studio.hint' => 'Closer and denser: less noise, softer “s”, more even, louder.',
			'enhance.presets.loudness.label' => 'Loudness only',
			'enhance.presets.loudness.hint' => 'No coloring: only the loudness, to compare with the raw take.',
			'enhance.presets.classic.label' => 'Classic',
			'enhance.presets.classic.hint' => 'The first sound of the app: fixed tone and a stronger compressor.',
			'enhance.main' => 'Main',
			'enhance.changed' => 'changed',
			'enhance.advanced' => 'Advanced',
			'enhance.advancedHint' => 'Every value of the chain, step by step',
			'enhance.stages.cleanup' => 'Cleanup',
			'enhance.stages.tone' => 'Tone',
			'enhance.stages.deEsser' => '“S” sounds',
			'enhance.stages.compressor' => 'Evenness',
			'enhance.stages.expander' => 'Pauses',
			'enhance.stages.width' => 'Stereo width',
			'enhance.stages.loudness' => 'Loudness and limiter',
			'enhance.stages.trim' => 'Silence trim',
			'enhance.controls.noiseReduction' => 'Noise reduction',
			'enhance.controls.clarity' => 'Clarity',
			'enhance.controls.brightness' => 'Brightness',
			'enhance.controls.boom' => 'Boom',
			'enhance.controls.sibilance' => 'Soften “s”',
			'enhance.controls.evenness' => 'Evenness',
			'enhance.controls.loudness' => 'Loudness',
			'enhance.controls.highPass' => 'Rumble filter',
			'enhance.controls.noiseSensitivity' => 'Noise sensitivity',
			'enhance.controls.noiseTransition' => 'Noise threshold softness',
			'enhance.controls.toneMaxBoost' => 'Tone balance: most boost',
			'enhance.controls.toneMaxCut' => 'Tone balance: most cut',
			'enhance.controls.toneNoBoostBelow' => 'Tone balance: no boost below',
			'enhance.controls.boomFrequency' => 'Boom frequency',
			'enhance.controls.clarityFrequency' => 'Clarity frequency',
			'enhance.controls.brightnessFrequency' => 'Brightness frequency',
			'enhance.controls.deEssLow' => '“S” band from',
			'enhance.controls.deEssHigh' => '“S” band to',
			'enhance.controls.deEssAboveVoice' => '“S” sensitivity',
			'enhance.controls.deEssAttack' => '“S” attack',
			'enhance.controls.deEssRelease' => '“S” release',
			'enhance.controls.compressionThreshold' => 'Threshold',
			'enhance.controls.compressionAttack' => 'Attack',
			'enhance.controls.compressionRelease' => 'Release',
			'enhance.controls.compressionKnee' => 'Knee',
			'enhance.controls.expanderRatio' => 'Pause quieting',
			'enhance.controls.expanderBelow' => 'Works below the voice by',
			'enhance.controls.expanderFloor' => 'Strongest quieting',
			'enhance.controls.expanderOpen' => 'Opening time',
			'enhance.controls.expanderClose' => 'Closing time',
			'enhance.controls.monoWidth' => 'Width level',
			'enhance.controls.monoWidthLow' => 'Width band from',
			'enhance.controls.monoWidthHigh' => 'Width band to',
			'enhance.controls.maxGain' => 'Most gain for a quiet take',
			'enhance.controls.truePeak' => 'Peak ceiling',
			'enhance.controls.limiterRelease' => 'Limiter release',
			'enhance.controls.limiterLookahead' => 'Limiter look-ahead',
			'enhance.controls.limiterMakeupMax' => 'Most gain after the limiter',
			'enhance.controls.trimPadding' => 'Silence kept around',
			'enhance.controls.trimAboveNoise' => 'Sound above the noise by',
			'enhance.controls.trimBelowLoud' => 'Sound under the loudest by at most',
			'enhance.controls.trimSilenceBelowLoud' => 'Silence under the loudest by at least',
			'enhance.controls.trimFade' => 'Fade at the cut',
			'enhance.hints.noiseReduction' => 'How much the room noise between the notes is lowered.',
			'enhance.hints.clarity' => 'Makes the words stand out; too much sounds harsh.',
			'enhance.hints.brightness' => 'Adds air and sparkle at the top.',
			'enhance.hints.boom' => 'Lower it if the voice sounds boomy or muffled.',
			'enhance.hints.sibilance' => 'Tames sharp “s” and “sh” sounds.',
			'enhance.hints.evenness' => 'Brings the quiet and the loud parts closer together.',
			'enhance.hints.loudness' => 'How loud the result is; −14 is the usual streaming level.',
			'enhance.sample.title' => 'Test clip',
			'enhance.sample.hint' => 'A short noisy voice: listen to it as it is and enhanced with the settings below.',
			'enhance.sample.original' => 'Original',
			'enhance.sample.enhanced' => 'Enhanced',
			'enhance.sample.stop' => 'Stop',
			'enhance.sample.preparing' => 'Enhancing…',
			_ => null,
		};
	}
}
