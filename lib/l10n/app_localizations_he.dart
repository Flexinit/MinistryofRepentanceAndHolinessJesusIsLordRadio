// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class AppLocalizationsHe extends AppLocalizations {
  AppLocalizationsHe([String locale = 'he']) : super(locale);

  @override
  String get appName => 'חזור בתשובה והכן את הדרך';

  @override
  String get ministryName => 'משרד התשובה והקדושה';

  @override
  String get radioStation => 'רדיו ישוע הוא אדון';

  @override
  String get liveStream => 'שידור חי';

  @override
  String get buffering => 'טוען...';

  @override
  String get loading => 'טוען';

  @override
  String get heIsComing => 'עברים יב:יד';

  @override
  String get beHoly => 'היו קדושים';

  @override
  String get landingLine1 => 'הכינו את הדרך';

  @override
  String get landingLine2 => 'המשיח בא';

  @override
  String get landingLine3 => 'ישעיהו מ:ג';

  @override
  String get shareMessage =>
      'הורד את אפליקציית חזור בתשובה והכן את הדרך ב-Google Play https://play.google.com/store/apps/details?id=com.jesusislordradio.org';

  @override
  String get recordingStart => 'מקליט שידור...';

  @override
  String recordingSaved(String fileName) {
    return 'ההקלטה נשמרה: $fileName';
  }

  @override
  String get streamError => 'מתנצלים, לא ניתן להפעיל את השידור. ננסה שוב.';

  @override
  String get menuHome => 'בית';

  @override
  String get menuRecordings => 'הקלטות';

  @override
  String get menuYoutube => 'YouTube';

  @override
  String get menuSettings => 'הגדרות';

  @override
  String get nowPlaying => 'מתנגן עכשיו';

  @override
  String get myRecordings => 'ההקלטות שלי';

  @override
  String get albumPhotos => 'אלבום תמונות';

  @override
  String get website => 'אתר אינטרנט';

  @override
  String get facebook => 'פייסבוק';

  @override
  String get xTwitter => 'x (לשעבר טוויטר)';

  @override
  String get contactUs => 'צור קשר';

  @override
  String get exit => 'יציאה';

  @override
  String get exitConfirm => 'האם אתה בטוח שברצונך לצאת?';

  @override
  String get yes => 'כן';

  @override
  String get no => 'לא';

  @override
  String get pressBackAgainToExit => 'לחץ שוב על חזור כדי לצאת';

  @override
  String get nameYourRecording => 'תן שם להקלטה שלך';

  @override
  String get enterFileName => 'הזן שם קובץ';

  @override
  String get cancel => 'ביטול';

  @override
  String get start => 'התחל';

  @override
  String recordingStarted(String fileName) {
    return 'ההקלטה החלה: $fileName';
  }

  @override
  String somethingWentWrong(String fileName) {
    return 'משהו השתבש: $fileName';
  }

  @override
  String get retry => 'נסה שוב';

  @override
  String get ok => 'אישור';

  @override
  String get getInTouch => 'נהיה בקשר';

  @override
  String get prayerAndCounselling => 'לתפילה וייעוץ';

  @override
  String get emailUs => 'שלח לנו אימייל';

  @override
  String get callUs => 'התקשר אלינו';

  @override
  String get whatsApp => 'WhatsApp';

  @override
  String get chatWithUsInstantly => 'צ\'אט איתנו מיידית';

  @override
  String get available247 => 'זמין 24/7';

  @override
  String get contactUsTitle => 'צור קשר';

  @override
  String get noRecordingsFound => 'לא נמצאו הקלטות.';

  @override
  String get deleteRecording => 'מחק הקלטה';

  @override
  String get deleteConfirm => 'האם אתה בטוח שברצונך למחוק הקלטה זו?';

  @override
  String get delete => 'מחק';

  @override
  String get language => 'שפה';

  @override
  String get selectLanguage => 'בחר שפה';

  @override
  String get english => 'אנגלית';

  @override
  String get swahili => 'סוואהילית';

  @override
  String get spanish => 'ספרדית';

  @override
  String get hebrew => 'עברית';

  @override
  String get noInternet => 'No internet connection. Please check your network.';
}
