/// Initial users, departments, and processes seeded when the server DB is empty.
class ServerSeedData {
  ServerSeedData._();

  static const List<Map<String, String>> users = [
    {
      'username': 'ahmed',
      'password': '123',
      'full_name': 'م. أحمد محمود عبد الله',
      'role': 'auditor',
      'title': 'مراجع داخلي',
    },
    {
      'username': 'sara',
      'password': '123',
      'full_name': 'م. سارة حسن إبراهيم',
      'role': 'auditor',
      'title': 'مراجع داخلي',
    },
    {
      'username': 'mohamed',
      'password': '123',
      'full_name': 'م. محمد علي السيد',
      'role': 'auditor',
      'title': 'رئيس فريق المراجعة',
    },
    {
      'username': 'manager',
      'password': '123',
      'full_name': 'أ. خالد عبد الرحمن',
      'role': 'manager',
      'title': 'مدير الجودة والنظم المتكاملة',
    },
  ];

  static const List<DepartmentSeed> departments = [
    DepartmentSeed(
      name: 'النظم المتكاملة',
      iconKey: 'settings',
      processes: [
        ProcessSeed('مراقبة الوثائق', 'QSE:04 / P:01', 'مراجعة اعتماد الوثائق، قوائم الإصدار، وضبط النسخ الملغاة.'),
        ProcessSeed('مراقبة السجلات', 'QSE:04 / P:02', 'التحقق من حفظ السجلات الرسمية، فترات الاستبقاء، وسهولة الاسترجاع.'),
        ProcessSeed('المراجعات الداخلية', 'QSE:04 / P:03', 'تقييم تنفيذ خطة المراجعة السنوية ومتابعة الإجراءات التصحيحية.'),
        ProcessSeed('الإجراءات التصحيحية', 'QSE:04 / P:04', 'متابعة حالات عدم المطابقة وتحليل الأسباب الجذرية وفاعلية الإجراءات.'),
        ProcessSeed('إجراء التطوير والتحسين', 'QSE:04 / P:05', 'مراجعة مبادرات التحسين المستمر وخطط التطوير المعتمدة.'),
        ProcessSeed('إجراء التعرف على المخاطر والفرص', 'QSE:04 / P:06', 'تقييم سجل المخاطر والفرص وخطط التعامل معها.'),
        ProcessSeed('إجراء أهداف نظم الجودة والسلامة والبيئة', 'QSE:04 / P:07', 'متابعة مؤشرات الأداء وتحقيق أهداف الجودة والسلامة والبيئة.'),
      ],
    ),
    DepartmentSeed(
      name: 'الإنتاج',
      iconKey: 'factory',
      processes: [
        ProcessSeed('إنتاج الغزل', 'PRD:01 / P:01', 'مراجعة مراحل تشغيل خطوط الغزل، معايير التشغيل، وسجلات الورديات.'),
      ],
    ),
    DepartmentSeed(
      name: 'الموارد البشرية',
      iconKey: 'people',
      processes: [
        ProcessSeed('الانتقاء والتعيين', 'HR:01 / P:01', 'مراجعة ملفات التعيين، الوصف الوظيفي، واستيفاء مسوغات التعيين.'),
        ProcessSeed('التدريب', 'HR:02 / P:01', 'التحقق من خطة التدريب السنوية وسجلات الحضور وتقييم الفاعلية.'),
      ],
    ),
    DepartmentSeed(
      name: 'البيع الخارجي',
      iconKey: 'public',
      processes: [
        ProcessSeed('خدمة العملاء الخارجية', 'EXP:01 / P:01', 'مراجعة طلبات وعقود التصدير والتواصل مع العملاء الخارجيين.'),
        ProcessSeed('شكاوى العملاء', 'EXP:02 / P:01', 'متابعة سجل شكاوى العملاء الخارجيين وإجراءات المعالجة.'),
        ProcessSeed('قياس رضاء العملاء', 'EXP:03 / P:01', 'مراجعة استبيانات وتحليلات قياس رضاء العملاء.'),
        ProcessSeed('مراقبة المنتجات Regenagri', 'EXP:04 / P:01', 'التحقق من التتبع ومتطلبات شهادة Regenagri.'),
        ProcessSeed('مراقبة المنتجات من القطن العضوي', 'EXP:05 / P:01', 'مراجعة فصل وتداول وتتبع منتجات القطن العضوي.'),
        ProcessSeed('مبادرة القطن الأفضل', 'EXP:06 / P:01', 'التحقق من سجلات ومتطلبات مبادرة القطن الأفضل (BCI).'),
      ],
    ),
    DepartmentSeed(
      name: 'البيع الداخلي',
      iconKey: 'storefront',
      processes: [
        ProcessSeed('خدمة العملاء الداخلية', 'LOC:01 / P:01', 'مراجعة أوامر البيع الداخلي ومتابعة تسليمات العملاء.'),
        ProcessSeed('شكاوى العملاء', 'LOC:02 / P:01', 'متابعة شكاوى عملاء السوق المحلي وسرعة الاستجابة لها.'),
      ],
    ),
    DepartmentSeed(
      name: 'تخطيط الغزل',
      iconKey: 'calendar',
      processes: [
        ProcessSeed('تخطيط الإنتاج الغزل', 'PLN:01 / P:01', 'مراجعة جداول تشغيل الغزل ومطابقة الخطط مع الطاقة الإنتاجية.'),
      ],
    ),
    DepartmentSeed(
      name: 'الصيانة',
      iconKey: 'build',
      processes: [
        ProcessSeed('الصيانة والإصلاح للغزل', 'MNT:01 / P:01', 'التحقق من خطط الصيانة الوقائية وأوامر الإصلاح لماكينات الغزل.'),
      ],
    ),
    DepartmentSeed(
      name: 'المخازن',
      iconKey: 'warehouse',
      processes: [
        ProcessSeed('تعليمات : مخزن الوارد', 'STR:01 / P:01', 'مراجعة إجراءات الفحص والاستلام والتخزين بمخزن الوارد.'),
        ProcessSeed('مخزن قطع الغيار', 'STR:02 / P:01', 'التحقق من أرصدة قطع الغيار وأذون الصرف والترتيب.'),
        ProcessSeed('مخزن الإنتاج التام غزل', 'STR:03 / P:01', 'مراجعة تخزين وتمييز وتسليم الإنتاج التام للغزل.'),
        ProcessSeed('مخزن مستلزمات إنتاج غزل', 'STR:04 / P:01', 'التحقق من حفظ وصرف مستلزمات إنتاج الغزل.'),
        ProcessSeed('مخزن الأقمشة', 'STR:05 / P:01', 'مراجعة بطاقات التمييز وظروف التخزين بمخزن الأقمشة.'),
        ProcessSeed('مخزن إنتاج تام ملابس', 'STR:06 / P:01', 'التحقق من التعبئة والفرز والتخزين للمنتج التام ملابس.'),
        ProcessSeed('شونة القطن', 'STR:07 / P:01', 'مراجعة اشتراطات السلامة والتخزين والتمييز بشونة القطن.'),
        ProcessSeed('شونة المخلفات', 'STR:08 / P:01', 'التحقق من فصل المخلفات وسجلات التخلص الآمن والبيع.'),
        ProcessSeed('مخزن مستلزمات إنتاج الحياكات', 'STR:09 / P:01', 'مراجعة استلام وصرف مستلزمات إنتاج الحياكات.'),
      ],
    ),
    DepartmentSeed(
      name: 'المشتريات',
      iconKey: 'shopping',
      processes: [
        ProcessSeed('المشتريات المحلية', 'PUR:01 / P:01', 'مراجعة طلبات الشراء وأوامر التوريد المحلية.'),
        ProcessSeed('تقييم الموردين', 'PUR:02 / P:01', 'التحقق من قوائم الموردين المعتمدين وتقييم أدائهم الدوري.'),
      ],
    ),
    DepartmentSeed(
      name: 'الجودة',
      iconKey: 'verified',
      processes: [
        ProcessSeed('جودة الغزل', 'QC:01 / P:01', 'مراجعة نتائج اختبارات المعمل وفحص جودة الغزل.'),
        ProcessSeed('مراقبة المنتجات الغير مطابقة', 'QC:02 / P:01', 'التحقق من عزل وتمييز والتصرف في المنتجات غير المطابقة.'),
        ProcessSeed('التتبع', 'QC:03 / P:01', 'اختبار فاعلية نظام التتبع للخامات والمنتجات النهائية.'),
      ],
    ),
    DepartmentSeed(
      name: 'الاستيراد والتصدير',
      iconKey: 'shipping',
      processes: [
        ProcessSeed('الاستيراد والتصدير', 'IMP:01 / P:01', 'مراجعة ملفات الشحن والتخليص الجمركي والمستندات الرسمية.'),
      ],
    ),
    DepartmentSeed(
      name: 'السلامة والبيئة',
      iconKey: 'health',
      processes: [
        ProcessSeed('السلامة والصحة المهنية - البيئة', 'HSE:01 / P:01', 'فحص اشتراطات السلامة المهنية، مهمات الوقاية، والالتزام البيئي.'),
      ],
    ),
    DepartmentSeed(
      name: 'جودة الحياكات',
      iconKey: 'checkroom',
      processes: [
        ProcessSeed('جودة الملابس', 'GQC:01 / P:01', 'مراجعة تقارير الفحص المرحلي والنهائي لجودة الملابس.'),
        ProcessSeed('فرز القص', 'GQC:02 / P:01', 'التحقق من مطابقة أجزاء القص واستبعاد القطع المعيبة.'),
        ProcessSeed('إجراءات التشغيل القياسية لتخفيف اجهاد الاقمشة', 'GQC:03 / P:01', 'مراجعة زمن وشروط إراحة الأقمشة قبل القص.'),
      ],
    ),
    DepartmentSeed(
      name: 'تخطيط الحياكات',
      iconKey: 'event',
      processes: [
        ProcessSeed('تخطيط الملابس', 'GPL:01 / P:01', 'مراجعة خطط تحميل خطوط الحياكة ومواعيد التسليم.'),
      ],
    ),
    DepartmentSeed(
      name: 'صيانة الحياكات',
      iconKey: 'handyman',
      processes: [
        ProcessSeed('صيانة الملابس', 'GMN:01 / P:01', 'التحقق من الصيانة الوقائية لماكينات الحياكة وسجلات الأعطال.'),
        ProcessSeed('التحكم في الابر والادوات المعدنية', 'GMN:02 / P:01', 'مراجعة سجلات استبدال الإبر المكسورة وضبط الأدوات المعدنية.'),
      ],
    ),
    DepartmentSeed(
      name: 'انتاج الحياكات',
      iconKey: 'precision',
      processes: [
        ProcessSeed('انتاج الملابس', 'GPR:01 / P:01', 'مراجعة كفاءة خطوط الإنتاج وتدفق العمل بورش الحياكة.'),
      ],
    ),
    DepartmentSeed(
      name: 'الإدارة الهندسية',
      iconKey: 'engineering',
      processes: [
        ProcessSeed('الورش الفنية: صيانة السيارات والكلارك', 'ENG:01 / P:01', 'مراجعة سجلات صيانة وفحص السيارات والكلارك.'),
        ProcessSeed('الترطيب', 'ENG:02 / P:01', 'التحقق من تشغيل وصيانة محطات الترطيب ونسب الرطوبة.'),
        ProcessSeed('الضواغط', 'ENG:03 / P:01', 'مراجعة كفاءة وتشغيل ضواغط الهواء وسجلات الفحص.'),
        ProcessSeed('المكابس', 'ENG:04 / P:01', 'التحقق من صيانة ومعايير أمان المكابس.'),
        ProcessSeed('التكييف', 'ENG:05 / P:01', 'مراجعة صيانة وحدات التكييف والتحكم الحراري.'),
        ProcessSeed('السباكة', 'ENG:06 / P:01', 'التحقق من أعمال الصيانة الصحية وشبكات المياه.'),
        ProcessSeed('المعايرة والتحقق', 'ENG:07 / P:01', 'مراجعة خطة المعايرة وشهادات معايرة أجهزة القياس.'),
      ],
    ),
    DepartmentSeed(
      name: 'الأمن',
      iconKey: 'security',
      processes: [
        ProcessSeed('الأمن الإداري', 'SEC:01 / P:01', 'مراجعة دفاتر البوابات، تصاريح الدخول، وإجراءات التأمين.'),
      ],
    ),
    DepartmentSeed(
      name: 'الحركة',
      iconKey: 'directions_car',
      processes: [
        ProcessSeed('الحركة', 'TRN:01 / P:01', 'التحقق من خطوط السير، أوامر التشغيل، ورخص السائقين.'),
      ],
    ),
    DepartmentSeed(
      name: 'القص المركزي',
      iconKey: 'content_cut',
      processes: [
        ProcessSeed('القص المركزي للحياكات', 'CUT:01 / P:01', 'مراجعة أوامر القص، الباترونات، وسجلات الهالك.'),
      ],
    ),
    DepartmentSeed(
      name: 'هندسية ، كهرباء ، حركة ، سلامة',
      iconKey: 'cleaning',
      processes: [
        ProcessSeed('إجراء النظافة', 'GEN:01 / P:01', 'التحقق من تنفيذ خطط النظافة والترتيب في المواقع المشتركة.'),
      ],
    ),
  ];
}

class DepartmentSeed {
  final String name;
  final String iconKey;
  final List<ProcessSeed> processes;

  const DepartmentSeed({
    required this.name,
    required this.iconKey,
    required this.processes,
  });
}

class ProcessSeed {
  final String name;
  final String code;
  final String description;

  const ProcessSeed(this.name, this.code, this.description);
}
