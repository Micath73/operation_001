// lib/data/stations_data.dart
// Bilingual Stations of the Cross data — CLC Ethiopia / ክሕማ
// Source: Tamrat W/Mariam (compiled from Abba Gebre Michael Mekonnen's prayer book)
//
// Data Model:
// Each StationLine has: id, role (PD/PE/ALL/null), amharic, english
// role == null → structural/separator row (e.g. "ወይም / or")
// alternativeGroup: 'A' | 'B' | null  — for A/B scripture alternatives
// isHymn: true for ALL hymn stanzas
//
// Sections:
//   StationGroup.type: 'opening' | 'station' | 'concluding'
//   For stations: number 1–14, titleAm, titleEn

class StationLine {
  final String id;
  final String? role; // 'PD' | 'PE' | 'ALL' | null
  final String? alternativeGroup; // 'A' | 'B' | null
  final bool isHymn;
  final bool isSeparator; // "ወይም / or" rows
  final String amharic;
  final String english;

  const StationLine({
    required this.id,
    this.role,
    this.alternativeGroup,
    this.isHymn = false,
    this.isSeparator = false,
    required this.amharic,
    required this.english,
  });
}

class StationGroup {
  final String type; // 'opening' | 'station' | 'concluding'
  final int? number; // 1–14 for stations
  final String titleEn;
  final String titleAm;
  final String? imageAssetPath;
  final List<StationLine> lines;

  const StationGroup({
    required this.type,
    this.number,
    required this.titleEn,
    required this.titleAm,
    this.imageAssetPath,
    required this.lines,
  });
}

// ---------------------------------------------------------------------------
// OPENING PRAYERS
// ---------------------------------------------------------------------------

const StationGroup openingPrayers = StationGroup(
  type: 'opening',
  titleEn: 'Opening Prayers',
  titleAm: 'መክፈቻ ጸሎቶች',
  lines: [
    // OP-A — Prayer to the Holy Cross
    StationLine(
      id: 'OP-A1',
      role: null,
      amharic:
          'መስቀል እርግጠኛ መድኃኒት ነው፤ ለመስቀል እሰግዳለሁ፤ የጌታዬ መስቀል ከኔ አይለይም፣ መስቀል መጠጊያዬ ነው፡፡ መስቀል ኃይላችን፣ ብርታታችን፣ ቤዛችን፣ የነፍሳችን መድኃኒት ነው፡፡',
      english:
          'The cross is a sure remedy; I bow down before the cross. May the cross of my Lord never be parted from me; the cross is my refuge. The cross is our power, our strength, our redemption, the healing of our souls.',
    ),
    // OP-B — Introductory Note
    StationLine(
      id: 'OP-B1',
      role: null,
      amharic:
          '‹‹ፍኖተ መስቀል ወይም የመስቀል መንገድ›› ማለት ጌታችን ኢየሱስ ክርስቶስ ዓለምን ለማዳን ሲል ተሰቅሎ ለመሞት መስቀሉን ተሸክሞ ወደ ቀራኒዮ ሲሄድ ያደረገውን የጭንቀት መንገድ የሚያሳስብ ጸሎት ነው፡፡ በዚህ ጸሎት ውስጥ ምዕመናን ብዙ የነፍስ ጥቅም ያገኙበታል፤ ሙሉ ስርየተ ኃጢአት የሚገኝበት ጸሎት ነው፡፡',
      english:
          '"Finot Meskel, the Way of the Cross" means a prayer that recalls the anguished journey our Lord Jesus Christ made, carrying his cross to Calvary to be crucified and die in order to save the world. In this prayer the faithful gain many spiritual benefits; it is a prayer in which full remission of sins is obtained.',
    ),
    // OP-C — Before the Altar
    StationLine(
      id: 'OP-C1',
      role: 'PD',
      amharic: 'በስመ አብ፣ በወልድና በመንፈስ ቅዱስ…….',
      english:
          'In the name of the Father, and of the Son, and of the Holy Spirit…',
    ),
    StationLine(
      id: 'OP-C2',
      role: 'PD',
      amharic:
          'አምላክ ሆይ፣ ጸሎታችንና ሥራችን በሙሉ ባንተ እንዲጀመርና ባንተም እንዲያልቅልን በሥራዎቻችን አስቀድመህ እርዳን፣ ረድተህም አስፈጽመን ብለን በጌታችን በኢየሱስ ክርስቶስ ስም እንለምንሃለን፡፡ አሜን፡፡',
      english:
          'O God, so that all our prayers and works may begin with you and be completed in you, go before us in all that we do and help us to bring it to completion. We ask this in the name of our Lord Jesus Christ. Amen.',
    ),
    // OP-D — Act of Contrition
    StationLine(
      id: 'OP-D1',
      role: 'PD',
      amharic:
          'የተወደድህ ደጉ ኢየሱስ ሆይ በክፉ ሥራዎቻችንና በኃጢአቶቻችን አንተን ስለበደልንህ እየተጸጸትንና እያዘንን እነሆ በቅዱስ ፊትህ ተደፍተን እንገኛለን፡፡ ከእንግዲህ ወዲህ አንበድልህም ብለን ቁርጥ ፈቃድ እናደረጋለን፣ ፀፀታችንን ተቀበልልን፡፡ ሕማማትህን በመንፈሳዊነት እንድናስብና የኃጢአቶቻችን ይቅርታና ሥርየት ለማግኘት እንድንችል ጸጋህን ስጠን፡፡ የምናገኘው ሥርየት ለራሳችንና በንሰሐ ቦታ ለሚገኙ ነፍሶች ሁሉ እንዲሆንልን እንፈልጋለን፡፡ አሜን፡፡',
      english:
          'Beloved, good Jesus, sorrowful and grieved that we have offended you by our evil deeds and our sins, we kneel here before your holy face. We firmly resolve not to offend you again; accept our sorrow. Give us your grace to meditate on your passion in a spiritual way, so that we may obtain forgiveness and remission of our sins. We desire that the remission we obtain be for ourselves and for all the souls in purgatory. Amen.',
    ),
    // OP-E — Opening Hymn
    StationLine(
      id: 'OP-E1',
      role: 'ALL',
      isHymn: true,
      amharic:
          'ያዘን እናት የንባ ባሕር\nቁማ ነበር እመስቀል ሥር\nተቸንክራ በፍቅር፡፡\nቅድስት እናት ለዘላለም\nበልቤ ውስጥ እንዲታተም\nየልጅሽ የኢየሱስ ሕማም፡፡',
      english:
          '[Traditional Passion hymn / song of the Cross — or an alternate song of the Passion]',
    ),
  ],
);

// ---------------------------------------------------------------------------
// THE FOURTEEN STATIONS
// ---------------------------------------------------------------------------

