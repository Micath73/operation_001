class PatronCategory {
  final String id;
  final String nameEn;
  final String nameAm;

  const PatronCategory({
    required this.id,
    required this.nameEn,
    required this.nameAm,
  });
}

class PatronCategoryId {
  static const String digitalLife = 'digital_life';
  static const String everydayProblems = 'everyday_problems';
  static const String studyExams = 'study_exams';
  static const String travelSafety = 'travel_safety';
  static const String healthHealing = 'health_healing';
  static const String peaceMentalHealth = 'peace_mental_health';
  static const String urgentNeeds = 'urgent_needs';
  static const String techWork = 'tech_work';
  static const String moneyBusiness = 'money_business';
  static const String familyRelationships = 'family_relationships';
  static const String spiritualWarfare = 'spiritual_warfare';
  static const String griefGuilt = 'grief_guilt';
  static const String justicePeace = 'justice_peace';
  static const String ethiopianWitness = 'ethiopian_witness';
  static const String universalIntercession = 'universal_intercession';
  static const String youthDiscernment = 'youth_discernment';
}

const List<PatronCategory> patronCategories = <PatronCategory>[
  PatronCategory(
    id: PatronCategoryId.digitalLife,
    nameEn: 'Digital Life, Gaming & Tech Balance',
    nameAm: 'ዲጂታል ሕይወት፣ ጌሚንግ እና የቴክኖሎጂ ሚዛን',
  ),
  PatronCategory(
    id: PatronCategoryId.everydayProblems,
    nameEn: 'Everyday Problems',
    nameAm: 'የዕለት ተዕለት ችግሮች',
  ),
  PatronCategory(
    id: PatronCategoryId.studyExams,
    nameEn: 'Study & Exams',
    nameAm: 'ጥናትና ፈተና',
  ),
  PatronCategory(
    id: PatronCategoryId.travelSafety,
    nameEn: 'Travel & Safety',
    nameAm: 'ጉዞና ደኅንነት',
  ),
  PatronCategory(
    id: PatronCategoryId.healthHealing,
    nameEn: 'Health & Healing',
    nameAm: 'ጤናና ፈውስ',
  ),
  PatronCategory(
    id: PatronCategoryId.peaceMentalHealth,
    nameEn: 'Peace & Mental Health',
    nameAm: 'ሰላምና የአእምሮ መረጋጋት',
  ),
  PatronCategory(
    id: PatronCategoryId.urgentNeeds,
    nameEn: 'Urgent Needs',
    nameAm: 'አስቸኳይ ጉዳዮች',
  ),
  PatronCategory(
    id: PatronCategoryId.techWork,
    nameEn: 'Tech & Work',
    nameAm: 'ቴክኖሎጂና ሥራ',
  ),
  PatronCategory(
    id: PatronCategoryId.moneyBusiness,
    nameEn: 'Money & Business',
    nameAm: 'ገንዘብና ንግድ',
  ),
  PatronCategory(
    id: PatronCategoryId.familyRelationships,
    nameEn: 'Family & Relationships',
    nameAm: 'ቤተሰብና ግንኙነት',
  ),
  PatronCategory(
    id: PatronCategoryId.spiritualWarfare,
    nameEn: 'Spiritual Warfare & Discernment',
    nameAm: 'መንፈሳዊ ተጋድሎና ማስተዋል',
  ),
  PatronCategory(
    id: PatronCategoryId.griefGuilt,
    nameEn: 'Healing from Grief & Guilt',
    nameAm: 'ከኀዘንና ከጸጸት ፈውስ',
  ),
  PatronCategory(
    id: PatronCategoryId.justicePeace,
    nameEn: 'Justice & Peace',
    nameAm: 'ፍትሕና ሰላም',
  ),
  PatronCategory(
    id: PatronCategoryId.ethiopianWitness,
    nameEn: 'Ethiopian Catholic & Christian Witness',
    nameAm: 'የኢትዮጵያ ካቶሊካዊና ክርስቲያናዊ ምስክርነት',
  ),
  PatronCategory(
    id: PatronCategoryId.universalIntercession,
    nameEn: 'Universal Intercession',
    nameAm: 'አጠቃላይ ምልጃ',
  ),
  PatronCategory(
    id: PatronCategoryId.youthDiscernment,
    nameEn: 'Youth & Discernment',
    nameAm: 'ወጣቶችና ማስተዋል',
  ),
];

String categoryIdForName(String name) {
  for (final category in patronCategories) {
    if (category.nameEn == name || category.nameAm == name) {
      return category.id;
    }
  }
  return name
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
}

String _asString(dynamic value, [String fallback = '']) {
  if (value == null) return fallback;
  return value.toString();
}

String? _asNullableString(dynamic value) {
  if (value == null) return null;
  final text = value.toString();
  return text.isEmpty ? null : text;
}

List<String> _asStringList(dynamic value) {
  if (value is! List) return const <String>[];
  return value
      .map((item) => item?.toString() ?? '')
      .where((item) => item.isNotEmpty)
      .toList();
}

