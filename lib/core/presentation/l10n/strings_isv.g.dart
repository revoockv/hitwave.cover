///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'strings.g.dart';

// Path: <root>
class TranslationsIsv extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsIsv({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.isv,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <isv>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsIsv _root = this; // ignore: unused_field

	@override 
	TranslationsIsv $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsIsv(meta: meta ?? this.$meta);

	// Translations
	@override String get appTitle => 'Hitwave Cover';
	@override late final _Translations$backup$isv backup = _Translations$backup$isv._(_root);
	@override late final _Translations$common$isv common = _Translations$common$isv._(_root);
	@override late final _Translations$history$isv history = _Translations$history$isv._(_root);
	@override late final _Translations$practice$isv practice = _Translations$practice$isv._(_root);
	@override late final _Translations$recordings$isv recordings = _Translations$recordings$isv._(_root);
	@override late final _Translations$settings$isv settings = _Translations$settings$isv._(_root);
	@override late final _Translations$song$isv song = _Translations$song$isv._(_root);
	@override late final _Translations$sync$isv sync = _Translations$sync$isv._(_root);
	@override late final _Translations$tuner$isv tuner = _Translations$tuner$isv._(_root);
	@override late final _Translations$vocalEnhance$isv vocalEnhance = _Translations$vocalEnhance$isv._(_root);
	@override late final _Translations$enhance$isv enhance = _Translations$enhance$isv._(_root);
}

// Path: backup
class _Translations$backup$isv extends Translations$backup$en {
	_Translations$backup$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get exportDialogTitle => 'Изберите папку за експорт';
	@override late final _Translations$backup$failure$isv failure = _Translations$backup$failure$isv._(_root);
	@override String fromFile({required Object file}) => 'Из «${file}»';
	@override String importChosen({required Object n}) => 'Импортовати означене (${n})';
	@override String get importHint => 'Из фајла, такоже из Google Drive';
	@override String importResult({required Object list}) => 'Импорт укончены: ${list}';
	@override String get includeRecordings => 'Вкључити записы';
	@override String get nothingNew => 'Все из того фајла уж јест ту';
	@override String get recordingsNote => 'Записы сут само на том устројству; с њими фајл стане ZIP-архивом.';
	@override String get reviewMessage => 'Внесене будут само означене измєны; все друго на том устројству остане, како јест. Что бы ту нєчто замєнило или одстранило, изпрва не јест означено.';
	@override String get reviewTitle => 'Изберите, что импортовати';
	@override String get share => 'Подєлити резервну копију';
	@override String get shareHint => 'Схраните ју в Google Drive или пошлите в другу апликацију';
	@override String get shareQuestion => 'Пєсње, тренингы и хисторија будут подєљене како фајл, кторы можете схранити в Google Drive или отворити на другом устројству. Записы идут само в ZIP-архиву.';
	@override late final _Translations$backup$songbook$isv songbook = _Translations$backup$songbook$isv._(_root);
}

// Path: common
class _Translations$common$isv extends Translations$common$en {
	_Translations$common$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get cancel => 'Ануловати';
	@override String get clear => 'Очистити';
	@override String get delete => 'Одстранити';
	@override String get nothingFound => 'Ничто не најдено.';
	@override String get songDeleted => 'Пєсња одстрањена';
}

// Path: history
class _Translations$history$isv extends Translations$history$en {
	_Translations$history$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override late final _Translations$history$failure$isv failure = _Translations$history$failure$isv._(_root);
}

// Path: practice
class _Translations$practice$isv extends Translations$practice$en {
	_Translations$practice$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get allStats => 'Вса статистика';
	@override String get clearFailed => 'Не удало се очистити тренингы';
	@override String get covers => 'Каверы';
	@override String get dayStreak => 'Серија дњев';
	@override String days({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('isv'))(n,
		one: '${n} дењ',
		few: '${n} дни',
		many: '${n} дњев',
		other: '${n} дњев',
	);
	@override String get deleteFailed => 'Не удало се одстранити тренинг';
	@override String get deleteMessage => 'Он буде одстрањены из статистикы.';
	@override String deleteTakes({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('isv'))(n,
		one: 'Такоже одстранити ${n} запис',
		few: 'Такоже одстранити ${n} записы',
		many: 'Такоже одстранити ${n} записов',
		other: 'Такоже одстранити ${n} записов',
	);
	@override String get deleteTitle => 'Одстранити тутој тренинг?';
	@override String get filterAll => 'Все';
	@override String get filterPracticeOnly => 'Само тренингы';
	@override String get filterWithTakes => 'С записами';
	@override String hoursMinutes({required Object hours, required Object minutes}) => '${hours} ч ${minutes} мин';
	@override String get importFailed => 'Не удало се додати тренингы';
	@override String get lessThanMinute => '< 1 мин';
	@override String longest({required Object value}) => 'рекорд ${value}';
	@override String minutes({required Object minutes}) => '${minutes} мин';
	@override List<String> get monthNames => [
		'Јануар',
		'Февруар',
		'Марец',
		'Априљ',
		'Мај',
		'Јуниј',
		'Јулиј',
		'Август',
		'Септембр',
		'Октобр',
		'Новембр',
		'Децембр',
	];
	@override String get nextMonth => 'Слєдујучи мєсец';
	@override String get noPracticeThisDay => 'Того дња не было тренинга.';
	@override String get noPracticeYet => 'Јешче нема тренингов. Отворите пєсњу и притискните «Старт».';
	@override String get previousMonth => 'Прєдходны мєсец';
	@override String get saveFailed => 'Не удало се схранити тренинг';
	@override String sessions({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('isv'))(n,
		one: '${n} тренинг',
		few: '${n} тренингы',
		many: '${n} тренингов',
		other: '${n} тренингов',
	);
	@override String get streak => 'Серија';
	@override String get takes => 'Записы';
	@override String takesCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('isv'))(n,
		one: '${n} запис',
		few: '${n} записы',
		many: '${n} записов',
		other: '${n} записов',
	);
	@override String get thisMonth => 'Тутој мєсец';
	@override String get thisWeek => 'Тутој тыдењ';
	@override String get today => 'Днес';
	@override String get topSongs => 'Најчестєје';
	@override String get total => 'Всего';
	@override String get week => 'Тыдењ';
	@override List<String> get weekdayLetters => [
		'П',
		'В',
		'С',
		'Ч',
		'П',
		'С',
		'Н',
	];
	@override List<String> get weekdayNames => [
		'Пон',
		'Вто',
		'Срє',
		'Чет',
		'Пет',
		'Суб',
		'Нед',
	];
}

// Path: recordings
class _Translations$recordings$isv extends Translations$recordings$en {
	_Translations$recordings$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get captionCopied => 'Опис скопированы — вставите јего (⌘V) како подпис к фајлу.';
	@override String get deleteMessage => 'Оригинал и улєпшены фајл будут одстрањене с устројства.';
	@override String get deleteTitle => 'Одстранити запис?';
	@override late final _Translations$recordings$enhanceFailure$isv enhanceFailure = _Translations$recordings$enhanceFailure$isv._(_root);
	@override String get enhanceNow => 'Улєпшити';
	@override String get enhanced => 'Улєпшены';
	@override String get enhancing => 'Улєпшајемо…';
	@override late final _Translations$recordings$failure$isv failure = _Translations$recordings$failure$isv._(_root);
	@override String get microphoneHint => 'Ако слушалкы сут подкључене к гнєздку, система може записывати из њих. Изберите внутрны микрофон.';
	@override String get microphoneTitle => 'Микрофон';
	@override String get noCovers => 'Јешче нема каверов. Отворите пєсњу, означите «Запис» и притискните «Старт».';
	@override String get noTakes => 'Јешче нема записов. Означите «Запис» и притискните «Старт».';
	@override String get notEnhanced => 'Не улєпшено';
	@override String get original => 'Оригинал';
	@override String get pause => 'Пауза';
	@override String get play => 'Слушати';
	@override String get preparingMp3 => 'Приправјајемо MP3…';
	@override String get retry => 'Улєпшити јешче раз';
	@override String get share => 'Послати';
	@override String get showInFolder => 'Показати в папке';
	@override String get silent => 'Без звука — провєрите микрофон';
	@override String get systemMicrophone => 'Како в системє';
	@override String get title => 'Записы';
}

// Path: settings
class _Translations$settings$isv extends Translations$settings$en {
	_Translations$settings$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get accentColor => 'Барва акцента';
	@override String get clear => 'Очистити';
	@override String get clearCovers => 'Каверы';
	@override String get clearData => 'Очистити дане';
	@override String get clearHistory => 'Недавно отворене и слушане';
	@override String get clearMessage => 'Изберите, что одстранити. То не можно вратити.';
	@override String get clearPractice => 'Статистика тренингов';
	@override String get clearSongs => 'Пєсње и јих каверы';
	@override String get clearTitle => 'Очистити дане?';
	@override String get cleared => 'Дане очишчене';
	@override late final _Translations$settings$colors$isv colors = _Translations$settings$colors$isv._(_root);
	@override String get data => 'Дане';
	@override String get language => 'Језык';
	@override String get open => 'Наставјења';
	@override String get openMailFailed => 'Не удало се отворити поштову апликацију';
	@override String get openProjectFailed => 'Не удало се отворити страницу пројекта';
	@override String get project => 'Пројект на GitHub';
	@override String get projectHint => 'Ако хочете познати вече о пројекту или поддржати јего, отворите јего страницу';
	@override String get recording => 'Запис';
	@override String get saveFailed => 'Не удало се схранити наставјења';
	@override late final _Translations$settings$storage$isv storage = _Translations$settings$storage$isv._(_root);
	@override String get support => 'Поддржка';
	@override String get theme => 'Тема';
	@override late final _Translations$settings$themes$isv themes = _Translations$settings$themes$isv._(_root);
	@override String get title => 'Наставјења';
	@override String get writeToSupport => 'Написати в поддржку';
}

// Path: song
class _Translations$song$isv extends Translations$song$en {
	_Translations$song$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get actions => 'Дєјања';
	@override String get add => 'Додати';
	@override String get addSong => 'Додати пєсњу';
	@override String get album => 'Албум';
	@override String get all => 'Все';
	@override String get allArtists => 'Вси артисти';
	@override String get artist => 'Артист';
	@override String get artistSearch => 'Искати артиста';
	@override String get countPractice => 'Тренинг';
	@override String get coverSearch => 'Искати каверы по пєсњи';
	@override String get coversTooltip => 'Каверы';
	@override String deleteMessage({required Object name}) => 'Пєсња «${name}» буде одстрањена навєкы.';
	@override String get deleteTitle => 'Одстранити пєсњу?';
	@override String get edit => 'Уредити';
	@override String get editSong => 'Уредити пєсњу';
	@override String get exportDone => 'Експорт укончены';
	@override String get exportQuestion => 'Пєсње, тренингы и хисторија будут схрањене в фајл. При импорту изберете, что из њего взети.';
	@override String get exportSongs => 'Експортовати';
	@override late final _Translations$song$failure$isv failure = _Translations$song$failure$isv._(_root);
	@override String get importSongs => 'Импортовати';
	@override String get leadIn => 'Вступ';
	@override String get lyrics => 'Текст пєсњи';
	@override String microphone({required Object name}) => 'Микрофон: ${name}';
	@override String get myCovers => 'Моје каверы';
	@override String get mySongs => 'Моје пєсње';
	@override String get newSong => 'Нова пєсња';
	@override String get noRecentCovers => 'Послушајте свој кавер — он јави се ту.';
	@override String get noRecentSongs => 'Отворите пєсњу — она јави се ту.';
	@override String get noSongsMessage => 'Додајте прву пєсњу или импортујте резервну копију.';
	@override String get noSongsTitle => 'Јешче нема пєсњеј';
	@override String get optional => 'Опционално';
	@override String get otherArtist => 'Другы артист';
	@override String get pause => 'Пауза';
	@override String get recentlyOpened => 'Недавно отворене';
	@override String get recentlyPlayed => 'Недавно слушане каверы';
	@override String get record => 'Запис';
	@override String get required => 'Наполните то поље';
	@override String get saveChanges => 'Схранити измєны';
	@override String get searchSongs => 'Искати пєсње или артистов';
	@override String get silentTake => 'Запис без звука. Провєрите микрофон (кнопка с микрофоном на панелу).';
	@override String get songName => 'Назва пєсњи';
	@override String songsCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('isv'))(n,
		one: '${n} пєсња',
		few: '${n} пєсње',
		many: '${n} пєсњеј',
		other: '${n} пєсњеј',
	);
	@override late final _Translations$song$sort$isv sort = _Translations$song$sort$isv._(_root);
	@override String get speed => 'Быстрост';
	@override String speedValue({required Object n}) => '${n} px/s';
	@override String get start => 'Старт';
	@override String get statistics => 'Статистика';
	@override String get stopRecording => 'Зауставити запис';
	@override String get sync => 'Синхронизација';
	@override String get tabCovers => 'Каверы';
	@override String get tabHome => 'Дом';
	@override String get tabSongs => 'Пєсње';
	@override String get tabStatistics => 'Прогрес';
	@override String get takeSaved => 'Запис схрањены';
	@override String get trimSilence => 'Одрєзати тишину';
}

// Path: sync
class _Translations$sync$isv extends Translations$sync$en {
	_Translations$sync$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get all => 'Все';
	@override String get anotherDevice => 'Друго устројство';
	@override String applyChosen({required Object n}) => 'Синхронизовати означене (${n})';
	@override late final _Translations$sync$badge$isv badge = _Translations$sync$badge$isv._(_root);
	@override String get codeCopied => 'Код скопированы';
	@override late final _Translations$sync$codes$isv codes = _Translations$sync$codes$isv._(_root);
	@override String get connect => 'Подкључити се';
	@override String get copyCode => 'Копировати код';
	@override String coverTitle({required Object song, required Object date}) => 'Кавер «${song}» од ${date}';
	@override String coversCount({required Object n}) => 'каверы: ${n}';
	@override String deletedCount({required Object n}) => 'одстрањено: ${n}';
	@override String deletedHereAt({required Object date, required Object time}) => 'Одстрањено ту ${date} в ${time}';
	@override String deletedThereAt({required Object date, required Object time}) => 'Одстрањено на другом устројству ${date} в ${time}';
	@override String deletedThereAtDevice({required Object device, required Object date, required Object time}) => 'Одстрањено на «${device}» ${date} в ${time}';
	@override late final _Translations$sync$difference$isv difference = _Translations$sync$difference$isv._(_root);
	@override String differs({required Object list}) => 'Различаје се: ${list}';
	@override String get done => 'Готово';
	@override late final _Translations$sync$failure$isv failure = _Translations$sync$failure$isv._(_root);
	@override String get goneSong => 'пєсња, кторој уж нема';
	@override String get hideList => 'Скрыти список';
	@override String get intro => 'Прєнесите пєсње, каверы, тренингы и хисторију међу устројствами. Прєд каждоју измєноју видите все измєны за оба устројства, додавања и одстрањења, и означајете те, кторе трєба внести.';
	@override String get orPaste => 'или вставите код из другого устројства';
	@override late final _Translations$sync$peer$isv peer = _Translations$sync$peer$isv._(_root);
	@override String peerStep({required Object device, required Object step}) => '${device}: ${step}';
	@override String peerStopped({required Object device, required Object reason}) => '${device} зауставил синхронизацију: ${reason}';
	@override String get qrHint => 'На другом устројству отворите «Синхронизација» → «Скановати QR-код». Оба устројства мора быти в једној сєти Wi‑Fi.';
	@override String get received => 'Додано ту';
	@override String get restoredHere => 'Было одстрањено на том устројству';
	@override String restoredThere({required Object device}) => 'Было одстрањено на «${device}»';
	@override String get reviewMessage => 'Внесене будут само означене измєны. Неозначене оставајут, како сут, на обох устројствах и будут прєдложене опет в слєдујучи раз.';
	@override String get reviewTitle => 'Изберите, что синхронизовати';
	@override String get scanQr => 'Скановати QR-код';
	@override String get scanTitle => 'Сканујте QR-код';
	@override String get sent => 'Додано на друго устројство';
	@override String sessionsCount({required Object n}) => 'тренингы: ${n}';
	@override String get showList => 'Показати список';
	@override String get showQr => 'Показати QR-код';
	@override String songItem({required Object song}) => 'Пєсња «${song}»';
	@override String songsCount({required Object n}) => 'пєсње: ${n}';
	@override late final _Translations$sync$step$isv step = _Translations$sync$step$isv._(_root);
	@override String get synced => 'Синхронизовано';
	@override String get title => 'Синхронизација';
	@override String toHere({required Object device}) => 'Из «${device}» на то устројство';
	@override String toThere({required Object device}) => 'Из того устројства на «${device}»';
	@override String updateHere({required Object list, required Object device}) => 'Бере ${list} из «${device}»';
	@override String updateThere({required Object device, required Object list}) => '«${device}» бере ${list} из того устројства';
	@override String updatedCount({required Object n}) => 'обновјено: ${n}';
	@override String get waiting => 'Чекајемо, доколє друго устројство сканује код…';
	@override String get webCantConnect => 'Тој код јест за синхронизацију прєз Wi‑Fi, ктору веб-версија не умєје. На другом устројству изберите «Веб-версија или без Wi‑Fi».';
	@override String withCovers({required Object n}) => 'с каверами: ${n}';
}

// Path: tuner
class _Translations$tuner$isv extends Translations$tuner$en {
	_Translations$tuner$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get title => 'Тјунер';
	@override String get open => 'Настројити инструмент';
	@override String get playString => 'Играј на струнє';
	@override String get inTune => 'Настројено';
	@override String get tuneUp => 'Натегни выше';
	@override String get tuneDown => 'Опусти ниже';
	@override String hertz({required Object value}) => '${value} Hz';
	@override String cents({required Object value}) => '${value} центов';
	@override String get retry => 'Попробовати поновно';
	@override late final _Translations$tuner$instruments$isv instruments = _Translations$tuner$instruments$isv._(_root);
	@override late final _Translations$tuner$failure$isv failure = _Translations$tuner$failure$isv._(_root);
}

// Path: vocalEnhance
class _Translations$vocalEnhance$isv extends Translations$vocalEnhance$en {
	_Translations$vocalEnhance$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override late final _Translations$vocalEnhance$failure$isv failure = _Translations$vocalEnhance$failure$isv._(_root);
}

// Path: enhance
class _Translations$enhance$isv extends Translations$enhance$en {
	_Translations$enhance$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get title => 'Улєпшење гласа';
	@override String get open => 'Улєпшење гласа';
	@override String get openHint => 'Како записы сут очишчене и улєпшене; послушајте приклад';
	@override String get reset => 'Вратити прєдуставјења';
	@override String get resetDone => 'Вратено к прєдуставјењам';
	@override String get appliesHint => 'Нове записы и «Улєпшити јешче раз» користајут те наставјења.';
	@override String get preset => 'Одправны пункт';
	@override String get presetHint => 'Избор врати все к јего наставјењам.';
	@override late final _Translations$enhance$presets$isv presets = _Translations$enhance$presets$isv._(_root);
	@override String get main => 'Главне';
	@override String get changed => 'измєнено';
	@override String get advanced => 'Подробне';
	@override String get advancedHint => 'Все наставјења, крок по кроку';
	@override late final _Translations$enhance$stages$isv stages = _Translations$enhance$stages$isv._(_root);
	@override late final _Translations$enhance$controls$isv controls = _Translations$enhance$controls$isv._(_root);
	@override late final _Translations$enhance$hints$isv hints = _Translations$enhance$hints$isv._(_root);
	@override late final _Translations$enhance$sample$isv sample = _Translations$enhance$sample$isv._(_root);
}

// Path: backup.failure
class _Translations$backup$failure$isv extends Translations$backup$failure$en {
	_Translations$backup$failure$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get exportSongbook => 'Не удало се направити пєснарник';
	@override String get exportSongs => 'Не удало се експортовати пєсње';
	@override String get importSongs => 'Не удало се импортовати пєсње';
	@override String get noSongs => 'Јешче нема пєсњ за пєснарник';
	@override String get notABackup => 'Тој фајл не јест резервна копија Hitwave Cover';
	@override String get shareBackup => 'Не удало се подєлити резервну копију';
}

// Path: backup.songbook
class _Translations$backup$songbook$isv extends Translations$backup$songbook$en {
	_Translations$backup$songbook$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get open => 'Пєснарник (PDF)';
	@override String get hint => 'Вси пєсње с акордами и табами, кажда од нове страницы, и содржанје со связами к њим';
	@override String get title => 'Пєснарник';
	@override String get contents => 'Содржанје';
	@override String subtitle({required Object count, required Object date}) => 'Пєсње: ${count} · ${date}';
	@override String get done => 'Пєснарник сохранены';
	@override String get dialogTitle => 'Изберите папку за пєснарник';
}

// Path: history.failure
class _Translations$history$failure$isv extends Translations$history$failure$en {
	_Translations$history$failure$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get clear => 'Не удало се очистити хисторију';
	@override String get save => 'Не удало се запаметати хисторију';
}

// Path: recordings.enhanceFailure
class _Translations$recordings$enhanceFailure$isv extends Translations$recordings$enhanceFailure$en {
	_Translations$recordings$enhanceFailure$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get failed => 'Не удало се улєпшити запис';
	@override String get interrupted => 'Улєпшење было прєрвано — пустите јего јешче раз';
	@override String get unavailable => 'Улєпшење звука не јест доступно на тој платформє';
}

// Path: recordings.failure
class _Translations$recordings$failure$isv extends Translations$recordings$failure$en {
	_Translations$recordings$failure$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get busy => 'Запис уже иде';
	@override String get delete => 'Не удало се одстранити запис';
	@override String get fileMissing => 'Фајл записа не најдены';
	@override String get importRecordings => 'Не удало се додати записы из архива';
	@override String get listMicrophones => 'Не удало се достати спис микрофонов';
	@override String get microphonePermission => 'Нема доступа к микрофону. Дозволите јего в наставјењах.';
	@override String get notFound => 'Запис не најдены';
	@override String get notRecording => 'Запис не иде';
	@override String get play => 'Не удало се пустити запис';
	@override String get save => 'Не удало се схранити запис';
	@override String get savePreferences => 'Не удало се запаметати наставјења записа';
	@override String get share => 'Не удало се послати запис';
	@override String get showInFolder => 'Не удало се отворити папку';
	@override String get start => 'Не удало се начети запис';
	@override String get enhanceSample => 'Не удало се приправити приклад';
	@override String get writeWav => 'Не удало се записати запис како WAV за старшу версију апликације';
}

// Path: settings.colors
class _Translations$settings$colors$isv extends Translations$settings$colors$en {
	_Translations$settings$colors$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get azure => 'Азурна';
	@override String get blue => 'Сиња';
	@override String get brown => 'Каштанова';
	@override String get coral => 'Коралова';
	@override String get gold => 'Злата';
	@override String get green => 'Зелена';
	@override String get indigo => 'Индиго';
	@override String get lilac => 'Лилова';
	@override String get olive => 'Маслинова';
	@override String get orange => 'Оранжева';
	@override String get pink => 'Розова';
	@override String get raspberry => 'Малинова';
	@override String get red => 'Чрвена';
	@override String get teal => 'Морска';
	@override String get violet => 'Фиолетова';
}

// Path: settings.storage
class _Translations$settings$storage$isv extends Translations$settings$storage$en {
	_Translations$settings$storage$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get title => 'Склад';
	@override String usedOf({required Object used, required Object quota}) => 'Зајето \$${used} од \$${quota}';
	@override String usedOfAbout({required Object used, required Object quota}) => 'Зајето \$${used} од приблизно \$${quota}';
	@override String megabytes({required Object value}) => '\$${value} МБ';
	@override String gigabytes({required Object value}) => '\$${value} ГБ';
	@override String get nearlyFull => 'Скоро полно: експортујте резервну копију и одстраните старе каверы, иначе нове записы може не будут сохранене';
	@override String get notKept => 'Прєгледач може одстранити дане апликације, когда на устројству не буде мєста, зато имајте резервну копију';
}

// Path: settings.themes
class _Translations$settings$themes$isv extends Translations$settings$themes$en {
	_Translations$settings$themes$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get glassDark => 'Темно стекло';
	@override String get glassLight => 'Свєтло стекло';
	@override String get neumorphicDark => 'Темны неуморфизм';
	@override String get neumorphicLight => 'Свєтлы неуморфизм';
}

// Path: song.failure
class _Translations$song$failure$isv extends Translations$song$failure$en {
	_Translations$song$failure$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get addCover => 'Не удало се додати кавер.';
	@override String get addSong => 'Не удало се додати пєсњу.';
	@override String get addSongs => 'Не удало се додати пєсње.';
	@override String get deleteCover => 'Не удало се одстранити кавер.';
	@override String get deleteSong => 'Не удало се одстранити пєсњу.';
	@override String get updateCover => 'Не удало се обновити кавер.';
	@override String get updateLeadIn => 'Не удало се схранити вступ.';
	@override String get updateLyrics => 'Не удало се схранити текст.';
	@override String get updateSong => 'Не удало се обновити пєсњу.';
	@override String get updateSpeed => 'Не удало се схранити быстрост.';
}

// Path: song.sort
class _Translations$song$sort$isv extends Translations$song$sort$en {
	_Translations$song$sort$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get artists => 'Артисти';
	@override String get covers => 'Каверы';
	@override String get name => 'A–Z';
	@override String get recent => 'Недавне';
}

// Path: sync.badge
class _Translations$sync$badge$isv extends Translations$sync$badge$en {
	_Translations$sync$badge$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get add => 'Додати';
	@override String get restore => 'Вратити';
	@override String get delete => 'Одстранити';
	@override String get update => 'Измєнити';
}

// Path: sync.codes
class _Translations$sync$codes$isv extends Translations$sync$codes$en {
	_Translations$sync$codes$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get nothingNew => 'Все из другого устројства уж јест ту';
	@override String progress({required Object percent}) => 'Прочитано ${percent}%. Држите камеру на кодах.';
	@override String get receiveHint => 'Наведите камеру на QR-код другого устројства, да был видны цєлы код.';
	@override String get send => 'Показати коды';
	@override String sendHint({required Object n}) => 'На другом устројству отворите «Синхронизација» → «Скановати QR-код» и наведите камеру сјемо. Не затварајте страницу, доколє оно не каже, же все прочитано. Једин круг траје около ${n} с.';
}

// Path: sync.difference
class _Translations$sync$difference$isv extends Translations$sync$difference$en {
	_Translations$sync$difference$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get album => 'албум';
	@override String get lyrics => 'текст';
}

// Path: sync.failure
class _Translations$sync$failure$isv extends Translations$sync$failure$en {
	_Translations$sync$failure$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get busy => 'Синхронизација уже иде';
	@override String get cancelled => 'Ануловано';
	@override String get connect => 'Не удало се подкључити к устројству. Провєрите, же оба сут в једној сєти Wi‑Fi.';
	@override String get emptyCode => 'Впишите или сканујте код';
	@override String get host => 'Не удало се начети синхронизацију';
	@override String get interrupted => 'Синхронизација прєрвала се';
	@override String get noNetwork => 'Нема свези с сєтју. Подкључите се к Wi‑Fi.';
	@override String get notACode => 'То не јест код синхронизације Hitwave Cover';
	@override String get nothingWaits => 'Нема синхронизације, ктора чека на рєшења';
	@override String get peerStopped => 'Друго устројство зауставило синхронизацију';
	@override String get tooBigForCodes => 'Даных јест много за QR-коды. Користајте експорт и импорт.';
}

// Path: sync.peer
class _Translations$sync$peer$isv extends Translations$sync$peer$en {
	_Translations$sync$peer$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get title => 'Что јест друго устројство?';
	@override String get app => 'Апликација в тој самој сєти Wi‑Fi';
	@override String get appHint => 'Android или компјутер. Иде все, такоже каверы.';
	@override String get codes => 'Веб-версија или без Wi‑Fi';
	@override String get codesHint => 'iPhone, прегледач или устројство в другој сєти. Идут пєсње, тренингы и хисторија; каверы остајут.';
}

// Path: sync.step
class _Translations$sync$step$isv extends Translations$sync$step$en {
	_Translations$sync$step$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get applying => 'Примєњајемо рєшења…';
	@override String get choosing => 'избира, что дєлати с разликами…';
	@override String get connecting => 'Подкључајемо се…';
	@override String downloading({required Object done, required Object total}) => 'Пријмајемо каверы ${done} из ${total}';
	@override String get joined => 'подкључило се, обмєњајемо дане…';
	@override String get merging => 'Сједињајемо дане…';
	@override String get reading => 'Доставајемо спис пєсњеј и каверов…';
	@override String uploading({required Object done, required Object total}) => 'Посылајемо каверы ${done} из ${total}';
}

// Path: tuner.instruments
class _Translations$tuner$instruments$isv extends Translations$tuner$instruments$en {
	_Translations$tuner$instruments$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get guitar => 'Гитара';
	@override String get ukulele => 'Укулеле';
	@override String get bass => 'Бас';
	@override String get violin => 'Скрипка';
	@override String get chromatic => 'Хроматичны';
}

// Path: tuner.failure
class _Translations$tuner$failure$isv extends Translations$tuner$failure$en {
	_Translations$tuner$failure$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get microphonePermission => 'Дозволи микрофон, да бы користати тјунер.';
	@override String get start => 'Не удало се отворити микрофон.';
}

// Path: vocalEnhance.failure
class _Translations$vocalEnhance$failure$isv extends Translations$vocalEnhance$failure$en {
	_Translations$vocalEnhance$failure$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get analyze => 'Не удало се измєрити запис';
	@override String get enhance => 'Не удало се улєпшити запис';
	@override String get negativeLeadIn => 'Тишина на почетку не може быти негативна';
	@override String get notWav => 'Улєпшены запис мора быти фајлом .flac или .wav';
	@override String get samePath => 'Улєпшены запис мора быти оддєљным фајлом';
	@override String get unavailable => 'Улєпшење звука не јест доступно на тој платформє';
	@override String get saveOptions => 'Не удало се схранити наставјења улєпшења';
}

// Path: enhance.presets
class _Translations$enhance$presets$isv extends Translations$enhance$presets$en {
	_Translations$enhance$presets$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override late final _Translations$enhance$presets$natural$isv natural = _Translations$enhance$presets$natural$isv._(_root);
	@override late final _Translations$enhance$presets$studio$isv studio = _Translations$enhance$presets$studio$isv._(_root);
	@override late final _Translations$enhance$presets$loudness$isv loudness = _Translations$enhance$presets$loudness$isv._(_root);
	@override late final _Translations$enhance$presets$classic$isv classic = _Translations$enhance$presets$classic$isv._(_root);
}

// Path: enhance.stages
class _Translations$enhance$stages$isv extends Translations$enhance$stages$en {
	_Translations$enhance$stages$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get cleanup => 'Очишчење';
	@override String get tone => 'Тон';
	@override String get deEsser => 'Звукы «с»';
	@override String get compressor => 'Изравњање';
	@override String get expander => 'Паузы';
	@override String get width => 'Ширина звука';
	@override String get loudness => 'Гласност и ограничење';
	@override String get trim => 'Одрєзање тишины';
}

// Path: enhance.controls
class _Translations$enhance$controls$isv extends Translations$enhance$controls$en {
	_Translations$enhance$controls$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get noiseReduction => 'Снижење шума';
	@override String get clarity => 'Јасност';
	@override String get brightness => 'Блєск';
	@override String get boom => 'Низкы тон';
	@override String get sibilance => 'Смекчење «с»';
	@override String get evenness => 'Изравњање';
	@override String get loudness => 'Гласност';
	@override String get highPass => 'Филтр низкого шума';
	@override String get noiseSensitivity => 'Чутливост на шум';
	@override String get noiseTransition => 'Меккост прага шума';
	@override String get toneMaxBoost => 'Баланс тона: највече усиљење';
	@override String get toneMaxCut => 'Баланс тона: највече снижење';
	@override String get toneNoBoostBelow => 'Баланс тона: без усиљења под';
	@override String get boomFrequency => 'Честота низкого тона';
	@override String get clarityFrequency => 'Честота јасности';
	@override String get brightnessFrequency => 'Честота блєска';
	@override String get deEssLow => '«С»: честота од';
	@override String get deEssHigh => '«С»: честота до';
	@override String get deEssAboveVoice => '«С»: чутливост';
	@override String get deEssAttack => '«С»: атака';
	@override String get deEssRelease => '«С»: спад';
	@override String get compressionThreshold => 'Праг';
	@override String get compressionAttack => 'Атака';
	@override String get compressionRelease => 'Спад';
	@override String get compressionKnee => 'Меккост прага';
	@override String get expanderRatio => 'Утишење пауз';
	@override String get expanderBelow => 'Работаје под гласом на';
	@override String get expanderFloor => 'Највече утишење';
	@override String get expanderOpen => 'Час отварјања';
	@override String get expanderClose => 'Час затварјања';
	@override String get monoWidth => 'Гласност ширины';
	@override String get monoWidthLow => 'Ширина: честота од';
	@override String get monoWidthHigh => 'Ширина: честота до';
	@override String get maxGain => 'Највече усиљење тихого записа';
	@override String get truePeak => 'Строп врхов';
	@override String get limiterRelease => 'Ограничење: спад';
	@override String get limiterLookahead => 'Ограничење: гледање напрєд';
	@override String get limiterMakeupMax => 'Највече усиљење по ограничењу';
	@override String get trimPadding => 'Тишина оставјена около';
	@override String get trimAboveNoise => 'Звук выше шума на';
	@override String get trimBelowLoud => 'Звук под најгласнєјшим највече на';
	@override String get trimSilenceBelowLoud => 'Тишина под најгласнєјшим најмење на';
	@override String get trimFade => 'Угасање при одрєзу';
}

// Path: enhance.hints
class _Translations$enhance$hints$isv extends Translations$enhance$hints$en {
	_Translations$enhance$hints$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get noiseReduction => 'Колико се снижаје шум међу нотами.';
	@override String get clarity => 'Слова звучат јаснєје; прємного звучи остро.';
	@override String get brightness => 'Додаје воздух и блєск высокым тонам.';
	@override String get boom => 'Снизите, ако глас звучи глухо или в њем јест много баса.';
	@override String get sibilance => 'Смекчаје остре звукы «с» и «ш».';
	@override String get evenness => 'Приближаје тихе и гласне мєста.';
	@override String get loudness => 'Колико гласны јест резултат; −14 јест обычна гласност музикы в интернету.';
}

// Path: enhance.sample
class _Translations$enhance$sample$isv extends Translations$enhance$sample$en {
	_Translations$enhance$sample$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get title => 'Приклад';
	@override String get hint => 'Краткы глас с шумом: послушајте јего како јест и улєпшены с наставјењами ниже.';
	@override String get original => 'Оригинал';
	@override String get enhanced => 'Улєпшены';
	@override String get stop => 'Зауставити';
	@override String get preparing => 'Улєпшајемо…';
}

// Path: enhance.presets.natural
class _Translations$enhance$presets$natural$isv extends Translations$enhance$presets$natural$en {
	_Translations$enhance$presets$natural$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get label => 'Природны';
	@override String get hint => 'Чисто и отворено: изравњаје тон и ослабјаје само најгласнєјше мєста.';
}

// Path: enhance.presets.studio
class _Translations$enhance$presets$studio$isv extends Translations$enhance$presets$studio$en {
	_Translations$enhance$presets$studio$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get label => 'Студио';
	@override String get hint => 'Ближе и густєје: мење шума, смекчене «с», вече изравњања, гласнєје.';
}

// Path: enhance.presets.loudness
class _Translations$enhance$presets$loudness$isv extends Translations$enhance$presets$loudness$en {
	_Translations$enhance$presets$loudness$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get label => 'Само гласност';
	@override String get hint => 'Без барвјења: само гласност, за сравњење с оригиналом.';
}

// Path: enhance.presets.classic
class _Translations$enhance$presets$classic$isv extends Translations$enhance$presets$classic$en {
	_Translations$enhance$presets$classic$isv._(TranslationsIsv root) : this._root = root, super.internal(root);

	final TranslationsIsv _root; // ignore: unused_field

	// Translations
	@override String get label => 'Класичны';
	@override String get hint => 'Првы звук апликације: постојанны тон и силнєјше изравњање.';
}

/// The flat map containing all translations for locale <isv>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsIsv {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'appTitle' => 'Hitwave Cover',
			'backup.exportDialogTitle' => 'Изберите папку за експорт',
			'backup.failure.exportSongbook' => 'Не удало се направити пєснарник',
			'backup.failure.exportSongs' => 'Не удало се експортовати пєсње',
			'backup.failure.importSongs' => 'Не удало се импортовати пєсње',
			'backup.failure.noSongs' => 'Јешче нема пєсњ за пєснарник',
			'backup.failure.notABackup' => 'Тој фајл не јест резервна копија Hitwave Cover',
			'backup.failure.shareBackup' => 'Не удало се подєлити резервну копију',
			'backup.fromFile' => ({required Object file}) => 'Из «${file}»',
			'backup.importChosen' => ({required Object n}) => 'Импортовати означене (${n})',
			'backup.importHint' => 'Из фајла, такоже из Google Drive',
			'backup.importResult' => ({required Object list}) => 'Импорт укончены: ${list}',
			'backup.includeRecordings' => 'Вкључити записы',
			'backup.nothingNew' => 'Все из того фајла уж јест ту',
			'backup.recordingsNote' => 'Записы сут само на том устројству; с њими фајл стане ZIP-архивом.',
			'backup.reviewMessage' => 'Внесене будут само означене измєны; все друго на том устројству остане, како јест. Что бы ту нєчто замєнило или одстранило, изпрва не јест означено.',
			'backup.reviewTitle' => 'Изберите, что импортовати',
			'backup.share' => 'Подєлити резервну копију',
			'backup.shareHint' => 'Схраните ју в Google Drive или пошлите в другу апликацију',
			'backup.shareQuestion' => 'Пєсње, тренингы и хисторија будут подєљене како фајл, кторы можете схранити в Google Drive или отворити на другом устројству. Записы идут само в ZIP-архиву.',
			'backup.songbook.open' => 'Пєснарник (PDF)',
			'backup.songbook.hint' => 'Вси пєсње с акордами и табами, кажда од нове страницы, и содржанје со связами к њим',
			'backup.songbook.title' => 'Пєснарник',
			'backup.songbook.contents' => 'Содржанје',
			'backup.songbook.subtitle' => ({required Object count, required Object date}) => 'Пєсње: ${count} · ${date}',
			'backup.songbook.done' => 'Пєснарник сохранены',
			'backup.songbook.dialogTitle' => 'Изберите папку за пєснарник',
			'common.cancel' => 'Ануловати',
			'common.clear' => 'Очистити',
			'common.delete' => 'Одстранити',
			'common.nothingFound' => 'Ничто не најдено.',
			'common.songDeleted' => 'Пєсња одстрањена',
			'history.failure.clear' => 'Не удало се очистити хисторију',
			'history.failure.save' => 'Не удало се запаметати хисторију',
			'practice.allStats' => 'Вса статистика',
			'practice.clearFailed' => 'Не удало се очистити тренингы',
			'practice.covers' => 'Каверы',
			'practice.dayStreak' => 'Серија дњев',
			'practice.days' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('isv'))(n, one: '${n} дењ', few: '${n} дни', many: '${n} дњев', other: '${n} дњев', ), 
			'practice.deleteFailed' => 'Не удало се одстранити тренинг',
			'practice.deleteMessage' => 'Он буде одстрањены из статистикы.',
			'practice.deleteTakes' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('isv'))(n, one: 'Такоже одстранити ${n} запис', few: 'Такоже одстранити ${n} записы', many: 'Такоже одстранити ${n} записов', other: 'Такоже одстранити ${n} записов', ), 
			'practice.deleteTitle' => 'Одстранити тутој тренинг?',
			'practice.filterAll' => 'Все',
			'practice.filterPracticeOnly' => 'Само тренингы',
			'practice.filterWithTakes' => 'С записами',
			'practice.hoursMinutes' => ({required Object hours, required Object minutes}) => '${hours} ч ${minutes} мин',
			'practice.importFailed' => 'Не удало се додати тренингы',
			'practice.lessThanMinute' => '< 1 мин',
			'practice.longest' => ({required Object value}) => 'рекорд ${value}',
			'practice.minutes' => ({required Object minutes}) => '${minutes} мин',
			'practice.monthNames.0' => 'Јануар',
			'practice.monthNames.1' => 'Февруар',
			'practice.monthNames.2' => 'Марец',
			'practice.monthNames.3' => 'Априљ',
			'practice.monthNames.4' => 'Мај',
			'practice.monthNames.5' => 'Јуниј',
			'practice.monthNames.6' => 'Јулиј',
			'practice.monthNames.7' => 'Август',
			'practice.monthNames.8' => 'Септембр',
			'practice.monthNames.9' => 'Октобр',
			'practice.monthNames.10' => 'Новембр',
			'practice.monthNames.11' => 'Децембр',
			'practice.nextMonth' => 'Слєдујучи мєсец',
			'practice.noPracticeThisDay' => 'Того дња не было тренинга.',
			'practice.noPracticeYet' => 'Јешче нема тренингов. Отворите пєсњу и притискните «Старт».',
			'practice.previousMonth' => 'Прєдходны мєсец',
			'practice.saveFailed' => 'Не удало се схранити тренинг',
			'practice.sessions' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('isv'))(n, one: '${n} тренинг', few: '${n} тренингы', many: '${n} тренингов', other: '${n} тренингов', ), 
			'practice.streak' => 'Серија',
			'practice.takes' => 'Записы',
			'practice.takesCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('isv'))(n, one: '${n} запис', few: '${n} записы', many: '${n} записов', other: '${n} записов', ), 
			'practice.thisMonth' => 'Тутој мєсец',
			'practice.thisWeek' => 'Тутој тыдењ',
			'practice.today' => 'Днес',
			'practice.topSongs' => 'Најчестєје',
			'practice.total' => 'Всего',
			'practice.week' => 'Тыдењ',
			'practice.weekdayLetters.0' => 'П',
			'practice.weekdayLetters.1' => 'В',
			'practice.weekdayLetters.2' => 'С',
			'practice.weekdayLetters.3' => 'Ч',
			'practice.weekdayLetters.4' => 'П',
			'practice.weekdayLetters.5' => 'С',
			'practice.weekdayLetters.6' => 'Н',
			'practice.weekdayNames.0' => 'Пон',
			'practice.weekdayNames.1' => 'Вто',
			'practice.weekdayNames.2' => 'Срє',
			'practice.weekdayNames.3' => 'Чет',
			'practice.weekdayNames.4' => 'Пет',
			'practice.weekdayNames.5' => 'Суб',
			'practice.weekdayNames.6' => 'Нед',
			'recordings.captionCopied' => 'Опис скопированы — вставите јего (⌘V) како подпис к фајлу.',
			'recordings.deleteMessage' => 'Оригинал и улєпшены фајл будут одстрањене с устројства.',
			'recordings.deleteTitle' => 'Одстранити запис?',
			'recordings.enhanceFailure.failed' => 'Не удало се улєпшити запис',
			'recordings.enhanceFailure.interrupted' => 'Улєпшење было прєрвано — пустите јего јешче раз',
			'recordings.enhanceFailure.unavailable' => 'Улєпшење звука не јест доступно на тој платформє',
			'recordings.enhanceNow' => 'Улєпшити',
			'recordings.enhanced' => 'Улєпшены',
			'recordings.enhancing' => 'Улєпшајемо…',
			'recordings.failure.busy' => 'Запис уже иде',
			'recordings.failure.delete' => 'Не удало се одстранити запис',
			'recordings.failure.fileMissing' => 'Фајл записа не најдены',
			'recordings.failure.importRecordings' => 'Не удало се додати записы из архива',
			'recordings.failure.listMicrophones' => 'Не удало се достати спис микрофонов',
			'recordings.failure.microphonePermission' => 'Нема доступа к микрофону. Дозволите јего в наставјењах.',
			'recordings.failure.notFound' => 'Запис не најдены',
			'recordings.failure.notRecording' => 'Запис не иде',
			'recordings.failure.play' => 'Не удало се пустити запис',
			'recordings.failure.save' => 'Не удало се схранити запис',
			'recordings.failure.savePreferences' => 'Не удало се запаметати наставјења записа',
			'recordings.failure.share' => 'Не удало се послати запис',
			'recordings.failure.showInFolder' => 'Не удало се отворити папку',
			'recordings.failure.start' => 'Не удало се начети запис',
			'recordings.failure.enhanceSample' => 'Не удало се приправити приклад',
			'recordings.failure.writeWav' => 'Не удало се записати запис како WAV за старшу версију апликације',
			'recordings.microphoneHint' => 'Ако слушалкы сут подкључене к гнєздку, система може записывати из њих. Изберите внутрны микрофон.',
			'recordings.microphoneTitle' => 'Микрофон',
			'recordings.noCovers' => 'Јешче нема каверов. Отворите пєсњу, означите «Запис» и притискните «Старт».',
			'recordings.noTakes' => 'Јешче нема записов. Означите «Запис» и притискните «Старт».',
			'recordings.notEnhanced' => 'Не улєпшено',
			'recordings.original' => 'Оригинал',
			'recordings.pause' => 'Пауза',
			'recordings.play' => 'Слушати',
			'recordings.preparingMp3' => 'Приправјајемо MP3…',
			'recordings.retry' => 'Улєпшити јешче раз',
			'recordings.share' => 'Послати',
			'recordings.showInFolder' => 'Показати в папке',
			'recordings.silent' => 'Без звука — провєрите микрофон',
			'recordings.systemMicrophone' => 'Како в системє',
			'recordings.title' => 'Записы',
			'settings.accentColor' => 'Барва акцента',
			'settings.clear' => 'Очистити',
			'settings.clearCovers' => 'Каверы',
			'settings.clearData' => 'Очистити дане',
			'settings.clearHistory' => 'Недавно отворене и слушане',
			'settings.clearMessage' => 'Изберите, что одстранити. То не можно вратити.',
			'settings.clearPractice' => 'Статистика тренингов',
			'settings.clearSongs' => 'Пєсње и јих каверы',
			'settings.clearTitle' => 'Очистити дане?',
			'settings.cleared' => 'Дане очишчене',
			'settings.colors.azure' => 'Азурна',
			'settings.colors.blue' => 'Сиња',
			'settings.colors.brown' => 'Каштанова',
			'settings.colors.coral' => 'Коралова',
			'settings.colors.gold' => 'Злата',
			'settings.colors.green' => 'Зелена',
			'settings.colors.indigo' => 'Индиго',
			'settings.colors.lilac' => 'Лилова',
			'settings.colors.olive' => 'Маслинова',
			'settings.colors.orange' => 'Оранжева',
			'settings.colors.pink' => 'Розова',
			'settings.colors.raspberry' => 'Малинова',
			'settings.colors.red' => 'Чрвена',
			'settings.colors.teal' => 'Морска',
			'settings.colors.violet' => 'Фиолетова',
			'settings.data' => 'Дане',
			'settings.language' => 'Језык',
			'settings.open' => 'Наставјења',
			'settings.openMailFailed' => 'Не удало се отворити поштову апликацију',
			'settings.openProjectFailed' => 'Не удало се отворити страницу пројекта',
			'settings.project' => 'Пројект на GitHub',
			'settings.projectHint' => 'Ако хочете познати вече о пројекту или поддржати јего, отворите јего страницу',
			'settings.recording' => 'Запис',
			'settings.saveFailed' => 'Не удало се схранити наставјења',
			'settings.storage.title' => 'Склад',
			'settings.storage.usedOf' => ({required Object used, required Object quota}) => 'Зајето \$${used} од \$${quota}',
			'settings.storage.usedOfAbout' => ({required Object used, required Object quota}) => 'Зајето \$${used} од приблизно \$${quota}',
			'settings.storage.megabytes' => ({required Object value}) => '\$${value} МБ',
			'settings.storage.gigabytes' => ({required Object value}) => '\$${value} ГБ',
			'settings.storage.nearlyFull' => 'Скоро полно: експортујте резервну копију и одстраните старе каверы, иначе нове записы може не будут сохранене',
			'settings.storage.notKept' => 'Прєгледач може одстранити дане апликације, когда на устројству не буде мєста, зато имајте резервну копију',
			'settings.support' => 'Поддржка',
			'settings.theme' => 'Тема',
			'settings.themes.glassDark' => 'Темно стекло',
			'settings.themes.glassLight' => 'Свєтло стекло',
			'settings.themes.neumorphicDark' => 'Темны неуморфизм',
			'settings.themes.neumorphicLight' => 'Свєтлы неуморфизм',
			'settings.title' => 'Наставјења',
			'settings.writeToSupport' => 'Написати в поддржку',
			'song.actions' => 'Дєјања',
			'song.add' => 'Додати',
			'song.addSong' => 'Додати пєсњу',
			'song.album' => 'Албум',
			'song.all' => 'Все',
			'song.allArtists' => 'Вси артисти',
			'song.artist' => 'Артист',
			'song.artistSearch' => 'Искати артиста',
			'song.countPractice' => 'Тренинг',
			'song.coverSearch' => 'Искати каверы по пєсњи',
			'song.coversTooltip' => 'Каверы',
			'song.deleteMessage' => ({required Object name}) => 'Пєсња «${name}» буде одстрањена навєкы.',
			'song.deleteTitle' => 'Одстранити пєсњу?',
			'song.edit' => 'Уредити',
			'song.editSong' => 'Уредити пєсњу',
			'song.exportDone' => 'Експорт укончены',
			'song.exportQuestion' => 'Пєсње, тренингы и хисторија будут схрањене в фајл. При импорту изберете, что из њего взети.',
			'song.exportSongs' => 'Експортовати',
			'song.failure.addCover' => 'Не удало се додати кавер.',
			'song.failure.addSong' => 'Не удало се додати пєсњу.',
			'song.failure.addSongs' => 'Не удало се додати пєсње.',
			'song.failure.deleteCover' => 'Не удало се одстранити кавер.',
			'song.failure.deleteSong' => 'Не удало се одстранити пєсњу.',
			'song.failure.updateCover' => 'Не удало се обновити кавер.',
			'song.failure.updateLeadIn' => 'Не удало се схранити вступ.',
			'song.failure.updateLyrics' => 'Не удало се схранити текст.',
			'song.failure.updateSong' => 'Не удало се обновити пєсњу.',
			'song.failure.updateSpeed' => 'Не удало се схранити быстрост.',
			'song.importSongs' => 'Импортовати',
			'song.leadIn' => 'Вступ',
			'song.lyrics' => 'Текст пєсњи',
			'song.microphone' => ({required Object name}) => 'Микрофон: ${name}',
			'song.myCovers' => 'Моје каверы',
			'song.mySongs' => 'Моје пєсње',
			'song.newSong' => 'Нова пєсња',
			'song.noRecentCovers' => 'Послушајте свој кавер — он јави се ту.',
			'song.noRecentSongs' => 'Отворите пєсњу — она јави се ту.',
			'song.noSongsMessage' => 'Додајте прву пєсњу или импортујте резервну копију.',
			'song.noSongsTitle' => 'Јешче нема пєсњеј',
			'song.optional' => 'Опционално',
			'song.otherArtist' => 'Другы артист',
			'song.pause' => 'Пауза',
			'song.recentlyOpened' => 'Недавно отворене',
			'song.recentlyPlayed' => 'Недавно слушане каверы',
			'song.record' => 'Запис',
			'song.required' => 'Наполните то поље',
			'song.saveChanges' => 'Схранити измєны',
			'song.searchSongs' => 'Искати пєсње или артистов',
			'song.silentTake' => 'Запис без звука. Провєрите микрофон (кнопка с микрофоном на панелу).',
			'song.songName' => 'Назва пєсњи',
			'song.songsCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('isv'))(n, one: '${n} пєсња', few: '${n} пєсње', many: '${n} пєсњеј', other: '${n} пєсњеј', ), 
			'song.sort.artists' => 'Артисти',
			'song.sort.covers' => 'Каверы',
			'song.sort.name' => 'A–Z',
			'song.sort.recent' => 'Недавне',
			'song.speed' => 'Быстрост',
			'song.speedValue' => ({required Object n}) => '${n} px/s',
			'song.start' => 'Старт',
			'song.statistics' => 'Статистика',
			'song.stopRecording' => 'Зауставити запис',
			'song.sync' => 'Синхронизација',
			'song.tabCovers' => 'Каверы',
			'song.tabHome' => 'Дом',
			'song.tabSongs' => 'Пєсње',
			'song.tabStatistics' => 'Прогрес',
			'song.takeSaved' => 'Запис схрањены',
			'song.trimSilence' => 'Одрєзати тишину',
			'sync.all' => 'Все',
			'sync.anotherDevice' => 'Друго устројство',
			'sync.applyChosen' => ({required Object n}) => 'Синхронизовати означене (${n})',
			'sync.badge.add' => 'Додати',
			'sync.badge.restore' => 'Вратити',
			'sync.badge.delete' => 'Одстранити',
			'sync.badge.update' => 'Измєнити',
			'sync.codeCopied' => 'Код скопированы',
			'sync.codes.nothingNew' => 'Все из другого устројства уж јест ту',
			'sync.codes.progress' => ({required Object percent}) => 'Прочитано ${percent}%. Држите камеру на кодах.',
			'sync.codes.receiveHint' => 'Наведите камеру на QR-код другого устројства, да был видны цєлы код.',
			'sync.codes.send' => 'Показати коды',
			'sync.codes.sendHint' => ({required Object n}) => 'На другом устројству отворите «Синхронизација» → «Скановати QR-код» и наведите камеру сјемо. Не затварајте страницу, доколє оно не каже, же все прочитано. Једин круг траје около ${n} с.',
			'sync.connect' => 'Подкључити се',
			'sync.copyCode' => 'Копировати код',
			'sync.coverTitle' => ({required Object song, required Object date}) => 'Кавер «${song}» од ${date}',
			'sync.coversCount' => ({required Object n}) => 'каверы: ${n}',
			'sync.deletedCount' => ({required Object n}) => 'одстрањено: ${n}',
			'sync.deletedHereAt' => ({required Object date, required Object time}) => 'Одстрањено ту ${date} в ${time}',
			'sync.deletedThereAt' => ({required Object date, required Object time}) => 'Одстрањено на другом устројству ${date} в ${time}',
			'sync.deletedThereAtDevice' => ({required Object device, required Object date, required Object time}) => 'Одстрањено на «${device}» ${date} в ${time}',
			'sync.difference.album' => 'албум',
			'sync.difference.lyrics' => 'текст',
			'sync.differs' => ({required Object list}) => 'Различаје се: ${list}',
			'sync.done' => 'Готово',
			'sync.failure.busy' => 'Синхронизација уже иде',
			'sync.failure.cancelled' => 'Ануловано',
			'sync.failure.connect' => 'Не удало се подкључити к устројству. Провєрите, же оба сут в једној сєти Wi‑Fi.',
			'sync.failure.emptyCode' => 'Впишите или сканујте код',
			'sync.failure.host' => 'Не удало се начети синхронизацију',
			'sync.failure.interrupted' => 'Синхронизација прєрвала се',
			'sync.failure.noNetwork' => 'Нема свези с сєтју. Подкључите се к Wi‑Fi.',
			'sync.failure.notACode' => 'То не јест код синхронизације Hitwave Cover',
			'sync.failure.nothingWaits' => 'Нема синхронизације, ктора чека на рєшења',
			'sync.failure.peerStopped' => 'Друго устројство зауставило синхронизацију',
			'sync.failure.tooBigForCodes' => 'Даных јест много за QR-коды. Користајте експорт и импорт.',
			'sync.goneSong' => 'пєсња, кторој уж нема',
			'sync.hideList' => 'Скрыти список',
			'sync.intro' => 'Прєнесите пєсње, каверы, тренингы и хисторију међу устројствами. Прєд каждоју измєноју видите все измєны за оба устројства, додавања и одстрањења, и означајете те, кторе трєба внести.',
			'sync.orPaste' => 'или вставите код из другого устројства',
			'sync.peer.title' => 'Что јест друго устројство?',
			'sync.peer.app' => 'Апликација в тој самој сєти Wi‑Fi',
			'sync.peer.appHint' => 'Android или компјутер. Иде все, такоже каверы.',
			'sync.peer.codes' => 'Веб-версија или без Wi‑Fi',
			'sync.peer.codesHint' => 'iPhone, прегледач или устројство в другој сєти. Идут пєсње, тренингы и хисторија; каверы остајут.',
			'sync.peerStep' => ({required Object device, required Object step}) => '${device}: ${step}',
			'sync.peerStopped' => ({required Object device, required Object reason}) => '${device} зауставил синхронизацију: ${reason}',
			'sync.qrHint' => 'На другом устројству отворите «Синхронизација» → «Скановати QR-код». Оба устројства мора быти в једној сєти Wi‑Fi.',
			'sync.received' => 'Додано ту',
			'sync.restoredHere' => 'Было одстрањено на том устројству',
			'sync.restoredThere' => ({required Object device}) => 'Было одстрањено на «${device}»',
			'sync.reviewMessage' => 'Внесене будут само означене измєны. Неозначене оставајут, како сут, на обох устројствах и будут прєдложене опет в слєдујучи раз.',
			'sync.reviewTitle' => 'Изберите, что синхронизовати',
			'sync.scanQr' => 'Скановати QR-код',
			'sync.scanTitle' => 'Сканујте QR-код',
			'sync.sent' => 'Додано на друго устројство',
			'sync.sessionsCount' => ({required Object n}) => 'тренингы: ${n}',
			'sync.showList' => 'Показати список',
			'sync.showQr' => 'Показати QR-код',
			'sync.songItem' => ({required Object song}) => 'Пєсња «${song}»',
			'sync.songsCount' => ({required Object n}) => 'пєсње: ${n}',
			'sync.step.applying' => 'Примєњајемо рєшења…',
			'sync.step.choosing' => 'избира, что дєлати с разликами…',
			'sync.step.connecting' => 'Подкључајемо се…',
			'sync.step.downloading' => ({required Object done, required Object total}) => 'Пријмајемо каверы ${done} из ${total}',
			'sync.step.joined' => 'подкључило се, обмєњајемо дане…',
			'sync.step.merging' => 'Сједињајемо дане…',
			'sync.step.reading' => 'Доставајемо спис пєсњеј и каверов…',
			'sync.step.uploading' => ({required Object done, required Object total}) => 'Посылајемо каверы ${done} из ${total}',
			'sync.synced' => 'Синхронизовано',
			'sync.title' => 'Синхронизација',
			'sync.toHere' => ({required Object device}) => 'Из «${device}» на то устројство',
			'sync.toThere' => ({required Object device}) => 'Из того устројства на «${device}»',
			'sync.updateHere' => ({required Object list, required Object device}) => 'Бере ${list} из «${device}»',
			'sync.updateThere' => ({required Object device, required Object list}) => '«${device}» бере ${list} из того устројства',
			'sync.updatedCount' => ({required Object n}) => 'обновјено: ${n}',
			'sync.waiting' => 'Чекајемо, доколє друго устројство сканује код…',
			'sync.webCantConnect' => 'Тој код јест за синхронизацију прєз Wi‑Fi, ктору веб-версија не умєје. На другом устројству изберите «Веб-версија или без Wi‑Fi».',
			'sync.withCovers' => ({required Object n}) => 'с каверами: ${n}',
			'tuner.title' => 'Тјунер',
			'tuner.open' => 'Настројити инструмент',
			'tuner.playString' => 'Играј на струнє',
			'tuner.inTune' => 'Настројено',
			'tuner.tuneUp' => 'Натегни выше',
			'tuner.tuneDown' => 'Опусти ниже',
			'tuner.hertz' => ({required Object value}) => '${value} Hz',
			'tuner.cents' => ({required Object value}) => '${value} центов',
			'tuner.retry' => 'Попробовати поновно',
			'tuner.instruments.guitar' => 'Гитара',
			'tuner.instruments.ukulele' => 'Укулеле',
			'tuner.instruments.bass' => 'Бас',
			'tuner.instruments.violin' => 'Скрипка',
			'tuner.instruments.chromatic' => 'Хроматичны',
			'tuner.failure.microphonePermission' => 'Дозволи микрофон, да бы користати тјунер.',
			'tuner.failure.start' => 'Не удало се отворити микрофон.',
			'vocalEnhance.failure.analyze' => 'Не удало се измєрити запис',
			'vocalEnhance.failure.enhance' => 'Не удало се улєпшити запис',
			'vocalEnhance.failure.negativeLeadIn' => 'Тишина на почетку не може быти негативна',
			'vocalEnhance.failure.notWav' => 'Улєпшены запис мора быти фајлом .flac или .wav',
			'vocalEnhance.failure.samePath' => 'Улєпшены запис мора быти оддєљным фајлом',
			'vocalEnhance.failure.unavailable' => 'Улєпшење звука не јест доступно на тој платформє',
			'vocalEnhance.failure.saveOptions' => 'Не удало се схранити наставјења улєпшења',
			'enhance.title' => 'Улєпшење гласа',
			'enhance.open' => 'Улєпшење гласа',
			'enhance.openHint' => 'Како записы сут очишчене и улєпшене; послушајте приклад',
			'enhance.reset' => 'Вратити прєдуставјења',
			'enhance.resetDone' => 'Вратено к прєдуставјењам',
			'enhance.appliesHint' => 'Нове записы и «Улєпшити јешче раз» користајут те наставјења.',
			'enhance.preset' => 'Одправны пункт',
			'enhance.presetHint' => 'Избор врати все к јего наставјењам.',
			'enhance.presets.natural.label' => 'Природны',
			'enhance.presets.natural.hint' => 'Чисто и отворено: изравњаје тон и ослабјаје само најгласнєјше мєста.',
			'enhance.presets.studio.label' => 'Студио',
			'enhance.presets.studio.hint' => 'Ближе и густєје: мење шума, смекчене «с», вече изравњања, гласнєје.',
			'enhance.presets.loudness.label' => 'Само гласност',
			'enhance.presets.loudness.hint' => 'Без барвјења: само гласност, за сравњење с оригиналом.',
			'enhance.presets.classic.label' => 'Класичны',
			'enhance.presets.classic.hint' => 'Првы звук апликације: постојанны тон и силнєјше изравњање.',
			'enhance.main' => 'Главне',
			'enhance.changed' => 'измєнено',
			'enhance.advanced' => 'Подробне',
			'enhance.advancedHint' => 'Все наставјења, крок по кроку',
			'enhance.stages.cleanup' => 'Очишчење',
			'enhance.stages.tone' => 'Тон',
			'enhance.stages.deEsser' => 'Звукы «с»',
			'enhance.stages.compressor' => 'Изравњање',
			'enhance.stages.expander' => 'Паузы',
			'enhance.stages.width' => 'Ширина звука',
			'enhance.stages.loudness' => 'Гласност и ограничење',
			'enhance.stages.trim' => 'Одрєзање тишины',
			'enhance.controls.noiseReduction' => 'Снижење шума',
			'enhance.controls.clarity' => 'Јасност',
			'enhance.controls.brightness' => 'Блєск',
			'enhance.controls.boom' => 'Низкы тон',
			'enhance.controls.sibilance' => 'Смекчење «с»',
			'enhance.controls.evenness' => 'Изравњање',
			'enhance.controls.loudness' => 'Гласност',
			'enhance.controls.highPass' => 'Филтр низкого шума',
			'enhance.controls.noiseSensitivity' => 'Чутливост на шум',
			'enhance.controls.noiseTransition' => 'Меккост прага шума',
			'enhance.controls.toneMaxBoost' => 'Баланс тона: највече усиљење',
			'enhance.controls.toneMaxCut' => 'Баланс тона: највече снижење',
			'enhance.controls.toneNoBoostBelow' => 'Баланс тона: без усиљења под',
			'enhance.controls.boomFrequency' => 'Честота низкого тона',
			'enhance.controls.clarityFrequency' => 'Честота јасности',
			'enhance.controls.brightnessFrequency' => 'Честота блєска',
			'enhance.controls.deEssLow' => '«С»: честота од',
			'enhance.controls.deEssHigh' => '«С»: честота до',
			'enhance.controls.deEssAboveVoice' => '«С»: чутливост',
			'enhance.controls.deEssAttack' => '«С»: атака',
			'enhance.controls.deEssRelease' => '«С»: спад',
			'enhance.controls.compressionThreshold' => 'Праг',
			'enhance.controls.compressionAttack' => 'Атака',
			'enhance.controls.compressionRelease' => 'Спад',
			'enhance.controls.compressionKnee' => 'Меккост прага',
			'enhance.controls.expanderRatio' => 'Утишење пауз',
			'enhance.controls.expanderBelow' => 'Работаје под гласом на',
			'enhance.controls.expanderFloor' => 'Највече утишење',
			'enhance.controls.expanderOpen' => 'Час отварјања',
			'enhance.controls.expanderClose' => 'Час затварјања',
			'enhance.controls.monoWidth' => 'Гласност ширины',
			'enhance.controls.monoWidthLow' => 'Ширина: честота од',
			'enhance.controls.monoWidthHigh' => 'Ширина: честота до',
			'enhance.controls.maxGain' => 'Највече усиљење тихого записа',
			'enhance.controls.truePeak' => 'Строп врхов',
			'enhance.controls.limiterRelease' => 'Ограничење: спад',
			'enhance.controls.limiterLookahead' => 'Ограничење: гледање напрєд',
			'enhance.controls.limiterMakeupMax' => 'Највече усиљење по ограничењу',
			'enhance.controls.trimPadding' => 'Тишина оставјена около',
			'enhance.controls.trimAboveNoise' => 'Звук выше шума на',
			'enhance.controls.trimBelowLoud' => 'Звук под најгласнєјшим највече на',
			'enhance.controls.trimSilenceBelowLoud' => 'Тишина под најгласнєјшим најмење на',
			'enhance.controls.trimFade' => 'Угасање при одрєзу',
			'enhance.hints.noiseReduction' => 'Колико се снижаје шум међу нотами.',
			'enhance.hints.clarity' => 'Слова звучат јаснєје; прємного звучи остро.',
			'enhance.hints.brightness' => 'Додаје воздух и блєск высокым тонам.',
			'enhance.hints.boom' => 'Снизите, ако глас звучи глухо или в њем јест много баса.',
			'enhance.hints.sibilance' => 'Смекчаје остре звукы «с» и «ш».',
			'enhance.hints.evenness' => 'Приближаје тихе и гласне мєста.',
			'enhance.hints.loudness' => 'Колико гласны јест резултат; −14 јест обычна гласност музикы в интернету.',
			'enhance.sample.title' => 'Приклад',
			'enhance.sample.hint' => 'Краткы глас с шумом: послушајте јего како јест и улєпшены с наставјењами ниже.',
			'enhance.sample.original' => 'Оригинал',
			'enhance.sample.enhanced' => 'Улєпшены',
			'enhance.sample.stop' => 'Зауставити',
			'enhance.sample.preparing' => 'Улєпшајемо…',
			_ => null,
		};
	}
}
