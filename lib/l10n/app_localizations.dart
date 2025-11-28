import 'package:flutter/widgets.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const supportedLocales = [Locale('ar'), Locale('en')];

  static const _localizedValues = <String, Map<String, String>>{
    'ar': {
      'appTitle': 'مهامي',
      'today': 'اليوم',
      'upcoming': 'قادم',
      'all': 'الكل',
      'newTask': 'مهمة جديدة',
      'onb1': 'نظّم يومك بسهولة مع مهام ذكية وحركة سلسة',
      'onb3Title': 'ذكّر نفسك دائمًا',
      'onb3Sub': 'تنبيهات كل ساعة عند اقتراب الموعد النهائي',
      'skip': 'تخطي',
      'next': 'التالي',
      'getStarted': 'ابدأ الان',
      'taskTitle': 'عنوان المهمة',
      'taskTitleHint': 'مثال: مراجعة التصميم',
      'notesOptional': 'ملاحظات (اختياري)',
      'tagsLabel': 'وسوم (افصلها بفاصلة)',
      'tagsHint': 'عمل, دراسة, صحة',
      'dueDate': 'تاريخ الاستحقاق',
      'pickTime': 'اختيار الوقت',
      'image': 'صورة',
      'pickFromGallery': 'اختيار من المعرض',
      'captureFromCamera': 'التقاط بالكاميرا',
      'add': 'إضافة',
      'noTasksIn': 'لا توجد مهام في',
      'addFirstTask': 'أضف أول مهمة لك الآن',
      'priorityLow': 'منخفض',
      'priorityNormal': 'عادي',
      'priorityHigh': 'مرتفع',
      'priorityUrgent': 'عاجل',
      'complete': 'إنهاء',
      'undo': 'تراجع',
      'delete': 'حذف',
      'edit': 'تعديل',
      'save': 'حفظ',
      'loading': 'جاري التنفيذ...',
      'toggleTheme': 'الوضع الفاتح/الداكن',
      'toggleLang': 'AR/EN',
      'congratsDone': 'أحسنت! تم إنجاز المهمة 👏',
    },
    'en': {
      'appTitle': 'My Tasks',
      'today': 'Today',
      'upcoming': 'Upcoming',
      'all': 'All',
      'newTask': 'New Task',
      'onb1': 'Organize your day with smart tasks and smooth motion',
      'onb3Title': 'Always stay reminded',
      'onb3Sub': 'Hourly nudges as deadlines approach',
      'skip': 'Skip',
      'next': 'Next',
      'getStarted': 'Get Started',
      'taskTitle': 'Task title',
      'taskTitleHint': 'e.g., Review the design',
      'notesOptional': 'Notes (optional)',
      'tagsLabel': 'Tags (comma separated)',
      'tagsHint': 'Work, Study, Health',
      'dueDate': 'Due date',
      'pickTime': 'Pick time',
      'image': 'Image',
      'pickFromGallery': 'Pick from gallery',
      'captureFromCamera': 'Capture from camera',
      'add': 'Add',
      'noTasksIn': 'No tasks in',
      'addFirstTask': 'Add your first task now',
      'priorityLow': 'Low',
      'priorityNormal': 'Normal',
      'priorityHigh': 'High',
      'priorityUrgent': 'Urgent',
      'complete': 'Complete',
      'undo': 'Undo',
      'delete': 'Delete',
      'edit': 'Edit',
      'save': 'Save',
      'loading': 'Loading...',
      'toggleTheme': 'Light/Dark mode',
      'toggleLang': 'AR/EN',
      'congratsDone': 'Great job! Task completed 👏',
    },
  };

  String _t(String key) =>
      _localizedValues[locale.languageCode]?[key] ??
      _localizedValues['en']![key]!;

  String get appTitle => _t('appTitle');
  String get today => _t('today');
  String get upcoming => _t('upcoming');
  String get all => _t('all');
  String get newTask => _t('newTask');
  String get onb1 => _t('onb1');
  String get onb3Title => _t('onb3Title');
  String get onb3Sub => _t('onb3Sub');
  String get skip => _t('skip');
  String get next => _t('next');
  String get getStarted => _t('getStarted');
  String get taskTitle => _t('taskTitle');
  String get taskTitleHint => _t('taskTitleHint');
  String get notesOptional => _t('notesOptional');
  String get tagsLabel => _t('tagsLabel');
  String get tagsHint => _t('tagsHint');
  String get dueDate => _t('dueDate');
  String get pickTime => _t('pickTime');
  String get image => _t('image');
  String get pickFromGallery => _t('pickFromGallery');
  String get captureFromCamera => _t('captureFromCamera');
  String get add => _t('add');
  String get noTasksIn => _t('noTasksIn');
  String get addFirstTask => _t('addFirstTask');
  String get priorityLow => _t('priorityLow');
  String get priorityNormal => _t('priorityNormal');
  String get priorityHigh => _t('priorityHigh');
  String get priorityUrgent => _t('priorityUrgent');
  String get complete => _t('complete');
  String get undo => _t('undo');
  String get deleteLbl => _t('delete');
  String get edit => _t('edit');
  String get save => _t('save');
  String get loading => _t('loading');
  String get toggleTheme => _t('toggleTheme');
  String get toggleLang => _t('toggleLang');
  String get congratsDone => _t('congratsDone');
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['ar', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}
