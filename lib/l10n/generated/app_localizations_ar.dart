// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get actionArchive => 'أرشفة';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionClear => 'مسح';

  @override
  String get actionClose => 'إغلاق';

  @override
  String get actionConfirm => 'تأكيد';

  @override
  String get actionCopy => 'نسخ';

  @override
  String get actionDelete => 'حذف';

  @override
  String get actionDisable => 'تعطيل';

  @override
  String get actionDone => 'تم';

  @override
  String get actionEdit => 'تعديل';

  @override
  String get actionSharePdf => 'مشاركة كشف حساب PDF';

  @override
  String get actionShareText => 'مشاركة كنص سريع';

  @override
  String get actionEnable => 'تفعيل';

  @override
  String get actionOk => 'حسنًا';

  @override
  String get actionRetry => 'إعادة المحاولة';

  @override
  String get actionSave => 'حفظ';

  @override
  String get actionSelect => 'اختيار';

  @override
  String get actionShare => 'مشاركة';

  @override
  String get actionUnarchive => 'استعادة';

  @override
  String get actionUndo => 'تراجع';

  @override
  String get activityCleared => 'تم حذف كل البيانات';

  @override
  String get activityDebtArchived => 'تمت أرشفة دين';

  @override
  String get activityDebtClosed => 'تم إغلاق دين';

  @override
  String get activityDebtCreated => 'تم إنشاء دين';

  @override
  String get activityDebtDeleted => 'تم حذف دين';

  @override
  String get activityDebtReopened => 'تمت إعادة فتح دين';

  @override
  String get activityDebtUpdated => 'تم تعديل دين';

  @override
  String get activityExported => 'تم تصدير بيانات';

  @override
  String get activityImported => 'تم استيراد بيانات';

  @override
  String get activityIncomeArchived => 'تمت أرشفة مصدر دخل';

  @override
  String get activityIncomeCreated => 'أُضيف مصدر دخل';

  @override
  String get activityIncomeDeleted => 'تم حذف مصدر دخل';

  @override
  String get activityIncomeRestored => 'تمت استعادة مصدر دخل';

  @override
  String get activityIncomeUpdated => 'حُدّث مصدر دخل';

  @override
  String get activityMonthSummary => 'تم إنشاء الملخص الشهري';

  @override
  String get activityObligationCreated => 'تم إنشاء التزام';

  @override
  String get activityObligationPaid => 'تم دفع التزام';

  @override
  String get activityObligationSkipped => 'تم تخطي دورة';

  @override
  String get activityPaymentDeleted => 'تم حذف دفعة';

  @override
  String get activityPaymentRecorded => 'تم تسجيل دفعة';

  @override
  String get activityPersonCreated => 'تمت إضافة شخص';

  @override
  String get activityPersonDeleted => 'تم حذف شخص';

  @override
  String get activityPersonUpdated => 'تم تعديل بيانات شخص';

  @override
  String get activityReminderCompleted => 'تم إنجاز تذكير';

  @override
  String get activityReminderCreated => 'تم إنشاء تذكير';

  @override
  String get addDebtAction => 'إضافة دين';

  @override
  String get addDebtIOwe => 'دين عليّ';

  @override
  String get addDebtIOweHint => 'مبلغ يجب عليّ دفعه';

  @override
  String get addDebtOwedToMe => 'دين لي';

  @override
  String get addDebtOwedToMeHint => 'مبلغ مستحق لي';

  @override
  String get addObligation => 'التزام';

  @override
  String get addObligationHint => 'إيجار، فاتورة، اشتراك…';

  @override
  String get addPersonAction => 'إضافة شخص جديد';

  @override
  String get addReminder => 'تذكير';

  @override
  String get addReminderHint => 'موعد لا يجب نسيانه';

  @override
  String get addTitle => 'إضافة';

  @override
  String get allRecords => 'كل السجلات';

  @override
  String get appName => 'ذِمّة';

  @override
  String get appTagline => 'اعرف ما لك وما عليك';

  @override
  String get appTaglineShort => 'ذمّتك المالية، منظمة في مكان واحد.';

  @override
  String appVersion(String version, String build) {
    return 'الإصدار $version ($build)';
  }

  @override
  String get attentionDueSoon => 'قريب الاستحقاق';

  @override
  String get attentionDueToday => 'يستحق اليوم';

  @override
  String get attentionOverdue => 'متأخر';

  @override
  String attentionOverdueGroup(int count) {
    return 'متأخرة ($count)';
  }

  @override
  String get biometricNotEnrolled => 'لم تُسجَّل أي بصمة على هذا الجهاز بعد.';

  @override
  String get biometricUnavailable => 'البصمة غير متاحة على هذا الجهاز.';

  @override
  String get brandPromise =>
      'هذا المكان يحفظ كل شيء عليّ ولي، ويذكّرني بما يجب أن أدفعه وما يجب أن أستلمه.';

  @override
  String get budgetAddIncome => 'إضافة دخل';

  @override
  String get budgetAllAvailable =>
      'كامل دخلك متاح هذا الشهر — لا التزامات مستحقة.';

  @override
  String budgetConsumed(String percent) {
    return '$percent من دخل هذا الشهر تذهب للالتزامات';
  }

  @override
  String get budgetEmptyBody =>
      'أضف راتبك أو دخلك الشهري لتعرف كم يتبقى لك بعد الالتزامات.';

  @override
  String get budgetEmptyTitle => 'ما المتبقي من راتبك؟';

  @override
  String get budgetManageIncome => 'إدارة الدخل';

  @override
  String get budgetNoObligations => 'لا توجد التزامات مستحقة هذا الشهر.';

  @override
  String get budgetOverBy => 'تجاوز الدخل بـ';

  @override
  String get budgetOverCommitted => 'الالتزامات تتجاوز الدخل هذا الشهر';

  @override
  String get budgetOverdueLabel => 'منها متأخر';

  @override
  String get budgetPaidLabel => 'دفعت منها';

  @override
  String get budgetRemaining => 'المتبقي من الدخل';

  @override
  String get budgetThisMonth => 'هذا الشهر';

  @override
  String get budgetTitle => 'الراتب والالتزامات';

  @override
  String get budgetTotalIncome => 'إجمالي الدخل';

  @override
  String get budgetTotalObligations => 'إجمالي الالتزامات';

  @override
  String get budgetUnpaidLabel => 'متبقٍ دفعه';

  @override
  String get categoryHousing => 'سكن';

  @override
  String get categoryInstallment => 'أقساط';

  @override
  String get categoryInsurance => 'تأمين';

  @override
  String get categoryLoan => 'قرض';

  @override
  String get categoryOther => 'أخرى';

  @override
  String get categorySalary => 'رواتب';

  @override
  String get categorySubscription => 'اشتراكات';

  @override
  String get categoryTax => 'ضرائب';

  @override
  String get categoryTelecom => 'اتصالات';

  @override
  String get categoryUtilities => 'فواتير';

  @override
  String get chooseOption => 'اختر';

  @override
  String get clearDataBody =>
      'سيُحذف كل الأشخاص والديون والدفعات والالتزامات والتذكيرات من هذا الجهاز. تُحفظ نسخة أمان أولًا وتبقى النسخ الاحتياطية على الجهاز، فيمكن استعادة الدفتر من «النسخ الاحتياطي والاستعادة».';

  @override
  String get clearDataTitle => 'حذف كل البيانات؟';

  @override
  String get collapse => 'طي';

  @override
  String get copiedToClipboard => 'تم النسخ';

  @override
  String currencySymbolWithCode(String code, String symbol) {
    return '$code $symbol';
  }

  @override
  String get dashboardAgainstYou => 'عليك';

  @override
  String get dashboardBalanced => 'متوازن';

  @override
  String get dashboardDueSoon => 'المستحق قريبًا';

  @override
  String dashboardDueSoonHint(int days) {
    return 'خلال $days أيام';
  }

  @override
  String get dashboardEmptyAddDebt => 'إضافة أول دين';

  @override
  String get dashboardEmptyAddObligation => 'إضافة التزام';

  @override
  String get dashboardEmptyBody =>
      'ابدأ بإضافة أول دين أو التزام، وسيتولى التطبيق التذكير والتنظيم.';

  @override
  String get dashboardEmptyTitle => 'ممتاز، لا توجد ديون مسجّلة حاليًا.';

  @override
  String get dashboardGreeting => 'مرحبًا';

  @override
  String get dashboardIOwe => 'عليّ';

  @override
  String get dashboardIOweHint => 'إجمالي ما يجب عليّ دفعه';

  @override
  String get dashboardInYourFavour => 'لمصلحتك';

  @override
  String get dashboardNetPosition => 'الصافي';

  @override
  String get dashboardObligations => 'التزامات قادمة';

  @override
  String get dashboardOtherCurrencies => 'أرصدة بعملات أخرى';

  @override
  String get dashboardOverdue => 'المتأخر';

  @override
  String get dashboardOverdueHint => 'تجاوز موعد الاستحقاق';

  @override
  String get dashboardOwedToMe => 'لي';

  @override
  String get dashboardOwedToMeHint => 'إجمالي ما هو مستحق لي';

  @override
  String get dashboardRecentActivity => 'آخر العمليات';

  @override
  String get dashboardSubtitle => 'هذه نظرة سريعة على ذمتك المالية';

  @override
  String get dashboardUpcoming => 'الاستحقاقات القادمة';

  @override
  String get dashboardViewAll => 'عرض الكل';

  @override
  String dateDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String dateDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'منذ $days يومًا',
      few: 'منذ $days أيام',
      two: 'منذ يومين',
      one: 'منذ يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String dateDueOn(String date) {
    return 'يستحق في $date';
  }

  @override
  String dateInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'خلال $days يومًا',
      few: 'خلال $days أيام',
      two: 'خلال يومين',
      one: 'خلال يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String dateInDaysCompact(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'خلال $days يومًا',
      few: 'خلال $days أيام',
      two: 'خلال يومين',
      one: 'خلال يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get dateNoDueDate => 'بدون استحقاق';

  @override
  String dateOverdueBy(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'متأخر $days يومًا',
      few: 'متأخر $days أيام',
      two: 'متأخر يومين',
      one: 'متأخر يومًا واحدًا',
    );
    return '$_temp0';
  }

  @override
  String dateOverdueByCompact(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'متأخر $days يومًا',
      few: 'متأخر $days أيام',
      two: 'متأخر يومين',
      one: 'متأخر يومًا واحدًا',
    );
    return '$_temp0';
  }

  @override
  String get dateToday => 'اليوم';

  @override
  String get dateTomorrow => 'غدًا';

  @override
  String get dateYesterday => 'أمس';

  @override
  String get debtArchived => 'تمت الأرشفة';

  @override
  String get debtClosed => 'تم إغلاق الدين';

  @override
  String get debtCreated => 'تم إنشاء الدين';

  @override
  String debtsCreatedCount(int count) {
    return 'تم إنشاء $count ديون مستقلة';
  }

  @override
  String get dueQuickMonth => 'بعد شهر';

  @override
  String get dueQuickMonthEnd => 'نهاية الشهر';

  @override
  String get dueQuickNone => 'بلا تاريخ';

  @override
  String get dueQuickWeek => 'بعد أسبوع';

  @override
  String get fieldIncomeName => 'اسم الدخل';

  @override
  String get fieldIncomeNameHint => 'مثال: الراتب الشهري';

  @override
  String get incomeArchivedToast => 'تمت أرشفة مصدر الدخل';

  @override
  String get incomeDeleteBody => 'لن تتأثر السجلات الأخرى.';

  @override
  String get incomeDeleteTitle => 'حذف مصدر الدخل؟';

  @override
  String get incomeDeletedToast => 'تم حذف مصدر الدخل';

  @override
  String get incomeFollowsStartDay => 'يتبع يومَ تاريخ البداية';

  @override
  String get incomeManageEmpty => 'لا يوجد دخل مسجل بعد.';

  @override
  String get incomeManageTitle => 'مصادر الدخل';

  @override
  String get incomePresetAllowance => 'مكافأة دراسية';

  @override
  String get incomePresetExtra => 'دخل إضافي';

  @override
  String get incomePresetFreelance => 'عمل حر';

  @override
  String get incomePresetSalary => 'راتب شهري';

  @override
  String get incomeRestoredToast => 'تمت استعادة مصدر الدخل';

  @override
  String get incomeSheetEdit => 'تعديل الدخل';

  @override
  String get incomeSheetNew => 'دخل جديد';

  @override
  String get incomeTitle => 'الدخل';

  @override
  String get legacySharedTitle => 'دين مشترك قديم يحتاج مراجعة';

  @override
  String get legacySharedBody =>
      'هذا الدين مسجّل على عدة أشخاص معاً بالنظام القديم. تسديد دفعة عليه سيُصفّر رصيد الجميع معاً، لذلك تم إيقاف السداد مؤقتاً. راجع الدفعات السابقة ثم حوّله إلى ديون مستقلة، وسيبقى سجل الدفعات على دين الشخص الأول.';

  @override
  String get legacySharedSplit => 'تحويل إلى ديون مستقلة';

  @override
  String get legacySharedSplitConfirmTitle => 'تحويل الدين المشترك؟';

  @override
  String get legacySharedSplitConfirmBody =>
      'سيتم إنشاء دين مستقل بنفس المبلغ لكل شخص، وتبقى الدفعات السابقة مسجّلة على دين الشخص الأول. هل تريد المتابعة؟';

  @override
  String get legacySharedSplitDone => 'تم التحويل إلى ديون مستقلة';

  @override
  String get legacySharedPayBlocked =>
      'السداد موقوف على الدين المشترك القديم. راجع الدفعات ثم حوّله إلى ديون مستقلة أولاً.';

  @override
  String get legacySharedSettledBody =>
      'هذا الدين المشترك القديم مُسدَّد بالكامل، وسجله وسجل دفعاته محفوظان للمراجعة.';

  @override
  String get debtFormSharedBlocked =>
      'لا يمكن إضافة شخص آخر أثناء تعديل الدين. أنشئ ديناً جديداً لكل شخص إضافي.';

  @override
  String get debtFormEdit => 'تعديل الدين';

  @override
  String get debtFormNewIOwe => 'دين عليّ';

  @override
  String get debtFormNewOwedToMe => 'دين لي';

  @override
  String get debtFormSubtitle => 'سجّل التفاصيل في ثوانٍ';

  @override
  String get debtRestored => 'تمت الاستعادة';

  @override
  String get debtSettled => 'تم سداد الدين بالكامل';

  @override
  String get debtUpdated => 'تم تحديث الدين';

  @override
  String get deleteConfirmBody => 'لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get deleteUndoableBody => 'سيُحذف الدين، ويمكنك التراجع خلال ثوانٍ.';

  @override
  String get personPaymentAllocation => 'التوزيع';

  @override
  String personPaymentAddedOn(String date) {
    return 'أُضيف في $date';
  }

  @override
  String get personPaymentEmpty => 'لا توجد ديون مفتوحة في هذا الاتجاه.';

  @override
  String get personPaymentExcluded => 'مستثنى';

  @override
  String personPaymentLeftoverCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ويتغيّر $count دينًا آخر',
      few: 'وتتغيّر $count ديون أخرى',
      two: 'ويتغيّر دينان آخران',
      one: 'ويتغيّر دين آخر',
      zero: 'ولا يتغيّر غيره',
    );
    return '$_temp0';
  }

  @override
  String get personPaymentNoShare => 'لا يصله شيء';

  @override
  String get personPaymentOrderOldest => 'الأقدم أولاً';

  @override
  String get personPaymentOrderUrgent => 'الأكثر إلحاحاً';

  @override
  String personPaymentOutstanding(String amount) {
    return 'إجمالي المستحق: $amount';
  }

  @override
  String personPaymentOverCap(String amount) {
    return 'المبلغ أكبر من المستحق ($amount).';
  }

  @override
  String get personPaymentPayAll => 'سداد الكل';

  @override
  String get personPaymentQuickHalf => '50%';

  @override
  String get personPaymentQuickQuarter => '25%';

  @override
  String personPaymentOnlyReduces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سينقص $count دينًا ولن يُسدَّد أيٌّ منها بالكامل',
      few: 'ستنقص $count ديون ولن يُسدَّد أيٌّ منها بالكامل',
      two: 'سينقص دينان ولن يُسدَّد أيٌّ منهما بالكامل',
      one: 'سينقص الدين ولن يُسدَّد بالكامل',
    );
    return '$_temp0';
  }

  @override
  String personPaymentRecordedToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تسجيل $count دفعة',
      few: 'تم تسجيل $count دفعات',
      two: 'تم تسجيل دفعتين',
      one: 'تم تسجيل دفعة',
    );
    return '$_temp0';
  }

  @override
  String personPaymentRowTakes(String amount, String total, String remaining) {
    return '$amount من $total · يتبقى $remaining';
  }

  @override
  String personPaymentSettledToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'وسُدّد $count دينًا',
      few: 'وسُدّد $count ديون',
      two: 'وسُدّد دينان',
      one: 'وسُدّد دين واحد',
    );
    return '$_temp0';
  }

  @override
  String personPaymentSettlingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سيُسدَّد $count دينًا',
      few: 'سيُسدَّد $count ديون',
      two: 'سيُسدَّد دينان',
      one: 'سيُسدَّد دين واحد',
      zero: 'لن يُسدَّد أي دين',
    );
    return '$_temp0';
  }

  @override
  String get personPaymentSharedNotice =>
      'يوجد دين مشترك قديم مع هذا الشخص. التوزيع التلقائي يستثنيه لأن دفعةً واحدة عليه تُصفّر رصيد الجميع، فحوّله إلى ديون مستقلة ليساهم هنا.';

  @override
  String get personPaymentSide => 'يُسدَّد على';

  @override
  String get personPaymentWillSettle => 'يُسدَّد بالكامل';

  @override
  String get personSettledBadge => 'الحساب مصفّى';

  @override
  String personSidesBreakdown(String owedToMe, String iOwe) {
    return 'لي $owedToMe · عليّ $iOwe';
  }

  @override
  String get recordGone => 'هذا السجل لم يعد موجودًا.';

  @override
  String get deleteConfirmTitle => 'تأكيد الحذف';

  @override
  String detailClosedOn(String date) {
    return 'أُغلق في $date';
  }

  @override
  String get detailDueOn => 'تاريخ الاستحقاق';

  @override
  String get detailIssuedOn => 'تاريخ الدين';

  @override
  String get detailNoPayments => 'لم تُسجَّل أي دفعة بعد.';

  @override
  String detailOverpaid(String amount) {
    return 'المبلغ المدفوع تجاوز أصل الدين بمقدار $amount.';
  }

  @override
  String get detailPaid => 'تم دفع';

  @override
  String detailProgress(int percent) {
    return '$percent% مدفوع';
  }

  @override
  String get detailRecordPayment => 'تسجيل دفعة';

  @override
  String get detailRemaining => 'المتبقي';

  @override
  String get detailTimeline => 'سجل العمليات';

  @override
  String get detailTotal => 'إجمالي الدين';

  @override
  String get expand => 'توسيع';

  @override
  String get exportCsv => 'CSV — جدول البيانات';

  @override
  String get exportCsvBody => 'افتحه في Excel أو Sheets';

  @override
  String get exportDone => 'تم التصدير';

  @override
  String get exportFailed => 'تعذّر التصدير. حاول مرة أخرى.';

  @override
  String get exportJson => 'JSON — نسخة كاملة';

  @override
  String get exportJsonBody => 'ملف يحتوي كل سجلاتك';

  @override
  String get exportPdf => 'PDF — تقرير';

  @override
  String get exportPdfBody => 'تقرير مرتب للمشاركة أو الطباعة';

  @override
  String get fieldAdvancedHint => 'الوصف، التذكير، التاريخ، الملاحظات';

  @override
  String get fieldAdvancedOptions => 'خيارات إضافية';

  @override
  String get fieldAdvancedSet => 'مضبوط';

  @override
  String get fieldAmount => 'المبلغ';

  @override
  String get fieldCategory => 'التصنيف';

  @override
  String get fieldCurrency => 'العملة';

  @override
  String get fieldDate => 'تاريخ الدين';

  @override
  String get fieldDayOfMonth => 'يوم الاستحقاق في الشهر';

  @override
  String get fieldDirection => 'نوع العملية';

  @override
  String get fieldDueDate => 'تاريخ الاستحقاق';

  @override
  String get fieldDueDateNone => 'بدون تاريخ استحقاق';

  @override
  String get fieldEndDate => 'تاريخ الانتهاء';

  @override
  String get fieldFrequency => 'التكرار';

  @override
  String get fieldNote => 'ملاحظات';

  @override
  String get fieldNoteHint => 'أي تفاصيل إضافية…';

  @override
  String get fieldObligationName => 'الاسم';

  @override
  String get fieldObligationNameHint => 'مثال: إيجار المنزل';

  @override
  String get fieldOptional => 'اختياري';

  @override
  String get fieldPerson => 'اسم الشخص';

  @override
  String get fieldPersonHint => 'اختر شخصًا أو أضف جديدًا';

  @override
  String get fieldPersonNone => 'بدون شخص';

  @override
  String get fieldRecurrence => 'تكرار الدين';

  @override
  String get fieldReminder => 'التذكير';

  @override
  String get fieldStartDate => 'تاريخ البداية';

  @override
  String get fieldTitle => 'الوصف';

  @override
  String get fieldTitleHint => 'مثال: سلفة، قرض سيارة';

  @override
  String get filterActive => 'نشط';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterApply => 'تطبيق';

  @override
  String get filterArchived => 'مؤرشف';

  @override
  String get filterDebts => 'ديون';

  @override
  String get filterDueSoon => 'قريب الاستحقاق';

  @override
  String get filterObligations => 'التزامات';

  @override
  String get filterPartiallyPaid => 'مدفوع جزئيًا';

  @override
  String get filterPeriod => 'الفترة';

  @override
  String get filterReset => 'إعادة تعيين';

  @override
  String get filterSort => 'الترتيب';

  @override
  String get filterStatus => 'الحالة';

  @override
  String get filterTitle => 'الفلاتر';

  @override
  String get filterType => 'النوع';

  @override
  String get filterUnpaid => 'غير مدفوع';

  @override
  String filtersApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فلاتر',
      one: 'فلتر واحد',
      zero: 'بدون فلاتر',
    );
    return '$_temp0';
  }

  @override
  String importDone(int count) {
    return 'تم استيراد $count سجلًا';
  }

  @override
  String get ioweEmptyBody => 'عندما تسجّل دينًا عليك سيظهر هنا مع موعده.';

  @override
  String get ioweEmptyTitle => 'لا توجد ديون عليك.';

  @override
  String get ioweSubtitle => 'الأموال التي يجب عليّ دفعها';

  @override
  String get ioweTitle => 'عليّ';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'الإنجليزية';

  @override
  String leadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تذكيرًا',
      few: '$count تذكيرات',
      two: 'تذكيران',
      one: 'تذكير واحد',
      zero: 'بدون تذكير',
    );
    return '$_temp0';
  }

  @override
  String get leadNone => 'بدون تذكير';

  @override
  String get leadOnDueDate => 'في يوم الاستحقاق';

  @override
  String get leadOneDayBefore => 'قبل يوم';

  @override
  String get leadOneWeekBefore => 'قبل أسبوع';

  @override
  String leadSummary(String lead) {
    return 'التذكير: $lead';
  }

  @override
  String get leadThreeDaysBefore => 'قبل 3 أيام';

  @override
  String get leadTwoDaysBefore => 'قبل يومين';

  @override
  String get leadTwoWeeksBefore => 'قبل أسبوعين';

  @override
  String get ledgerAllPeople => 'الأشخاص';

  @override
  String get ledgerSwitchIOwe => 'عليّ';

  @override
  String get ledgerSwitchOwedToMe => 'لي';

  @override
  String get loading => 'جارٍ التحميل…';

  @override
  String lockAttemptsLeft(int count) {
    return 'المحاولات المتبقية: $count';
  }

  @override
  String get lockBiometricReason => 'تأكيد هويتك لفتح ذِمّة';

  @override
  String get lockConfirmPin => 'أعد إدخال الرمز للتأكيد';

  @override
  String lockCreatePin(int length) {
    return 'أنشئ رمزًا مكونًا من $length أرقام';
  }

  @override
  String get lockCurrentPin => 'الرمز الحالي';

  @override
  String get lockDisabledForSession => 'القفل معطّل حتى إغلاق التطبيق.';

  @override
  String get lockEnterPin => 'أدخل الرمز للمتابعة';

  @override
  String get lockNewPin => 'الرمز الجديد';

  @override
  String get lockPinMismatch => 'الرمزان غير متطابقين.';

  @override
  String get lockPinUpdated => 'تم تحديث الرمز';

  @override
  String get lockTitle => 'قفل التطبيق';

  @override
  String get lockTooManyAttempts => 'محاولات كثيرة. حاول بعد قليل.';

  @override
  String get lockUseBiometric => 'استخدم البصمة';

  @override
  String get lockWrongPin => 'الرمز غير صحيح. حاول مرة أخرى.';

  @override
  String get longPressForOptions => 'اضغط مطولًا للمزيد';

  @override
  String monthEndDayNumber(int day) {
    return 'يوم $day';
  }

  @override
  String get monthEndLastDay => 'آخر يوم من الشهر';

  @override
  String get moreFollowUpSection => 'المتابعة';

  @override
  String get moreAppSection => 'التطبيق';

  @override
  String backupLastDone(String date) {
    return 'آخر نسخة: $date';
  }

  @override
  String get moreTitle => 'المزيد';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navIOwe => 'عليّ';

  @override
  String get navLedger => 'السجل';

  @override
  String get navMore => 'المزيد';

  @override
  String get navObligations => 'الالتزامات';

  @override
  String get navObligationsShort => 'التزامات';

  @override
  String get navOwedToMe => 'لي';

  @override
  String get navPeople => 'الأشخاص';

  @override
  String get navReminders => 'التذكيرات';

  @override
  String get navReports => 'التقارير';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get netLabel => 'الصافي';

  @override
  String get noInternetNeeded => 'يعمل بدون إنترنت';

  @override
  String get notifChannelDueBody => 'دفعة مستحقة اليوم أو متأخرة';

  @override
  String get notifChannelDueName => 'مستحق الآن';

  @override
  String get notifChannelBackupName => 'مشكلة في النسخ الاحتياطي';

  @override
  String get notifChannelBackupBody =>
      'تنبيه عندما يتعذّر على ذِمّة حفظ نسخة من بياناتك';

  @override
  String get backupAlertTitle => 'النسخ الاحتياطية تحتاج انتباهك';

  @override
  String get backupAlertBody =>
      'لم يتمكن ذِمّة من حفظ نسخة من تغييراتك. بياناتك محفوظة داخل التطبيق، وسيُعيد المحاولة تلقائيًا.';

  @override
  String get notifChannelSummaryBody => 'ملخص ذمتك في نهاية كل شهر';

  @override
  String get notifChannelSummaryName => 'الملخص الشهري';

  @override
  String get notifChannelUpcomingBody => 'دفعة تستحق خلال الأيام القادمة';

  @override
  String get notifChannelUpcomingName => 'استحقاقات قادمة';

  @override
  String notifDueSoonBody(String name, String amount, String when) {
    return '$name — $amount · $when';
  }

  @override
  String get notifDueSoonTitle => 'دفعة مستحقة قريبًا';

  @override
  String notifDueTodayBody(String name, String amount) {
    return '$name — $amount يستحق اليوم.';
  }

  @override
  String get notifDueTodayTitle => 'موعد سداد اليوم';

  @override
  String notifMonthEndBody(String iOwe, String owedToMe, String paid) {
    return 'عليّ $iOwe · لي $owedToMe · مدفوع $paid';
  }

  @override
  String notifMonthEndBodyWithOverdue(
    String iOwe,
    String owedToMe,
    String paid,
    String overdue,
  ) {
    return 'عليّ $iOwe · لي $owedToMe · مدفوع $paid · متأخر $overdue';
  }

  @override
  String get notifMonthEndTitle => 'ملخص ذمتك لهذا الشهر';

  @override
  String get notifObligationTitle => 'التزام مستحق';

  @override
  String notifOverdueBody(String name, String amount, String when) {
    return '$name — $amount · $when';
  }

  @override
  String get notifOverdueTitle => 'دفعة متأخرة';

  @override
  String get notifPermissionDenied => 'الإشعارات غير مفعّلة في إعدادات النظام.';

  @override
  String notifReminderBody(String title) {
    return '$title';
  }

  @override
  String get notifReminderTitle => 'تذكير';

  @override
  String notifWeeklyDigestTitle(int count) {
    return '$count التزامات قادمة هذا الأسبوع';
  }

  @override
  String get numeralsArabicIndic => 'أرقام عربية (١٢٣٤)';

  @override
  String get numeralsLatin => 'أرقام غربية (1234)';

  @override
  String get obligationArchived => 'التزام مؤرشف';

  @override
  String obligationEndedOn(String date) {
    return 'ينتهي في $date';
  }

  @override
  String get obligationFormEdit => 'تعديل الالتزام';

  @override
  String get obligationFormNew => 'التزام جديد';

  @override
  String get obligationHistory => 'السجل';

  @override
  String get obligationMarkPaid => 'تسجيل الدفع';

  @override
  String get obligationMarkedPaid => 'تم تسجيل الدفع';

  @override
  String get obligationMarkedSkipped => 'تم تخطي هذه الدورة';

  @override
  String get obligationMonthlyAmount => 'المبلغ';

  @override
  String obligationNextDue(String date) {
    return 'الاستحقاق القادم $date';
  }

  @override
  String get obligationSkip => 'تخطي هذه الدورة';

  @override
  String get obligationUndoPayment => 'إلغاء الدفع';

  @override
  String get obligationsEmptyBody =>
      'أضف الإيجار أو الفواتير أو الاشتراكات ليتابعها التطبيق تلقائيًا.';

  @override
  String get obligationsEmptyTitle => 'لا توجد التزامات قادمة.';

  @override
  String get obligationsSubtitle => 'كل ما يجب دفعه بشكل متكرر';

  @override
  String get obligationsTitle => 'الالتزامات';

  @override
  String get onboardingBack => 'السابق';

  @override
  String get onboardingCurrencyBody =>
      'ستُستخدم في السجلات الجديدة. كل سجل يمكن أن يكون بعملة مختلفة.';

  @override
  String get onboardingCurrencyTitle => 'عملتك الافتراضية';

  @override
  String get onboardingEnableNotifications => 'تفعيل التذكيرات';

  @override
  String get onboardingMaybeLater => 'ليس الآن';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingNotificationsBody =>
      'نذكّرك قبل كل موعد استحقاق، في الوقت الذي تختاره. التذكيرات تُجدول على جهازك ولا تحتاج إنترنت.';

  @override
  String get onboardingNotificationsDenied =>
      'لم يتم منح الإذن. يمكنك تفعيله من الإعدادات.';

  @override
  String get onboardingNotificationsTitle => 'لا يفوتك أي موعد';

  @override
  String get onboardingSkip => 'تخطي';

  @override
  String get onboardingStart => 'ابدأ الآن';

  @override
  String get owedToMeEmptyBody => 'سجّل ما لك عند الآخرين لتتابعه.';

  @override
  String get owedToMeEmptyTitle => 'لا توجد أموال مستحقة لك.';

  @override
  String get owedToMeSubtitle => 'الأموال المستحقة لي';

  @override
  String get owedToMeTitle => 'لي';

  @override
  String get paymentAmount => 'المبلغ';

  @override
  String get paymentDate => 'التاريخ';

  @override
  String get paymentDeleteBody => 'سيعود الرصيد إلى ما كان عليه قبل تسجيلها.';

  @override
  String get paymentDeleteTitle => 'حذف الدفعة؟';

  @override
  String get paymentDeleted => 'تم حذف الدفعة';

  @override
  String get paymentEditTitle => 'تعديل الدفعة';

  @override
  String paymentExceedsRemaining(String amount) {
    return 'المبلغ أكبر من المتبقي ($amount). سيُسدَّد الدين بالكامل.';
  }

  @override
  String get paymentNote => 'ملاحظة';

  @override
  String get paymentPayFull => 'سداد كامل المتبقي';

  @override
  String paymentRemainingAfter(String amount) {
    return 'المتبقي بعد الدفعة: $amount';
  }

  @override
  String get paymentSave => 'حفظ الدفعة';

  @override
  String get paymentSaved => 'تم تسجيل الدفعة';

  @override
  String get paymentTitle => 'تسجيل دفعة';

  @override
  String get paymentWillSettle => 'هذه الدفعة ستُغلق الدين بالكامل.';

  @override
  String get peopleEmptyBody => 'أضف شخصًا لتربط به الديون وتتابع الرصيد.';

  @override
  String get peopleEmptyTitle => 'لا يوجد أشخاص بعد.';

  @override
  String get peopleTitle => 'الأشخاص';

  @override
  String get periodAny => 'أي وقت';

  @override
  String get periodCustom => 'مخصص';

  @override
  String periodFrom(String date) {
    return 'من $date';
  }

  @override
  String get periodFromLabel => 'من تاريخ';

  @override
  String get periodThisMonth => 'هذا الشهر';

  @override
  String get periodThisWeek => 'هذا الأسبوع';

  @override
  String periodTo(String date) {
    return 'إلى $date';
  }

  @override
  String get periodToLabel => 'إلى تاريخ';

  @override
  String get periodToday => 'اليوم';

  @override
  String get personAddDebt => 'إضافة دين لهذا الشخص';

  @override
  String get personArchived => 'شخص مؤرشف';

  @override
  String get personAvatarColor => 'لون الصورة الرمزية';

  @override
  String get personBalance => 'الرصيد';

  @override
  String personDebtCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دينًا',
      few: '$count ديون',
      two: 'دينان',
      one: 'دين واحد',
      zero: 'لا توجد ديون',
    );
    return '$_temp0';
  }

  @override
  String get personDebtsSection => 'الديون';

  @override
  String get personDeleteBody =>
      'ستبقى الديون محفوظة لكن بدون ارتباط بهذا الشخص.';

  @override
  String get personDeleteTitle => 'حذف الشخص؟';

  @override
  String get personDeleted => 'تم حذف الشخص';

  @override
  String get personFormEdit => 'تعديل الشخص';

  @override
  String get personNameLabel => 'اسم الشخص';

  @override
  String get personNew => 'شخص جديد';

  @override
  String get personNoDebts => 'لا توجد ديون مرتبطة بهذا الشخص.';

  @override
  String get personPhoneLabel => 'رقم الهاتف';

  @override
  String get progressLabel => 'نسبة السداد';

  @override
  String get recordDeleted => 'تم الحذف';

  @override
  String get recordSaved => 'تم الحفظ';

  @override
  String recordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجلًا',
      few: '$count سجلات',
      two: 'سجلان',
      one: 'سجل واحد',
      zero: 'لا توجد سجلات',
    );
    return '$_temp0';
  }

  @override
  String get recurrenceCustom => 'مخصص';

  @override
  String recurrenceEveryN(int count, String unit) {
    return 'كل $count $unit';
  }

  @override
  String get recurrenceMonthly => 'شهري';

  @override
  String get recurrenceNone => 'لا يتكرر';

  @override
  String get recurrenceQuarterly => 'كل 3 أشهر';

  @override
  String get recurrenceWeekly => 'أسبوعي';

  @override
  String get recurrenceYearly => 'سنوي';

  @override
  String get reminderCompletedMessage => 'تم إنجاز التذكير';

  @override
  String get reminderCreated => 'تم إنشاء التذكير';

  @override
  String get reminderFormEdit => 'تعديل التذكير';

  @override
  String get reminderMarkDone => 'تم';

  @override
  String get reminderNew => 'تذكير جديد';

  @override
  String get reminderReopen => 'إعادة فتح';

  @override
  String get reminderTitleHint => 'مثال: تجديد التأمين';

  @override
  String get reminderTitleLabel => 'العنوان';

  @override
  String get remindersCompleted => 'مكتملة';

  @override
  String get remindersEmptyBody => 'أنشئ تذكيرًا لأي موعد لا تريد نسيانه.';

  @override
  String get remindersEmptyTitle => 'لا توجد تذكيرات.';

  @override
  String get remindersLater => 'لاحقًا';

  @override
  String get remindersOverdue => 'متأخر';

  @override
  String get remindersSubtitle => 'كل ما لا يجب نسيانه';

  @override
  String get remindersThisWeek => 'هذا الأسبوع';

  @override
  String get remindersTitle => 'التذكيرات';

  @override
  String get remindersToday => 'اليوم';

  @override
  String get remindersTomorrow => 'غدًا';

  @override
  String get reportAccountSummary => 'ملخص الحساب';

  @override
  String get reportActiveDebts => 'ديون نشطة';

  @override
  String get reportChartPaidVsNew => 'المدفوع مقابل الديون الجديدة';

  @override
  String get reportClosedDebts => 'ديون مغلقة';

  @override
  String get reportColumnAmount => 'المبلغ';

  @override
  String get reportColumnBalance => 'الرصيد';

  @override
  String get reportColumnDate => 'التاريخ';

  @override
  String get reportColumnDebt => 'الدين';

  @override
  String get reportColumnDirection => 'النوع';

  @override
  String get reportColumnDue => 'الاستحقاق';

  @override
  String get reportColumnOperation => 'العملية';

  @override
  String get reportColumnPaid => 'المدفوع';

  @override
  String get reportColumnRemaining => 'المتبقي';

  @override
  String get reportColumnTotal => 'الإجمالي';

  @override
  String get reportCurrentPosition => 'المركز الحالي';

  @override
  String get reportDebtsBreakdown => 'تفصيل الديون';

  @override
  String get reportDeclaration =>
      'هذا المستند صادر من تطبيق ذِمّة بناءً على السجلات التي أدخلها صاحبه، ويُعرض للمراجعة والتذكير فقط.';

  @override
  String get reportDocumentId => 'معرّف المستند';

  @override
  String get reportDocumentNumber => 'رقم المستند';

  @override
  String get reportEmptyBody => 'جرّب اختيار شهر آخر، أو أضف عملية جديدة.';

  @override
  String get reportEmptyTitle => 'لا توجد بيانات لهذا الشهر.';

  @override
  String get reportEntryIOwe => 'دين عليّ';

  @override
  String get reportEntryOwedToMe => 'دين لي';

  @override
  String get reportEntryPaid => 'دفعة مسدّدة';

  @override
  String get reportEntryReceived => 'دفعة مستلمة';

  @override
  String get reportExportPdf => 'تصدير PDF';

  @override
  String get reportFutureMonth => 'هذا الشهر لم يبدأ بعد.';

  @override
  String get reportGeneratedBy => 'تم إنشاء هذا المستند بواسطة تطبيق ذِمّة';

  @override
  String get reportInsightAllClear => 'لا توجد متأخرات، وكل شيء تحت السيطرة.';

  @override
  String reportInsightClosed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم إغلاق $count دينًا هذا الشهر.',
      few: 'تم إغلاق $count ديون هذا الشهر.',
      two: 'تم إغلاق دينين هذا الشهر.',
      one: 'تم إغلاق دين واحد هذا الشهر.',
      zero: 'لم تُغلق أي ديون هذا الشهر.',
    );
    return '$_temp0';
  }

  @override
  String reportInsightOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دينًا متأخرًا يحتاج متابعة.',
      few: '$count ديون متأخرة تحتاج متابعة.',
      two: 'دينان متأخران يحتاجان متابعة.',
      one: 'دين واحد متأخر يحتاج متابعة.',
      zero: 'لا ديون متأخرة.',
    );
    return '$_temp0';
  }

  @override
  String get reportInsightQuiet => 'لم تُسجَّل عمليات هذا الشهر بعد.';

  @override
  String reportInsightUpcoming(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لديك $count التزامًا يستحق خلال الأيام القادمة.',
      few: 'لديك $count التزامات تستحق خلال الأيام القادمة.',
      two: 'لديك التزامان يستحقان خلال الأيام القادمة.',
      one: 'لديك التزام واحد يستحق خلال الأيام القادمة.',
      zero: 'لا التزامات مستحقة خلال الأيام القادمة.',
    );
    return '$_temp0';
  }

  @override
  String get reportIssuedOn => 'تاريخ الإصدار';

  @override
  String get reportMonthlyTitle => 'التقرير الشهري';

  @override
  String get reportNeedsAttention => 'يحتاج انتباهك';

  @override
  String get reportNeedsAttentionEmpty => 'لا شيء متأخر ولا مستحق اليوم.';

  @override
  String get reportNetIOwe => 'الصافي عليّ';

  @override
  String get reportNetOwedToMe => 'الصافي لي';

  @override
  String get reportNewDebts => 'ديون جديدة';

  @override
  String get reportObligations => 'إجمالي الالتزامات';

  @override
  String get reportOpenPdf => 'فتح الملف';

  @override
  String get reportOptionBreakdown => 'تفصيل كل دين';

  @override
  String get reportOptionNotes => 'الملاحظات';

  @override
  String get reportOptionPayments => 'تفاصيل الدفعات';

  @override
  String get reportOptionPhone => 'رقم الهاتف';

  @override
  String get reportOptionsTitle => 'خيارات الكشف';

  @override
  String get reportOverdue => 'المتأخرات';

  @override
  String reportPageOf(int page, int total) {
    return 'صفحة $page من $total';
  }

  @override
  String get reportPaidOut => 'ما تم دفعه';

  @override
  String get reportPaymentHistory => 'سجل الدفعات';

  @override
  String get reportPeopleCount => 'عدد الأشخاص';

  @override
  String get reportPickMonth => 'اختر الشهر';

  @override
  String get reportReceived => 'ما تم استلامه';

  @override
  String get reportRemainingIOwe => 'المتبقي عليّ';

  @override
  String get reportRemainingOwedToMe => 'المتبقي لي';

  @override
  String get reportSavePdf => 'طباعة أو حفظ';

  @override
  String get reportSettled => 'إجمالي ما تم سداده';

  @override
  String get reportSharePdf => 'مشاركة PDF';

  @override
  String get reportShareStatement => 'مشاركة كشف';

  @override
  String get reportStatementShort => 'كشف';

  @override
  String get reportStatementFor => 'الحساب مع';

  @override
  String get reportStatementReady => 'تم إنشاء كشف الحساب';

  @override
  String get reportStatementReadyBody => 'يمكنك مراجعته قبل الإرسال.';

  @override
  String get reportStatementTitle => 'كشف حساب';

  @override
  String reportTrend(int months) {
    return 'آخر $months أشهر';
  }

  @override
  String get reportTrendNewDebt => 'ديون جديدة';

  @override
  String get reportTrendSettled => 'السداد (لك وعليك)';

  @override
  String get reportsSubtitle => 'ملخص شهري بسيط وواضح';

  @override
  String get reportsTitle => 'التقارير';

  @override
  String get requiredMark => 'مطلوب';

  @override
  String get saveChanges => 'حفظ التعديلات';

  @override
  String get saveDebt => 'حفظ الدين';

  @override
  String get saving => 'جارٍ الحفظ…';

  @override
  String get searchAction => 'بحث';

  @override
  String get searchEmptyBody => 'جرّب كلمة أخرى أو أزل الفلاتر.';

  @override
  String get searchEmptyTitle => 'لا توجد نتائج مطابقة.';

  @override
  String get searchHint => 'ابحث في الأسماء والالتزامات والملاحظات';

  @override
  String get searchRecent => 'آخر ما بحثت عنه';

  @override
  String get searchTitle => 'البحث';

  @override
  String get seeAll => 'الكل';

  @override
  String get settingsAbout => 'حول التطبيق';

  @override
  String get settingsAboutBody =>
      'ذِمّة تطبيق شخصي لإدارة ما لك وما عليك. يعمل بالكامل بدون إنترنت، وبياناتك محفوظة على جهازك فقط.';

  @override
  String get settingsAppLock => 'قفل التطبيق';

  @override
  String get settingsAppLockBody => 'اطلب رمزًا عند فتح التطبيق';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get settingsBiometric => 'فتح بالبصمة';

  @override
  String get settingsBiometricBody => 'استخدم بصمة الإصبع أو الوجه';

  @override
  String get settingsChangePin => 'تغيير الرمز';

  @override
  String get settingsClearData => 'حذف جميع البيانات';

  @override
  String get settingsCurrenciesInUse => 'العملات المستخدمة';

  @override
  String get settingsCurrency => 'العملة الافتراضية';

  @override
  String get settingsDangerZone => 'منطقة الخطر';

  @override
  String get settingsData => 'البيانات';

  @override
  String get settingsDueSoonWindow => 'نافذة «قريب الاستحقاق»';

  @override
  String get settingsExport => 'تصدير البيانات';

  @override
  String get settingsExportBody => 'احتفظ بنسخة من بياناتك';

  @override
  String get settingsImport => 'استيراد البيانات';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsLicenses => 'التراخيص';

  @override
  String get settingsMonthEnd => 'ملخص نهاية الشهر';

  @override
  String get settingsMonthEndBody => 'ملخص تلقائي لذمتك في نهاية كل شهر';

  @override
  String get settingsMonthEndDay => 'يوم الإشعار';

  @override
  String get settingsMonthEndTime => 'وقت الملخص';

  @override
  String get settingsNotificationTime => 'وقت التذكير';

  @override
  String get settingsNotifications => 'التنبيهات';

  @override
  String get settingsNumerals => 'شكل الأرقام';

  @override
  String get settingsPrivacyNote => 'بياناتك على جهازك فقط';

  @override
  String get settingsPrivacyPolicy => 'سياسة الخصوصية';

  @override
  String get settingsPrivacyPolicyBody => 'تُفتح في المتصفح';

  @override
  String get linkOpenFailed =>
      'تعذّر فتح الرابط. تأكد من وجود متصفح على الجهاز.';

  @override
  String get settingsRateApp => 'قيّم التطبيق';

  @override
  String get settingsRateAppBody => 'تُفتح صفحته في Google Play';

  @override
  String get settingsReminderLead => 'التذكير قبل الاستحقاق';

  @override
  String get settingsRemindersEnabled => 'التذكيرات';

  @override
  String get settingsRemindersEnabledBody => 'إشعارات محلية تعمل بدون إنترنت';

  @override
  String get settingsSecurity => 'الأمان';

  @override
  String get settingsSendFeedback => 'أرسل ملاحظاتك';

  @override
  String get settingsTheme => 'الوضع';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get shareApp => 'شارك التطبيق';

  @override
  String get shareAppBody => 'أرسله لمن يحتاج دفترًا لديونه';

  @override
  String shareAppMessage(String link) {
    return 'ذِمّة: دفتر للديون والحسابات يعمل بدون إنترنت، ويرسل كشف الحساب PDF بالعربي.\n$link';
  }

  @override
  String get shareFooter => 'أُرسلت من تطبيق ذِمّة';

  @override
  String get shareLineDirectionIOwe => 'عليّ';

  @override
  String get shareLineDirectionOwedToMe => 'لي';

  @override
  String shareLineDue(String date) {
    return 'موعد الاستحقاق: $date';
  }

  @override
  String shareLinePaid(String amount) {
    return 'المدفوع: $amount';
  }

  @override
  String shareLinePaidOn(String date) {
    return 'تاريخ الدفع: $date';
  }

  @override
  String shareLineRemaining(String amount) {
    return 'المتبقي: $amount';
  }

  @override
  String shareLinePeriodBalance(String period, String amount) {
    return 'رصيد نهاية الفترة $period: $amount';
  }

  @override
  String shareLineTotal(String amount) {
    return 'إجمالي الدين: $amount';
  }

  @override
  String sharePaymentBody(String person, String amount, String date) {
    return '$person · $amount · $date';
  }

  @override
  String get sharePaymentTitle => 'إيصال دفعة';

  @override
  String get shareSubject => 'تفاصيل الدين';

  @override
  String get somethingWentWrong => 'تعذّر إكمال ذلك. حاول مرة أخرى.';

  @override
  String get sortAmountHighest => 'الأعلى مبلغًا';

  @override
  String get sortAmountLowest => 'الأقل مبلغًا';

  @override
  String get sortDueLatest => 'الأبعد استحقاقًا';

  @override
  String get sortDueSoonest => 'الأقرب استحقاقًا';

  @override
  String get sortNameAscending => 'الاسم (أ–ي)';

  @override
  String get sortOldestAdded => 'الأقدم إضافة';

  @override
  String get sortRecentlyAdded => 'الأحدث إضافة';

  @override
  String get startupFailedBody => 'حدث خطأ أثناء فتح البيانات على جهازك.';

  @override
  String get startupFailedRetry => 'إعادة المحاولة';

  @override
  String get startupFailedSafe => 'لم يُغيَّر أي شيء في سجلاتك.';

  @override
  String get startupFailedTitle => 'تعذّر فتح دفاترك';

  @override
  String get startupFailedTooNew =>
      'هذه البيانات كُتبت بنسخة أحدث من ذِمّة. حدِّث التطبيق ثم أعد المحاولة.';

  @override
  String get statusActive => 'جاري';

  @override
  String get statusArchived => 'مؤرشف';

  @override
  String get statusCancelled => 'ملغى';

  @override
  String get statusCompleted => 'مكتمل';

  @override
  String get statusDismissed => 'متجاهَل';

  @override
  String get statusDueSoon => 'قريب الاستحقاق';

  @override
  String get statusDueToday => 'مستحق اليوم';

  @override
  String get statusOverdue => 'متأخر';

  @override
  String get statusPaid => 'مدفوع بالكامل';

  @override
  String get statusPartiallyPaid => 'مدفوع جزئيًا';

  @override
  String get statusSkipped => 'متجاوز';

  @override
  String get statusUnpaid => 'غير مدفوع';

  @override
  String get statusUpcoming => 'قادم';

  @override
  String get swipeToDelete => 'اسحب للحذف';

  @override
  String get themeDark => 'ليلي';

  @override
  String get themeLight => 'نهاري';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get todayLabel => 'اليوم';

  @override
  String get totalLabel => 'الإجمالي';

  @override
  String get unitDay => 'يوم';

  @override
  String get unitMonth => 'شهر';

  @override
  String get unitWeek => 'أسبوع';

  @override
  String get unitYear => 'سنة';

  @override
  String get unknownPerson => 'بدون عنوان';

  @override
  String get updateAvailableBody =>
      'يوجد إصدار أحدث من ذِمّة جاهز على Google Play.';

  @override
  String get updateAvailableTitle => 'تحديث جديد متوفر';

  @override
  String get updateDownloadingBody =>
      'يمكنك متابعة عملك في ذِمّة أثناء التنزيل.';

  @override
  String get updateDownloadingTitle => 'جارٍ تنزيل التحديث';

  @override
  String get updateLater => 'لاحقًا';

  @override
  String get updateNow => 'تحديث الآن';

  @override
  String updatePercent(int percent) {
    return '$percent%';
  }

  @override
  String get updateReadyBody =>
      'أُكمل التنزيل. سيتولّى Google Play التثبيت ويعيد تشغيل ذِمّة.';

  @override
  String get updateReadyTitle => 'التحديث جاهز للتثبيت';

  @override
  String get updateRestartAndInstall => 'إعادة التشغيل والتحديث';

  @override
  String validationAmountDecimals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'هذه العملة تقبل $count خانات عشرية على الأكثر.',
      two: 'هذه العملة تقبل خانتين عشريتين على الأكثر.',
      zero: 'هذه العملة بلا كسور. اكتب مبلغًا صحيحًا.',
    );
    return '$_temp0';
  }

  @override
  String get validationAmountTooLarge => 'المبلغ كبير جدًا.';

  @override
  String get validationCurrencyChangeBlocked =>
      'لا يمكن تغيير العملة: بعض المبالغ المسجّلة لا تُكتب كما هي بالعملة الجديدة.';

  @override
  String get validationDayOfMonth => 'اختر يومًا بين 1 و 31.';

  @override
  String get validationDueBeforeIssue => 'تاريخ الاستحقاق قبل تاريخ الدين.';

  @override
  String get validationEndBeforeStart => 'تاريخ الانتهاء قبل تاريخ البداية.';

  @override
  String get validationInvalidAmount => 'أدخل مبلغًا صحيحًا أكبر من صفر.';

  @override
  String get validationNameExists => 'يوجد شخص بهذا الاسم بالفعل.';

  @override
  String get validationNameTooLong => 'الاسم طويل جدًا.';

  @override
  String get validationNameTooShort => 'الاسم قصير جدًا.';

  @override
  String get validationNegative => 'لا يمكن إدخال قيمة سالبة.';

  @override
  String get validationNoteTooLong => 'الملاحظات طويلة جدًا.';

  @override
  String validationOverPayment(String amount) {
    return 'المبلغ أكبر من المتبقي ($amount).';
  }

  @override
  String get validationPhoneInvalid => 'أدخل رقم هاتف صحيحًا.';

  @override
  String get validationRequired => 'هذا الحقل مطلوب.';

  @override
  String get validationTitleTooLong => 'الوصف طويل جدًا.';

  @override
  String debtFormWithPerson(String name) {
    return 'الدين مع $name';
  }

  @override
  String debtSavedMoved(String side) {
    return 'تم الحفظ، وانتقل الدين إلى «$side».';
  }

  @override
  String debtSavedParticipantRemoved(String name) {
    return 'تم الحفظ، ولم يعد الدين مرتبطًا بـ $name.';
  }

  @override
  String get fieldPeople => 'الأشخاص';

  @override
  String get fieldPersonPlaceholder => 'اختر شخصًا أو أكثر';

  @override
  String get participantsAdd => 'إضافة شخص';

  @override
  String get participantsAddMore => 'إضافة أشخاص آخرين';

  @override
  String get participantsSearchHint => 'ابحث عن شخص';

  @override
  String get participantsSelected => 'المحددون';

  @override
  String requiredFieldsMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حقل مطلوب لم يكتمل.',
      many: '$count حقلًا مطلوبًا لم يكتمل.',
      few: '$count حقول مطلوبة لم تكتمل.',
      two: 'حقلان مطلوبان لم يكتملا.',
      one: 'حقل مطلوب واحد لم يكتمل.',
    );
    return '$_temp0';
  }

  @override
  String get unsavedChangesBody =>
      'لم تُحفظ التغييرات التي أدخلتها. هل تريد الخروج؟';

  @override
  String get unsavedChangesLeave => 'خروج بدون حفظ';

  @override
  String get unsavedChangesStay => 'متابعة التعديل';

  @override
  String get unsavedChangesTitle => 'تغييرات غير محفوظة';

  @override
  String get validationSelectDirection => 'اختر نوع الدين: عليّ أو لي.';

  @override
  String get validationSelectParticipant => 'اختر شخصًا واحدًا على الأقل.';

  @override
  String get reminderNotArmedOff =>
      'التذكيرات متوقفة في الإعدادات، فلن يصلك إشعار عن هذا الدين.';

  @override
  String get reminderNotArmedDenied =>
      'الإشعارات غير مسموح بها من النظام، فلن يصلك إشعار عن هذا الدين.';

  @override
  String get settingsBackup => 'النسخ الاحتياطي والاستعادة';

  @override
  String get backupSectionHint =>
      'نسخة من كل بياناتك في ملف واحد يمكنك الاحتفاظ به.';

  @override
  String get backupAutoTitle => 'النسخ التلقائي';

  @override
  String get backupAutoStateOn => 'مفعّل';

  @override
  String get backupAutoStateOff => 'متوقف';

  @override
  String get backupAutoOnBody =>
      'يحفظ ذِمّة تغييراتك تلقائيًا بعد كل تغيير مهم، وعند مغادرة التطبيق.';

  @override
  String get backupAutoOffBody =>
      'بياناتك الحالية محفوظة داخل التطبيق. لن تُنشأ نسخ جديدة تلقائيًا حتى تُشغّل «الحفظ التلقائي» مرة أخرى.';

  @override
  String get backupDetailAutomatic => 'الحفظ التلقائي';

  @override
  String get backupDetailLastCopy => 'آخر نسخة';

  @override
  String get backupDetailRestorable => 'نسخ للاستعادة';

  @override
  String get backupDetailPending => 'تغييرات غير محفوظة';

  @override
  String get backupDetailFolder => 'مجلد النسخ';

  @override
  String get backupDetailAttempts => 'محاولات فاشلة';

  @override
  String get backupHistoryLatest => 'أحدث نسخة';

  @override
  String get backupHistoryVerified => 'متحقق منها';

  @override
  String get backupFolderTitle => 'مجلد النسخ الاحتياطية';

  @override
  String get backupFolderSetupTitle => 'أنشئ مكانًا لنسخك الاحتياطية';

  @override
  String get backupFolderSetupBody =>
      'سيستخدم ذِمّة هذا المجلد لحفظ النسخ الاحتياطية وفتحها مباشرة عند الاستعادة.';

  @override
  String get backupFolderChoose => 'اختيار مجلد النسخ الاحتياطية';

  @override
  String get backupFolderChange => 'تغيير المجلد';

  @override
  String get backupFolderCheck => 'فحص الآن';

  @override
  String get backupFolderLater => 'لاحقًا';

  @override
  String get backupFolderAvailable => 'متاح';

  @override
  String get backupFolderMissing => 'مجلد النسخ الاحتياطية غير متاح';

  @override
  String get backupFolderLostAccess =>
      'لم يعد للتطبيق وصول إلى هذا المجلد: إمّا أن الإذن أُلغي، أو أن المجلد نُقل أو حُذف.';

  @override
  String get backupFolderReauthorize => 'إعادة السماح';

  @override
  String backupFolderBackupsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نسخة صالحة',
      many: '$count نسخة صالحة',
      few: '$count نسخ صالحة',
      two: 'نسختان صالحتان',
      one: 'نسخة واحدة صالحة',
      zero: 'لا نسخ صالحة',
    );
    return '$_temp0';
  }

  @override
  String get backupFolderEmpty => 'لا توجد نسخ احتياطية في هذا المجلد';

  @override
  String get backupFolderConfirmTitle => 'استخدام هذا المجلد؟';

  @override
  String get backupFolderConfirmBody =>
      'لا يمكن إنشاء مجلد «Dhimmah Backups» هنا. هل تريد حفظ النسخ في المجلد الذي اخترته؟';

  @override
  String get backupFolderUseIt => 'استخدم هذا المجلد';

  @override
  String get backupFolderDecline => 'اختيار مجلد آخر';

  @override
  String backupFolderInvalidNote(int count) {
    return 'ملفات تشبه النسخ لكنها غير صالحة: $count';
  }

  @override
  String get backupFolderNotWritable => 'المجلد لا يقبل الكتابة';

  @override
  String get backupFolderError => 'تعذّر الوصول إلى المجلد';

  @override
  String get backupFolderVerifying => 'جارٍ فحص المجلد';

  @override
  String get backupHistoryInternal => 'داخل التطبيق';

  @override
  String get backupHistoryFolder => 'في مجلد النسخ';

  @override
  String get backupExternalDeleted => 'حُذفت النسخة من المجلد';

  @override
  String get backupExternalDeleteFailed => 'تعذّر حذف النسخة من المجلد';

  @override
  String get backupNowAction => 'حفظ نسخة خارجية';

  @override
  String get backupSaveExternalBody => 'ملف تحفظه أنت في المكان الذي تختاره.';

  @override
  String get backupShareTile => 'مشاركة النسخة';

  @override
  String get backupShareTileBody => 'أرسل نسخة إلى تطبيق آخر.';

  @override
  String get backupExternalSaved => 'حُفظت النسخة خارجيًا وتحقّقنا منها';

  @override
  String backupExternalSavedBody(String name, String size) {
    return 'الملف: $name · $size';
  }

  @override
  String get backupExternalFailedWrite =>
      'تعذّر كتابة الملف في المكان الذي اخترته';

  @override
  String get backupExternalFailedReadBack =>
      'كُتب الملف لكن تعذّر التحقق منه بعد الحفظ';

  @override
  String get backupExternalFailedIncomplete => 'الملف المحفوظ فارغ أو ناقص';

  @override
  String get backupExternalFailedInvalid =>
      'الملف المحفوظ لم يجتز التحقق من المحتوى';

  @override
  String get backupExternalFailedUnavailable =>
      'هذا الجهاز لا يوفّر اختيار مكان للحفظ';

  @override
  String get backupRestoreAction => 'استعد من ملف';

  @override
  String get backupPreviousAction => 'النسخ السابقة';

  @override
  String backupCopiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نسخة',
      many: '$count نسخة',
      few: '$count نسخ',
      two: 'نسختان',
      one: 'نسخة واحدة',
      zero: 'لا توجد نسخ',
    );
    return '$_temp0';
  }

  @override
  String get backupPreviousTitle => 'النسخ السابقة';

  @override
  String get backupPreviousEmpty => 'لا توجد نسخ محفوظة على هذا الجهاز.';

  @override
  String get backupProtectionProtected => 'بياناتك محمية';

  @override
  String get backupProtectionPending => 'هناك تغييرات بانتظار الحفظ';

  @override
  String get backupProtectionBackingUp => 'جارٍ حفظ التغييرات';

  @override
  String get backupProtectionNever => 'بياناتك غير محمية بعد';

  @override
  String get backupProtectionRecoverable => 'توجد نسخة يمكن استعادتها';

  @override
  String get backupProtectionAttention => 'النسخ الاحتياطية تحتاج انتباهك';

  @override
  String get backupProtectionStorage => 'تعذّر الحفظ في مكان النسخ';

  @override
  String get backupProtectionNoLocation => 'لم يُحدَّد مكان دائم للنسخ';

  @override
  String get backupFirstCopyPending => 'ستُحفظ أول نسخة عند أول تغيير';

  @override
  String get backupKeepCopyNow => 'احتفظ بنسخة الآن';

  @override
  String backupProtectionLastSuccess(String when) {
    return 'آخر نسخة ناجحة · $when';
  }

  @override
  String get backupProtectionNeverWorked => 'لم تُحفظ نسخة بعد';

  @override
  String get backupProtectionDetails => 'تفاصيل الحماية';

  @override
  String get backupProtectionHideDetails => 'إخفاء التفاصيل';

  @override
  String backupProtectionCopiesInside(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نسخة داخل التطبيق',
      many: '$count نسخة داخل التطبيق',
      few: '$count نسخ داخل التطبيق',
      two: 'نسختان داخل التطبيق',
      one: 'نسخة واحدة داخل التطبيق',
      zero: 'لا شيء داخل التطبيق',
    );
    return '$_temp0';
  }

  @override
  String backupProtectionCopiesOutside(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نسخة في مجلدك',
      many: '$count نسخة في مجلدك',
      few: '$count نسخ في مجلدك',
      two: 'نسختان في مجلدك',
      one: 'نسخة واحدة في مجلدك',
      zero: 'لا شيء في مجلدك',
    );
    return '$_temp0';
  }

  @override
  String backupProtectionWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجل',
      many: '$count سجلًا',
      few: '$count سجلات',
      two: 'سجلان',
      one: 'سجل واحد',
      zero: 'لا سجلات',
    );
    return '$_temp0';
  }

  @override
  String get backupProtectionFolderNone => 'لم يُختر بعد';

  @override
  String get backupProtectionAutoOff => 'الحفظ التلقائي متوقف';

  @override
  String backupProtectionFailedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مرة',
      many: '$count مرة',
      few: '$count مرات',
      two: 'مرتان',
      one: 'مرة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get backupProtectionDataSafe =>
      'بياناتك الحالية محفوظة داخل التطبيق ولم تتأثر.';

  @override
  String get backupProtectionHowTitle => 'كيف يحمي ذِمّة بياناتك؟';

  @override
  String get backupProtectionHowBody =>
      'يحفظ ذِمّة نسخة من تغييراتك من تلقاء نفسه، ويتحقق من كل نسخة بعد كتابتها بقراءتها مرة أخرى. تُحفظ نقاط استعادة تكفي للرجوع خطوة إلى الوراء، ولا تُحذف النسخة اليدوية أبدًا. الاستعادة لا تبدأ إلا بتأكيد منك، وقبلها تُؤخذ نسخة أمان من بياناتك الحالية. وإذا تعذّر الحفظ، فبياناتك في التطبيق تبقى كما هي.';

  @override
  String get backupEntryAuto => 'نسخة تلقائية';

  @override
  String get backupEntryManual => 'نسخة يدوية';

  @override
  String get backupEntrySafety => 'نسخة قبل استعادة';

  @override
  String get backupShareAction => 'مشاركة';

  @override
  String get backupDeleteAction => 'حذف';

  @override
  String get backupDeleted => 'حُذفت النسخة';

  @override
  String get backupDeleteFailed => 'تعذّر حذف النسخة، وما زالت في القائمة';

  @override
  String get backupCreated => 'تم إنشاء النسخة الاحتياطية';

  @override
  String get backupStepReading => 'قراءة السجلات';

  @override
  String get backupStepBuilding => 'تجهيز بيانات النسخة';

  @override
  String get backupStepHashing => 'حساب بصمة التحقق';

  @override
  String get backupStepWriting => 'كتابة الملف';

  @override
  String get backupStepVerifying => 'التحقق من الملف بعد كتابته';

  @override
  String get backupStepRetaining => 'ترتيب النسخ السابقة';

  @override
  String get restoreStepReading => 'قراءة الملف';

  @override
  String get restoreStepDecoding => 'فك محتوى الملف';

  @override
  String get restoreStepChecking => 'التحقق من سلامة الملف';

  @override
  String get restoreStepValidating => 'تدقيق البيانات';

  @override
  String get restoreStepPlanning => 'تحديد ما سيُكتب';

  @override
  String get restoreStepSnapshot => 'أخذ نسخة أمان من بياناتك الحالية';

  @override
  String get restoreStepWriting => 'كتابة البيانات';

  @override
  String get restoreStepVerifying => 'التحقق من النتيجة';

  @override
  String get restoreStepRebuilding => 'إعادة بناء الجداول والتذكيرات';

  @override
  String get backupCreateFailed => 'تعذّر إنشاء النسخة الاحتياطية';

  @override
  String get backupRestoreTitle => 'استعادة نسخة احتياطية';

  @override
  String get backupRestoreQuestion => 'هل تريد استعادة هذه البيانات؟';

  @override
  String get backupRestoreFrom => 'نسخة احتياطية من';

  @override
  String backupRestoreCounts(int people, int debts, int payments) {
    String _temp0 = intl.Intl.pluralLogic(
      people,
      locale: localeName,
      other: '$people شخص',
      many: '$people شخصًا',
      few: '$people أشخاص',
      two: 'شخصان',
      one: 'شخص واحد',
      zero: '$people أشخاص',
    );
    String _temp1 = intl.Intl.pluralLogic(
      debts,
      locale: localeName,
      other: '$debts دين',
      many: '$debts دينًا',
      few: '$debts ديون',
      two: 'دينان',
      one: 'دين واحد',
      zero: '$debts ديون',
    );
    String _temp2 = intl.Intl.pluralLogic(
      payments,
      locale: localeName,
      other: '$payments دفعة',
      many: '$payments دفعة',
      few: '$payments دفعات',
      two: 'دفعتان',
      one: 'دفعة واحدة',
      zero: '$payments دفعات',
    );
    return '$_temp0 · $_temp1 · $_temp2';
  }

  @override
  String backupRestoreContents(int obligations, int incomes, int reminders) {
    String _temp0 = intl.Intl.pluralLogic(
      obligations,
      locale: localeName,
      other: '$obligations التزام',
      many: '$obligations التزامًا',
      few: '$obligations التزامات',
      two: 'التزامان',
      one: 'التزام واحد',
      zero: '$obligations التزامات',
    );
    String _temp1 = intl.Intl.pluralLogic(
      incomes,
      locale: localeName,
      other: '$incomes مصدر دخل',
      many: '$incomes مصدر دخل',
      few: '$incomes مصادر دخل',
      two: 'مصدرا دخل',
      one: 'مصدر دخل واحد',
      zero: '$incomes مصادر دخل',
    );
    String _temp2 = intl.Intl.pluralLogic(
      reminders,
      locale: localeName,
      other: '$reminders تذكير',
      many: '$reminders تذكيرًا',
      few: '$reminders تذكيرات',
      two: 'تذكيران',
      one: 'تذكير واحد',
      zero: '$reminders تذكيرات',
    );
    return '$_temp0 · $_temp1 · $_temp2';
  }

  @override
  String backupRestoreMore(int obligations, int reminders, int links) {
    String _temp0 = intl.Intl.pluralLogic(
      obligations,
      locale: localeName,
      other: '$obligations التزام',
      many: '$obligations التزامًا',
      few: '$obligations التزامات',
      two: 'التزامان',
      one: 'التزام واحد',
      zero: '$obligations التزامات',
    );
    String _temp1 = intl.Intl.pluralLogic(
      reminders,
      locale: localeName,
      other: '$reminders تذكير',
      many: '$reminders تذكيرًا',
      few: '$reminders تذكيرات',
      two: 'تذكيران',
      one: 'تذكير واحد',
      zero: '$reminders تذكيرات',
    );
    String _temp2 = intl.Intl.pluralLogic(
      links,
      locale: localeName,
      other: '$links ارتباط',
      many: '$links ارتباطًا',
      few: '$links ارتباطات',
      two: 'ارتباطان',
      one: 'ارتباط واحد',
      zero: '$links ارتباطات',
    );
    return '$_temp0 · $_temp1 · $_temp2';
  }

  @override
  String backupRestoreLastChange(String when) {
    return 'آخر تغيير في النسخة: $when';
  }

  @override
  String backupRestoreCurrencies(String codes, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'العملات: $codes',
      one: 'العملة: $codes',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreUnencrypted =>
      'الملف غير مشفّر: من يفتحه يقرأ بياناتك.';

  @override
  String get backupRestoreSafetyNote =>
      'سيأخذ ذِمّة نسخة من بياناتك الحالية قبل الاستعادة، ويمكنك الرجوع إليها.';

  @override
  String get backupRestoreMode => 'طريقة الاستعادة';

  @override
  String get backupModeReplace => 'استبدال';

  @override
  String get backupModeReplaceBody =>
      'تصبح النسخة هي بياناتك، وتُستبدل بيانات الجهاز الحالية.';

  @override
  String get backupModeMerge => 'دمج';

  @override
  String get backupModeMergeBody =>
      'تُضاف السجلات الجديدة، وتُحدَّث الأحدث، ويُبلَّغ عن أي تعارض بدل تخمينه.';

  @override
  String get backupRestoreConfirm => 'استعادة';

  @override
  String get backupRestoreDone => 'تمت الاستعادة بنجاح';

  @override
  String backupRestoreSummary(int people, int debts, int payments) {
    String _temp0 = intl.Intl.pluralLogic(
      people,
      locale: localeName,
      other: '$people شخص',
      many: '$people شخصًا',
      few: '$people أشخاص',
      two: 'شخصان',
      one: 'شخص واحد',
      zero: '$people أشخاص',
    );
    String _temp1 = intl.Intl.pluralLogic(
      debts,
      locale: localeName,
      other: '$debts دين',
      many: '$debts دينًا',
      few: '$debts ديون',
      two: 'دينان',
      one: 'دين واحد',
      zero: '$debts ديون',
    );
    String _temp2 = intl.Intl.pluralLogic(
      payments,
      locale: localeName,
      other: '$payments دفعة',
      many: '$payments دفعة',
      few: '$payments دفعات',
      two: 'دفعتان',
      one: 'دفعة واحدة',
      zero: '$payments دفعات',
    );
    return '$_temp0 · $_temp1 · $_temp2';
  }

  @override
  String backupRestoreSkipped(int count) {
    return 'سجلات موجودة أصلًا: $count';
  }

  @override
  String get backupRestoreConflictsTitle => 'سجلات تحتاج مراجعة';

  @override
  String backupRestoreConflictsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجلًا مختلفة في النسخة ولم تكن أحدث؛ أُبقي الموجود عندك.',
      one: 'سجل واحد مختلف في النسخة ولم يكن أحدث؛ أُبقي الموجود عندك.',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreFailed => 'تعذّرت الاستعادة، ولم تتغيّر بياناتك.';

  @override
  String get backupRestoreInvalid =>
      'تعذّر استعادة النسخة لأن الملف غير صالح أو تالف.';

  @override
  String get backupRestoreNotOurs =>
      'هذا الملف ليس نسخة احتياطية صالحة لتطبيق ذِمّة.';

  @override
  String get backupRestoreTooNew =>
      'هذه النسخة من إصدار أحدث من التطبيق. حدّث ذِمّة ثم حاول مرة أخرى.';

  @override
  String get backupRestoreContinue => 'متابعة إلى ذِمّة';

  @override
  String get backupFoundTitle => 'وجدنا نسخة احتياطية';

  @override
  String get backupFoundBody =>
      'لا توجد بيانات على هذا الجهاز، وهناك نسخة محفوظة يمكن استعادتها.';

  @override
  String get backupPrivacyTitle => 'أين تُحفظ النسخ؟';

  @override
  String get backupPrivacyBody =>
      'النسخ التلقائية داخل التطبيق ولا يقرؤها غيره. وعند المشاركة تختار أنت المكان — الملفات أو Drive أو غيره — والملف غير مشفّر. حذف التطبيق يحذف النسخ التي داخله، فاحتفظ بنسخة خارج الجهاز إن كانت بياناتك تهمّك.';

  @override
  String get backupSeparateFromExport =>
      'التصدير (CSV وJSON) للقراءة والتحليل، ولا يُستخدم للاستعادة. النسخة الاحتياطية هي التي تُستعاد.';

  @override
  String get currencyNameAed => 'درهم إماراتي';

  @override
  String get currencyNameEur => 'يورو';

  @override
  String get currencyNameGbp => 'جنيه إسترليني';

  @override
  String get currencyNameInr => 'روبية هندية';

  @override
  String get currencyNameSar => 'ريال سعودي';

  @override
  String get currencyNameUsd => 'دولار أمريكي';

  @override
  String get currencyNameYer => 'ريال يمني';

  @override
  String get currencyNameKwd => 'دينار كويتي';

  @override
  String get currencyNameQar => 'ريال قطري';

  @override
  String get currencyNameBhd => 'دينار بحريني';

  @override
  String get currencyNameOmr => 'ريال عُماني';

  @override
  String get currencyNameJod => 'دينار أردني';

  @override
  String get currencyNameIqd => 'دينار عراقي';

  @override
  String get currencyNameSyp => 'ليرة سورية جديدة';

  @override
  String get currencyNameLbp => 'ليرة لبنانية';

  @override
  String get currencyNameIls => 'شيكل';

  @override
  String get currencyNameEgp => 'جنيه مصري';

  @override
  String get currencyNameSdg => 'جنيه سوداني';

  @override
  String get currencyNameLyd => 'دينار ليبي';

  @override
  String get currencyNameTnd => 'دينار تونسي';

  @override
  String get currencyNameDzd => 'دينار جزائري';

  @override
  String get currencyNameMad => 'درهم مغربي';

  @override
  String get currencyNameMru => 'أوقية موريتانية';

  @override
  String get currencyNameSos => 'شلن صومالي';

  @override
  String get currencyNameDjf => 'فرنك جيبوتي';

  @override
  String get currencyNameKmf => 'فرنك قمري';

  @override
  String get currencyNameTry => 'ليرة تركية';

  @override
  String get currencyNamePkr => 'روبية باكستانية';

  @override
  String get currencyNameCad => 'دولار كندي';

  @override
  String get currencyNameAud => 'دولار أسترالي';

  @override
  String get currencyNameChf => 'فرنك سويسري';

  @override
  String get currencyNameCny => 'يوان صيني';

  @override
  String get currencyNameMyr => 'رينغيت ماليزي';

  @override
  String get currencyNameJpy => 'ين ياباني';

  @override
  String get currencySearchHint => 'ابحث بالاسم أو الدولة أو الرمز';

  @override
  String get currencySearchEmpty => 'لا توجد عملة بهذا الاسم.';

  @override
  String get currencySectionNear => 'الأقرب إليك';

  @override
  String get currencySectionArab => 'عملات عربية';

  @override
  String get currencySectionOther => 'عملات أخرى';

  @override
  String get onboardingAllCurrencies => 'كل العملات';

  @override
  String get currencySuggestedForRegion => 'مقترحة حسب منطقتك';

  @override
  String get languageDevice => 'لغة الجهاز';

  @override
  String languageDeviceCurrently(String language) {
    return 'حاليًا: $language';
  }

  @override
  String get languageFollowsDevice => 'تتبع لغة جهازك';

  @override
  String get onboardingChangeLanguage => 'تغيير اللغة';

  @override
  String get onboardingChangeLater => 'يمكنك تغيير ذلك في أي وقت من الإعدادات.';

  @override
  String get onboardingFeatureBooksBody =>
      'سجّل الديون والدفعات الجزئية والالتزامات الشهرية، ويُحسب المتبقي تلقائيًا.';

  @override
  String get onboardingFeatureBooksTitle => 'ما لك وما عليك في دفتر واحد';

  @override
  String get onboardingFeaturePrivateBody =>
      'يعمل بدون إنترنت، ولا يُرفع شيء إلى أي خادم.';

  @override
  String get onboardingFeatureRemindersBody =>
      'تنبيه قبل موعد الاستحقاق، وملخص لذمتك في آخر كل شهر.';

  @override
  String get onboardingFeatureRemindersTitle => 'تذكير قبل كل موعد';

  @override
  String onboardingMonthEndWhen(String day, String time) {
    return '$day، الساعة $time';
  }

  @override
  String onboardingReminderTime(String time) {
    return 'الساعة $time';
  }

  @override
  String onboardingStepOf(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get reportScopeOpen => 'المفتوحة';

  @override
  String get reportScopeAll => 'الكل';

  @override
  String get reportScopeSelected => 'اختيار…';

  @override
  String get reportSelectDebts => 'اختر الديون';

  @override
  String get reportOptionArchived => 'إظهار المؤرشفة';

  @override
  String get reportOptionArchivedHint =>
      'الديون المؤرشفة تبقى خارج الكشف ما لم تفعّل هذا.';

  @override
  String reportHiddenSettled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دينًا مسدَّدًا غير معروض',
      few: '$count ديون مسدَّدة غير معروضة',
      two: 'دينان مسدَّدان غير معروضين',
      one: 'دين مسدَّد واحد غير معروض',
    );
    return '$_temp0';
  }

  @override
  String reportHiddenArchived(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دينًا مؤرشفًا غير معروض',
      few: '$count ديون مؤرشفة غير معروضة',
      two: 'دينان مؤرشفان غير معروضين',
      one: 'دين مؤرشف واحد غير معروض',
    );
    return '$_temp0';
  }

  @override
  String get reportShowThem => 'إظهار';

  @override
  String get reportNothingOpenTitle => 'لا ديون مفتوحة';

  @override
  String get reportNothingOpenBody =>
      'كل الديون بهذه العملة مسدَّدة أو مؤرشفة.';

  @override
  String get reportShowSettled => 'إظهار المسدَّدة';

  @override
  String get reportNothingSelectedTitle => 'لم تختر أي دين';

  @override
  String get reportScopeLabel => 'النطاق';

  @override
  String get reportScopeOpenFull => 'الديون المفتوحة';

  @override
  String get reportScopeAllFull => 'كل الديون';

  @override
  String get reportScopeSelectedFull => 'ديون مختارة';

  @override
  String reportOwedByName(String name) {
    return 'المتبقي على $name';
  }

  @override
  String reportOwedToName(String name) {
    return 'المتبقي لصالح $name';
  }

  @override
  String reportNetOwedByName(String name) {
    return 'الصافي على $name';
  }

  @override
  String reportNetOwedToName(String name) {
    return 'الصافي لصالح $name';
  }

  @override
  String reportSideByName(String name) {
    return 'على $name';
  }

  @override
  String reportSideToName(String name) {
    return 'لصالح $name';
  }

  @override
  String get reportNothingOutstanding => 'لا مبالغ متبقية بين الطرفين';

  @override
  String get reportSideOwes => 'عليه';

  @override
  String get reportSideIsOwed => 'له';

  @override
  String get reportSideTableOwed => 'له';

  @override
  String reportSideLegend(String name) {
    return 'عليه: مستحق على $name · له: مستحق لصالح $name';
  }

  @override
  String get reportColumnSide => 'الجهة';

  @override
  String get reportColumnStatus => 'الحالة';

  @override
  String get reportColumnDebtAmount => 'دين';

  @override
  String get reportColumnPaymentAmount => 'دفعة';

  @override
  String get reportMovementsTitle => 'كشف الحركات';

  @override
  String get reportPeriod => 'الفترة';

  @override
  String reportPeriodRange(String from, String to) {
    return 'من $from إلى $to';
  }

  @override
  String get reportPeriodUntil => 'حتى';

  @override
  String get reportOpeningBalance => 'رصيد سابق';

  @override
  String get reportClearanceTitle => 'مخالصة';

  @override
  String get reportAppLink => 'حمّل تطبيق ذِمّة من Google Play';

  @override
  String get reportFooterNotice =>
      'أُعدّ هذا المستند من سجلات مُصدِره في تطبيق ذِمّة، ولا يُعدّ إقرارًا من الطرف الآخر.';

  @override
  String reportClearanceSentence(String date) {
    return 'لا متبقٍّ بين الطرفين حتى $date، بحسب السجلات المسجّلة في ذِمّة.';
  }

  @override
  String get statementPeriodChip => 'الفترة';

  @override
  String get statementPeriodAll => 'كل الفترات';

  @override
  String get reportEntryDebt => 'دين جديد';

  @override
  String get reportEntryPayment => 'دفعة';

  @override
  String get reportClosingBalance => 'الرصيد الختامي';

  @override
  String get reportUntitledDebt => 'دين بلا عنوان';

  @override
  String reportPaidPercent(String percent) {
    return '$percent مدفوع';
  }

  @override
  String get reportNextDue => 'أقرب استحقاق';

  @override
  String get reportWasDue => 'أقرب استحقاق';

  @override
  String get detailPaymentsHeader => 'الدفعات';

  @override
  String get paymentRowTitle => 'دفعة';

  @override
  String get reportIssuerLabel => 'من';

  @override
  String get reportOptionIssuer => 'اسم المُصدر';

  @override
  String get reportOptionIssuerHint =>
      'اسمك كما يظهر في الكشف. اتركه فارغًا لإخفائه.';

  @override
  String get receiptTitleIn => 'سند قبض';

  @override
  String get receiptTitleOut => 'سند دفع';

  @override
  String get receiptReceivedFrom => 'استُلم من';

  @override
  String get receiptPaidTo => 'دُفع إلى';

  @override
  String get receiptReceivedBy => 'المستلم';

  @override
  String get receiptPaidBy => 'الدافع';

  @override
  String get receiptPaidOn => 'تاريخ الدفع';

  @override
  String get receiptFor => 'وذلك عن';

  @override
  String get receiptRemainingNow => 'المتبقي من الدين حاليًا';

  @override
  String get receiptAction => 'إيصال PDF';

  @override
  String get receiptOptionsTitle => 'خيارات السند';

  @override
  String peopleMoreCurrencies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'و$count عملة أخرى',
      few: 'و$count عملات أخرى',
      two: 'وعملتان أخريان',
      one: 'وعملة أخرى',
    );
    return '$_temp0';
  }

  @override
  String personOpenDebtCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دينًا مفتوحًا',
      few: '$count ديون مفتوحة',
      two: 'دينان مفتوحان',
      one: 'دين مفتوح',
      zero: 'لا ديون مفتوحة',
    );
    return '$_temp0';
  }

  @override
  String personSettledDebtCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دينًا، كلها مسدَّدة',
      few: '$count ديون، كلها مسدَّدة',
      two: 'دينان، كلاهما مسدَّد',
      one: 'دين واحد، مسدَّد',
    );
    return '$_temp0';
  }

  @override
  String personOpenShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مفتوحًا',
      few: '$count مفتوحة',
      two: 'اثنان مفتوحان',
      one: 'واحد مفتوح',
    );
    return '$_temp0';
  }

  @override
  String personDebtCountWithOpen(String all, String open) {
    return '$all، $open';
  }

  @override
  String debtUntitledOn(String date) {
    return 'دين بتاريخ $date';
  }

  @override
  String get filterClearAll => 'مسح الفلاتر';

  @override
  String obligationWasDue(String date) {
    return 'كان مستحقًا في $date';
  }

  @override
  String get obligationMoreActions => 'خيارات الالتزام';

  @override
  String get obligationSkipShort => 'تخطي الدورة';

  @override
  String obligationUpcomingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'القادمة ($count دورة)',
      few: 'القادمة ($count دورات)',
      two: 'القادمة (دورتان)',
      one: 'القادمة (دورة واحدة)',
    );
    return '$_temp0';
  }

  @override
  String get reportDebtMovement => 'حركة ديون الشهر';

  @override
  String get reportMonthMovement => 'حركة الشهر';

  @override
  String reportNetReceived(String amount) {
    return 'استلمتَ أكثر مما دفعت بـ $amount';
  }

  @override
  String reportNetPaid(String amount) {
    return 'دفعتَ أكثر مما استلمت بـ $amount';
  }

  @override
  String chartThousands(String value) {
    return '$value ألف';
  }

  @override
  String chartMillions(String value) {
    return '$value مليون';
  }

  @override
  String chartBillions(String value) {
    return '$value مليار';
  }

  @override
  String get attentionKindObligation => 'التزام';

  @override
  String get attentionKindDebt => 'دين';

  @override
  String get debtMoreActions => 'خيارات الدين';

  @override
  String get peopleSideIOwe => 'عليّ';

  @override
  String get peopleSideOwedToMe => 'لي';

  @override
  String get debtFormNewTitle => 'دين جديد';

  @override
  String get debtFormSideIOwe => 'عليّ · سأدفعه';

  @override
  String get debtFormSideOwedToMe => 'لي · سأستلمه';

  @override
  String get debtFormSideIOweShort => 'عليّ';

  @override
  String get debtFormSideOwedToMeShort => 'لي';

  @override
  String get peopleSearchHint => 'ابحث بالاسم أو الرقم';

  @override
  String get peopleSortActiveFirst => 'من له ديون مفتوحة أولًا';

  @override
  String get peopleSortLargest => 'الأعلى مبلغًا';

  @override
  String get peopleSortRecent => 'الأحدث نشاطًا';

  @override
  String get peopleSortAlphabetical => 'أبجديًا';

  @override
  String get settingsBiometricNeedsLock => 'فعّل قفل التطبيق أولًا';

  @override
  String get backupActionsSection => 'حفظ واستعادة';

  @override
  String recordsFilteredTitle(String filter) {
    return 'السجل · $filter';
  }

  @override
  String get obligationsShowArchived => 'إظهار المؤرشفة';

  @override
  String get obligationsHideArchived => 'إخفاء المؤرشفة';

  @override
  String get paymentDeleteAction => 'حذف الدفعة';

  @override
  String get personNameHint => 'مثال: أحمد محمد';

  @override
  String get personPhoneHint => 'رقم هاتفه، إن أردت';

  @override
  String get receiptShareAction => 'إيصال';

  @override
  String get personMoreActions => 'خيارات الشخص';

  @override
  String get reportAppendixTitle => 'قيم كاملة';

  @override
  String get reportAppendixName => 'الاسم الكامل';

  @override
  String get reportAppendixDebtTitle => 'عنوان الدين كاملاً';

  @override
  String get listSeparator => '، ';

  @override
  String shareStatementFor(String name) {
    return 'كشف حساب $name';
  }
}