const List<StationGroup> stations = [
  // ── Station 1 ──────────────────────────────────────────────────────────────
  StationGroup(
    type: 'station',
    number: 1,
    titleEn: 'Jesus is condemned to death',
    titleAm: 'ኢየሱስ ሞት ተፈረደበት',
    imageAssetPath: 'assets/images/stations/station_01.webp',
    lines: [
      StationLine(
        id: 'S01-01',
        role: 'PD',
        amharic: 'ኢየሱስ ሞት ተፈረደበት፡፡ ክርስቶስ ሆይ እንሰግድልሃለን፡፡',
        english: 'Jesus is condemned to death. We adore you, O Christ.',
      ),
      StationLine(
        id: 'S01-02',
        role: 'PE',
        amharic: 'በተቀደሰ መስቀል ዓለምን ያዳንህ አንተ ነህና እንሰግድልሃለን እናመሰግንሃለን፡፡',
        english:
            'Because by your holy cross you have redeemed the world, we adore you and give you thanks.',
      ),
      StationLine(
        id: 'S01-03A',
        role: 'PD',
        alternativeGroup: 'A',
        amharic:
            'ከዮሐንስ ወንጌል 18:38-40\nከዚህ በኋላ ጲላጦስ እንደገና ወደ አይሁዳውያን ወጣና እንዲህ አላቸው፡፡ ‹እኔ ምንም ጥፋት አላገኘሁበትም፤ ነገር ግን በልማዳችሁ መሰረት በፋሲካ በዓል ሁል ጊዜ አንድ እስረኛ እፈታላችኋለሁ፤ ስለዚህ የአይሁዳውያን ንጉሥ እንድፈታላችሁ ትፈልጋላችሁ?› አለ:: እነርሱ ግን ‹ባርባንን ፍታልን እንጂ ይህን አይደለም!› እያሉ ጮኹ፡፡ ባርባን ግን ወንበዴ ነበር፡፡',
        english:
            'From the Gospel of John 18:38-40\nAfter saying this, Pilate went out again to the Jews and said to them, "I find no basis for a charge against him. But you have a custom that I release one prisoner for you at the Passover. Do you want me to release to you the King of the Jews?" They all shouted again, "Not this man, but Barabbas!" Now Barabbas was a robber.',
      ),
      StationLine(
        id: 'S01-03B',
        role: 'PD',
        alternativeGroup: 'B',
        amharic:
            'ከማቴዎስ ወንጌል 5:6, 10\nጽድቅ እንደ እህል የሚርባቸውና እንደ ውሃ የሚጠማቸው ጽድቅን አግኝተው ስለሚረኩ ደስ ይበላቸው፡፡ ስለ ጽድቅ ስደትና መከራን የሚቀበሉ መንግሥት ሰማይ የእነርሱ ስለሆነች ደስ ይበላቸው፡፡',
        english:
            'From the Gospel of Matthew 5:6, 10\nBlessed are those who hunger and thirst for righteousness, for they shall be satisfied. Blessed are those who are persecuted for righteousness\' sake, for theirs is the kingdom of heaven.',
      ),
      StationLine(
        id: 'S01-04',
        role: 'PD',
        amharic:
            'ሕዝቡን የሚመሩ እውነቱን እያከበሩ ሕዝቡን በመልካም መንገድና በትህትና እንዲመሩ እንዲህ እያልን እንጸልያልን፡- ጌታ ሆይ ጸሎታችንን ስማ፡፡',
        english:
            'For those who lead the people: that they may honor the truth and guide the people in the way of goodness and humility, we pray: Lord, hear our prayer.',
      ),
      StationLine(
        id: 'S01-05',
        role: 'PE',
        amharic: 'ጌታ ሆይ ጸሎታችንን ስማ፡፡',
        english: 'Lord, hear our prayer.',
      ),
      StationLine(
        id: 'S01-06',
        role: 'PD',
        amharic:
            'በጽድቅና በእውነት ምክንያት ለሚሰቃዩ፣ እንዲሁም በፖለቲካ ምክንያት እየተሰቃዩ ከቤተሰቦቻቸዉ ለተለዩ፣ ታስረው የሞት ፍርድ ለተፈረደባቸው ሁሉ አንጸልይ፡- ጌታ ሆይ ጸሎታችንን ስማ፡፡',
        english:
            'For those who suffer for the sake of righteousness and truth; for those separated from their families because of political persecution; and for all who are imprisoned and condemned to death, let us pray: Lord, hear our prayer.',
      ),
      StationLine(
        id: 'S01-07',
        role: 'PE',
        amharic: 'ጌታ ሆይ ጸሎታችንን ስማ፡፡',
        english: 'Lord, hear our prayer.',
      ),
      StationLine(
        id: 'S01-08',
        role: 'PD',
        amharic:
            'እኛ በጥንካሬ የራሳችን ቅድስና እየጠበቅን በሌሎችን ላይ እንዳንፈርድና ያለ ምንም ምክንያት ጓደኞቻችንን እንዳናቋሽሽ እንዲህ ብለን እንጸልያለን፡፡ ጌታ ሆይ ጸሎታችንን ስማ፡፡',
        english:
            'That, while firmly guarding our own holiness, we may not judge others nor needlessly disparage our friends, we pray: Lord, hear our prayer.',
      ),
      StationLine(
        id: 'S01-09',
        role: 'PE',
        amharic: 'ጌታ ሆይ ጸሎታችንን ስማ፡፡',
        english: 'Lord, hear our prayer.',
      ),
      StationLine(
        id: 'S01-10',
        role: 'PD',
        amharic: 'አባታችን ሆይ…\nጸጋ የመላሽ ማርያም ሆይ…\nለአብ፣ ለወልድና …',
        english:
            'Our Father…\nHail Mary, full of grace…\nGlory be to the Father, and to the Son…',
      ),
      StationLine(
        id: 'S01-11',
        role: 'PD',
        amharic: 'ጌታችን ሆይ ማረን፡፡',
        english: 'Our Lord, have mercy on us.',
      ),
      StationLine(
        id: 'S01-12',
        role: 'PE',
        amharic: 'ማረን፡፡',
        english: 'Have mercy on us.',
      ),
      StationLine(
        id: 'S01-13',
        role: 'ALL',
        isHymn: true,
        amharic:
            'ክቡድ ኀዘን የተጫናት\nነፍስዋን ቦታ የጠበባት\nየኀዘን ሰይፍ የወጋት፤\nቅድስት እናት ለዘላለም…',
        english:
            '[Traditional Passion hymn / song of the Cross — or an alternate song of the Passion]',
      ),
    ],
  ),

  // ── Station 2 ──────────────────────────────────────────────────────────────
  StationGroup(
    type: 'station',
    number: 2,
    titleEn: 'Jesus takes up his cross',
    titleAm: 'ኢየሱስ መስቀሉን ተሸከመ',
    imageAssetPath: 'assets/images/stations/station_02.webp',
    lines: [
      StationLine(
        id: 'S02-01',
        role: 'PD',
        amharic: 'ክርስቶስ መስቀሉን ለመሸከም ተቀበለ፡፡ ክርስቶስ ሆይ እንሰግድልሃለን፡፡',
        english: 'Jesus accepts his cross. We adore you, O Christ.',
      ),
      StationLine(
        id: 'S02-02',
        role: 'PE',
        amharic: 'በተቀደሰ መስቀል ዓለምን ያዳንህ አንተ ነህና እንሰግድልሃለን እናመሰግንሃለን፡፡',
        english:
            'Because by your holy cross you have redeemed the world, we adore you and give you thanks.',
      ),
      StationLine(
        id: 'S02-03A',
        role: 'PD',
        alternativeGroup: 'A',
        amharic:
            'ከዮሐንስ ወንጌል 19:17\nኢየሱስ መስቀሉን ተሸክሞ ‹‹የራስ ቅል›› ወደሚባለው ስፍራ ወጣ፣ ይህ ስፍራ በዕብራይስጥ ቋንቋ ‹‹ጎልጎታ›› ይባላል፡፡',
        english:
            'From the Gospel of John 19:17\nCarrying his own cross, he went out to the place called the Place of the Skull, which in Hebrew is called Golgotha.',
      ),
      StationLine(
        id: 'S02-03B',
        role: 'PD',
        alternativeGroup: 'B',
        amharic:
            'ከሉቃስ ወንጌል 9:23\nሊከተለኝ የሚወድ ቢኖር ራሱን ይካድ፣ በየቀኑም መስቀሉን ተሸክሞ ይከተለኝ፡፡',
        english:
            'From the Gospel of Luke 9:23\nIf anyone desires to come after me, let him deny himself, take up his cross daily, and follow me.',
      ),
      StationLine(
        id: 'S02-04',
        role: 'PD',
        amharic:
            'በኢየሱስ ላይ ያደረግነው ተስፋ የእምነት ፈተና በሚደርስበት ጊዜ እንዳይደክም እንዲህ እያልን እንጸልያለን፡- ጌታ ሆይ ፈቃድህን እንድንፈጽም እርዳን፡፡',
        english:
            'That our hope in Jesus may not fail when the trial of faith comes, we pray: Lord, help us to do your will.',
      ),
      StationLine(
        id: 'S02-05',
        role: 'PE',
        amharic: 'ጌታ ሆይ ፈቃድህን እንድንፈጽም እርዳን፡፡',
        english: 'Lord, help us to do your will.',
      ),
      StationLine(
        id: 'S02-06',
        role: 'PD',
        amharic: 'መከራና በሽታ በሚደርስብን ጊዜ፣',
        english: 'When suffering and sickness come upon us,',
      ),
      StationLine(
        id: 'S02-07',
        role: 'PE',
        amharic: 'ጌታ ሆይ ፈቃድህን እንድንፈጽም እርዳን፡፡',
        english: 'Lord, help us to do your will.',
      ),
      StationLine(
        id: 'S02-08',
        role: 'PD',
        amharic: 'በጥርጣሬ፣ በስጋትና በሐሳብ ተይዘን በምንሸበርበት ጊዜ፣',
        english:
            'When doubt, fear and anxious thoughts seize us and fill us with dread,',
      ),
      StationLine(
        id: 'S02-09',
        role: 'PE',
        amharic: 'ጌታ ሆይ ፈቃድህን እንድንፈጽም እርዳን፡፡',
        english: 'Lord, help us to do your will.',
      ),
      StationLine(
        id: 'S02-10',
        role: 'PD',
        amharic: 'የቅርብ ዘመዶች ትቶን ለብቻችን በምንሆንበት ጊዜ፣',
        english:
            'When even our closest relatives abandon us and we are left alone,',
      ),
      StationLine(
        id: 'S02-11',
        role: 'PE',
        amharic: 'ጌታ ሆይ ፈቃድህን እንድንፈጽም እርዳን፡፡',
        english: 'Lord, help us to do your will.',
      ),
      StationLine(
        id: 'S02-12',
        role: 'PD',
        amharic: 'አባታችን ሆይ…\nጸጋ የመላሽ ማርያም ሆይ…\nለአብ፣ ለወልድና…',
        english:
            'Our Father…\nHail Mary, full of grace…\nGlory be to the Father, and to the Son…',
      ),
      StationLine(
        id: 'S02-13',
        role: 'PD',
        amharic: 'ጌታችን ሆይ ማረን፡፡',
        english: 'Our Lord, have mercy on us.',
      ),
      StationLine(
        id: 'S02-14',
        role: 'PE',
        amharic: 'ማረን፡፡',
        english: 'Have mercy on us.',
      ),
      StationLine(
        id: 'S02-15',
        role: 'ALL',
        isHymn: true,
        amharic:
            'ዋ የጭንቅሽ የንባሽ ባሕር\nመጠን የለው ስፍር ቁጥር\nቅድስት ያንድ አምላክ ወንበር፡፡\nቅድስት እናት ለዘላለም…',
        english:
            '[Traditional Passion hymn / song of the Cross — or an alternate song of the Passion]',
      ),
    ],
  ),

  // ── Station 3 ──────────────────────────────────────────────────────────────
  StationGroup(
    type: 'station',
    number: 3,
    titleEn: 'Jesus falls beneath the cross (first fall)',
    titleAm: 'ኢየሱስ ለመጀመሪያ ጊዜ ወደቀ',
    imageAssetPath: 'assets/images/stations/station_03.webp',
    lines: [
      StationLine(
        id: 'S03-01',
        role: 'PD',
        amharic: 'ኢየሱስ መስቀሉን እንደተሸከመ ወደቀ፡፡ ክርስቶስ ሆይ እንሰግድልሃለን፡፡',
        english: 'Jesus falls beneath his cross. We adore you, O Christ.',
      ),
      StationLine(
        id: 'S03-02',
        role: 'PE',
        amharic: 'በተቀደሰ መስቀል ዓለምን ያዳንህ አንተ ነህና እንሰግድልሃለን እናመሰግንሃለን፡፡',
        english:
            'Because by your holy cross you have redeemed the world, we adore you and give you thanks.',
      ),
      StationLine(
        id: 'S03-03A',
        role: 'PD',
        alternativeGroup: 'A',
        amharic:
            'ከመዝሙረ ዳዊት 38:8-9\nዴክሜአለሁ ፈጽሞም ደቅቄአለሁ፤ ልቤ ተጨንቆአል፤ በሥቃይም እጮኻለሁ፡፡ ጌታ ሆይ ምኞቴ ምን እንደሆነ ታውቃለህ፤ የሥቃዬ ጩኸት ከአንተ የተሰወረ አይደለም፡፡',
        english:
            'From the Psalms 38:8-9\nI am feeble and severely crushed; I groan because of the anguish of my heart. Lord, all my longing is known to you; my sighing is not hidden from you.',
      ),
      StationLine(
        id: 'S03-03B',
        role: 'PD',
        alternativeGroup: 'B',
        amharic:
            'ከማቴዎስ ወንጌል 11:28\n‹ሸክማችሁ የከበዳችሁ እናንተ ደካሞች ሁሉ፣ ወደ እኔ ኑ! እኔም አሳርፋችኋለሁ፡፡›',
        english:
            'From the Gospel of Matthew 11:28\nCome to me, all you who labor and are heavily burdened, and I will give you rest.',
      ),
      StationLine(
        id: 'S03-04',
        role: 'PD',
        amharic: 'ቅድስት ማርያም የአምላክ እናት ሆይ… ለምኝልን',
        english: 'Holy Mary, Mother of God … pray for us.',
      ),
      StationLine(
        id: 'S03-05',
        role: 'PD',
        amharic: 'የክርስቶስ እናት … ለምኝልን',
        english: 'Mother of Christ … pray for us.',
      ),
      StationLine(
        id: 'S03-06',
        role: 'PD',
        amharic: 'የክርስቲያኖች እናት ሆይ… ለምኝልን',
        english: 'Mother of Christians … pray for us.',
      ),
      StationLine(
        id: 'S03-07',
        role: 'PD',
        amharic: 'የበሽተኞች ፈውስ ሆይ… ለምኝልን',
        english: 'Health of the sick … pray for us.',
      ),
      StationLine(
        id: 'S03-08',
        role: 'PD',
        amharic: 'የኃጢአተኞች መማጠኛ ሆይ… ለምኝልን',
        english: 'Refuge of sinners … pray for us.',
      ),
      StationLine(
        id: 'S03-09',
        role: 'PD',
        amharic: 'የሐዘንተኞች አጥናኝ ሆይ… ለምኝልን',
        english: 'Comforter of the afflicted … pray for us.',
      ),
      StationLine(
        id: 'S03-10',
        role: 'PD',
        amharic: 'የክርስቲያኖች ረዳት ሆይ… ለምኝልን',
        english: 'Help of Christians … pray for us.',
      ),
      StationLine(
        id: 'S03-11',
        role: 'PD',
        amharic: 'የሰማዕታት ንግሥት ሆይ… ለምኝልን',
        english: 'Queen of Martyrs … pray for us.',
      ),
      StationLine(
        id: 'S03-12',
        role: 'PD',
        amharic: 'አባታችን ሆይ…\nጸጋ የመላሽ ማርያም…\nለአብ፣ ለወልድና…',
        english:
            'Our Father…\nHail Mary, full of grace…\nGlory be to the Father, and to the Son…',
      ),
      StationLine(
        id: 'S03-13',
        role: 'PD',
        amharic: 'ጌታችን ሆይ ማረን፡፡',
        english: 'Our Lord, have mercy on us.',
      ),
      StationLine(
        id: 'S03-14',
        role: 'PE',
        amharic: 'ማረን፡፡',
        english: 'Have mercy on us.',
      ),
      StationLine(
        id: 'S03-15',
        role: 'ALL',
        isHymn: true,
        amharic: 'ምን ይመስል ኃዘንሽ\nከመስቀሉ ያ ልጅሽ\nቁልቁል አንቺን ሲያይሽ፡፡\nቅድስት እናት ለዘላለም…',
        english:
            '[Traditional Passion hymn / song of the Cross — or an alternate song of the Passion]',
      ),
    ],
  ),

  // ── Station 4 ──────────────────────────────────────────────────────────────
  StationGroup(
    type: 'station',
    number: 4,
    titleEn: 'Jesus meets his holy Mother',
    titleAm: 'ኢየሱስ ቅድስት እናቱን ተገናኘ',
    imageAssetPath: 'assets/images/stations/station_04.webp',
    lines: [
      StationLine(
        id: 'S04-01',
        role: 'PD',
        amharic: 'ኢየሱስ ከቅድስት እናቱ ጋር ተገናኘ፡፡ ክርስቶስ ሆይ እንሰግድልሃለን፡፡',
        english: 'Jesus meets his holy Mother. We adore you, O Christ.',
      ),
      StationLine(
        id: 'S04-02',
        role: 'PE',
        amharic: 'በተቀደሰ መስቀል ዓለምን ያዳንህ አንተ ነህና እንሰግድልሃለን እናመሰግንሃለን፡፡',
        english:
            'Because by your holy cross you have redeemed the world, we adore you and give you thanks.',
      ),
      StationLine(
        id: 'S04-03A',
        role: 'PD',
        alternativeGroup: 'A',
        amharic:
            'ከሉቃስ ወንጌል 2:34-35\nስምዖን ከባረካቸው በኋላ፣ በተለይ የሕፃኑን እናት ማርያምን እንዲህ አላት፣ ‹‹እነሆ ይህ ሕፃን በእስራኤል ውስጥ ለብዙዎቹ የመጥፋት፣ ለብዙዎቹ ግን የመዳን ምክንያት ይሆናል፤ እርሱም ብዙዎች የማይቀበሉት ምልክት ይሆናል፡፡ በዚህም በብዙዎች ልብ ያለው ስውር አሳብ ይገለጣል፤ የአንቺንም ልብ የሐዘን ሰይፍ ሰንጥቆ ያልፋል፡፡›› ',
        english:
            'From the Gospel of Luke 2:34-35\nSimeon blessed them and said to Mary, his mother, "Behold, this child is set for the falling and the rising of many in Israel, and for a sign that is spoken against. Yes, a sword will pierce through your own soul, so that the thoughts of many hearts may be revealed."',
      ),
      StationLine(
        id: 'S04-03B',
        role: 'PD',
        alternativeGroup: 'B',
        amharic:
            'ከሉቃስ ወንጌል 1:38\nከዚያም በኋላ ማርያም ‹‹እነሆ እኔ የእግዚአብሔር አገልጋይ ነኝ፤ አንተ እንዳልህ ይሁንልኝ›› አለችው፡፡ በዚህ ጊዜ መልአኩ ተለይቶአት ሄደ፡፡',
        english:
            'From the Gospel of Luke 1:38\nMary said, "Behold, I am the servant of the Lord; let it be done to me according to your word." Then the angel departed from her.',
      ),
      StationLine(
        id: 'S04-04',
        role: 'PD',
        amharic:
            'የእናታችንን የማርያም ምሳሌ እየተከተልን ጠንካሮችና ኃይለኞች ለመሆን እርዳን፡፡ ደግሞም ለእግዚአብሔር ጥሪ መልስ እንድንሰጥ እንዲህ እያልን እንጸልያለን ጌታ ሆይ አዲስ ልብ ስጠን፡፡',
        english:
            'Following the example of our Mother Mary, help us to be strong and steadfast, and to answer God\'s call; we pray: Lord, give us a new heart.',
      ),
      StationLine(
        id: 'S04-05',
        role: 'PE',
        amharic: 'ጌታ ሆይ አዲስ ልብ ስጠን፡፡',
        english: 'Lord, give us a new heart.',
      ),
      StationLine(
        id: 'S04-06',
        role: 'PD',
        amharic: 'ራሳችንን ብቻ እንዳንወድ፤',
        english: 'That we may not love only ourselves;',
      ),
      StationLine(
        id: 'S04-07',
        role: 'PE',
        amharic: 'ጌታ ሆይ አዲስ ልብ ስጠን፡፡',
        english: 'Lord, give us a new heart.',
      ),
      StationLine(
        id: 'S04-08',
        role: 'PD',
        amharic: 'ከእግዚአብሔር በተቀበልን ስጦታ ሌሎችንም እንድንረዳ፤',
        english:
            'That we may use the gifts we have received from God to help others;',
      ),
      StationLine(
        id: 'S04-09',
        role: 'PE',
        amharic: 'ጌታ ሆይ አዲስ ልብ ስጠን፡፡',
        english: 'Lord, give us a new heart.',
      ),
      StationLine(
        id: 'S04-10',
        role: 'PD',
        amharic: 'አባታችን ሆይ…\nፀጋ የመላሽ ማርያም…\nለአብ፣ ለወልድና…',
        english:
            'Our Father…\nHail Mary, full of grace…\nGlory be to the Father, and to the Son…',
      ),
      StationLine(
        id: 'S04-11',
        role: 'PD',
        amharic: 'ጌታችን ሆይ ማረን፡፡',
        english: 'Our Lord, have mercy on us.',
      ),
      StationLine(
        id: 'S04-12',
        role: 'PE',
        amharic: 'ማረን፡፡',
        english: 'Have mercy on us.',
      ),
      StationLine(
        id: 'S04-13',
        role: 'ALL',
        isHymn: true,
        amharic:
            'ማነው ከኛ እስዋን አይቶ\nያንን ጭንቋን ተመልክቶ\nእምባ የማያወጣው ከቶ፡፡\nቅድስት እናት ለዘላለም…',
        english:
            '[Traditional Passion hymn / song of the Cross — or an alternate song of the Passion]',
      ),
    ],
  ),

  // ── Station 5 ──────────────────────────────────────────────────────────────
  StationGroup(
    type: 'station',
    number: 5,
    titleEn: 'Simon of Cyrene helps Jesus',
    titleAm: 'ቀሬናዊው ስምዖን ኢየሱስን ረዳ',
    imageAssetPath: 'assets/images/stations/station_05.webp',
    lines: [
      StationLine(
        id: 'S05-01',
        role: 'PD',
        amharic: 'ቀሬናዊዉ ስምዖን ኢየሱስን ረዳ፡፡ ክርስቶስ ሆይ እንሰግድልሃለን፡፡',
        english:
            'Simon of Cyrene helps Jesus carry his cross. We adore you, O Christ.',
      ),
      StationLine(
        id: 'S05-02',
        role: 'PE',
        amharic: 'በተቀደሰ መስቀል ዓለምን ያዳንህ አንተ ነህና እንሰግድልሃለን እናመሰግንሃለን፡፡',
        english:
            'Because by your holy cross you have redeemed the world, we adore you and give you thanks.',
      ),
      StationLine(
        id: 'S05-03A',
        role: 'PD',
        alternativeGroup: 'A',
        amharic:
            'ከማርቆስ ወንጌል 15:21\nሲሄዱም ሳሉ የቀሬና ሰው የሆነውን የእስክንድርንና የሩፎስን አባት ስምዖንን ከገጠር ወደ ከተማ ሲገባ አገኙት፤ የኢየሱስን መስቀል እንዲሸከም አስገደዱት፡፡',
        english:
            'From the Gospel of Mark 15:21\nThey compelled a passer-by, Simon of Cyrene, who was coming in from the country, the father of Alexander and Rufus, to carry his cross.',
      ),
      StationLine(
        id: 'S05-03B',
        role: 'PD',
        alternativeGroup: 'B',
        amharic:
            'ከሮሜ መልዕክት 13:8\nየማንም ባለ ዕዳ አትሁኑ! ሊኖርባችሁ የሚገባ ዕዳ እርስ በርስ መዋደድ ብቻ ይሁን፤ ምክንያቱም ሰውን የሚወድ ሕግን ፈጽሞአል፡፡',
        english:
            'From the Letter to the Romans 13:8\nOwe no one anything, except to love one another; for whoever loves his neighbor has fulfilled the law.',
      ),
      StationLine(
        id: 'S05-04',
        role: 'PD',
        amharic:
            'ወንድሞቻችን በሚቸገሩበት ጊዜ የምንረዳ እንድንሆን እንዲህ እያልን እንጸልይ፡- ጌታ ሆይ ማረን፡፡',
        english:
            'That we may help our brothers and sisters in their need, let us pray: Lord, have mercy.',
      ),
      StationLine(
        id: 'S05-05',
        role: 'PE',
        amharic: 'ጌታ ሆይ ማረን፡፡',
        english: 'Lord, have mercy.',
      ),
      StationLine(
        id: 'S05-06',
        role: 'PD',
        amharic: 'ፍቅር ጠፍቶን በወንድሞቻችን ዘንድ ትዕግሥትንና ደግነትን ስላጣን፤',
        english:
            'For our lack of love, and for lacking patience and kindness toward our brothers and sisters;',
      ),
      StationLine(
        id: 'S05-07',
        role: 'PE',
        amharic: 'ጌታ ሆይ ማረን፡፡',
        english: 'Lord, have mercy.',
      ),
      StationLine(
        id: 'S05-08',
        role: 'PD',
        amharic: 'በእምነት ላይ ስለተጠጣጠርንና የልብ ንጽሕና ስላጣን፤',
        english: 'For our doubts in faith and our lack of purity of heart;',
      ),
      StationLine(
        id: 'S05-09',
        role: 'PE',
        amharic: 'ጌታ ሆይ ማረን፡፡',
        english: 'Lord, have mercy.',
      ),
      StationLine(
        id: 'S05-10',
        role: 'PD',
        amharic: 'አባታችን ሆይ…\nፀጋ የመላሽ ማርያም…\nለአብ፣ ለወልድና…',
        english:
            'Our Father…\nHail Mary, full of grace…\nGlory be to the Father, and to the Son…',
      ),
      StationLine(
        id: 'S05-11',
        role: 'PD',
        amharic: 'ጌታችን ሆይ ማረን፡፡',
        english: 'Our Lord, have mercy on us.',
      ),
      StationLine(
        id: 'S05-12',
        role: 'PE',
        amharic: 'ማረን፡፡',
        english: 'Have mercy on us.',
      ),
      StationLine(
        id: 'S05-13',
        role: 'ALL',
        isHymn: true,
        amharic:
            'ማነው ከኛ ሳያዝንላት\nደፍሮ ጭንቋን የሚያይላት\nለዚያች ላንድ አምላክ እናት፡፡\nቅድስት እናት ለዘላለም…',
        english:
            '[Traditional Passion hymn / song of the Cross — or an alternate song of the Passion]',
      ),
    ],
  ),

  // ── Station 6 ──────────────────────────────────────────────────────────────
  StationGroup(
    type: 'station',
    number: 6,
    titleEn: 'Veronica wipes the face of Jesus',
    titleAm: 'ቬሮኒካ የኢየሱስን ፊት ጠረገችለት',
    imageAssetPath: 'assets/images/stations/station_06.webp',
    lines: [
      StationLine(
        id: 'S06-01',
        role: 'PD',
        amharic: 'ቨሮኒካ የሚትባል ሴት የኢየሱስን ፊት ጠረገችለት፡፡ ክርስቶስ ሆይ እንሰግድልሃለን፡፡',
        english:
            'A woman named Veronica wipes the face of Jesus. We adore you, O Christ.',
      ),
      StationLine(
        id: 'S06-02',
        role: 'PE',
        amharic: 'በተቀደሰ መስቀል ዓለምን ያዳንህ አንተ ነህና እንሰግድልሃለን እናመሰግንሃለን፡፡',
        english:
            'Because by your holy cross you have redeemed the world, we adore you and give you thanks.',
      ),
      StationLine(
        id: 'S06-03A',
        role: 'PD',
        alternativeGroup: 'A',
        amharic:
            'ከዮሐንስ ወንጌል 13:34\nእርስ በርሳችሁ እንድተዋደዱ አዲስ ትዕዛዝ እሰጣችኋለሁ፤ እኔ እንደ ወደድኋችሁ እናንተም እርስ በእርሳችሁ ተዋደዱ፡፡',
        english:
            'From the Gospel of John 13:34\nA new commandment I give to you, that you love one another; just as I have loved you, you also love one another.',
      ),
      StationLine(
        id: 'S06-03B',
        role: 'PD',
        alternativeGroup: 'B',
        amharic:
            'ከማቴዎስ ወንጌል 10:40-42\n‹እናንተን የሚቀበል እኔን ይቀበላል፤ እኔንም የሚቀበል የላከኝን አብን ይቀበላል፤ ነቢይን በነቢይ ስም የሚቀበል የነቢይን ዋጋ ያገኛል፤ ጻድቅን በጻድቅ ስም የሚቀበል የጻድቁን ዋጋ ያገኛል፡፡ በእውነት እላችኋለሁ የእኔ ደቀ መዝሙር በመሆኑ ከነዚህ ታናናሾቸ ለአንዱ አንድ ብርጭቆ ቀዝቃዛ ውኃ እንኳ የሚሰጥ ሰው ዋጋውን አያጣም::›',
        english:
            'From the Gospel of Matthew 10:40-42\nWhoever receives you receives me, and whoever receives me receives him who sent me. Whoever receives a prophet because he is a prophet will receive a prophet\'s reward. Truly I say to you, whoever gives even a cup of cold water to one of these little ones because he is a disciple will not lose his reward.',
      ),
      StationLine(
        id: 'S06-04',
        role: 'PD',
        amharic:
            'ቨሮኒካ የምትባል ሴት እንዳደረገች እኛም የተቸገሩትን ወንድሞቻችንና እህቶቻችን በሙሉ ለመርዳት እንዲህ እያልን እንፀልያለን፡- ኢየሱስ እኛ ሌሎችን እንድንወድ አድርገን፡፡',
        english:
            'Like the woman Veronica, that we too may help all our brothers and sisters in need, we pray: Jesus, help us to love others.',
      ),
      StationLine(
        id: 'S06-05',
        role: 'PE',
        amharic: 'ኢየሱስ እኛ ሌሎችን እንድንወድ አድርገን፡፡',
        english: 'Jesus, help us to love others.',
      ),
      StationLine(
        id: 'S06-06',
        role: 'PD',
        amharic: 'ለኛ ካለን ለድሆች ማሰብ እንዳለብን፤',
        english: 'That, out of what we have, we may remember the poor;',
      ),
      StationLine(
        id: 'S06-07',
        role: 'PE',
        amharic: 'ኢየሱስ እኛ ሌሎችን እንድንወድ አድርገን፡፡',
        english: 'Jesus, help us to love others.',
      ),
      StationLine(
        id: 'S06-08',
        role: 'PD',
        amharic: 'የሚያዝኑትን ለማበረታታት፣ አቅም የሌላቸውም ለመርዳት እንድንችል፤',
        english:
            'That we may be able to comfort those who grieve and to help those who have no strength;',
      ),
      StationLine(
        id: 'S06-09',
        role: 'PE',
        amharic: 'ኢየሱስ እኛ ሌሎችን እንድንወድ አድርገን፡፡',
        english: 'Jesus, help us to love others.',
      ),
      StationLine(
        id: 'S06-10',
        role: 'PD',
        amharic: 'አባታችን ሆይ…\nፀጋ የመላሽ ማርያም…\nለአብ፣ ለወልድና…',
        english:
            'Our Father…\nHail Mary, full of grace…\nGlory be to the Father, and to the Son…',
      ),
      StationLine(
        id: 'S06-11',
        role: 'PD',
        amharic: 'ጌታችን ሆይ ማረን፡፡',
        english: 'Our Lord, have mercy on us.',
      ),
      StationLine(
        id: 'S06-12',
        role: 'PE',
        amharic: 'ማረን፡፡',
        english: 'Have mercy on us.',
      ),
      StationLine(
        id: 'S06-13',
        role: 'ALL',
        isHymn: true,
        amharic: 'ስለ ሕዝቡ ኃጢአት\nኢየሱስን ሲገርፉት\nታየው ነበር በጭንቀት፡፡\nቅድስት እናት ለዘላለም…',
        english:
            '[Traditional Passion hymn / song of the Cross — or an alternate song of the Passion]',
      ),
    ],
  ),

  // ── Station 7 ──────────────────────────────────────────────────────────────
  StationGroup(
    type: 'station',
    number: 7,
    titleEn: 'Jesus falls a second time',
    titleAm: 'ኢየሱስ ሁለተኛ ጊዜ ወደቀ',
    imageAssetPath: 'assets/images/stations/station_07.webp',
    lines: [
      StationLine(
        id: 'S07-01',
        role: 'PD',
        amharic: 'ኢየሱስ ሁለተኛ ጊዜ ወደቀ፡፡ ክርስቶስ ሆይ እንሰግድልሃለን፡፡',
        english: 'Jesus falls a second time. We adore you, O Christ.',
      ),
      StationLine(
        id: 'S07-02',
        role: 'PE',
        amharic: 'በተቀደሰ መስቀል ዓለምን ያዳንህ አንተ ነህና እንሰግድልሃለን እናመሰግንሃለን፡፡',
        english:
            'Because by your holy cross you have redeemed the world, we adore you and give you thanks.',
      ),
      StationLine(
        id: 'S07-03A',
        role: 'PD',
        alternativeGroup: 'A',
        amharic:
            'ከትንቢት ኢሳይያስ 53:5\nይሁን እንጂ እርሱ ተወግቶ የቆሰለው ስለ ኃጢአታችን ሲሆን በመገረፍ የደቀቀውም እኛ ስለፈጸምነው በደል ነው፤ እርሱ በተቀበለው ቅጣት፣ እኛ ሰላምን አገኘን፤ እርሱም በመቁሰሉ፣ እኛ ተፈወስን፡፡',
        english:
            'From the Prophecy of Isaiah 53:5\nBut he was pierced for our transgressions, he was crushed for our iniquities; upon him was the punishment that brought us peace, and by his stripes we are healed.',
      ),
      StationLine(
        id: 'S07-03B',
        role: 'PD',
        alternativeGroup: 'B',
        amharic:
            'መዝሙረ ዳዊት 25:6-7\nእግዚአብሔር ሆይ! ከጥንት ጀምሮ የምታሳየውን፤ ምሕረትና ቸርነት አስብ፤ የወጣትነቴን ኃጢአት ይቅር በልልኝ፤ እግዚአብሔር ሆይ በማያቋርጠው ፍቅርህና ቸርነትህ አስበኝ፡፡',
        english:
            'Psalms 25:6-7\nRemember your compassion, O Lord, and your steadfast love, for they are from of old. Do not remember the sins of my youth or my transgressions; according to your steadfast love remember me, for your goodness\' sake, O Lord.',
      ),
      StationLine(
        id: 'S07-04',
        role: 'PD',
        amharic:
            'በኃጢአታችን ምክንያት ኢየሱስን ስላሳዘንን ከልባችን እየተጸጸትን እንዲህ እያልን ምሕረት እንለምናለን፡- ጌታ ሆይ ከስህተታችን አንጻን፡፡',
        english:
            'Because our sins have grieved Jesus, we ask for mercy, repenting from our hearts, and pray: Lord, cleanse us from our faults.',
      ),
      StationLine(
        id: 'S07-05',
        role: 'PE',
        amharic: 'ጌታ ሆይ ከስህተታችን አንጻን፡፡',
        english: 'Lord, cleanse us from our faults.',
      ),
      StationLine(
        id: 'S07-06',
        role: 'PD',
        amharic: 'ኢየሱስ እኛ አንተን ስለበደልንህ፤',
        english: 'Jesus, because we have offended you;',
      ),
      StationLine(
        id: 'S07-07',
        role: 'PE',
        amharic: 'ጌታ ሆይ ከስህተታችን አንጻን፡፡',
        english: 'Lord, cleanse us from our faults.',
      ),
      StationLine(
        id: 'S07-08',
        role: 'PD',
        amharic: 'ጌታ ሆይ እኛን ተመልከትና ከኃጢአታችን እጠበን፤',
        english: 'Lord, look upon us and wash away our sins;',
      ),
      StationLine(
        id: 'S07-09',
        role: 'PE',
        amharic: 'ጌታ ሆይ ከስህተታችን አንጻን፡፡',
        english: 'Lord, cleanse us from our faults.',
      ),
      StationLine(
        id: 'S07-10',
        role: 'PD',
        amharic: 'አባታችን ሆይ…\nፀጋ የመላሽ ማርያም…\nለአብ፣ ለወልድና…',
        english:
            'Our Father…\nHail Mary, full of grace…\nGlory be to the Father, and to the Son…',
      ),
      StationLine(
        id: 'S07-11',
        role: 'PD',
        amharic: 'ጌታችን ሆይ ማረን፡፡',
        english: 'Our Lord, have mercy on us.',
      ),
      StationLine(
        id: 'S07-12',
        role: 'PE',
        amharic: 'ማረን፡፡',
        english: 'Have mercy on us.',
      ),
      // Note: refrain is "ቅድስት ማርያም…" (not "ቅድስት እናት…") — kept as printed
      StationLine(
        id: 'S07-13',
        role: 'ALL',
        isHymn: true,
        amharic: 'ያንን ልጅዋን\nእመስቀል ላይ ድካሙን\nታየው ነበር ሞቱን፡፡\nቅድስት ማርያም…',
        english:
            '[Traditional Passion hymn / song of the Cross — or an alternate song of the Passion]',
      ),
    ],
  ),

  // ── Station 8 ──────────────────────────────────────────────────────────────
  StationGroup(
    type: 'station',
    number: 8,
    titleEn: 'Jesus counsels the women of Jerusalem',
    titleAm: 'ኢየሱስ የኢየሩሳሌምን ሴቶች መከረ',
    imageAssetPath: 'assets/images/stations/station_08.webp',
    lines: [
      StationLine(
        id: 'S08-01',
        role: 'PD',
        amharic: 'ኢየሱስ የኢየሩሳሌምን ሴቶች መከረ፡፡ ክርስቶስ ሆይ እንሰግድልሃለን፡፡',
        english:
            'Jesus counsels the women of Jerusalem. We adore you, O Christ.',
      ),
      StationLine(
        id: 'S08-02',
        role: 'PE',
        amharic: 'በተቀደሰ መስቀል ዓለምን ያዳንህ አንተ ነህና እንሰግድልሃለን እናመሰግንሃለን፡፡',
        english:
            'Because by your holy cross you have redeemed the world, we adore you and give you thanks.',
      ),
      StationLine(
        id: 'S08-03A',
        role: 'PD',
        alternativeGroup: 'A',
        amharic:
            'ከሉቃስ ወንጌል 23:27-29\nብዙ ሰዎችም ኢየሱስን ይከተሉ ነበር፤ ከእነርሱም መካከል በብርቱ አዝነው የሚያለቅሱለት ሴቶች ነበሩ፡፡ ኢየሱስ ግን ወደ እነርሱ መለስ ብሎ እንዲህ አላቸው ‹‹እናንተ የኢየሩሳሌም ሴቶች፥ ስለ ራሳችሁና ስለ ልጆቻችሁ አልቅሱ እንጂ ስለ እኔ አታልቅሱ!›› ',
        english:
            'From the Gospel of Luke 23:27-29\nA great multitude of the people followed him, including women who mourned and lamented him. But Jesus, turning to them, said, "Daughters of Jerusalem, do not weep for me, but weep for yourselves and for your children."',
      ),
      StationLine(
        id: 'S08-03B',
        role: 'PD',
        alternativeGroup: 'B',
        amharic:
            'ከመዝሙረ ዳዊት 51:2-3\nከበደሌ ፈጽሞ እጠበኝ፤ ከኃጢአቴም አንጻኝ፡፡ እኔ መተላለፌን አውቃለሁና ኃጢአቴም ሁል ጊዜ በፊቴ ነውና፡፡',
        english:
            'From the Psalms 51:2-3\nWash me thoroughly from my iniquity, and cleanse me from my sin. For I know my transgressions, and my sin is always before me.',
      ),
      StationLine(
        id: 'S08-04',
        role: 'PD',
        amharic:
            'ደካማነታችን አውቀን ከክፉ ሥራ ሁሉ እንድንነጻ የጌታችንን እርዳታ እንዲህ እያልን እንማጠናለን፡- ጌታ ሆይ አድነን፡፡',
        english:
            'Knowing our weakness, we implore our Lord\'s help that we may be cleansed of every evil deed, saying: Lord, save us.',
      ),
      StationLine(
        id: 'S08-05',
        role: 'PE',
        amharic: 'ጌታ ሆይ አድነን፡፡',
        english: 'Lord, save us.',
      ),
      StationLine(
        id: 'S08-06',
        role: 'PD',
        amharic: 'ከእንቢተኛነትና ከቁጣ ለመራቅ፤',
        english: 'Keep us far from stubbornness and anger;',
      ),
      StationLine(
        id: 'S08-07',
        role: 'PE',
        amharic: 'ጌታ ሆይ አድነን፡፡',
        english: 'Lord, save us.',
      ),
      StationLine(
        id: 'S08-08',
        role: 'PD',
        amharic: 'ከጥላቻና ከብቀላ ሐሳብ ለመራቅ፤',
        english: 'Keep us far from hatred and thoughts of revenge;',
      ),
      StationLine(
        id: 'S08-09',
        role: 'PE',
        amharic: 'ጌታ ሆይ አድነን፡፡',
        english: 'Lord, save us.',
      ),
      StationLine(
        id: 'S08-10',
        role: 'PD',
        amharic: 'ተስፋ ከመቁረጥና ከመሸበር ለመራቅ፤',
        english: 'Keep us far from despair and panic;',
      ),
      StationLine(
        id: 'S08-11',
        role: 'PE',
        amharic: 'ጌታ ሆይ አድነን፡፡',
        english: 'Lord, save us.',
      ),
      StationLine(
        id: 'S08-12',
        role: 'PD',
        amharic: 'ከዘላለማዊ ሞት አድነን ብለን እንለምንሃለን፤',
        english: 'From eternal death, we beg you, save us;',
      ),
      StationLine(
        id: 'S08-13',
        role: 'PE',
        amharic: 'ጌታ ሆይ አድነን፡፡',
        english: 'Lord, save us.',
      ),
      StationLine(
        id: 'S08-14',
        role: 'PD',
        amharic: 'አባታችን ሆይ…\nጸጋ የመላሽ ማርያም…\nለአብ፣ ለወልድና…',
        english:
            'Our Father…\nHail Mary, full of grace…\nGlory be to the Father, and to the Son…',
      ),
      StationLine(
        id: 'S08-15',
        role: 'PD',
        amharic: 'ጌታችን ሆይ ማረን፡፡',
        english: 'Our Lord, have mercy on us.',
      ),
      StationLine(
        id: 'S08-16',
        role: 'PE',
        amharic: 'ማረን፡፡',
        english: 'Have mercy on us.',
      ),
      StationLine(
        id: 'S08-17',
        role: 'ALL',
        isHymn: true,
        amharic:
            'ካንቺ ጋራ እንዳነባ\nያንቺ ኀዘን ልቤን ይግባ\nቅድስት የፍቅር አበባ፡፡\nቅድስት እናት ለዘላለም…',
        english:
            '[Traditional Passion hymn / song of the Cross — or an alternate song of the Passion]',
      ),
    ],
  ),

  // ── Station 9 ──────────────────────────────────────────────────────────────
  StationGroup(
    type: 'station',
    number: 9,
    titleEn: 'Jesus falls a third time',
    titleAm: 'ኢየሱስ ሶስተኛ ጊዜ ወደቀ',
    imageAssetPath: 'assets/images/stations/station_09.webp',
    lines: [
      StationLine(
        id: 'S09-01',
        role: 'PD',
        amharic: 'ኢሱስ ሶስተኛ ጊዜ ወደቀ፡፡ ክርስቶስ ሆይ እንሰግድልሃለን፡፡',
        english: 'Jesus falls a third time. We adore you, O Christ.',
      ),
      StationLine(
        id: 'S09-02',
        role: 'PE',
        amharic: 'በተቀደሰ መስቀል ዓለምን ያዳንህ አንተ ነህና እንሰግድልሃለን እናመሰግንሃለን፡፡',
        english:
            'Because by your holy cross you have redeemed the world, we adore you and give you thanks.',
      ),
      StationLine(
        id: 'S09-03A',
        role: 'PD',
        alternativeGroup: 'A',
        amharic:
            'ከመዝሙረ ዳዊት 35:14-15\nእናቱም የሞተችበት ሰው የሚያዝነውን ያህል ራሴን ዝቅ አድርጌ አለቀሰሁ፡፡ በእኔ ላይ ችግር በደረሴ ጊዜ ግን እነርሱ ደስ አላቸው፤ በእኔም ላይ ለማፌዝ በዙሪያዬ ተሰበሰቡ፡፡',
        english:
            'From the Psalms 35:14-15\nI went about mourning as for a friend or a brother; I bowed down in grief, as one who mourns for his mother. But when I stumbled, they rejoiced and gathered together.',
      ),
      StationLine(
        id: 'S09-03B',
        role: 'PD',
        alternativeGroup: 'B',
        amharic:
            'ከሉቃስ ወንጌል 15:18-19\n‹ተነሥቼ ወደ አባቴ ልሄድና አባባ! በእግዚአብሔር እና በአንተ ፊት በድያለሁ፣ ከእንግድህ ወዲህ የአንተ ልጅ ልባል አይገባኝም፤ ነገር ግን ከቅጥረኞች አገልጋዮችህ እንደ አንዱ አድርገኝ ልበለው፡፡›',
        english:
            'From the Gospel of Luke 15:18-19\nI will arise and go to my father, and I will say to him, "Father, I have sinned against heaven and before you. I am no longer worthy to be called your son; make me like one of your hired servants."',
      ),
      StationLine(
        id: 'S09-04',
        role: 'PD',
        amharic:
            'ለኛ እንዲራራልንና ከበደላችን እንዲያድነን የእግዚአብሔርን ምሕረት እንዲህ እያልን እንጠይቃለን፡- ጌታ ሆይ ማረን፡፡',
        english:
            'That God may have pity on us and save us from our offenses, we ask his mercy, saying: Lord, have mercy.',
      ),
      StationLine(
        id: 'S09-05',
        role: 'PE',
        amharic: 'ጌታ ሆይ ማረን፡፡',
        english: 'Lord, have mercy.',
      ),
      StationLine(
        id: 'S09-06',
        role: 'PD',
        amharic: 'በኃጢአታቸው የሚጸጸቱትን ለማዳን የተላክህ ጌታ ሆይ ማረን፡፡',
        english:
            'Lord, sent to save those who are sorry for their sins, have mercy.',
      ),
      StationLine(
        id: 'S09-07',
        role: 'PE',
        amharic: 'ጌታ ሆይ ማረን፡፡',
        english: 'Lord, have mercy.',
      ),
      StationLine(
        id: 'S09-08',
        role: 'PD',
        amharic: 'ኃጢአተኞችን ለመጥራት የመጣህ ጌታ ሆይ ማረን፤',
        english: 'Lord, who came to call sinners, have mercy;',
      ),
      StationLine(
        id: 'S09-09',
        role: 'PE',
        amharic: 'ጌታ ሆይ ማረን፡፡',
        english: 'Lord, have mercy.',
      ),
      StationLine(
        id: 'S09-10',
        role: 'PD',
        amharic: 'በአባትህ አጠገብ የምታማልድ ጌታ ሆይ ማረን፤',
        english: 'Lord, who intercede for us with the Father, have mercy;',
      ),
      StationLine(
        id: 'S09-11',
        role: 'PE',
        amharic: 'ጌታ ሆይ ማረን፡፡',
        english: 'Lord, have mercy.',
      ),
      StationLine(
        id: 'S09-12',
        role: 'PD',
        amharic: 'አባታችን ሆይ…\nጸጋ የመላሽ ማርያም…\nለአብ፣ ለወልድና…',
        english:
            'Our Father…\nHail Mary, full of grace…\nGlory be to the Father, and to the Son…',
      ),
      StationLine(
        id: 'S09-13',
        role: 'PD',
        amharic: 'ጌታችን ሆይ ማረን፡፡',
        english: 'Our Lord, have mercy on us.',
      ),
      StationLine(
        id: 'S09-14',
        role: 'PE',
        amharic: 'ማረን፡፡',
        english: 'Have mercy on us.',
      ),
      StationLine(
        id: 'S09-15',
        role: 'ALL',
        isHymn: true,
        amharic:
            'ልቤ እንደ እሳት እንዲቃጠል\nኢየሱስን በማገልገል\nአማልጅኝ ቅድስት ድንግል፡፡\nቅድስት እናት ለዘላለም…',
        english:
            '[Traditional Passion hymn / song of the Cross — or an alternate song of the Passion]',
      ),
    ],
  ),

  // ── Station 10 ─────────────────────────────────────────────────────────────
  StationGroup(
    type: 'station',
    number: 10,
    titleEn: 'Jesus is stripped of his garments',
    titleAm: 'ኢየሱስ ልብሶቹን ተገፈፈ',
    imageAssetPath: 'assets/images/stations/station_10.webp',
    lines: [
      StationLine(
        id: 'S10-01',
        role: 'PD',
        amharic: 'ኢየሱስ ልብሶቹን ተገፈፈ፡፡ ክርስቶስ ሆይ እንሰግድልሃለን፡፡',
        english: 'Jesus is stripped of his garments. We adore you, O Christ.',
      ),
      StationLine(
        id: 'S10-02',
        role: 'PE',
        amharic: 'በተቀደሰ መስቀል ዓለምን ያዳንህ አንተ ነህና እንሰግድልሃለን እናመሰግንሃለን፡፡',
        english:
            'Because by your holy cross you have redeemed the world, we adore you and give you thanks.',
      ),
      StationLine(
        id: 'S10-03A',
        role: 'PD',
        alternativeGroup: 'A',
        amharic:
            'ከዮሐንስ ወንጌል 19:23\nወታደሮቹ ኢየሱስን በሰቀሉት በኋላ ልብሶቹን ወስደው ለእያንዳንዱ ወታደር አንድ ክፍል እንዲደርስ በአራት ከፋፈሉአቸው፡፡',
        english:
            'From the Gospel of John 19:23\nWhen the soldiers had crucified Jesus, they took his garments and divided them into four parts, one for each soldier.',
      ),
      StationLine(
        id: 'S10-03B',
        role: 'PD',
        alternativeGroup: 'B',
        amharic:
            'ከዮሐንስ ወንጌል 4:34\nኢየሱስም እንዲህ አላቸው፣ የእኔስ መብል የላከኝን ፈቃድ አደርግ ዘንድ ሥራውንም እፈጽም ዘንድ ነው፡፡',
        english:
            'From the Gospel of John 4:34\nJesus said to them, "My food is to do the will of him who sent me and to complete his work."',
      ),
      StationLine(
        id: 'S10-04',
        role: 'PD',
        amharic: 'ትዕግሥተኛና ይቅር ባይ ኢየሱስ ሆይ ማረን ብለን እንጸልይ፡፡',
        english:
            'Let us pray, saying: Patient and forgiving Jesus, have mercy on us.',
      ),
      StationLine(
        id: 'S10-05',
        role: 'PE',
        amharic: 'ትዕግሥተኛና ይቅር ባይ ኢየሱስ ሆይ ማረን፡፡',
        english: 'Patient and forgiving Jesus, have mercy on us.',
      ),
      StationLine(
        id: 'S10-06',
        role: 'PD',
        amharic: 'ስለ እኛ ብለህ ብዙ ስድብ የተቀበልክ ኢየሱስ ሆይ ማረን፡፡',
        english:
            'Jesus, who for our sake endured many insults, have mercy on us.',
      ),
      StationLine(
        id: 'S10-07',
        role: 'PE',
        amharic: 'ትዕግሥተኛና ይቅር ባይ ኢየሱስ ሆይ ማረን፡፡',
        english: 'Patient and forgiving Jesus, have mercy on us.',
      ),
      StationLine(
        id: 'S10-08',
        role: 'PD',
        amharic: 'ስለ እኛ ኃጢአት ብለህ መሥዋዕት ሆነህ የቀረብህ ኢየሱስ ሆይ ማረን፡፡',
        english:
            'Jesus, who offered yourself as a sacrifice for our sins, have mercy on us.',
      ),
      StationLine(
        id: 'S10-09',
        role: 'PE',
        amharic: 'ትዕግሥተኛና ይቅር ባይ ኢየሱስ ሆይ ማረን፡፡',
        english: 'Patient and forgiving Jesus, have mercy on us.',
      ),
      StationLine(
        id: 'S10-10',
        role: 'PD',
        amharic: 'እስከ ሞት ድረስ የታዘዝክ ኢየሱስ ሆይ ማረን፡፡',
        english: 'Jesus, obedient even to death, have mercy on us.',
      ),
      StationLine(
        id: 'S10-11',
        role: 'PE',
        amharic: 'ትዕግሥተኛና ይቅር ባይ ኢየሱስ ሆይ ማረን፡፡',
        english: 'Patient and forgiving Jesus, have mercy on us.',
      ),
      StationLine(
        id: 'S10-12',
        role: 'PD',
        amharic: 'አባታችን ሆይ…\nፀጋ የመላሽ ማርያም…\nለአብ፣ ለወልድና…',
        english:
            'Our Father…\nHail Mary, full of grace…\nGlory be to the Father, and to the Son…',
      ),
      StationLine(
        id: 'S10-13',
        role: 'PD',
        amharic: 'ጌታችን ሆይ ማረን፡፡',
        english: 'Our Lord, have mercy on us.',
      ),
      StationLine(
        id: 'S10-14',
        role: 'PE',
        amharic: 'ማረን፡፡',
        english: 'Have mercy on us.',
      ),
      StationLine(
        id: 'S10-15',
        role: 'ALL',
        isHymn: true,
        amharic:
            'ያ አንዱ ልጅሽ የሞተልኝ\nያለ መጠን የወደደኝ\nሕማሙ ሕማም ይሁነኝ፡፡\nቅድስት እናት ለዘላለም…',
        english:
            '[Traditional Passion hymn / song of the Cross — or an alternate song of the Passion]',
      ),
    ],
  ),

  // ── Station 11 ─────────────────────────────────────────────────────────────
  StationGroup(
    type: 'station',
    number: 11,
    titleEn: 'Jesus is nailed to the cross',
    titleAm: 'ኢየሱስ በመስቀል ላይ ተቸነከረ',
    imageAssetPath: 'assets/images/stations/station_11.webp',
    lines: [
      StationLine(
        id: 'S11-01',
        role: 'PD',
        amharic: 'ኢየሱስ በመስቀል ላይ ተቸነከረ፡፡ ክርስቶስ ሆይ እንሰግድልሃለን፡፡',
        english: 'Jesus is nailed to the cross. We adore you, O Christ.',
      ),
      StationLine(
        id: 'S11-02',
        role: 'PE',
        amharic: 'በተቀደሰ መስቀል ዓለምን ያዳንህ አንተ ነህና እንሰግድልሃለን እናመሰግንሃለን፡፡',
        english:
            'Because by your holy cross you have redeemed the world, we adore you and give you thanks.',
      ),
      StationLine(
        id: 'S11-03A',
        role: 'PD',
        alternativeGroup: 'A',
        amharic:
            'ከሉቃስ ወንጌል 23:33-34\nቀራንዮም ወደ ሚባል ስፍራ በደረሱ ጊዜ በዚያ እርሱን ክፉ አድራጊዎቹንም አንዱን በቀኝ ሁለተኛውንም በግራ ሰቀሉ፡፡ ኢየሱስም አባት ሆይ የሚያደርጉትን አያውቁምና ይቅር በላቸው አለ፡፡',
        english:
            'From the Gospel of Luke 23:33-34\nWhen they came to the place called Calvary, they crucified him there, together with the criminals, one on his right and the other on his left. Then Jesus said, "Father, forgive them, for they do not know what they are doing."',
      ),
      StationLine(
        id: 'S11-03B',
        role: 'PD',
        alternativeGroup: 'B',
        amharic:
            'ከዮሐንስ ወንጌል 15:13\nነፍሱን ስለ ወዳጆቹ ከመስጠት ይልቅ ከዚህ የሚበልጥ ፍቅር ለማንም የለውም፡፡',
        english:
            'From the Gospel of John 15:13\nGreater love has no one than this: to lay down one\'s life for one\'s friends.',
      ),
      StationLine(
        id: 'S11-04',
        role: 'PD',
        amharic: 'ቅዱስና ዘላለማዊ እግዚአብሔር ሆይ ይቅር በለን እያልን አንድ ላይ እንጸልይ፡-',
        english:
            'Let us pray together, saying: Holy and eternal God, forgive us.',
      ),
      StationLine(
        id: 'S11-05',
        role: 'PE',
        amharic: 'ቅዱስና ዘላለማዊ እግዚአብሔር ሆይ ይቅር በለን፡፡',
        english: 'Holy and eternal God, forgive us.',
      ),
      StationLine(
        id: 'S11-06',
        role: 'PD',
        amharic:
            'እናንተ ሕዝብ እኔ የእናንተን ኃጢአት ይቅር ብያለሁ፣ ነገር ግን ለሚያድን እግዚአብሔር መስቀል አዘጋጃችሁት፤',
        english:
            'My people, I have forgiven your sins, yet you have prepared a cross for the God who saves;',
      ),
      StationLine(
        id: 'S11-07',
        role: 'PE',
        amharic: 'ቅዱስና ዘላለማዊ እግዚአብሔር ሆይ ይቅር በለን፡፡',
        english: 'Holy and eternal God, forgive us.',
      ),
      StationLine(
        id: 'S11-08',
        role: 'PD',
        amharic:
            'እኔ በጥምቀት በኩል የእግዚአብሔር ልጅ አድረግኳችሁ ግን አናንተ እኔን ለሞት አሳልፋችሁ ሰጥታችሁኛል፤',
        english:
            'Through baptism I made you children of God, but you handed me over to death;',
      ),
      StationLine(
        id: 'S11-09',
        role: 'PE',
        amharic: 'ቅዱስና ዘላለማዊ እግዚአብሔር ሆይ ይቅር በለን፡፡',
        english: 'Holy and eternal God, forgive us.',
      ),
      StationLine(
        id: 'S11-10',
        role: 'PD',
        amharic: 'እኔ እናንተን ሥጋና ደም አጠገብኋችሁ፣ ግን እናንተ እኔን መራራ ሆምጣጤ አጠጣችሁኝ፡፡',
        english:
            'I fed you with my flesh and blood, but you gave me bitter vinegar to drink.',
      ),
      StationLine(
        id: 'S11-11',
        role: 'PE',
        amharic: 'ቅዱስና ዘላለማዊ እግዚአብሔር ሆይ ይቅር በለን፡፡',
        english: 'Holy and eternal God, forgive us.',
      ),
      StationLine(
        id: 'S11-12',
        role: 'PD',
        amharic: 'አባታችን ሆይ…\nጸጋ የመላሽ ማርያም…\nለአብ፣ ለወልድና…',
        english:
            'Our Father…\nHail Mary, full of grace…\nGlory be to the Father, and to the Son…',
      ),
      StationLine(
        id: 'S11-13',
        role: 'PD',
        amharic: 'ጌታችን ሆይ ማረን፡፡',
        english: 'Our Lord, have mercy on us.',
      ),
      StationLine(
        id: 'S11-14',
        role: 'PE',
        amharic: 'ማረን፡፡',
        english: 'Have mercy on us.',
      ),
      StationLine(
        id: 'S11-15',
        role: 'ALL',
        isHymn: true,
        amharic:
            'ላልቅስ ላልቅስ ካንቺ ጋራ\nነፍሴ ሳለች ሳላባራ\nስለ ክርስቶስ መከራ፡፡\nቅድስት እናት ለዘላለም…',
        english:
            '[Traditional Passion hymn / song of the Cross — or an alternate song of the Passion]',
      ),
    ],
  ),

  // ── Station 12 ─────────────────────────────────────────────────────────────
  StationGroup(
    type: 'station',
    number: 12,
    titleEn: 'Jesus dies on the cross',
    titleAm: 'ኢየሱስ በመስቀል ላይ ሞተ',
    imageAssetPath: 'assets/images/stations/station_12.webp',
    lines: [
      StationLine(
        id: 'S12-01',
        role: 'PD',
        amharic: 'ኢየሱስ በመስቀል ላይ ተቸንክሮ ሞተ፡፡ ክርስቶስ ሆይ እንሰግድልሃለን፡፡',
        english: 'Jesus dies on the cross. We adore you, O Christ.',
      ),
      StationLine(
        id: 'S12-02',
        role: 'PE',
        amharic: 'በተቀደሰ መስቀል ዓለምን ያዳንህ አንተ ነህና እንሰግድልሃለን እናመሰግንሃለን፡፡',
        english:
            'Because by your holy cross you have redeemed the world, we adore you and give you thanks.',
      ),
      StationLine(
        id: 'S12-03A',
        role: 'PD',
        alternativeGroup: 'A',
        amharic:
            'ከሉቃስ ወንጌል 23:44-46\nስድስት ሰዓትም ያህል ነበረ፤ ጨለማም እስከ ዘጠኝ ሰዓት በምድረ ሁሉ ላይ ሆነ፡፡ ፀሐይም ጨለመ፡፡ የቤተ መቅደስም መጋረጃ ከመካከሉ ተቀደደ፡፡ ኢየሱስ በታላቅ ድምጽ ጮኾ አባት ሆይ ነፍሴን በእጅህ አደራ እሰጣለሁ አለ፡፡ ይህም ብሎ ነፍሱን ሰጠ፡፡',
        english:
            'From the Gospel of Luke 23:44-46\nIt was now about the sixth hour, and darkness came over the whole land until the ninth hour; the sun was darkened. And the curtain of the temple was torn in two. Then Jesus, crying out in a loud voice, said, "Father, into your hands I commend my spirit." And having said this, he breathed his last.',
      ),
      StationLine(
        id: 'S12-03B',
        role: 'PD',
        alternativeGroup: 'B',
        amharic:
            'ከዮሐንስ ወንጌል 3:14-15\nሙሴም በምድረ በዳ እባብን እንደሰቀለ፣ እንዲሁ በእርሱ የሚያምን ሁሉ የዘላለምን ሕይወት እንዲኖረው እንጂ እንዳይጠፋ የሰው ልጅ ይሰቀል ይገበዋል፡፡',
        english:
            'From the Gospel of John 3:14-15\nAs Moses lifted up the serpent in the wilderness, so must the Son of Man be lifted up, so that everyone who believes in him may not perish but have eternal life.',
      ),
      StationLine(
        id: 'S12-04',
        role: 'PD',
        amharic:
            'ለኃጢአተኞች መሥዋዕት የሆንክ ኢየሱስ ሆይ ማረን ብለን እንጸልይ፡-\nይኸውላችሁ! አዳኝ መድኃኒት የሆነው ኢየሱስ የተሸከመውን የእንጨት መስቀል፡፡',
        english:
            'Let us pray, saying: Jesus, sacrifice for sinners, have mercy on us.\nBehold the wooden cross borne by Jesus, our Savior and healer.',
      ),
      StationLine(
        id: 'S12-05',
        role: 'PE',
        amharic: 'ለኃጢአተኞች መሥዋዕት የሆንክ ኢየሱስ ሆይ ማረን፡፡',
        english: 'Jesus, sacrifice for sinners, have mercy on us.',
      ),
      StationLine(
        id: 'S12-06',
        role: 'PD',
        amharic: 'ባንተ ለሚያምኑት መድኃኒት የሆንክ ኢየሱስ ሆይ ማረን፤',
        english: 'Jesus, healing for all who believe in you, have mercy on us;',
      ),
      StationLine(
        id: 'S12-07',
        role: 'PE',
        amharic: 'ለኃጢአተኞች መሥዋዕት የሆንክ ሆይ ማረን፡፡',
        english: 'Jesus, sacrifice for sinners, have mercy on us.',
      ),
      StationLine(
        id: 'S12-08',
        role: 'PD',
        amharic: 'አንተን አምነው ለሞቱት ተስፋ የሆንክ ኢየሱስ ሆይ ማረን፤',
        english:
            'Jesus, hope of those who died believing in you, have mercy on us;',
      ),
      StationLine(
        id: 'S12-09',
        role: 'PE',
        amharic: 'ለኃጢአተኞች መሥዋዕት የሆንክ ኢየሱስ ሆይ ማረን፡፡',
        english: 'Jesus, sacrifice for sinners, have mercy on us.',
      ),
      StationLine(
        id: 'S12-10',
        role: 'PD',
        amharic: 'ሕይወትና ትንሣኤ የሆንክ ኢየሱስ ሆይ ማረን፤',
        english: 'Jesus, our life and our resurrection, have mercy on us;',
      ),
      StationLine(
        id: 'S12-11',
        role: 'PE',
        amharic: 'ለኃጢአተኞች መሥዋዕት የሆንክ ኢየሱስ ሆይ ማረን፡፡',
        english: 'Jesus, sacrifice for sinners, have mercy on us.',
      ),
      StationLine(
        id: 'S12-12',
        role: 'PD',
        amharic: 'አባታችን ሆይ…\nጸጋ የመላሽ ማርያም ሆይ…\nለአብ፣ ለወልድና…',
        english:
            'Our Father…\nHail Mary, full of grace…\nGlory be to the Father, and to the Son…',
      ),
      StationLine(
        id: 'S12-13',
        role: 'PD',
        amharic: 'ጌታችን ሆይ ማረን፡፡',
        english: 'Our Lord, have mercy on us.',
      ),
      StationLine(
        id: 'S12-14',
        role: 'PE',
        amharic: 'ማረን፡፡',
        english: 'Have mercy on us.',
      ),
      StationLine(
        id: 'S12-15',
        role: 'ALL',
        isHymn: true,
        amharic:
            'እመስቀል ሥር በተገኘሁ\nካንቺ ጋራ ዋይ በነበርሁ\nበደም እንባ በታጠብሁ፡፡\nቅድስት እናት ለዘላለም…',
        english:
            '[Traditional Passion hymn / song of the Cross — or an alternate song of the Passion]',
      ),
    ],
  ),

  // ── Station 13 ─────────────────────────────────────────────────────────────
  StationGroup(
    type: 'station',
    number: 13,
    titleEn: 'Jesus is taken down from the cross',
    titleAm: 'ኢየሱስ ከመስቀል አወረዱት',
    imageAssetPath: 'assets/images/stations/station_13.webp',
    lines: [
      StationLine(
        id: 'S13-01',
        role: 'PD',
        amharic: 'ኢየሱስን ከመስቀል አውርደው ለእናቱ አስታቀፏት፡፡ ክርስቶስ ሆይ እንሰግድልሃለን፡፡',
        english:
            'They take Jesus down from the cross and lay him in the arms of his Mother. We adore you, O Christ.',
      ),
      StationLine(
        id: 'S13-02',
        role: 'PE',
        amharic: 'በተቀደሰ መስቀል ላይ ዓለምን ያዳንህ አንተ ነህና እንሰግድልሃለን እናመስግንሃለን',
        english:
            'Because by your holy cross you have redeemed the world, we adore you and give you thanks.',
      ),
      StationLine(
        id: 'S13-03A',
        role: 'PD',
        alternativeGroup: 'A',
        amharic:
            'ከዮሐንስ ወንጌል 19:38\nከዚህ በኋላ አይሁድን ስለፈራ በስውር የኢየሱስ ደቀ መዝሙር የነበረ የአርማትያስ ዮሴፍ የኢየሱስን ሥጋ ሊወስድ ጲላጦስን ለመነ፤ ጲላጦስም ፈቀደለት፡፡ ስለዚህም መጥቶ የኢየሱስን ሥጋ ወሰደ፡፡',
        english:
            'From the Gospel of John 19:38\nAfter this, Joseph of Arimathea, who was a disciple of Jesus, though a secret one for fear of the Jews, asked Pilate for permission to take away the body of Jesus; and Pilate granted it. So he came and took away his body.',
      ),
      StationLine(
        id: 'S13-03B',
        role: 'PD',
        alternativeGroup: 'B',
        amharic:
            'ከዮሐንስ ወንጌል 7:37-38\nከበዓሉም በታላቁ በኋለኛው ቀን ኢየሱስ ቆሞ፡- ማንም የተጠማ ቢኖር ወደ እኔ ይምጣና ይጠጣ፡፡ በእኔ የሚያምን መጽሐፍ እንዳለ፣ የሕይወት ውኃ ወንዝ ከሆዱ ይፈልቃል ብሎ ጮኸ፡፡',
        english:
            'From the Gospel of John 7:37-38\nOn the last and greatest day of the feast, Jesus stood and cried out, "If anyone is thirsty, let him come to me and drink. As the Scripture has said, whoever believes in me, from within him will flow rivers of living water."',
      ),
      StationLine(
        id: 'S13-04',
        role: 'PD',
        amharic: 'እንዲህ እያልን እንጸልይ፡- የክርስቶስ ነፍስ ሆይ አጽድቂኝ፡፡',
        english: 'Let us pray, saying: Soul of Christ, sanctify me.',
      ),
      StationLine(
        id: 'S13-05',
        role: 'PE',
        amharic: 'የክርስቶስ ነፍስ ሆይ አጽድቂኝ፡፡',
        english: 'Soul of Christ, sanctify me.',
      ),
      StationLine(
        id: 'S13-06',
        role: 'PD',
        amharic: 'የክርስቶስ ሥጋ ሆይ አድነኝ፤',
        english: 'Body of Christ, save me;',
      ),
      StationLine(
        id: 'S13-07',
        role: 'PE',
        amharic: 'የክርስቶስ ሥጋ ሆይ አድነኝ፡፡',
        english: 'Body of Christ, save me.',
      ),
      StationLine(
        id: 'S13-08',
        role: 'PD',
        amharic: 'የክርስቶስ ስቃይ ሆይ አበርታኝ፤',
        english: 'Passion of Christ, strengthen me;',
      ),
      StationLine(
        id: 'S13-09',
        role: 'PE',
        amharic: 'የክርስቶስ ስቃይ ሆይ አበርታኝ፡፡',
        english: 'Passion of Christ, strengthen me.',
      ),
      StationLine(
        id: 'S13-10',
        role: 'PD',
        amharic: 'የክርስቶስ ሞት ሆይ አንጻኝ፤',
        english: 'Death of Christ, cleanse me;',
      ),
      StationLine(
        id: 'S13-11',
        role: 'PE',
        amharic: 'የክርስቶስ ሞት ሆይ አንጻኝ፡፡',
        english: 'Death of Christ, cleanse me.',
      ),
      StationLine(
        id: 'S13-12',
        role: 'PD',
        amharic: 'ከክርስቶስ ልብ የወጣ ውኃ ሆይ እጠበኝ፤',
        english: 'Water that flowed from the heart of Christ, wash me;',
      ),
      StationLine(
        id: 'S13-13',
        role: 'PE',
        amharic: 'ከክርስቶስ ልብ የወጣ ውኃ ሆይ እጠበኝ፡፡',
        english: 'Water that flowed from the heart of Christ, wash me.',
      ),
      StationLine(
        id: 'S13-14',
        role: 'PD',
        amharic: 'የኢየሱስ ደም ሆይ አበርታኝ፤',
        english: 'Blood of Jesus, strengthen me;',
      ),
      StationLine(
        id: 'S13-15',
        role: 'PE',
        amharic: 'የኢየሱስ ደም ሆይ አበርታኝ፡፡',
        english: 'Blood of Jesus, strengthen me.',
      ),
      StationLine(
        id: 'S13-16',
        role: 'PD',
        amharic: 'አባታችን ሆይ…\nጸጋ የመላሽ ማርያም…\nለአብ፣ ለወልድና…',
        english:
            'Our Father…\nHail Mary, full of grace…\nGlory be to the Father, and to the Son…',
      ),
      StationLine(
        id: 'S13-17',
        role: 'PD',
        amharic: 'ጌታችን ሆይ ማረን፡፡',
        english: 'Our Lord, have mercy on us.',
      ),
      StationLine(
        id: 'S13-18',
        role: 'PE',
        amharic: 'ማረን፡፡',
        english: 'Have mercy on us.',
      ),
      StationLine(
        id: 'S13-19',
        role: 'ALL',
        isHymn: true,
        amharic:
            'ከደናግል ሁሉ ድንግል\nእምባ ይመጣል ስላንቺ ሲል\nስለ ልጅሽም መስቀል፡፡\nቅድስት እናት ለዘላለም…',
        english:
            '[Traditional Passion hymn / song of the Cross — or an alternate song of the Passion]',
      ),
    ],
  ),

  // ── Station 14 ─────────────────────────────────────────────────────────────
  StationGroup(
    type: 'station',
    number: 14,
    titleEn: 'Jesus is buried',
    titleAm: 'ኢየሱስ ተቀበረ',
    imageAssetPath: 'assets/images/stations/station_14.webp',
    lines: [
      StationLine(
        id: 'S14-01',
        role: 'PD',
        amharic: 'ኢየሱስ ተቀበረ፡፡ ክርስቶስ ሆይ እንሰግድልሃለን፡፡',
        english: 'Jesus is laid in the tomb. We adore you, O Christ.',
      ),
      StationLine(
        id: 'S14-02',
        role: 'PE',
        amharic: 'በተቀደሰ መስቀል ዓለምን ያዳንህ አንተ ነህና እንሰግድልሃለን እናመስግንሃለን፡፡',
        english:
            'Because by your holy cross you have redeemed the world, we adore you and give you thanks.',
      ),
      StationLine(
        id: 'S14-03A',
        role: 'PD',
        alternativeGroup: 'A',
        amharic:
            'ከማቴዎስ ወንጌል 27:59-60\nዮሴፍም ሥጋውን ይዞ በንጹህ በፍታ ከፈነው፣ ከዓለት በወቀረው በአዲሱ መቃብርም አኖረው፣ በመቃብሩም ደጃፍ ታላቅ ድንጋይ አንከባሎ ሄደ፡፡',
        english:
            'From the Gospel of Matthew 27:59-60\nJoseph took the body, wrapped it in a clean linen cloth, and laid it in his own new tomb, which he had hewn out of the rock; then he rolled a great stone against the door of the tomb and went away.',
      ),
      StationLine(
        id: 'S14-03B',
        role: 'PD',
        alternativeGroup: 'B',
        amharic:
            'ከሮሜ መልዕክት 6:4\nእንግዲህ ክርስቶስ በአብ ክብር ከሙታን እንደ ተነሣ እንዲሁ እኛም በአዲስ ሕይወት እንድንመላለስ፥ ከሞቱ ጋር አንድ እንሆን ዘንድ በጥምቀት ከእርሱ ጋር ተቀበርን፡፡',
        english:
            'From the Letter to the Romans 6:4\nWe were buried with him through baptism into death, so that, just as Christ was raised from the dead by the glory of the Father, we too might walk in newness of life.',
      ),
      StationLine(
        id: 'S14-04',
        role: 'PD',
        amharic:
            'መጠመቃችን እያስታወስን ከኃጢአት ሁሉ ርቀን የክርስትና መኀላችን እናድስ፡፡ እንደ እግዚአብሔር ልጆች ሆናችሁ ኃጢአትን ትክዳላችሁን?',
        english:
            'Remembering our baptism, let us turn away from all sin and renew our baptismal promises. As children of God, do you renounce sin?',
      ),
      StationLine(
        id: 'S14-05',
        role: 'PE',
        amharic: 'አዎን እንክዳለን፡፡',
        english: 'We do.',
      ),
      StationLine(
        id: 'S14-06',
        role: 'PD',
        amharic: 'የኃጢአት ባሪያዎች እንዳትሆኑ ክፉ ዝንባሌዎቻችሁን ሁሉ ትክዳላችሁን?',
        english:
            'That you may not be slaves to sin, do you renounce all your evil inclinations?',
      ),
      StationLine(
        id: 'S14-07',
        role: 'PE',
        amharic: 'አዎን እንክዳለን፡፡',
        english: 'We do.',
      ),
      StationLine(
        id: 'S14-08',
        role: 'PD',
        amharic: 'የኃጢአት ምንጭና ምክንያት የሆነውን ሰይጣንን ትክዳላችሁን?',
        english: 'Do you renounce Satan, the source and cause of sin?',
      ),
      StationLine(
        id: 'S14-09',
        role: 'PE',
        amharic: 'አዎን እንክዳለን፡፡',
        english: 'We do.',
      ),
      StationLine(
        id: 'S14-10',
        role: 'PD',
        amharic: 'አባታችን ሆይ…\nጸጋ የመላሽ ማርያም…\nለአብ፣ ለወልድና…',
        english:
            'Our Father…\nHail Mary, full of grace…\nGlory be to the Father, and to the Son…',
      ),
      StationLine(
        id: 'S14-11',
        role: 'PD',
        amharic: 'ጌታችን ሆይ ማረን፡፡',
        english: 'Our Lord, have mercy on us.',
      ),
      StationLine(
        id: 'S14-12',
        role: 'PE',
        amharic: 'ማረን፡፡',
        english: 'Have mercy on us.',
      ),
      // Station 14 has five hymn stanzas
      StationLine(
        id: 'S14-13',
        role: 'ALL',
        isHymn: true,
        amharic:
            'ሸክሜ ይሁን የአምለክ ሞቱ\nደግሞም ርስቴ ሕማማቱ\nትዝታዬም ግርፋቱ፡፡\nቅድስት እናት ለዘላለም…',
        english:
            '[Traditional Passion hymn / song of the Cross — or an alternate song of the Passion]',
      ),
      StationLine(
        id: 'S14-14',
        role: 'ALL',
        isHymn: true,
        amharic:
            'እኔን ይውጋኝ ይውጋኝ ቁስሉ\nስክር ያርገኝ በመስቀሉ\nክብር ደሙ በሙሉ፡፡\nቅድስት እናት ለዘላለም…',
        english:
            '[Traditional Passion hymn / song of the Cross — or an alternate song of the Passion]',
      ),
      StationLine(
        id: 'S14-15',
        role: 'ALL',
        isHymn: true,
        amharic:
            'አበሳዬ ለዚያች ለእሳት\nአሳልፎ እንዳይሰጣት\nድንግል ነፍሴን ታደጊያት፡፡\nቅድስት እናት ለዘላለም…',
        english:
            '[Traditional Passion hymn / song of the Cross — or an alternate song of the Passion]',
      ),
      StationLine(
        id: 'S14-16',
        role: 'ALL',
        isHymn: true,
        amharic: 'ነፍሴ ከሥጋ ስትወጣ\nኢየሱስ ሆይ ደጉን እጣ\nስለ አናትህ እንዳላጣ\nቅድስት እናት ለዘላለም…',
        english:
            '[Traditional Passion hymn / song of the Cross — or an alternate song of the Passion]',
      ),
      StationLine(
        id: 'S14-17',
        role: 'ALL',
        isHymn: true,
        amharic:
            'ስበሰብስ አፈር ስሆን\nየነፍሴ ርስት ገነት ይሁን\nኢየሱስ ሆይ አደራህን፡፡\nቅድስት እናት ለዘላለም…',
        english:
            '[Traditional Passion hymn / song of the Cross — or an alternate song of the Passion]',
      ),
    ],
  ),
];