class PatronSaint {
  final String id;
  final String nameEn;
  final String nameAm;
  final String primaryCategoryEn;
  final String primaryCategoryAm;
  final List<String> categoriesEn;
  final List<String> categoriesAm;
  final List<String> situationTagsEn;
  final List<String> situationTagsAm;
  final String lifehackEn;
  final String lifehackAm;
  final String invocationEn;
  final String invocationAm;
  final String recognitionStatusEn;
  final String recognitionStatusAm;
  final String? recognitionNoteEn;
  final String? recognitionNoteAm;
  final String? fullPrayerEn;
  final String? fullPrayerAm;
  final String? feastDay;
  final String? _primaryCategoryId;
  final List<String>? _categoryIds;

  const PatronSaint({
    required this.id,
    required this.nameEn,
    required this.nameAm,
    required this.primaryCategoryEn,
    required this.primaryCategoryAm,
    required this.categoriesEn,
    required this.categoriesAm,
    required this.situationTagsEn,
    required this.situationTagsAm,
    required this.lifehackEn,
    required this.lifehackAm,
    required this.invocationEn,
    required this.invocationAm,
    this.recognitionStatusEn = 'Saint',
    this.recognitionStatusAm = 'ቅዱስ',
    this.recognitionNoteEn,
    this.recognitionNoteAm,
    this.fullPrayerEn,
    this.fullPrayerAm,
    this.feastDay,
    String? primaryCategoryId,
    List<String>? categoryIds,
  }) : _primaryCategoryId = primaryCategoryId,
       _categoryIds = categoryIds;

  String get primaryCategoryId =>
      _primaryCategoryId ?? categoryIdForName(primaryCategoryEn);

  List<String> get categoryIds {
    final explicitIds = _categoryIds;
    if (explicitIds != null && explicitIds.isNotEmpty) return explicitIds;
    final derivedIds = categoriesEn.map(categoryIdForName).toList();
    if (derivedIds.isNotEmpty) return derivedIds;
    final primary = primaryCategoryId;
    return primary.isEmpty ? const <String>[] : <String>[primary];
  }

  String get categoryEn => primaryCategoryEn;
  String get categoryAm => primaryCategoryAm;

  factory PatronSaint.fromJson(Map<String, dynamic> json) {
    final catEn = _asString(
      json['primaryCategoryEn'],
      _asString(json['categoryEn']),
    );
    final catAm = _asString(
      json['primaryCategoryAm'],
      _asString(json['categoryAm']),
    );

    final catsEn = _asStringList(json['categoriesEn']);
    final catsAm = _asStringList(json['categoriesAm']);

    return PatronSaint(
      id: _asString(json['id']),
      nameEn: _asString(json['nameEn']),
      nameAm: _asString(json['nameAm']),
      primaryCategoryEn: catEn,
      primaryCategoryAm: catAm,
      categoriesEn: catsEn.isEmpty && catEn.isNotEmpty
          ? <String>[catEn]
          : catsEn,
      categoriesAm: catsAm.isEmpty && catAm.isNotEmpty
          ? <String>[catAm]
          : catsAm,
      situationTagsEn: _asStringList(json['situationTagsEn']),
      situationTagsAm: _asStringList(json['situationTagsAm']),
      lifehackEn: _asString(json['lifehackEn']),
      lifehackAm: _asString(json['lifehackAm']),
      invocationEn: _asString(json['invocationEn']),
      invocationAm: _asString(json['invocationAm']),
      recognitionStatusEn: _asString(json['recognitionStatusEn'], 'Saint'),
      recognitionStatusAm: _asString(json['recognitionStatusAm'], 'ቅዱስ'),
      recognitionNoteEn: _asNullableString(json['recognitionNoteEn']),
      recognitionNoteAm: _asNullableString(json['recognitionNoteAm']),
      fullPrayerEn: _asNullableString(json['fullPrayerEn']),
      fullPrayerAm: _asNullableString(json['fullPrayerAm']),
      feastDay: _asNullableString(json['feastDay']),
      primaryCategoryId: _asNullableString(json['primaryCategoryId']),
      categoryIds: _asStringList(json['categoryIds']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nameEn': nameEn,
      'nameAm': nameAm,
      'primaryCategoryId': primaryCategoryId,
      'primaryCategoryEn': primaryCategoryEn,
      'primaryCategoryAm': primaryCategoryAm,
      'categoryIds': categoryIds,
      'categoriesEn': categoriesEn,
      'categoriesAm': categoriesAm,
      'situationTagsEn': situationTagsEn,
      'situationTagsAm': situationTagsAm,
      'lifehackEn': lifehackEn,
      'lifehackAm': lifehackAm,
      'invocationEn': invocationEn,
      'invocationAm': invocationAm,
      'recognitionStatusEn': recognitionStatusEn,
      'recognitionStatusAm': recognitionStatusAm,
      if (recognitionNoteEn != null) 'recognitionNoteEn': recognitionNoteEn,
      if (recognitionNoteAm != null) 'recognitionNoteAm': recognitionNoteAm,
      if (fullPrayerEn != null) 'fullPrayerEn': fullPrayerEn,
      if (fullPrayerAm != null) 'fullPrayerAm': fullPrayerAm,
      if (feastDay != null) 'feastDay': feastDay,
    };
  }
}
