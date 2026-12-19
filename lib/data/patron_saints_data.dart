import 'package:operation_001/models/patron_saint.dart';

const List<PatronSaint> patronSaintsList = [
  // ---------------------------------------------------------------------------
  // DIGITAL LIFE, GAMING & TECH BALANCE
  // ---------------------------------------------------------------------------
  PatronSaint(
    id: 'ps_acutis',
    primaryCategoryId: PatronCategoryId.digitalLife,
    categoryIds: [
      PatronCategoryId.digitalLife,
      PatronCategoryId.peaceMentalHealth,
      PatronCategoryId.youthDiscernment,
    ],
    nameEn: 'St. Carlo Acutis',
    nameAm: 'ቅዱስ ካርሎ አኩቲስ',
    primaryCategoryEn: 'Digital Life, Gaming & Tech Balance',
    primaryCategoryAm: 'ዲጂታል ሕይወት፣ ጌሚንግ እና የቴክኖሎጂ ሚዛን',
    categoriesEn: [
      'Digital Life, Gaming & Tech Balance',
      'Peace & Mental Health',
      'Youth & Discernment',
    ],
    categoriesAm: [
      'ዲጂታል ሕይወት፣ ጌሚንግ እና የቴክኖሎጂ ሚዛን',
      'ሰላምና የአእምሮ መረጋጋት',
      'ወጣቶችና ማስተዋል',
    ],
    situationTagsEn: [
      'gaming balance',
      'screen time',
      'social media',
      'youth',
      'teenagers',
      'coding',
      'internet',
      'eucharistic devotion',
      'digital addiction',
      'gaming overload',
      'loss of faith in the Eucharist',
    ],
    situationTagsAm: [
      'የጌሚንግ ሚዛን',
      'የስክሪን ሰዓት',
      'ማኅበራዊ ሚዲያ',
      'ወጣቶች',
      'ታዳጊዎች',
      'ኮዲንግ',
      'ኢንተርኔት',
      'የቁርባን ፍቅር',
      'የዲጂታል ሱስ',
      'ከመጠን በላይ ጌሚንግ',
      'የቁርባን እምነት ማጣት',
    ],
    lifehackEn:
        'A tech-savvy gamer and web creator who documented Eucharistic miracles, Carlo limited his PlayStation time to one hour a week. He famously said, "All people are born as originals, but many die as photocopies." He models balanced digital habits and placing the Eucharist at the center of modern youth life.',
    lifehackAm:
        'የኮምፒውተር ፕሮግራሚንግና ጌሚንግ የሚወደው ወጣቱ ካርሎ የቁርባን ተአምራትን በድረ-ገጽ በማጠናቀር የሚታወቅ ሲሆን፣ የፕሌይስቴሽን ጨዋታውን በሳምንት ወደ አንድ ሰዓት ብቻ በመገደብ ሚዛናዊነትን አስተምሯል። "ሁሉም ሰው ኦሪጅናል ሆኖ ይወለዳል፤ ነገር ግን ብዙዎች የሌላ ሰው ፎቶ ኮፒ ሆነው ይሞታሉ" በማለት ወጣቶች በዲጂታል ዘመን በማንነታቸውና በቅዱስ ቁርባን ጸንተው እንዲኖሩ አርዓያ ሆኗል።',
    invocationEn:
        'St. Carlo Acutis, help me master my screen time and digital habits instead of letting them master me. Guide me to use technology for truth and kindness, and make the Holy Eucharist my highway to Heaven. Amen.',
    invocationAm:
        'ቅዱስ ካርሎ አኩቲስ ሆይ፣ ስልኬና ስክሪኔ እኔን ከመቆጣጠራቸው በፊት እኔ ራሴን እንድገዛ እርዳኝ። ቴክኖሎጂን ለእውነትና ለበጎ ነገር እንድጠቀም፣ ቅዱስ ቁርባንንም ወደ ሰማይ የሚያደርሰኝ የሕይወቴ አውራ ጎዳና እንዳደርገው አማልደኝ። አሜን።',
    recognitionStatusEn: 'Saint',
    recognitionStatusAm: 'ቅዱስ',
    recognitionNoteEn:
        'Canonized in the Jubilee Year 2025 by Pope Francis; widely celebrated as the first millennial saint and patron of the internet and digital creators.',
    recognitionNoteAm:
        'በ2025 የኢዮቤልዩ ዓመት በርእሰ ሊቃነ ጳጳሳት ፍራንሲስ ቅዱስ ተብሎ የታወጀ፤ የመጀመሪያው የዘመናችን ሚሌኒያል ቅዱስና የኢንተርኔት እንዲሁም የቴክኖሎጂ አገልጋዮች ጠባቂ።',
    feastDay: 'October 12',
    fullPrayerEn:
        'O God, our Father, thank You for giving us Carlo, a model of life for young people, and a message of love for all. You made him fall in love with Your Son Jesus in the Eucharist, making it his highway to heaven. You gave him Mary as a most beloved Mother, and with the Rosary you made him a poet of her tenderness. Through his intercession, grant us the grace to live as originals and to turn our hearts toward You each day. Amen.',
    fullPrayerAm:
        'አባታችን እግዚአብሔር ሆይ፣ ለወጣቶች የሕይወት አርዓያና ለሰው ሁሉ የፍቅር መልእክት የሆነውን ካርሎን ስለሰጠኸን እናመሰግንሃለን። በቅዱስ ቁርባን ውስጥ ልጁን ኢየሱስን እንዲወድና ወደ ሰማይ የሚያደርሰውን አውራ ጎዳና እንዲያደርገው ረዳኸው። ድንግል ማርያምን የተወደደች እናቱ አድርገህ ሰጠኸው፤ በመቁጠሪያ ጸሎትም ፍቅሯን ገለጠ። በእርሱ ምልጃ እኛም እንደ ተፈጠርንበት ልዩ ክብር እንድንኖር፣ ልባችንንም ሁልጊዜ ወደ አንተ እንድናቀና ጸጋህን ስጠን። አሜን።',
  ),

  // ---------------------------------------------------------------------------
  // EVERYDAY PROBLEMS
  // ---------------------------------------------------------------------------
  PatronSaint(
    id: 'ps_01',
    primaryCategoryId: PatronCategoryId.everydayProblems,
    categoryIds: [
      PatronCategoryId.everydayProblems,
      PatronCategoryId.urgentNeeds,
    ],
    nameEn: 'St. Anthony of Padua',
    nameAm: 'ቅዱስ አንቶኒ ዘፓዱዋ',
    primaryCategoryEn: 'Everyday Problems',
    primaryCategoryAm: 'የዕለት ተዕለት ችግሮች',
    categoriesEn: ['Everyday Problems', 'Urgent Needs'],
    categoriesAm: ['የዕለት ተዕለት ችግሮች', 'አስቸኳይ ጉዳዮች'],
    situationTagsEn: [
      'lost items',
      'keys',
      'phone',
      'documents',
      'wallet',
      'searching',
    ],
    situationTagsAm: ['የጠፉ ነገሮች', 'ቁልፍ', 'ስልክ', 'ሰነድ', 'ቦርሳ', 'መፈለግ'],
    lifehackEn:
        'A renowned Franciscan preacher and Doctor of the Church, St. Anthony is the classic intercessor invoked when searching for lost or misplaced belongings.',
    lifehackAm:
        'በስብከታቸውና በትምህርታቸው የታወቁት ቅዱስ አንቶኒ፣ የጠፉ ወይም የተዘነጉ ነገሮችን ሲፈልጉ በባህላዊ ምልጃ የሚጠሩ ታዋቂ ቅዱስ ናቸው።',
    invocationEn:
        "St. Anthony, help me find what I have lost. Calm my worry, guide my mind, and lead me to it if it is God's will. Amen.",
    invocationAm:
        'ቅዱስ አንቶኒ ሆይ፣ የጠፋብኝን ነገር እንድፈልግ አግዘኝ። ጭንቀቴን አረጋግ፣ አእምሮዬን ምራ፣ የእግዚአብሔር ፈቃድም ከሆነ እንዳገኘው እርዳኝ። አሜን።',
    recognitionStatusEn: 'Saint',
    recognitionStatusAm: 'ቅዱስ',
    recognitionNoteEn: 'Doctor of the Church and Franciscan friar.',
    recognitionNoteAm: 'የቤተክርስቲያን መምህር (ዶክተር) እና የፍራንቸስካውያን ማኅበር አባል::',
    feastDay: 'June 13',
  ),

  // ---------------------------------------------------------------------------
  // STUDY & EXAMS
  // ---------------------------------------------------------------------------
  PatronSaint(
    id: 'ps_02',
    primaryCategoryId: PatronCategoryId.studyExams,
    categoryIds: [PatronCategoryId.studyExams, PatronCategoryId.travelSafety],
    nameEn: 'St. Joseph of Cupertino',
    nameAm: 'ቅዱስ ዮሴፍ ዘኩፐርቲኖ',
    primaryCategoryEn: 'Study & Exams',
    primaryCategoryAm: 'ጥናትና ፈተና',
    categoriesEn: ['Study & Exams', 'Travel & Safety'],
    categoriesAm: ['ጥናትና ፈተና', 'ጉዞና ደኅንነት'],
    situationTagsEn: [
      'exams',
      'studying',
      'difficult subjects',
      'concentration',
      'test anxiety',
      'flights',
      'aviation',
      'fear of flying',
    ],
    situationTagsAm: [
      'ፈተና',
      'ጥናት',
      'ከባድ ትምህርት',
      'ትኩረት',
      'የፈተና ጭንቀት',
      'በረራ',
      'አውሮፕላን',
      'የበረራ ፍርሃት',
    ],
    lifehackEn:
        'Struggling intensely with books and exams during his youth before ordination, he is the companion of students carrying academic anxiety. Also invoked by pilots and airline passengers due to his miraculous levitations during prayer.',
    lifehackAm:
        'በወጣትነታቸው በትምህርትና በፈተና በእጅጉ ቢቸገሩም በጸሎትና በትጋት ስለተመረቁ፣ በፈተና ጭንቀትና በትምህርት ጫና ውስጥ ላሉ ተማሪዎች ታማኝ አማላጅ ናቸው። በተጨማሪም በጸሎት ወቅት ከመሬት ከፍ እያሉ በመቆማቸው የተነሳ በአውሮፕላን ለሚጓዙና የበረራ ፍርሃት ላለባቸው ሰዎች ጠባቂ ተደርገው ይጠራሉ።',
    invocationEn:
        'St. Joseph of Cupertino, pray for me as I face these studies, exams, and travels. Grant clarity to my mind, peace to my heart, and quiet confidence in God. Amen.',
    invocationAm:
        'ቅዱስ ዮሴፍ ዘኩፐርቲኖ ሆይ፣ በፈተናዬና በጉዞዬ ጊዜ ጸልይልኝ። ጥርት ያለ አእምሮ፣ የተረጋጋ ልብ፣ በእግዚአብሔርም ላይ የጸና እምነት ስጠኝ። አሜን።',
    recognitionStatusEn: 'Saint',
    recognitionStatusAm: 'ቅዱስ',
    recognitionNoteEn:
        'Conventual Franciscan mystic and patron of test takers and aviators.',
    recognitionNoteAm: 'የፈተና ተፈታኞችና የአውሮፕላን ተጓዦች ጠባቂ::',
    feastDay: 'September 18',
  ),

  PatronSaint(
    id: 'ps_03',
    primaryCategoryId: PatronCategoryId.studyExams,
    categoryIds: [
      PatronCategoryId.studyExams,
      PatronCategoryId.spiritualWarfare,
    ],
    nameEn: 'St. Thomas Aquinas',
    nameAm: 'ቅዱስ ቶማስ አኩዊናስ',
    primaryCategoryEn: 'Study & Exams',
    primaryCategoryAm: 'ጥናትና ፈተና',
    categoriesEn: ['Study & Exams', 'Spiritual Warfare & Discernment'],
    categoriesAm: ['ጥናትና ፈተና', 'መንፈሳዊ ተጋድሎና ማስተዋል'],
    situationTagsEn: [
      'wisdom',
      'research',
      'writing',
      'teaching',
      'understanding',
      'theology',
    ],
    situationTagsAm: ['ጥበብ', 'ምርምር', 'ጽሑፍ', 'ማስተማር', 'መረዳት', 'ነገረ መለኮት'],
    lifehackEn:
        'Known as the "Angelic Doctor," Thomas harmonized deep faith with rigorous intellect. He composed prayers before study asking for sharpness of understanding and ease in learning without pride.',
    lifehackAm:
        'እምነትንና ጥልቅ ምክንያታዊ አስተሳሰብን በማዋሃድ የሚታወቁት ቅዱስ ቶማስ አኩዊናስ፣ ተማሪዎች፣ ተመራማሪዎችና አስተማሪዎች ለማስተዋል፣ ለጽሑፍና ለትህትና የሚጠሯቸው ቅዱስ ናቸው።',
    invocationEn:
        'St. Thomas Aquinas, obtain for me light to understand, patience to learn, and wisdom to use knowledge for good. Amen.',
    invocationAm:
        'ቅዱስ ቶማስ አኩዊናስ ሆይ፣ ለማስተዋል ብርሃን፣ ለመማር ትዕግሥት፣ እውቀትንም ለበጎ ዓላማ ለመጠቀም ጥበብ አሰጠኝ። አሜን።',
    recognitionStatusEn: 'Saint',
    recognitionStatusAm: 'ቅዱስ',
    recognitionNoteEn:
        'Doctor of the Church and universal patron of Catholic schools and universities.',
    recognitionNoteAm: 'የካቶሊክ ትምህርት ቤቶችና ዩኒቨርሲቲዎች ዓለም አቀፍ ጠባቂ::',
    feastDay: 'January 28',
  ),

  // ---------------------------------------------------------------------------
  // TRAVEL & SAFETY
  // ---------------------------------------------------------------------------
  PatronSaint(
    id: 'ps_04',
    primaryCategoryId: PatronCategoryId.travelSafety,
    categoryIds: [
      PatronCategoryId.travelSafety,
      PatronCategoryId.everydayProblems,
    ],
    nameEn: 'St. Christopher',
    nameAm: 'ቅዱስ ክርስቶፈር',
    primaryCategoryEn: 'Travel & Safety',
    primaryCategoryAm: 'ጉዞና ደኅንነት',
    categoriesEn: ['Travel & Safety', 'Everyday Problems'],
    categoriesAm: ['ጉዞና ደኅንነት', 'የዕለት ተዕለት ችግሮች'],
    situationTagsEn: [
      'road safety',
      'driving',
      'commuting',
      'long journeys',
      'traffic',
    ],
    situationTagsAm: ['የመንገድ ደኅንነት', 'መንዳት', 'መመላለስ', 'ረጅም ጉዞ', 'ትራፊክ'],
    lifehackEn:
        'Traditionally honored as the bearer of the Christ Child across dangerous waters, drivers and commuters place medals and prayers in their vehicles for alertness and safe arrival.',
    lifehackAm:
        'ሕፃኑን ክርስቶስን ተሸክሞ ፈታኝ የሆነውን ወንዝ እንዳሻገረ በባህል የሚታወቀው ቅዱስ ክርስቶፈር፣ በመንገድ ላይ እና በረጅም ጉዞዎች አደጋን ለመከላከልና በሰላም ለመድረስ ይጠራል።',
    invocationEn:
        'St. Christopher, protect all who travel with me. Keep our path safe, our minds alert, and bring us home in peace. Amen.',
    invocationAm:
        'ቅዱስ ክርስቶፈር ሆይ፣ ከእኔ ጋር የሚጓዙትን ሁሉ ጠብቅ። መንገዳችንን በደኅንነት ጠብቅ፣ አእምሯችንን ንቁ አድርግ፣ በሰላምም ወደ መድረሻችን አድርሰን። አሜን።',
    recognitionStatusEn: 'Saint',
    recognitionStatusAm: 'ቅዱስ',
    recognitionNoteEn:
        'Ancient martyr and traditional patron of travelers and motorists.',
    recognitionNoteAm: 'ጥንታዊ ሰማዕትና የመንገደኞችና የአሽከርካሪዎች ባህላዊ ጠባቂ::',
    feastDay: 'July 25',
  ),

  // ---------------------------------------------------------------------------
  // HEALTH, HEALING & TRAVEL/GUIDANCE (ST. RAPHAEL MERGED/CROSS-LISTED)
  // ---------------------------------------------------------------------------
  PatronSaint(
    id: 'ps_06',
    primaryCategoryId: PatronCategoryId.healthHealing,
    categoryIds: [
      PatronCategoryId.healthHealing,
      PatronCategoryId.travelSafety,
      PatronCategoryId.familyRelationships,
    ],
    nameEn: 'St. Raphael the Archangel',
    nameAm: 'ቅዱስ ሩፋኤል ሊቀ መልአክ',
    primaryCategoryEn: 'Health & Healing',
    primaryCategoryAm: 'ጤናና ፈውስ',
    categoriesEn: [
      'Health & Healing',
      'Travel & Safety',
      'Family & Relationships',
    ],
    categoriesAm: ['ጤናና ፈውስ', 'ጉዞና ደኅንነት', 'ቤተሰብና ግንኙነት'],
    situationTagsEn: [
      'healing',
      'blindness',
      'caregivers',
      'guidance',
      'relocation',
      'pilgrimage',
      'safe travel',
      'healthy marriage',
    ],
    situationTagsAm: [
      'ፈውስ',
      'የዓይን ሕመም',
      'ተንከባካቢዎች',
      'መመሪያ',
      'መዛወር',
      'ስለት ጉዞ',
      'ደኅንነቱ የተጠበቀ ጉዞ',
      'የጋብቻ ሰላም',
    ],
    lifehackEn:
        'His name means "God heals." In the Book of Tobit, Raphael serves both as the faithful guide accompanying young Tobias on an uncertain road and the celestial physician who cures Tobit\'s blindness and delivers Sarah. He is the bridge between safe guidance and bodily/relational healing.',
    lifehackAm:
        'ስሙ "እግዚአብሔር ፈዋሽ ነው" ማለት ነው። በጦቢት መጽሐፍ ጦቢያን በረጅም ጉዞ በሰላም ከመምራቱም በላይ፣ የአባቱን የጦቢትን ዓይነ-ስውርነት የፈወሰና ለሣራም ፈውስና ጋብቻን የሰጠ ታላቅ ፈዋሽ መልአክ ነው። ለጉዞ ደኅንነትና ለሕመም ፈውስ ድልድይ ሆኖ ያገለግላል።',
    invocationEn:
        'St. Raphael, medicine of God and faithful guide, heal my wounds of body and heart. Guide my footsteps in safe pathways, lead me to wise physicians and faithful companions, and restore our sight to behold God\'s mercy. Amen.',
    invocationAm:
        'ቅዱስ ሩፋኤል ሆይ፣ የእግዚአብሔር ፈዋሽ መድኃኒትና ታማኝ መሪ፣ የሥጋዬንና የልቤን ቁስል ፈውስ። ጉዞዬን በሰላም ምራ፣ ወደ መልካም ሐኪሞችና ረዳቶች ውሰደኝ፣ የእግዚአብሔርንም ምሕረት እንድናይ ዓይኖቻችንን አብራ። አሜን።',
    recognitionStatusEn: 'Archangel',
    recognitionStatusAm: 'ሊቀ መልአክ',
    recognitionNoteEn:
        'One of the seven archangels standing before the throne of God.',
    recognitionNoteAm: 'በእግዚአብሔር ዙፋን ፊት ከሚቆሙት ከሰባቱ ሊቃነ መላእክት አንዱ::',
    feastDay: 'September 29',
  ),

  // ---------------------------------------------------------------------------
  // PEACE, MENTAL HEALTH & GENERATIONAL STRUGGLES
  // ---------------------------------------------------------------------------
  PatronSaint(
    id: 'ps_07',
    primaryCategoryId: PatronCategoryId.peaceMentalHealth,
    categoryIds: [
      PatronCategoryId.peaceMentalHealth,
      PatronCategoryId.healthHealing,
    ],
    nameEn: 'St. Dymphna',
    nameAm: 'ቅድስት ዲምፍና',
    primaryCategoryEn: 'Peace & Mental Health',
    primaryCategoryAm: 'ሰላምና የአእምሮ መረጋጋት',
    categoriesEn: ['Peace & Mental Health', 'Health & Healing'],
    categoriesAm: ['ሰላምና የአእምሮ መረጋጋት', 'ጤናና ፈውስ'],
    situationTagsEn: [
      'anxiety',
      'panic',
      'mental health',
      'emotional distress',
      'depression',
      'loneliness',
      'caregivers',
      'loss of inner peace',
      'youth anxiety',
      'youth depression',
      'youth loneliness',
    ],
    situationTagsAm: [
      'ጭንቀት',
      'ድንጋጤ',
      'የአእምሮ ጤና',
      'ስሜታዊ ህመም',
      'ድባቴ',
      'ብቸኝነት',
      'ተንከባካቢዎች',
      'የውስጥ ሰላም ማጣት',
      'የወጣቶች ጭንቀት',
      'የወጣቶች ድባቴ',
      'የወጣቶች ብቸኝነት',
    ],
    lifehackEn:
        'Honored as the patron of those suffering nervous afflictions and mental exhaustion. The town of Gheel in Belgium, where she is buried, pioneered a compassionate community foster-care model for people living with mental illness.',
    lifehackAm:
        'በጭንቀት፣ በድባቴና በአእምሮ ድካም ውስጥ ለሚያልፉ ሰዎችና ለተንከባካቢዎቻቸው መጽናኛ ናት። ቅድስት ዲምፍና የተቀበረችበት የቤልጂየም ከተማ ጊል የአእምሮ ሕመምተኞችን በቤተሰብ ፍቅር በመንከባከብ በዓለም አቀፍ ደረጃ የታወቀ ምሳሌ ሆኗል።',
    invocationEn:
        'St. Dymphna, pray for my peace of mind. When anxiety feels overwhelming, help me breathe, seek professional and communal support, and remember that my worth in God is unshakable. Amen.',
    invocationAm:
        'ቅድስት ዲምፍና ሆይ፣ ለአእምሮዬ ሰላም ጸልይልኝ። ጭንቀት በሚከብደኝ ጊዜ እንድተነፍስ፣ ተገቢ እርዳታ እንድፈልግ፣ በእግዚአብሔር ዘንድ ያለኝም ዋጋ የማይናወጥ መሆኑን እንዳምን እርዳኝ። አሜን።',
    recognitionStatusEn: 'Saint',
    recognitionStatusAm: 'ቅድስት',
    recognitionNoteEn:
        'Virgin and martyr, universal patron of nervous and mental illnesses.',
    recognitionNoteAm: 'የአእምሮና የስነ-ልቦና ጤና ተጋዳዮች ዓለም አቀፍ ጠባቂ::',
    feastDay: 'May 15',
  ),

  PatronSaint(
    id: 'ps_09',
    primaryCategoryId: PatronCategoryId.peaceMentalHealth,
    categoryIds: [
      PatronCategoryId.peaceMentalHealth,
      PatronCategoryId.spiritualWarfare,
      PatronCategoryId.youthDiscernment,
    ],
    nameEn: 'St. Thérèse of Lisieux',
    nameAm: 'ቅድስት ቴሬዛ ዘሊዚየ',
    primaryCategoryEn: 'Peace & Mental Health',
    primaryCategoryAm: 'ሰላምና የአእምሮ መረጋጋት',
    categoriesEn: [
      'Peace & Mental Health',
      'Spiritual Warfare & Discernment',
      'Youth & Discernment',
    ],
    categoriesAm: ['ሰላምና የአእምሮ መረጋጋት', 'መንፈሳዊ ተጋድሎና ማስተዋል', 'ወጣቶችና ማስተዋል'],
    situationTagsEn: [
      'sadness',
      'grief',
      'discouragement',
      'spiritual dryness',
      'heartbreak',
      'feeling unworthy',
    ],
    situationTagsAm: [
      'ሐዘን',
      'ኀዘን',
      'ተስፋ መቁረጥ',
      'መንፈሳዊ ድርቀት',
      'የልብ ስብራት',
      'ብቃት እንደሌለኝ መሰማት',
    ],
    lifehackEn:
        'Her "Little Way" proves that spiritual greatness does not require extraordinary deeds, but doing ordinary, everyday tasks with deep love and trust in God\'s child-like intimacy.',
    lifehackAm:
        'ትናንሽ የዕለት ተዕለት ነገሮችን በታላቅ ፍቅር የማከናወን "ትንሿ መንገድ" ትምህርቷ፣ በመንፈሳዊ ድርቀትና በልብ ስብራት ጊዜ ራስን በሕፃንነት አደራ ለእግዚአብሔር እንድናስረክብ ያበረታታል።',
    invocationEn:
        'St. Thérèse, Little Flower of Jesus, teach me your gentle confidence. In moments of discouragement, remind me that God loves me not for what I achieve, but as His cherished child. Amen.',
    invocationAm:
        'ቅድስት ቴሬዛ ሆይ፣ ያንን ገር የሆነ የመተማመን መንገድሽን አስተምሪኝ። በተስፋ መቁረጥ ጊዜ፣ እግዚአብሔር የሚወደኝ በሥራዬ ሳይሆን በውድ ልጁነቴ መሆኑን አስታውሺኝ። አሜን።',
    recognitionStatusEn: 'Saint',
    recognitionStatusAm: 'ቅድስት',
    recognitionNoteEn: 'Doctor of the Church and co-patron of world missions.',
    recognitionNoteAm: 'የቤተክርስቲያን መምህርት (ዶክተር) እና የሚሲዮን ዓለም አቀፍ ጠባቂ::',
    feastDay: 'October 1',
  ),

  // ---------------------------------------------------------------------------
  // URGENT NEEDS (ST. JUDE MERGED INTO SINGLE RICH ENTRY)
  // ---------------------------------------------------------------------------
  PatronSaint(
    id: 'ps_08',
    primaryCategoryId: PatronCategoryId.urgentNeeds,
    categoryIds: [
      PatronCategoryId.urgentNeeds,
      PatronCategoryId.familyRelationships,
      PatronCategoryId.peaceMentalHealth,
    ],
    nameEn: 'St. Jude Thaddeus',
    nameAm: 'ቅዱስ ይሁዳ ታዴዎስ',
    primaryCategoryEn: 'Urgent Needs',
    primaryCategoryAm: 'አስቸኳይ ጉዳዮች',
    categoriesEn: [
      'Urgent Needs',
      'Family & Relationships',
      'Peace & Mental Health',
    ],
    categoriesAm: ['አስቸኳይ ጉዳዮች', 'ቤተሰብና ግንኙነት', 'ሰላምና የአእምሮ መረጋጋት'],
    situationTagsEn: [
      'urgent problems',
      'crisis',
      'overwhelmed',
      'difficult situations',
      'impossible cases',
      'desperate situations',
      'hopelessness',
      'delayed hope',
      'perseverance',
    ],
    situationTagsAm: [
      'አስቸኳይ ችግር',
      'ቀውስ',
      'መጨናነቅ',
      'ከባድ ሁኔታ',
      'የማይቻል የሚመስል ነገር',
      'ተስፋ መቁረጥ',
      'የዘገየ ተስፋ',
      'ጽናት',
    ],
    lifehackEn:
        'Historically confused with Judas Iscariot, early Christians rarely invoked him until desperately backed into a corner. His reputation grew as the apostle of difficult and seemingly hopeless causes when all human avenues seem exhausted.',
    lifehackAm:
        'በስሙ ምክንያት ከይሁዳ አስቆሮታዊ ጋር እንዳይመሳሰል ቀደምት አማኞች ከባድ ጭንቅ ላይ ሲወድቁ ብቻ ይጠሩት ስለነበር፣ መፍትሔ የጠፋ ለሚመስሉና ተስፋ ለተቆረጠባቸው ጉዳዮች ልዩ አማላጅ ሆኖ ታውቋል። የሰው አቅም ሲደክም የእግዚአብሔር እጅ እንዲገለጥ ታማኝ ድጋፍ ነው።',
    invocationEn:
        'St. Jude, apostle of hope and helper in desperate causes, intercede for me in this urgent trial. Bring swift aid where options are closed, grant me courage to persevere, and deepen my trust in the Lord\'s timing. Amen.',
    invocationAm:
        'ቅዱስ ይሁዳ ሆይ፣ የተስፋ ሐዋርያና በከባድ ጭንቅ ረዳት፣ በዚህ አስቸኳይ ፈተናዬ ውስጥ አማልደኝ። በሮች በተዘጉበት ጊዜ የእግዚአብሔርን እርዳታ አምጣ፣ እንድጸና ድፍረትን ስጠኝ፣ በእግዚአብሔርም ሰዓት እንድታመን አግዘኝ። አሜን።',
    recognitionStatusEn: 'Apostle & Saint',
    recognitionStatusAm: 'ሐዋርያና ቅዱስ',
    recognitionNoteEn:
        'One of the Twelve Apostles; universal patron of hopeless cases and lost causes.',
    recognitionNoteAm: 'ከአሥራ ሁለቱ ሐዋርያት አንዱ፤ ተስፋ የጠፋባቸው ከባድ ጉዳዮች ዓለም አቀፍ ጠባቂ::',
    feastDay: 'October 28',
    fullPrayerEn:
        'Most holy Apostle, St. Jude, faithful servant and friend of Jesus, the Church honors and invokes you universally as the patron of difficult and hopeless cases. Pray for me, for I am so helpless and alone. Intercede with God that He bring visible and speedy help where help is almost despaired of. Come to my assistance in this great need that I may receive the consolation and help of heaven in all my necessities, tribulations, and sufferings, and that I may praise God with you throughout eternity. Amen.',
    fullPrayerAm:
        'የክርስቶስ ታማኝ አገልጋይና ወዳጅ የሆንክ ቅዱስ ሐዋርያው ይሁዳ ሆይ፣ ቤተክርስቲያን መፍትሔ ለሌላቸውና ተስፋ ለተቆረጠባቸው ጉዳዮች ልዩ አማላጅ አድርጋ ታከብርሃለች። ረዳት ለሌለኝና ለተጨነቅሁት ለእኔ ጸልይልኝ። የሰው ተስፋ በተሟጠጠበት ጊዜ እግዚአብሔር ፈጣንና ግልጽ እርዳታውን እንዲልክልኝ በፊቱ አማልደኝ። በዚህ ከባድ ጭንቄ ውስጥ የሰማይን ማጽናናትና ረድኤት እንዳገኝ፣ ከቅዱሳን ሁሉ ጋርም እግዚአብሔርን ለዘላለም እንዳመሰግነው እርዳኝ። አሜን።',
  ),

  // ---------------------------------------------------------------------------
  // TECH & WORK
  // ---------------------------------------------------------------------------
  PatronSaint(
    id: 'ps_10',
    primaryCategoryId: PatronCategoryId.techWork,
    categoryIds: [PatronCategoryId.techWork, PatronCategoryId.studyExams],
    nameEn: 'St. Isidore of Seville',
    nameAm: 'ቅዱስ ኢሲዶረ ዘሴቪላ',
    primaryCategoryEn: 'Tech & Work',
    primaryCategoryAm: 'ቴክኖሎጂና ሥራ',
    categoriesEn: ['Tech & Work', 'Study & Exams'],
    categoriesAm: ['ቴክኖሎጂና ሥራ', 'ጥናትና ፈተና'],
    situationTagsEn: [
      'coding',
      'programming',
      'tech',
      'internet',
      'computers',
      'databases',
    ],
    situationTagsAm: ['ኮዲንግ', 'ፕሮግራሚንግ', 'ቴክኖሎጂ', 'ኢንተርኔት', 'ኮምፒውተር', 'ዳታቤዝ'],
    lifehackEn:
        'Compiler of the massive 20-volume "Etymologiae" that served as the foundational encyclopedia of Europe for nearly a millennium. In the late 1990s, the Holy See proposed him as the patron of computer scientists and the internet.',
    lifehackAm:
        'መላውን የዘመኑን እውቀት በ20 ጥራዝ ያጠናቀሩት ሊቀ ጳጳስ ቅዱስ ኢሲዶረ፣ ዘመናዊው ኢንተርኔት ከመፈጠሩ ከብዙ መቶ ዓመታት በፊት መረጃዎችን በማደራጀት የታወቁ በመሆናቸው ለፕሮግራመሮችና ለኮምፒውተር ባለሙያዎች ጠባቂ ሆነዋል።',
    invocationEn:
        'St. Isidore, guide my thoughts as I work with software, data, and technology. Grant me patience with elusive bugs, clarity in design, and the wisdom to build tools that uplift human dignity. Amen.',
    invocationAm:
        'ቅዱስ ኢሲዶረ ሆይ፣ በሶፍትዌር፣ በዳታና በቴክኖሎጂ በምሠራበት ጊዜ አእምሮዬን ምራ። ከባድ ስህተቶችን ለመፍታት ትዕግሥትን፣ የሰው ልጅን ክብር የሚያገለግሉ መተግበሪያዎችን ለመገንባትም ጥበብ ስጠኝ። አሜን።',
    recognitionStatusEn: 'Saint',
    recognitionStatusAm: 'ቅዱስ',
    recognitionNoteEn:
        'Doctor of the Church and patron saint of the internet, programmers, and students.',
    recognitionNoteAm: 'የቤተክርስቲያን መምህር (ዶክተር) እና የኢንተርኔትና የኮምፒውተር ባለሙያዎች ጠባቂ::',
    feastDay: 'April 4',
  ),

  PatronSaint(
    id: 'ps_11',
    primaryCategoryId: PatronCategoryId.techWork,
    categoryIds: [
      PatronCategoryId.techWork,
      PatronCategoryId.moneyBusiness,
      PatronCategoryId.familyRelationships,
    ],
    nameEn: 'St. Joseph the Worker',
    nameAm: 'ቅዱስ ዮሴፍ ሠራተኛው',
    primaryCategoryEn: 'Tech & Work',
    primaryCategoryAm: 'ቴክኖሎጂና ሥራ',
    categoriesEn: ['Tech & Work', 'Money & Business', 'Family & Relationships'],
    categoriesAm: ['ቴክኖሎጂና ሥራ', 'ገንዘብና ንግድ', 'ቤተሰብና ግንኙነት'],
    situationTagsEn: [
      'job search',
      'work stress',
      'unemployment',
      'livelihood',
      'career decisions',
    ],
    situationTagsAm: ['ሥራ መፈለግ', 'የሥራ ጭንቀት', 'ሥራ ማጣት', 'ኑሮ', 'የሥራ ውሳኔ'],
    lifehackEn:
        'As a craftsman who taught the Creator of the universe how to work with wood, St. Joseph sanctified daily labor and models quiet, resilient provision without complaint.',
    lifehackAm:
        'የዓለማት ፈጣሪ የሆነውን ጌታ በእንጨት ሥራ እያስተማሩ ያሳደጉት ጻድቁ ቅዱስ ዮሴፍ፣ የዕለት ተዕለት ድካምን በመቀደስ ለቅን ሥራና ለቤተሰብ ሲሳይ ታማኝ አርዓያ ናቸው።',
    invocationEn:
        'St. Joseph the Worker, intercede for all who seek employment and all who labor under heavy burdens. Bless my hands, protect my livelihood, and give dignity to my daily toil. Amen.',
    invocationAm:
        'ቅዱስ ዮሴፍ ሠራተኛው ሆይ፣ ሥራ ለሚፈልጉና በከባድ የሥራ ጫና ውስጥ ላሉት ጸልይላቸው። እጆቼን ባርክ፣ ኑሮዬን ጠብቅ፣ ለዕለት ድካሜም ክብርንና በረከትን ስጠው። አሜን።',
    recognitionStatusEn: 'Saint',
    recognitionStatusAm: 'ቅዱስ',
    recognitionNoteEn:
        'Patron of workers, craftsmen, and the universal Church.',
    recognitionNoteAm: 'የሠራተኞች፣ የዕደ-ጥበብ ባለሙያዎችና የዓለም አቀፍ ካቶሊካዊት ቤተክርስቲያን ጠባቂ::',
    feastDay: 'May 1',
  ),

  // ---------------------------------------------------------------------------
  // MONEY & BUSINESS
  // ---------------------------------------------------------------------------
  PatronSaint(
    id: 'ps_12',
    primaryCategoryId: PatronCategoryId.moneyBusiness,
    categoryIds: [
      PatronCategoryId.moneyBusiness,
      PatronCategoryId.familyRelationships,
    ],
    nameEn: 'St. Nicholas of Myra',
    nameAm: 'ቅዱስ ኒቆላዎስ ዘሚራ',
    primaryCategoryEn: 'Money & Business',
    primaryCategoryAm: 'ገንዘብና ንግድ',
    categoriesEn: ['Money & Business', 'Family & Relationships'],
    categoriesAm: ['ገንዘብና ንግድ', 'ቤተሰብና ግንኙነት'],
    situationTagsEn: [
      'finances',
      'bills',
      'debt',
      'generosity',
      'provision',
      'children',
      'parenting',
    ],
    situationTagsAm: ['ፋይናንስ', 'ክፍያ', 'ዕዳ', 'ልግስና', 'አቅርቦት', 'ልጆች', 'ወላጅነት'],
    lifehackEn:
        'Remembered for anonymously tossing gold bags through windows to rescue impoverished sisters from destitution. Inspires honest financial stewardship and sharing with those in hidden need.',
    lifehackAm:
        'ለተቸገሩ ቤተሰቦች በስውር ወርቅ በመወርወር ከውድቀት ያዳኗቸው ቅዱስ ኒቆላዎስ፣ በገንዘብ ችግርና በዕዳ ወቅት ለመፍትሔ እንዲሁም ያለንን በልግስና ለማካፈል ታላቅ ምሳሌ ናቸው።',
    invocationEn:
        'St. Nicholas, friend of the poor and protector of the young, help me meet my financial obligations with honesty, manage resources wisely, and open my heart to those in need. Amen.',
    invocationAm:
        'ቅዱስ ኒቆላዎስ ሆይ፣ የድሆች ወዳጅና የሕፃናት ጠባቂ፣ የፋይናንስ ግዴታዎቼን በቅንነት እንድወጣ፣ ሀብቴን በጥበብ እንዳስተዳድር፣ ለተቸገሩትም ልቤን እንድከፍት እርዳኝ። አሜን።',
    recognitionStatusEn: 'Saint',
    recognitionStatusAm: 'ቅዱስ',
    recognitionNoteEn:
        'Bishop of Myra, Council of Nicaea father, patron of children and merchants.',
    recognitionNoteAm: 'የኒቂያ ጉባኤ አባት፣ የሕፃናትና የነጋዴዎች ጠባቂ::',
    feastDay: 'December 6',
  ),

  PatronSaint(
    id: 'ps_13',
    primaryCategoryId: PatronCategoryId.moneyBusiness,
    categoryIds: [PatronCategoryId.moneyBusiness, PatronCategoryId.techWork],
    nameEn: 'St. Homobonus',
    nameAm: 'ቅዱስ ሆሞቦነስ',
    primaryCategoryEn: 'Money & Business',
    primaryCategoryAm: 'ገንዘብና ንግድ',
    categoriesEn: ['Money & Business', 'Tech & Work'],
    categoriesAm: ['ገንዘብና ንግድ', 'ቴክኖሎጂና ሥራ'],
    situationTagsEn: [
      'business',
      'trade',
      'workplace ethics',
      'honesty',
      'fair contracts',
    ],
    situationTagsAm: ['ንግድ', 'ግብይት', 'የሥራ ስነምግባር', 'ቅንነት', 'ፍትሐዊ ውል'],
    lifehackEn:
        'A married merchant who proved that one can operate a thriving business without deceit, usury, or exploitation, using his profits to feed orphans and clothe the naked.',
    lifehackAm:
        'ያለ ማጭበርበር፣ ያለ አራጣና ብዝበዛ የተሳካ ንግድ ማካሄድ እንደሚቻል በተግባር ያሳዩት ቅዱስ ሆሞቦነስ፣ ትርፋቸውን የተራቡትን ለመመገብና እርቃናቸውን የሆኑትን ለማልበስ አውለዋል።',
    invocationEn:
        'St. Homobonus, bless my trade and professional dealings. Keep me honest, protect me from greed, and grant that my enterprise may serve my household and the common good. Amen.',
    invocationAm:
        'ቅዱስ ሆሞቦነስ ሆይ፣ ንግዴንና የሥራ ግንኙነቴን ባርክ። በቅንነት እንድመላለስ አድርገኝ፣ ከስግብግብነት ጠብቀኝ፣ ሥራዬም ለቤተሰቤና ለማኅበረሰቡ በረከት እንዲሆን አድርግ። አሜን።',
    recognitionStatusEn: 'Saint',
    recognitionStatusAm: 'ቅዱስ',
    recognitionNoteEn:
        'Lay cloth merchant, canonized in 1199; patron of entrepreneurs and business leaders.',
    recognitionNoteAm: 'የነጋዴዎችና የሥራ ፈጣሪዎች ጠባቂ::',
    feastDay: 'November 13',
  ),

  // ---------------------------------------------------------------------------
  // FAMILY & RELATIONSHIPS (MARRIAGE STRUGGLES, LOSS OF LOVE, HEALING)
  // ---------------------------------------------------------------------------
  PatronSaint(
    id: 'ps_15',
    primaryCategoryId: PatronCategoryId.familyRelationships,
    categoryIds: [
      PatronCategoryId.familyRelationships,
      PatronCategoryId.peaceMentalHealth,
    ],
    nameEn: 'The Holy Family (Jesus, Mary & Joseph)',
    nameAm: 'ቅዱስ ቤተሰብ (ኢየሱስ፣ ማርያምና ዮሴፍ)',
    primaryCategoryEn: 'Family & Relationships',
    primaryCategoryAm: 'ቤተሰብና ግንኙነት',
    categoriesEn: ['Family & Relationships', 'Peace & Mental Health'],
    categoriesAm: ['ቤተሰብና ግንኙነት', 'ሰላምና የአእምሮ መረጋጋት'],
    situationTagsEn: [
      'family',
      'marriage',
      'home peace',
      'parenting',
      'refugees',
      'unity',
    ],
    situationTagsAm: ['ቤተሰብ', 'ጋብቻ', 'የቤት ሰላም', 'ልጅ ማሳደግ', 'ስደት', 'አንድነት'],
    lifehackEn:
        'Facing displacement, refugee flight into Egypt, poverty, and everyday hardships, Nazareth shows that family strength is forged through shared prayer and humble communication.',
    lifehackAm:
        'የስደት፣ የድህነትና የዕለት ፈተናዎችን በጸጋ ያሳለፈው የናዝሬቱ ቅዱስ ቤተሰብ፣ የቤተሰብ ጥንካሬ በጋራ ጸሎት፣ በትዕግሥትና በፍቅር መደማመጥ ውስጥ እንደሚገነባ ያሳያል።',
    invocationEn:
        'Holy Family of Nazareth, bless our households. Where there is division bring unity, where there is exhaustion bring rest, and guard all parents and children in love. Amen.',
    invocationAm:
        'የናዝሬቱ ቅዱስ ቤተሰብ ሆይ፣ ቤታችንን ባርኩ። መለያየት ባለበት አንድነትን፣ ድካም ባለበት እረፍትን አምጡ፤ ወላጆችንና ልጆችን ሁሉ በፍቅር ጠብቁ። አሜን።',
    recognitionStatusEn: 'Holy Family',
    recognitionStatusAm: 'ቅዱስ ቤተሰብ',
    recognitionNoteEn: 'Model and guardian of all Christian homes.',
    recognitionNoteAm: 'የክርስቲያን ቤተሰቦች ሁሉ ምሳሌና ጠባቂ::',
    feastDay: 'First Sunday after Christmas',
  ),

  PatronSaint(
    id: 'ps_16',
    primaryCategoryId: PatronCategoryId.familyRelationships,
    categoryIds: [
      PatronCategoryId.familyRelationships,
      PatronCategoryId.urgentNeeds,
    ],
    nameEn: 'St. Rita of Cascia',
    nameAm: 'ቅድስት ሪታ ዘካሻ',
    primaryCategoryEn: 'Family & Relationships',
    primaryCategoryAm: 'ቤተሰብና ግንኙነት',
    categoriesEn: ['Family & Relationships', 'Urgent Needs'],
    categoriesAm: ['ቤተሰብና ግንኙነት', 'አስቸኳይ ጉዳዮች'],
    situationTagsEn: [
      'difficult marriage',
      'divorce struggles',
      'forgiveness',
      'family feud',
      'loss of love',
      'heartbreak',
    ],
    situationTagsAm: [
      'ከባድ የትዳር ፈተና',
      'የፍቺ ስጋት',
      'ይቅርታ',
      'የቤተሰብ ጠብ',
      'የፍቅር መቀዝቀዝ',
      'የልብ ስብራት',
    ],
    lifehackEn:
        'Enduring an abusive marriage for eighteen years before winning her husband\'s conversion, then preventing her sons from violent vengeance. She is invoked by those navigating troubled marriages, divorce grief, and broken trust.',
    lifehackAm:
        'በከባድና አስቸጋሪ ትዳር ውስጥ ለ18 ዓመታት በጸሎትና በትዕግሥት ጸንታ የባሏን መለወጥ ያየች፣ ልጆቿም የደም በቀል ውስጥ እንዳይገቡ የታገለች ቅድስት ሪታ፣ በትዳር ፈተናና በፍቺ ኀዘን ውስጥ ላሉት የይቅርታና የተስፋ አርዓያ ናት።',
    invocationEn:
        'St. Rita, advocate in desperate domestic trials, bring healing to my relationship. Soften hardened hearts, remove bitterness, and grant me wisdom to know how to love and protect with dignity. Amen.',
    invocationAm:
        'ቅድስት ሪታ ሆይ፣ በከባድ የትዳርና የቤተሰብ ፈተና ውስጥ የምትማልጂ፣ ለግንኙነቴ ፈውስን አምጪ። የደነደነውን ልብ አርኪ፣ ቂም በቀልን አስወግጂ፣ በክብርና በጥበብ የመጓዝ ብርታትን ስጪኝ። አሜን።',
    recognitionStatusEn: 'Saint',
    recognitionStatusAm: 'ቅድስት',
    recognitionNoteEn:
        'Augustinian nun, patroness of impossible marriages and heartbreaks.',
    recognitionNoteAm: 'የአውግስቲናውያን ማኅበር አባል፤ የከበዱ ትዳሮችና የልብ ስብራት ጠባቂ::',
    feastDay: 'May 22',
  ),

  PatronSaint(
    id: 'ps_18',
    primaryCategoryId: PatronCategoryId.familyRelationships,
    categoryIds: [
      PatronCategoryId.familyRelationships,
      PatronCategoryId.peaceMentalHealth,
    ],
    nameEn: 'St. John the Evangelist',
    nameAm: 'ቅዱስ ዮሐንስ ወንጌላዊ',
    primaryCategoryEn: 'Family & Relationships',
    primaryCategoryAm: 'ቤተሰብና ግንኙነት',
    categoriesEn: ['Family & Relationships', 'Peace & Mental Health'],
    categoriesAm: ['ቤተሰብና ግንኙነት', 'ሰላምና የአእምሮ መረጋጋት'],
    situationTagsEn: [
      'friendship',
      'loneliness',
      'community',
      'brotherhood',
      'loyalty',
    ],
    situationTagsAm: ['ወዳጅነት', 'ብቸኝነት', 'ማኅበረሰብ', 'ወንድማማችነት', 'ታማኝነት'],
    lifehackEn:
        'The disciple who reclined on Jesus\' bosom at the Last Supper and stood loyal beneath the Cross. He reminds us that authentic spiritual friendship is grounded in Christ\'s sacrificial love.',
    lifehackAm:
        'በመጨረሻው እራት በጌታ ደረት ላይ ያረፈውና በመስቀሉ ሥር በታማኝነት የቆመው ተወዳጁ ደቀ መዝሙር ቅዱስ ዮሐንስ፣ እውነተኛ ወዳጅነትና የወንድማማችነት ፍቅር በክርስቶስ መስዋዕትነት ላይ እንደሚመሠረት ያሳያል።',
    invocationEn:
        'St. John, beloved apostle, comfort me in seasons of loneliness. Send faithful Christian companions into my life, and help me be a sincere, self-giving friend to those around me. Amen.',
    invocationAm:
        'ቅዱስ ዮሐንስ ወንጌላዊ ሆይ፣ በብቸኝነት ጊዜ አጽናናኝ። ታማኝና ክርስቲያናዊ ወዳጆችን በሕይወቴ አብዛልኝ፣ እኔም ለሌሎች ቅንና መስዋዕትነት ያለው እውነተኛ ወዳጅ እንድሆን እርዳኝ። አሜን።',
    recognitionStatusEn: 'Apostle & Evangelist',
    recognitionStatusAm: 'ሐዋርያና ወንጌላዊ',
    recognitionNoteEn:
        'Author of the Fourth Gospel, three epistles, and Revelation.',
    recognitionNoteAm: 'የአራተኛው ወንጌል፣ የሦስቱ መልእክታትና የራእይ ጸሐፊ::',
    feastDay: 'December 27',
  ),

  // ---------------------------------------------------------------------------
  // HEALTH & HEALING
  // ---------------------------------------------------------------------------
  PatronSaint(
    id: 'ps_19',
    primaryCategoryId: PatronCategoryId.healthHealing,
    categoryIds: [
      PatronCategoryId.healthHealing,
      PatronCategoryId.spiritualWarfare,
    ],
    nameEn: 'St. Padre Pio',
    nameAm: 'ቅዱስ ፓድሬ ፒዮ',
    primaryCategoryEn: 'Health & Healing',
    primaryCategoryAm: 'ጤናና ፈውስ',
    categoriesEn: ['Health & Healing', 'Spiritual Warfare & Discernment'],
    categoriesAm: ['ጤናና ፈውስ', 'መንፈሳዊ ተጋድሎና ማስተዋል'],
    situationTagsEn: [
      'healing',
      'illness',
      'recovery',
      'suffering',
      'confession',
      'worry',
    ],
    situationTagsAm: ['ፈውስ', 'ሕመም', 'ማገገም', 'መከራ', 'ንስሐ', 'ጭንቀት'],
    lifehackEn:
        'Founder of the "Home for the Relief of Suffering" hospital in San Giovanni Rotondo. His motto "Pray, hope, and don\'t worry" anchors those bearing bodily pain and spiritual burdens.',
    lifehackAm:
        'በሳን ጆቫኒ ሮቶንዶ ዘመናዊ የፈውስ ሆስፒታል የመሠረቱት ቅዱስ ፓድሬ ፒዮ "ጸልይ፣ ተስፋ አድርግ፣ አትጨነቅ" በሚለው የታወቀ መመሪያቸው አማካኝነት የሥጋን ሕመም ከክርስቶስ መስቀል ጋር በማያያዝ ብርታትን ይሰጣሉ።',
    invocationEn:
        'St. Padre Pio, intercede for my health and peace of heart. When illness drains my strength, help me unite my suffering to Jesus and trust in God\'s compassionate care. Amen.',
    invocationAm:
        'ቅዱስ ፓድሬ ፒዮ ሆይ፣ ለጤንነቴና ለልቤ ሰላም ጸልይልኝ። ሕመም አቅሜን ሲያደክመው፣ መከራዬን ከኢየሱስ መስቀል ጋር እንዳስተባብርና በምሕረቱ እንድታመን አግዘኝ። አሜን።',
    recognitionStatusEn: 'Saint',
    recognitionStatusAm: 'ቅዱስ',
    recognitionNoteEn: 'Capuchin priest and stigmatist.',
    recognitionNoteAm: 'የካፑቺን ካህንና የክርስቶስ ሕማማት ምልክት የተቀበሉ ቅዱስ::',
    feastDay: 'September 23',
  ),

  PatronSaint(
    id: 'ps_20',
    primaryCategoryId: PatronCategoryId.healthHealing,
    categoryIds: [PatronCategoryId.healthHealing, PatronCategoryId.urgentNeeds],
    nameEn: 'St. Peregrine Laziosi',
    nameAm: 'ቅዱስ ፔሬግሪን ላዚዮሲ',
    primaryCategoryEn: 'Health & Healing',
    primaryCategoryAm: 'ጤናና ፈውስ',
    categoriesEn: ['Health & Healing', 'Urgent Needs'],
    categoriesAm: ['ጤናና ፈውስ', 'አስቸኳይ ጉዳዮች'],
    situationTagsEn: [
      'cancer',
      'serious illness',
      'chemotherapy',
      'tumors',
      'chronic pain',
    ],
    situationTagsAm: ['ካንሰር', 'ከባድ ሕመም', 'ኬሞቴራፒ', 'ዕጢ', 'ሥር የሰደደ ሕመም'],
    lifehackEn:
        'Cured of advanced leg cancer on the eve of his scheduled amputation through an overnight vision of Christ on the cross touching his limb, making him the premier companion for cancer patients.',
    lifehackAm:
        'እግሩ በካንሰር ምክንያት ሊቆረጥ በቀጠሮ ዋዜማ ላይ ሳለ ክርስቶስ በመስቀል ላይ ተገልጦ እግሩን በመዳሰስ በተአምር የፈወሰው ቅዱስ ፔሬግሪን፣ በካንሰርና በረጅም ሕክምና ውስጥ ለሚያልፉ ወገኖች የብርታት ምልክት ነው።',
    invocationEn:
        'St. Peregrine, comforter of the sick, stand by me in this battle with illness. Strengthen my body, guide my doctors, grant patience to my caregivers, and fill my soul with hope. Amen.',
    invocationAm:
        'ቅዱስ ፔሬግሪን ሆይ፣ የሕሙማን አጽናኝ፣ በዚህ የሕመም ፈተናዬ ከእኔ ጋር ሁን። ሥጋዬን አበርታ፣ ሐኪሞቼን ምራ፣ ለቤተሰቤ ትዕግሥትን ለልቤም ተስፋን ስጥ። አሜን።',
    recognitionStatusEn: 'Saint',
    recognitionStatusAm: 'ቅዱስ',
    recognitionNoteEn:
        'Servite friar, universal patron of cancer and chronic illness sufferers.',
    recognitionNoteAm: 'የካንሰርና የከባድ ሥር-ሰደድ ሕመምተኞች ዓለም አቀፍ ጠባቂ::',
    feastDay: 'May 4',
  ),

  PatronSaint(
    id: 'ps_21',
    primaryCategoryId: PatronCategoryId.healthHealing,
    categoryIds: [
      PatronCategoryId.healthHealing,
      PatronCategoryId.travelSafety,
    ],
    nameEn: 'St. Sebastian',
    nameAm: 'ቅዱስ ሴባስቲያን',
    primaryCategoryEn: 'Health & Healing',
    primaryCategoryAm: 'ጤናና ፈውስ',
    categoriesEn: ['Health & Healing', 'Travel & Safety'],
    categoriesAm: ['ጤናና ፈውስ', 'ጉዞና ደኅንነት'],
    situationTagsEn: [
      'athletes',
      'physical injury',
      'surgery recovery',
      'plague',
      'courage',
    ],
    situationTagsAm: ['ስፖርተኞች', 'አካላዊ ጉዳት', 'የቀዶ-ሕክምና ማገገም', 'ወረርሽኝ', 'ድፍረት'],
    lifehackEn:
        'Surviving arrows by the care of St. Irene before his final martyrdom, soldiers and athletes admire his legendary endurance, physical recovery, and moral fortitude.',
    lifehackAm:
        'በፍላጻ ቢወጋም በቅድስት አይሪን እንክብካቤ አገግሞ በእምነቱ የጸናው ሰማዕቱ ቅዱስ ሴባስቲያን፣ ከአካላዊ ጉዳትና ከቀዶ-ሕክምና ለማገገም እንዲሁም ለስፖርተኞች ጽናት ይጠራል።',
    invocationEn:
        'St. Sebastian, brave soldier of Christ, strengthen my physical resilience and protect me from injury. Grant patience during rehabilitation and courage in all bodily trials. Amen.',
    invocationAm:
        'ቅዱስ ሴባስቲያን ሆይ፣ የክርስቶስ ደፋር ወታደር፣ አካላዊ ብርታቴን አጠንክርልኝ፣ ከጉዳትም ጠብቀኝ። በማገገም ጊዜ ትዕግሥትን፣ በማንኛውም የሥጋ ፈተና ውስጥም ጽናትን ስጠኝ። አሜን።',
    recognitionStatusEn: 'Saint & Martyr',
    recognitionStatusAm: 'ቅዱስና ሰማዕት',
    recognitionNoteEn:
        'Roman martyr and patron saint of athletes, soldiers, and archers.',
    recognitionNoteAm: 'የሮማ ሰማዕት፤ የስፖርተኞችና የወታደሮች ጠባቂ::',
    feastDay: 'January 20',
  ),

  // ---------------------------------------------------------------------------
  // SPIRITUAL WARFARE, DISCERNMENT, FAITH & ADDICTIONS
  // ---------------------------------------------------------------------------
  PatronSaint(
    id: 'ps_22',
    primaryCategoryId: PatronCategoryId.spiritualWarfare,
    categoryIds: [
      PatronCategoryId.spiritualWarfare,
      PatronCategoryId.travelSafety,
      PatronCategoryId.justicePeace,
    ],
    nameEn: 'St. Michael the Archangel',
    nameAm: 'ቅዱስ ሚካኤል ሊቀ መልአክ',
    primaryCategoryEn: 'Spiritual Warfare & Discernment',
    primaryCategoryAm: 'መንፈሳዊ ተጋድሎና ማስተዋል',
    categoriesEn: [
      'Spiritual Warfare & Discernment',
      'Travel & Safety',
      'Justice & Peace',
    ],
    categoriesAm: ['መንፈሳዊ ተጋድሎና ማስተዋል', 'ጉዞና ደኅንነት', 'ፍትሕና ሰላም'],
    situationTagsEn: [
      'protection',
      'spiritual attack',
      'evil',
      'temptation',
      'fear',
      'crime safety',
      'crime victims',
      'injustice',
      'courage',
    ],
    situationTagsAm: [
      'ጥበቃ',
      'መንፈሳዊ ውጊያ',
      'ክፋት',
      'ፈተና',
      'ፍርሃት',
      'የወንጀል ደኅንነት',
      'የወንጀል ሰለባዎች',
      'ግፍ',
      'ድፍረት',
    ],
    lifehackEn:
        'Whose name is the battle cry "Who is like God?" Invoked at the close of Mass and in moments of grave temptation, fear, and exposure to crime or oppression.',
    lifehackAm:
        '"እንደ እግዚአብሔር ያለ ማን ነው?" በሚለው ታላቅ ስሙ የሚታወቀው ቅዱስ ሚካኤል፣ ከሰይጣን ወጥመድ፣ ከክፉ ፈተናዎችና ከወንጀል ስጋት ለመጠበቅ የጸና ጋሻ ነው።',
    invocationEn:
        'St. Michael the Archangel, defend us in battle. Be our defense against the wickedness and snares of the devil. May God rebuke him, we humbly pray, and do thou, O Prince of the heavenly hosts, thrust into hell Satan and all evil spirits. Amen.',
    invocationAm:
        'ቅዱስ ሚካኤል ሊቀ መልአክ ሆይ፣ በሰልፍ ጊዜ ጠብቀን። ከዲያብሎስ ክፋትና ወጥመድ መከለያ ሁነን፤ እግዚአብሔር ይገስጸው ዘንድ በትህትና እንለምናለን። አንተም የሰማይ ሠራዊት አለቃ ሆይ፣ ሰይጣንንና ክፉ መናፍስትን በእግዚአብሔር ኃይል ወደ ሲኦል ጣላቸው። አሜን።',
    recognitionStatusEn: 'Archangel',
    recognitionStatusAm: 'ሊቀ መልአክ',
    recognitionNoteEn:
        'Prince of the Heavenly Host and defender of the Church.',
    recognitionNoteAm: 'የሰማይ ሠራዊት አለቃና የቤተክርስቲያን ጠባቂ::',
    feastDay: 'September 29',
  ),

  PatronSaint(
    id: 'ps_23',
    primaryCategoryId: PatronCategoryId.spiritualWarfare,
    categoryIds: [
      PatronCategoryId.spiritualWarfare,
      PatronCategoryId.studyExams,
    ],
    nameEn: 'St. Ignatius of Loyola',
    nameAm: 'ቅዱስ ኢግናቲየስ ዘሎዮላ',
    primaryCategoryEn: 'Spiritual Warfare & Discernment',
    primaryCategoryAm: 'መንፈሳዊ ተጋድሎና ማስተዋል',
    categoriesEn: ['Spiritual Warfare & Discernment', 'Study & Exams'],
    categoriesAm: ['መንፈሳዊ ተጋድሎና ማስተዋል', 'ጥናትና ፈተና'],
    situationTagsEn: [
      'discernment',
      'decisions',
      'vocation',
      'clarity',
      'consolation',
      'desolation',
    ],
    situationTagsAm: ['ማስተዋል', 'ውሳኔ', 'ጥሪ', 'ግልጽነት', 'መጽናናት', 'መንፈሳዊ ድቀት'],
    lifehackEn:
        'Founder of the Jesuits and author of the Spiritual Exercises. Formulated the rules for discernment of spirits, teaching how to recognize God\'s gentle peace versus the restless deception of the enemy.',
    lifehackAm:
        'የኢየሱሳውያን ማኅበር መሥራችና የ"መንፈሳዊ ልምምዶች" ጸሐፊ። በሕይወት ውሳኔዎች ጊዜ የእግዚአብሔርን ሰላም ከጠላት የሐሰት ደስታ እንዴት መለየት እንደምንችል ተግባራዊ የማስተዋል ሕጎችን አስተምረዋል።',
    invocationEn:
        'St. Ignatius, teach me to seek and find God in all things. Guide my discernment, quiet false anxieties, and grant me the generous courage to choose what brings greater glory to God. Amen.',
    invocationAm:
        'ቅዱስ ኢግናቲየስ ሆይ፣ በሁሉ ነገር ውስጥ እግዚአብሔርን መፈለግና ማግኘት አስተምረኝ። ውሳኔዬን ምራ፣ ከንቱ ጭንቀትን አረጋግ፣ ለእግዚአብሔር ታላቅ ክብር የሚበጀውን እንድመርጥም ድፍረትን ስጠኝ። አሜን።',
    recognitionStatusEn: 'Saint',
    recognitionStatusAm: 'ቅዱስ',
    recognitionNoteEn:
        'Founder of the Society of Jesus (Jesuits) and master of spiritual retreats.',
    recognitionNoteAm: 'የኢየሱሳውያን ማኅበር መሥራችና የመንፈሳዊ ሱባኤዎች መምህር::',
    feastDay: 'July 31',
  ),

  PatronSaint(
    id: 'ps_24',
    primaryCategoryId: PatronCategoryId.spiritualWarfare,
    categoryIds: [
      PatronCategoryId.spiritualWarfare,
      PatronCategoryId.peaceMentalHealth,
    ],
    nameEn: 'St. Augustine of Hippo',
    nameAm: 'ቅዱስ አውግስቲኖስ ዘሂፖ',
    primaryCategoryEn: 'Spiritual Warfare & Discernment',
    primaryCategoryAm: 'መንፈሳዊ ተጋድሎና ማስተዋል',
    categoriesEn: ['Spiritual Warfare & Discernment', 'Peace & Mental Health'],
    categoriesAm: ['መንፈሳዊ ተጋድሎና ማስተዋል', 'ሰላምና የአእምሮ መረጋጋት'],
    situationTagsEn: [
      'conversion',
      'bad habits',
      'addictions',
      'sexual purity',
      'doubt',
      'starting over',
    ],
    situationTagsAm: ['መመለስ', 'መጥፎ ልማድ', 'ሱሶች', 'ንጽሕና', 'ጥርጣሬ', 'አዲስ ጅማሬ'],
    lifehackEn:
        'Having battled lust, ambition, and heresy for decades before his baptism, Augustine wrote, "You have made us for Yourself, O Lord, and our hearts are restless until they rest in You." The patron of those breaking addictions and turning over a new leaf.',
    lifehackAm:
        'ለረጅም ዓመታት በስሜት፣ በጥርጣሬና በሱስ ውስጥ ቢዋዥቅም በእናቱ በቅድስት ሞኒካ ጸሎትና በእግዚአብሔር ጸጋ የተመለሰው አውግስቲኖስ "አቤቱ ለእራስህ ፈጥረኸናልና ልባችን በአንተ እስካላረፈ ድረስ ዕረፍት የለውም" በማለት ከመጥፎ ልማድ ለሚላቀቁ ሰዎች ታላቅ ተስፋ ነው።',
    invocationEn:
        'St. Augustine, pray for my conversion and healing from enslaving habits. Break the chains of past mistakes, give me purity of heart, and lead my restless soul to peace in Christ. Amen.',
    invocationAm:
        'ቅዱስ አውግስቲኖስ ሆይ፣ ከሚገዙኝ ልማዶች እንድላቀቅና ወደ እግዚአብሔር እንድመለስ ጸልይልኝ። የኃጢአትን ሰንሰለት ሰባብር፣ የልብ ንጽሕናን ስጠኝ፣ የደከመች ነፍሴንም በክርስቶስ ሰላም እንድታርፍ ምራት። አሜን።',
    recognitionStatusEn: 'Saint',
    recognitionStatusAm: 'ቅዱስ',
    recognitionNoteEn: 'Doctor of the Church and author of the Confessions.',
    recognitionNoteAm: 'የቤተክርስቲያን መምህርና የንስሐ ታሪክ (ኮንፌሽንስ) ጸሐፊ::',
    feastDay: 'August 28',
  ),

  PatronSaint(
    id: 'ps_25',
    primaryCategoryId: PatronCategoryId.spiritualWarfare,
    categoryIds: [
      PatronCategoryId.spiritualWarfare,
      PatronCategoryId.peaceMentalHealth,
    ],
    nameEn: 'St. John of the Cross',
    nameAm: 'ቅዱስ ዮሐንስ ዘመስቀል',
    primaryCategoryEn: 'Spiritual Warfare & Discernment',
    primaryCategoryAm: 'መንፈሳዊ ተጋድሎና ማስተዋል',
    categoriesEn: ['Spiritual Warfare & Discernment', 'Peace & Mental Health'],
    categoriesAm: ['መንፈሳዊ ተጋድሎና ማስተዋል', 'ሰላምና የአእምሮ መረጋጋት'],
    situationTagsEn: [
      'dark night of the soul',
      'loss of faith',
      'spiritual dryness',
      'frustration with Church',
      'loss of faith in the Church',
      'perseverance',
    ],
    situationTagsAm: [
      'የነፍስ ጨለማ ሌሊት',
      'እምነት ማጣት',
      'መንፈሳዊ ድርቀት',
      'በቤተክርስቲያን መከፋት',
      'በቤተክርስቲያን ላይ እምነት ማጣት',
      'ጽናት',
    ],
    lifehackEn:
        'Imprisoned in a tiny dark cell by his own religious brethren, he penned sublime mystical poetry on the "Dark Night." He teaches that when emotional consolations disappear, God is purifying our faith to love Him for who He is, not for the gifts He gives.',
    lifehackAm:
        'በገዛ ወንድሞቹ ሳይቀር በጨለማ ክፍል ውስጥ ታስሮ በነበረበት ጊዜ "የነፍስ የጨለማ ሌሊት" የሚለውን ጥልቅ መንፈሳዊ ትምህርት የጻፈው ቅዱስ ዮሐንስ ዘመስቀል፣ መንፈሳዊ መጽናናት በሚጠፋበት ጊዜ እግዚአብሔር እምነታችንን ወደ ጥልቅ ፍቅር እያሳደገው መሆኑን ያስተምራል።',
    invocationEn:
        'St. John of the Cross, when faith feels dry and God seems silent, help me not to walk away. Anchor my soul in patient perseverance, and turn my darkness into pure light. Amen.',
    invocationAm:
        'ቅዱስ ዮሐንስ ዘመስቀል ሆይ፣ እምነቴ ሲደርቅና እግዚአብሔር ሩቅ በሚመስልበት ጊዜ እንዳልሸሽ እርዳኝ። ነፍሴን በትዕግሥት ጽናት አጽና፣ ጨለማዬንም ወደ እውነተኛ የእግዚአብሔር ብርሃን ለውጠው። አሜን።',
    recognitionStatusEn: 'Saint',
    recognitionStatusAm: 'ቅዱስ',
    recognitionNoteEn: 'Doctor of the Church and Carmelite reformer.',
    recognitionNoteAm: 'የቤተክርስቲያን መምህር (ዶክተር) እና የቀርሜሎሳውያን ማኅበር አዳሽ::',
    feastDay: 'December 14',
  ),

  // ---------------------------------------------------------------------------
  // HEAVY STRUGGLES: ABORTION GRIEF, WAR, DISPLACEMENT & PEACE
  // ---------------------------------------------------------------------------
  PatronSaint(
    id: 'ps_margaret',
    primaryCategoryId: PatronCategoryId.griefGuilt,
    categoryIds: [
      PatronCategoryId.griefGuilt,
      PatronCategoryId.peaceMentalHealth,
    ],
    nameEn: 'St. Margaret of Cortona',
    nameAm: 'ቅድስት ማርጋሬት ዘኮርቶና',
    primaryCategoryEn: 'Healing from Grief & Guilt',
    primaryCategoryAm: 'ከኀዘንና ከጸጸት ፈውስ',
    categoriesEn: ['Healing from Grief & Guilt', 'Peace & Mental Health'],
    categoriesAm: ['ከኀዘንና ከጸጸት ፈውስ', 'ሰላምና የአእምሮ መረጋጋት'],
    situationTagsEn: [
      'abortion grief',
      'post-abortion healing',
      'regret',
      'guilt',
      'unplanned pregnancy',
      'single mothers',
      'mercy',
    ],
    situationTagsAm: [
      'ውርጃ የፈጠረው ኀዘን',
      'ከውርጃ በኋላ መዳን',
      'ጸጸት',
      'የጥፋተኝነት ስሜት',
      'ያልታሰበ እርግዝና',
      'ብቸኛ እናቶች',
      'ምሕረት',
    ],
    lifehackEn:
        'Having known traumatic heartbreak, unwed motherhood, and deep sorrow, she found complete renewal in Franciscan penance and became a vessel of Christ\'s healing mercy for women wounded by guilt, loss, and societal shame.',
    lifehackAm:
        'በወጣትነቷ ያሳለፈችው የስሜት ስብራት፣ ብቸኛ እናትነትና ከባድ ኀዘን በእግዚአብሔር ማለቂያ በሌለው ምሕረት ተለውጦ ለተሰበሩና በጥፋተኝነት ስሜት፣ በውርጃ ኀዘንና በጸጸት ለሚሰቃዩ ሴቶች የእግዚአብሔር ርኅራኄ መሸሸጊያ ሆናለች።',
    invocationEn:
        'St. Margaret of Cortona, pray for all who carry the silent ache of abortion, loss, and past guilt. Wrap our broken hearts in Christ\'s tender forgiveness, banish condemnation, and restore our peace. Amen.',
    invocationAm:
        'ቅድስት ማርጋሬት ዘኮርቶና ሆይ፣ በውርጃ፣ በኀዘንና ባለፈው ጥፋት ጸጸት ውስጥ ላሉት ሁሉ ጸልዪ። የተሰበረውን ልባችንን በክርስቶስ ይቅርታ ፍቅር አጽናኝ፣ የጥፋተኝነትን ፍርሃት አስወግጂ፣ ሰላማችንንም መልሺልን። አሜን።',
    recognitionStatusEn: 'Saint',
    recognitionStatusAm: 'ቅድስት',
    recognitionNoteEn:
        'Franciscan tertiary, patroness of the falsely accused, single mothers, and penitent souls.',
    recognitionNoteAm: 'የፍራንቸስካውያን ማኅበር አባል፤ የብቸኛ እናቶችና የንስሐ ነፍሳት ጠባቂ::',
    feastDay: 'February 22',
  ),

  PatronSaint(
    id: 'ps_francis',
    primaryCategoryId: PatronCategoryId.justicePeace,
    categoryIds: [
      PatronCategoryId.justicePeace,
      PatronCategoryId.universalIntercession,
    ],
    nameEn: 'St. Francis of Assisi',
    nameAm: 'ቅዱስ ፍራንቸስኮስ ዘአሲዚ',
    primaryCategoryEn: 'Justice & Peace',
    primaryCategoryAm: 'ፍትሕና ሰላም',
    categoriesEn: ['Justice & Peace', 'Universal Intercession'],
    categoriesAm: ['ፍትሕና ሰላም', 'አጠቃላይ ምልጃ'],
    situationTagsEn: [
      'war',
      'violence',
      'displacement',
      'peace',
      'reconciliation',
      'poverty',
      'refugees',
    ],
    situationTagsAm: ['ጦርነት', 'ጥቃት', 'መፈናቀል', 'ሰላም', 'እርቅ', 'ድህነት', 'ስደተኞች'],
    lifehackEn:
        'Crossing the frontline unarmed during the Fifth Crusade to speak peace with Sultan al-Kamil, Francis shows that true peace begins by disarming our own hearts and becoming instruments of reconciliation amid armed conflict and displacement.',
    lifehackAm:
        'በጦርነት ወቅት መሳሪያ ሳይይዝ የሰላም ንግግር ለማድረግ ግንባር አቋርጦ እንደሄደው ቅዱስ ፍራንቸስኮስ፣ እውነተኛ ሰላም ከልባችን የቂም ትጥቅ መፍታት እንደሚጀምር ያስተምራል። በጦርነትና በመፈናቀል ለሚሰቃዩ ወገኖች የሰላም ምልክት ነው።',
    invocationEn:
        'Lord, make me an instrument of your peace. St. Francis of Assisi, pray for nations torn by war, for displaced families and refugees, and silence the weapons of violence with the power of Christ\'s love. Amen.',
    invocationAm:
        'አቤቱ የሰላምህ መሣሪያ አድርገኝ። ቅዱስ ፍራንቸስኮስ ሆይ፣ በጦርነት ለሚሰቃዩ ሕዝቦች፣ ለተፈናቀሉ ቤተሰቦችና ስደተኞች ጸልይላቸው፤ የጥቃትና የጦርነት መሣሪያዎችን በክርስቶስ ፍቅር ዝም አሰኛቸው። አሜን።',
    recognitionStatusEn: 'Saint',
    recognitionStatusAm: 'ቅዱስ',
    recognitionNoteEn:
        'Founder of the Franciscan Order; patron of peace, ecology, and Italy.',
    recognitionNoteAm: 'የፍራንቸስካውያን ማኅበር መሥራች፤ የሰላምና የተፈጥሮ ጠባቂ::',
    feastDay: 'October 4',
    fullPrayerEn:
        'Lord, make me an instrument of your peace: where there is hatred, let me sow love; where there is injury, pardon; where there is doubt, faith; where there is despair, hope; where there is darkness, light; where there is sadness, joy. O divine Master, grant that I may not so much seek to be consoled as to console, to be understood as to understand, to be loved as to love. For it is in giving that we receive, it is in pardoning that we are pardoned, and it is in dying that we are born to eternal life. Amen.',
    fullPrayerAm:
        'አቤቱ የሰላምህ መሣሪያ አድርገኝ፤ ጥላቻ ባለበት፣ ፍቅርን እንድዘራ፤ በደል ባለበት፣ ይቅርታን፤ መጠራጠር ባለበት፣ እምነትን፤ ተስፋ መቁረጥ ባለበት፣ ተስፋን፤ ጨለማ ባለበት፣ ብርሃንን፤ ሐዘን ባለበት፣ ደስታን እንዳመጣ እርዳኝ። መለኮታዊ ጌታዬ ሆይ፣ ከመጽናናት ይልቅ ለማጽናናት፤ ከመወደድ ይልቅ ለመውደድ፤ ከመረዳት ይልቅ ለማስተዋል እንድተጋ አድርገኝ። በመስጠት እንቀበላለንና፤ ይቅር በማለት ይቅር እንባላለንና፤ በመሞትም ለዘላለም ሕይወት እንነሣለንና። አሜን።',
  ),

  // ---------------------------------------------------------------------------
  // ETHIOPIAN CATHOLIC & CHRISTIAN WITNESS (FOCUSED & AUTHENTIC)
  // ---------------------------------------------------------------------------
  PatronSaint(
    id: 'ps_ghebre_michael',
    primaryCategoryId: PatronCategoryId.ethiopianWitness,
    categoryIds: [
      PatronCategoryId.ethiopianWitness,
      PatronCategoryId.spiritualWarfare,
      PatronCategoryId.studyExams,
    ],
    nameEn: 'Blessed Ghebre Michael',
    nameAm: 'ብፁዕ ገብረ ሚካኤል',
    primaryCategoryEn: 'Ethiopian Catholic & Christian Witness',
    primaryCategoryAm: 'የኢትዮጵያ ካቶሊካዊና ክርስቲያናዊ ምስክርነት',
    categoriesEn: [
      'Ethiopian Catholic & Christian Witness',
      'Spiritual Warfare & Discernment',
      'Study & Exams',
    ],
    categoriesAm: [
      'የኢትዮጵያ ካቶሊካዊና ክርስቲያናዊ ምስክርነት',
      'መንፈሳዊ ተጋድሎና ማስተዋል',
      'ጥናትና ፈተና',
    ],
    situationTagsEn: [
      'perseverance in faith',
      'unity',
      'ecumenism',
      'imprisonment',
      'enduring persecution',
      'theological study',
      'faithfulness to truth',
      'intercessory prayer',
      'witness of faith',
    ],
    situationTagsAm: [
      'በእምነት መጽናት',
      'አንድነት',
      'ታማኝነት',
      'እስራት',
      'ስደትን መታገስ',
      'የነገረ መለኮት ጥናት',
      'ለእውነት መቆም',
      'የምልጃ ጸሎት',
      'የእምነት ምስክርነት',
    ],
    lifehackEn:
        'A distinguished Ethiopian scholar and monk who sought spiritual truth with rigorous integrity, led to full communion with the Catholic Church alongside St. Justin de Jacobis. Chained and marched for months under intense interrogation, he refused to renounce his faith, declaring: "I will not change my faith, which is the faith of Christ." His steadfast witness anchors Ethiopian Catholics facing intellectual doubts, persecution, and social pressure.',
    lifehackAm:
        'በጥልቅ እውቀታቸውና በመንፈሳዊ ተጋድሏቸው የታወቁት ታላቁ ኢትዮጵያዊ ምሁርና መነኩሴ ብፁዕ ገብረ ሚካኤል፣ ከቅዱስ ያዕቆብ ደያኮቢስ ጋር በመሆን እውነተኛውን የቤተክርስቲያን አንድነት ተቀበሉ። ለወራት በከባድ ሰንሰለት ታስረውና እየተገረፉ በበረሃ ሲጓዙ "የክርስቶስ የሆነችውን እምነቴን ፈጽሞ አልለውጥም" በማለት ለእውነት ደማቸውን አፍስሰዋል። በእምነት ለመጽናት፣ በጫና ውስጥ ላለመፍራትና ለኢትዮጵያ ቤተክርስቲያን አንድነት ታላቅ አርዓያ ናቸው።',
    invocationEn:
        'Blessed Ghebre Michael, glorious martyr of Ethiopia, pray for our Church and our nation. When trials shake our courage and social pressures urge compromise, grant us your unyielding fidelity to Christ and to the fullness of the Catholic faith. Amen.',
    invocationAm:
        'የኢትዮጵያ ክብርና ብርሃን የሆንክ ብፁዕ ገብረ ሚካኤል ሆይ፣ ስለ ቤተክርስቲያናችንና ስለ አገራችን ጸልይልን። ፈተና ድፍረታችንን ሲፈታተነውና ዓለማዊ ጫናዎች እምነታችንን እንድንጥል ሲገፋፉን፣ አንተ ለክርስቶስና ለእውነተኛዋ ቤተክርስቲያን ያሳየኸውን ጽናት ለእኛም አሰጠን። አሜን።',
    recognitionStatusEn: 'Blessed & Martyr',
    recognitionStatusAm: 'ብፁዕ ሰማዕት',
    recognitionNoteEn:
        'Beatified by Pope Pius XI in 1926 as a martyr of the Catholic faith in Ethiopia; Feast celebrated on August 30.',
    recognitionNoteAm:
        'በ1926 ዓ.ም. በርእሰ ሊቃነ ጳጳሳት ፒዮስ 11ኛ በኢትዮጵያ የካቶሊክ እምነት ሰማዕት ተብለው በብፅዕና የታወጁ፤ በዓላቸው ነሐሴ 24 (August 30) ይከበራል::',
    feastDay: 'August 30 (ነሐሴ 24)',
  ),

  PatronSaint(
    id: 'ps_27',
    primaryCategoryId: PatronCategoryId.ethiopianWitness,
    categoryIds: [
      PatronCategoryId.ethiopianWitness,
      PatronCategoryId.travelSafety,
      PatronCategoryId.spiritualWarfare,
    ],
    nameEn: 'St. George',
    nameAm: 'ቅዱስ ጊዮርጊስ',
    primaryCategoryEn: 'Ethiopian Catholic & Christian Witness',
    primaryCategoryAm: 'የኢትዮጵያ ካቶሊካዊና ክርስቲያናዊ ምስክርነት',
    categoriesEn: [
      'Ethiopian Catholic & Christian Witness',
      'Travel & Safety',
      'Spiritual Warfare & Discernment',
    ],
    categoriesAm: [
      'የኢትዮጵያ ካቶሊካዊና ክርስቲያናዊ ምስክርነት',
      'ጉዞና ደኅንነት',
      'መንፈሳዊ ተጋድሎና ማስተዋል',
    ],
    situationTagsEn: [
      'courage',
      'standing firm',
      'protection',
      'safety',
      'fearlessness',
      'overcoming injustice',
    ],
    situationTagsAm: ['ድፍረት', 'መጽናት', 'ጥበቃ', 'ደኅንነት', 'ፍርሃት ማጣት', 'ግፍን ማሸነፍ'],
    lifehackEn:
        'Venerated deeply across Ethiopia as the Megalo-martyr (ታላቁ ሰማዕት), George laid down his Roman military armor rather than obey the imperial edict to sacrifice to idols, teaching us that fidelity to Christ supersedes all worldly commands.',
    lifehackAm:
        'በኢትዮጵያ በሰፊው የሚከበረው ታላቁ ሰማዕት ቅዱስ ጊዮርጊስ፣ ለጣዖት እንዲሰግድ የተሰጠውን የንጉሥ ትዕዛዝ ባለመቀበል ክብሩንና ሥጋውን ለሰማዕትነት ሰጥቷል። ከምድራዊ ጫናና ከግፍ ይልቅ ለእግዚአብሔር ታማኝ ሆኖ የመቆም ታላቅ ምሳሌ ነው።',
    invocationEn:
        'St. George, victorious martyr of Christ, clothe me in spiritual armor. Remove cowardly fear from my heart and grant me boldness to defend the truth and protect the defenseless. Amen.',
    invocationAm:
        'የክርስቶስ ታላቅ ሰማዕት ቅዱስ ጊዮርጊስ ሆይ፣ የመንፈስ ቅዱስን የጦር ትጥቅ አልብሰኝ። ፈሪነትን ከልቤ አስወግድ፣ ለእውነት እንድቆምና አቅመ-ደካሞችን እንድከላከል ድፍረትን ስጠኝ። አሜን።',
    recognitionStatusEn: 'Saint & Great Martyr',
    recognitionStatusAm: 'ቅዱስ ታላቅ ሰማዕት',
    recognitionNoteEn:
        'Great martyr venerated throughout Eastern and Western Christendom.',
    recognitionNoteAm: 'በምሥራቅና በምዕራብ ቤተክርስቲያን ሁሉ በታላቅ ክብር የሚታወቅ ሰማዕት::',
    feastDay: 'April 23 (ሚያዝያ 23)',
  ),

  // ---------------------------------------------------------------------------
  // UNIVERSAL INTERCESSION
  // ---------------------------------------------------------------------------
  PatronSaint(
    id: 'ps_30',
    primaryCategoryId: PatronCategoryId.universalIntercession,
    categoryIds: [
      PatronCategoryId.universalIntercession,
      PatronCategoryId.familyRelationships,
      PatronCategoryId.peaceMentalHealth,
    ],
    nameEn: 'Mary, Mother of God',
    nameAm: 'ቅድስት ድንግል ማርያም የእግዚአብሔር እናት',
    primaryCategoryEn: 'Universal Intercession',
    primaryCategoryAm: 'አጠቃላይ ምልጃ',
    categoriesEn: [
      'Universal Intercession',
      'Family & Relationships',
      'Peace & Mental Health',
    ],
    categoriesAm: ['አጠቃላይ ምልጃ', 'ቤተሰብና ግንኙነት', 'ሰላምና የአእምሮ መረጋጋት'],
    situationTagsEn: [
      'every intention',
      'daily prayer',
      'surrender',
      'gratitude',
      'motherly care',
      'heartbreak',
      'hope',
    ],
    situationTagsAm: [
      'ማንኛውም ፍላጎት',
      'የዕለት ጸሎት',
      'ራስን ማስረከብ',
      'ምስጋና',
      'የእናትነት እንክብካቤ',
      'የልብ ስብራት',
      'ተስፋ',
    ],
    lifehackEn:
        'At Cana, she told the servants, "Do whatever He tells you." In all human trials, joys, and uncertainties, our Lady does not keep us focused on herself, but gently takes our hand and guides us straight to the Heart of her divine Son.',
    lifehackAm:
        'በቃና ዘገሊላ "የሚላችሁን ሁሉ አድርጉ" እንዳለችው እናታችን ቅድስት ድንግል ማርያም፣ በማንኛውም የሕይወት ደስታ፣ ፈተናና ጭንቀት ውስጥ እጆቻችንን ይዛ በቀጥታ ወደ ልጇ ወደ ኢየሱስ ክርስቶስ ልብ ትመራናለች።',
    invocationEn:
        'Mary, Mother of God and our Mother, under your mantle we seek refuge. Take every intention of our heart, present it to your Son, and obtain for us the grace of loving surrender. Amen.',
    invocationAm:
        'የእግዚአብሔር እናት እመቤታችን ቅድስት ድንግል ማርያም ሆይ፣ በምልጃሽ ጥላ ሥር ተማጽነናል። የልባችንን ፍላጎት ሁሉ ተቀብለሽ ለልጅሽ አቅርቢልን፣ ራሳችንንም በታማኝነት ለእርሱ ፈቃድ እንድናስረክብ ጸጋውን አሰጪን። አሜን።',
    recognitionStatusEn: 'Mother of God',
    recognitionStatusAm: 'የእግዚአብሔር እናት',
    recognitionNoteEn: 'Theotokos, Queen of Heaven, Mother of the Church.',
    recognitionNoteAm: 'ወላዲተ አምላክ፣ የሰማይ ንግሥት፣ የቤተክርስቲያን እናት::',
    feastDay: 'January 1 & August 15',
  ),

  PatronSaint(
    id: 'ps_bosco',
    primaryCategoryId: PatronCategoryId.youthDiscernment,
    categoryIds: [
      PatronCategoryId.youthDiscernment,
      PatronCategoryId.peaceMentalHealth,
      PatronCategoryId.studyExams,
    ],
    nameEn: 'St. John Bosco',
    nameAm: 'ቅዱስ ዮሐንስ ቦስኮ',
    primaryCategoryEn: 'Youth & Discernment',
    primaryCategoryAm: 'ወጣቶችና ማስተዋል',
    categoriesEn: [
      'Youth & Discernment',
      'Peace & Mental Health',
      'Study & Exams',
    ],
    categoriesAm: ['ወጣቶችና ማስተዋል', 'ሰላምና የአእምሮ መረጋጋት', 'ጥናትና ፈተና'],
    situationTagsEn: [
      'youth',
      'youth anxiety',
      'youth depression',
      'loneliness',
      'teenagers',
      'friendship',
      'education',
      'joy',
    ],
    situationTagsAm: [
      'ወጣቶች',
      'የወጣቶች ጭንቀት',
      'የወጣቶች ድባቴ',
      'ብቸኝነት',
      'ታዳጊዎች',
      'ወዳጅነት',
      'ትምህርት',
      'ደስታ',
    ],
    lifehackEn:
        'Known as the father of youth, Don Bosco built schools and workshops where lonely, anxious boys found belonging, practical skills, and joyful spirituality. His approach relied on reason, religion, and loving kindness rather than punishment.',
    lifehackAm:
        'የወጣቶች አባት በመባል የሚታወቁት ቅዱስ ዮሐንስ ቦስኮ፣ ብቸኞችና በጭንቀት ውስጥ ያሉ ወጣቶች የሚማሩበትና እደ-ጥበብ የሚያገኙበት ቤቶችን አቋቋሙ። ዘዴያቸውም በቅጣት ሳይሆን በምክንያት፣ በሃይማኖትና በፍቅር ገርነት የተመሠረተ ነበር።',
    invocationEn:
        'St. John Bosco, draw near to every anxious, lonely, or discouraged young person. Give them a safe community, patient mentors, and the joy of being loved by God. Amen.',
    invocationAm:
        'የወጣቶች ወዳጅ ቅዱስ ዮሐንስ ቦስኮ ሆይ፣ በጭንቀት፣ በብቸኝነትና በተስፋ መቁረጥ ውስጥ ያለውን ወጣት ሁሉ ቅረብ። ደኅንነቱ የተጠበቀ ማኅበረሰብ፣ ታጋሽ መካሪዎችና ከእግዚአብሔር ፍቅር የሚመጣውን ደስታ ስጣቸው። አሜን።',
    recognitionStatusEn: 'Saint',
    recognitionStatusAm: 'ቅዱስ',
    recognitionNoteEn:
        'Founder of the Salesians; patron of youth, teachers, and apprentices.',
    recognitionNoteAm: 'የሳሌዚያኖች ማኅበር መሥራች፤ የወጣቶች፣ የመምህራንና የአፕሬንቲሶች ጠባቂ::',
    feastDay: 'January 31',
  ),

  PatronSaint(
    id: 'ps_paschal',
    primaryCategoryId: PatronCategoryId.spiritualWarfare,
    categoryIds: [
      PatronCategoryId.spiritualWarfare,
      PatronCategoryId.universalIntercession,
      PatronCategoryId.peaceMentalHealth,
    ],
    nameEn: 'St. Paschal Baylon',
    nameAm: 'ቅዱስ ፓስካል ባይሎን',
    primaryCategoryEn: 'Spiritual Warfare & Discernment',
    primaryCategoryAm: 'መንፈሳዊ ተጋድሎና ማስተዋል',
    categoriesEn: [
      'Spiritual Warfare & Discernment',
      'Universal Intercession',
      'Peace & Mental Health',
    ],
    categoriesAm: ['መንፈሳዊ ተጋድሎና ማስተዋል', 'አጠቃላይ ምልጃ', 'ሰላምና የአእምሮ መረጋጋት'],
    situationTagsEn: [
      'loss of faith in the Eucharist',
      'Eucharistic devotion',
      'doubt',
      'Real Presence',
      'adoration',
      'spiritual dryness',
      'humility',
    ],
    situationTagsAm: [
      'የቁርባን እምነት ማጣት',
      'የቁርባን ፍቅር',
      'ጥርጣሬ',
      'የእውነተኛ መገኘት እምነት',
      'አምልኮተ ቁርባን',
      'መንፈሳዊ ድርቀት',
      'ትህትና',
    ],
    lifehackEn:
        'An unlettered Franciscan lay brother who spent long hours in adoration and defended the Real Presence with clarity. He is invoked when the Eucharist feels ordinary, doubtful, or distant, helping believers rediscover wonder at Christ truly present in the Host.',
    lifehackAm:
        'ምንም ሰፊ የመጻሕፍት ትምህርት ባይኖረውም ለሰዓታት በቁርባን አምልኮ የሚቆምና የእውነተኛ መገኘትን ጥልቀት በጥብቅ የሚያስረዳ የፍራንቸስካውያን ወንድም ነበር። ቁርባን የተለመደ፣ ጥርጣሬ የሚያጠላበት ወይም ልቡ ከእርሱ የራቀ ለሚመስል ሰው የመደነቅ ጸጋን መልሶ ያመጣል።',
    invocationEn:
        'St. Paschal Baylon, strengthen my faith in the Holy Eucharist. When doubt or dryness clouds my heart, lead me back to adoration and help me say in humility: Lord, I believe You are truly present here. Amen.',
    invocationAm:
        'ቅዱስ ፓስካል ባይሎን ሆይ፣ በቅዱስ ቁርባን ላይ ያለኝን እምነት አጠንክርልኝ። ጥርጣሬ ወይም መንፈሳዊ ድርቀት ልቤን ሲያጨልም፣ ወደ አምልኮተ ቁርባን መልሰህ ወስደኝ፤ ጌታ ሆይ እዚህ በእውነት አለህ ብዬ በትህትና እንድናገር አግዘኝ። አሜን።',
    recognitionStatusEn: 'Saint',
    recognitionStatusAm: 'ቅዱስ',
    recognitionNoteEn:
        'Franciscan lay brother and Doctor of the Church; patron of Eucharistic devotion.',
    recognitionNoteAm: 'የፍራንቸስካውያን ዓለማዊ ወንድምና የቤተክርስቲያን መምህር፤ የቁርባን አምልኮ ጠባቂ::',
    feastDay: 'May 17',
    fullPrayerEn:
        'O Lord Jesus Christ, who in this wonderful Sacrament left us a memorial of Your Passion, grant that we may so venerate the sacred mysteries of Your Body and Blood that we may ever perceive the fruit of Your redemption. Amen.',
    fullPrayerAm:
        'ኢየሱስ ክርስቶስ ጌታ ሆይ፣ በዚህ አስደናቂ ስክሬመንት ውስጥ የመከራህን መታሰቢያ ለእኛ መተውህን እናመሰግንሃለን። የሥጋህንና የደምህን ቅዱስ ምስጢር እንድናከብር ስጠን፤ በውስጣችንም የድኅነትህን ፍሬ ሁልጊዜ እንድናገኝ አርዳኝ። አሜን።',
  ),

  PatronSaint(
    id: 'ps_catherine',
    primaryCategoryId: PatronCategoryId.spiritualWarfare,
    categoryIds: [
      PatronCategoryId.spiritualWarfare,
      PatronCategoryId.justicePeace,
      PatronCategoryId.universalIntercession,
    ],
    nameEn: 'St. Catherine of Siena',
    nameAm: 'ቅድስት ካተሪና ዘሴይና',
    primaryCategoryEn: 'Spiritual Warfare & Discernment',
    primaryCategoryAm: 'መንፈሳዊ ተጋድሎና ማስተዋል',
    categoriesEn: [
      'Spiritual Warfare & Discernment',
      'Justice & Peace',
      'Universal Intercession',
    ],
    categoriesAm: ['መንፈሳዊ ተጋድሎና ማስተዋል', 'ፍትሕና ሰላም', 'አጠቃላይ ምልጃ'],
    situationTagsEn: [
      'loss of faith in the Church',
      'Church renewal',
      'truth',
      'courage',
      'prayer',
      'dialogue',
      'reform',
      'peace',
    ],
    situationTagsAm: [
      'በቤተክርስቲያን ላይ እምነት ማጣት',
      'የቤተክርስቲያን መታደስ',
      'እውነት',
      'ድፍረት',
      'ጸሎት',
      'ንግግር',
      'ማሻሻል',
      'ሰላም',
    ],
    lifehackEn:
        'A lay Dominican mystic who wrote fearlessly to popes and rulers, urging reform and peace while remaining deeply loyal to the Church she loved. Her example holds honest critique and faithful love together when the Church feels broken or disappointing.',
    lifehackAm:
        'የዶሚኒካን ማኅበር ዓለማዊት አባል የሆነችው ቅድስት ካተሪና፣ ለጳጳሳትና ለገዥዎች በመልእክት እውነትን እየነገረች ለቤተክርስቲያን መታደስና ለሰላም ተጋድላለች። ቤተክርስቲያን የተሰበረች ወይም አሳዛኝ ስትመስል ቅን ትችትንና ጥልቅ ታማኝነትን አንድ ላይ ማቆየትን ታስተምራለች።',
    invocationEn:
        'St. Catherine of Siena, pray for the Church when she feels wounded or far from her Lord. Give us courage to speak truth with love, patience to work for renewal, and grace never to abandon the Bride of Christ. Amen.',
    invocationAm:
        'ቅድስት ካተሪና ዘሴይና ሆይ፣ ቤተክርስቲያን የቆሰለች ወይም ከጌታዋ የራቀች ስትመስል ጸልይልን። እውነትን በፍቅር የመናገር ድፍረት፣ ለመታደስም የሚያስፈልገውን ትዕግሥት ስጠን፤ የክርስቶስን ሙሽራ ፈጽሞ እንዳንተዋም ጸጋውን አሰጠን። አሜን።',
    recognitionStatusEn: 'Saint & Doctor of the Church',
    recognitionStatusAm: 'ቅድስትና የቤተክርስቲያን መምህርት',
    recognitionNoteEn:
        'Doctor of the Church and co-patroness of Europe; known for her letters to Church and civil leaders.',
    recognitionNoteAm:
        'የቤተክርስቲያን መምህርትና የአውሮፓ ጠባቂ፤ ለቤተክርስቲያና ለመንግሥት መሪዎች በጻፈቻቸው መልእክቶች የሚታወቁ ናቸው::',
    feastDay: 'April 29',
  ),
];