// ---------------------------------------------------------------------------
// CONCLUDING PRAYERS
// ---------------------------------------------------------------------------

const StationGroup concludingPrayers = StationGroup(
  type: 'concluding',
  titleEn: 'Concluding Prayers & Blessing',
  titleAm: 'መደምደሚያ ጸሎቶችና ቡራኬ',
  lines: [
    // CL-A — Before the Altar
    StationLine(
      id: 'CL-A1',
      role: 'PD',
      amharic: 'ክርስቶስ ሆይ እንሰግድልሃለን፡፡',
      english: 'We adore you, O Christ.',
    ),
    StationLine(
      id: 'CL-A2',
      role: 'PE',
      amharic: 'በተቀደሰ መስቀል ዓለምን ያዳንህ አንተ ነህና እንሰግድልሃለን እናመስግንሃለን፡፡',
      english:
          'Because by your holy cross you have redeemed the world, we adore you and give you thanks.',
    ),
    StationLine(
      id: 'CL-A3',
      role: 'PD',
      amharic:
          'ስለ ርእስ ሊቃነ ጳጳሳት ሐሳብ እናድርግ፡-\nአባታችን ሆይ…\nጸጋ የመላሽ ማርያም ሆይ…\nለአብ፣ ለወልድና…',
      english:
          'Let us pray for the intentions of the Holy Father:\nOur Father…\nHail Mary, full of grace…\nGlory be to the Father, and to the Son…',
    ),
    // CL-B — Word of St. Paul (Philippians 2:7-11)
    StationLine(
      id: 'CL-B1',
      role: 'PD',
      amharic:
          'ኢየሱስ የባርያን መልክ ይዞ ሰዉን መስሎ ሰዉ መሆኑም ባኗኗሩ ታይቶ ራሱን ዝቅ አደረገ፤ ለሞትም እስኪ ደርስ ድረስ ታዛዥ ሆኖ ራሱን አዋረደ:: ስለዚህ እግዚአብሄር አብ እጅግ አከበረዉ:: ለኢየሱስ ስም በሰማይ በምድር በሲኦልም የሚገኝ ጉልበት ሁሉ ይሰግድ ዘንድ፤ አንደበትም ሁሉ ጌታችን ኢየሱስ ክርስቶስ በእግዚአብሄር አብ ክብር ይታመን ዘንድ ከስም ሁሉ የሚበልጥ ስምን ሰጠዉ::',
      english:
          'The Word of St. Paul (Philippians 2:7-11)\nJesus emptied himself, taking the form of a servant, being born in human likeness. And being found in human form, he humbled himself, becoming obedient to death, even death on a cross. Therefore God greatly exalted him and gave him the name that is above every name, so that at the name of Jesus every knee should bow, in heaven and on earth and under the earth, and every tongue confess that Jesus Christ is Lord, to the glory of God the Father.',
    ),
    // CL-C — Concluding Prayer of the Passion
    StationLine(
      id: 'CL-C1',
      role: 'ALL',
      amharic:
          'ዓለምን ለማዳን መወለድን በድኽነት መኖርን በአይሁድ እጅ መጣልን፤ ከከዳተኛዉ ይሁዳ በመሳም አልፎ መሰጠትን መታሰርን፤ እንደ ንጹህ በግ ለመስዋዕት መጎተትን፤ ማሰርን ወዘተ… ። ከአብና ከመንፈስ ቅዱስ ጋራ ለዘለዓለም የምትኖርና የምትነግሥ አምላክ ሆይ ስለነዚህ እጅግ ስለተቀደሱት ሕማማትህ ስለ ቅዱስ መስቀልህና ስለሞትህም ከገሃነም ሥቃዮች ሠዉረን። አሜን።',
      english:
          'O God, to save the world you willed to be born, to live in poverty, and to be handed over; to be betrayed by the kiss of the traitor Judas and to be bound; to be dragged like an innocent lamb to sacrifice; and to endure all your holy sufferings. You live and reign with the Father and the Holy Spirit, God forever. By these most holy sufferings, by your holy cross and your death, deliver us from the torments of hell, and bring us to the place where you brought the thief crucified at your right hand. Amen.',
    ),
    // CL-D — Closing Prayer
    StationLine(
      id: 'CL-D1',
      role: 'PD',
      amharic:
          'እንጸልይ\nሁሉን የምትችል አምላክ ሆይ፣ ለሰው የዘወትር ምሳሌ እንዲሆን መድኃኒታችን ኢየሱስ ክርስቶስ ሥጋ ለብሶ የመስቀልን ስቃይ እንዲቀበል ፈቅደሃልና እኛም የትዕግስቱን ምሳሌ በመከተል ከእርሱ ጋር ከሞት ለመነሳት እንድንበቃ በእርሱ በልጅህ በጌታችን በኢየሱስ ክርስቶስ ስም እንለምንሃለን፡፡',
      english:
          'Let us pray.\nAlmighty God, you willed that our Savior Jesus Christ, taking flesh, should endure the suffering of the cross as an enduring example for all people; grant that, following the example of his patience, we may be worthy to rise with him from death. We ask this in the name of your Son, our Lord Jesus Christ.',
    ),
    StationLine(id: 'CL-D2', role: 'PE', amharic: 'አሜን፡፡', english: 'Amen.'),
    StationLine(
      id: 'CL-D3',
      role: 'PD',
      amharic:
          'የክርስቶስ ውርደትና ሕማማት ተካፋዮች የሆናችሁ ሁላችሁ የትንሣኤውም ተሳታፊዎች እንድትሆኑ ያብቃችሁ፡፡',
      english:
          'May he enable all of you who share in the humiliation and passion of Christ to share also in his resurrection.',
    ),
    StationLine(id: 'CL-D4', role: 'PE', amharic: 'አሜን፡፡', english: 'Amen.'),
    // CL-E — Blessing
    StationLine(
      id: 'CL-E1',
      role: 'PD',
      amharic: 'ሁሉን የሚችል እግዚአብሔር አብ፣ ወልድና መንፈስ ቅዱስ ይባርካችሁ፡፡',
      english:
          'May almighty God bless you: the Father, and the Son, and the Holy Spirit.',
    ),
    StationLine(id: 'CL-E2', role: 'PE', amharic: 'አሜን፡፡', english: 'Amen.'),
  ],
);

// ---------------------------------------------------------------------------
// ALL GROUPS (for sequential navigation)
// ---------------------------------------------------------------------------

List<StationGroup> get allStationGroups => [
  openingPrayers,
  ...stations,
  concludingPrayers,
];
