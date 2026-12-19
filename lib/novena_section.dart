import 'package:flutter/material.dart';
import 'package:operation_001/controllers/language_controller.dart';
import 'package:operation_001/controllers/saint_of_the_day_controller.dart';
import 'package:operation_001/l10n/app_localizations.dart';
import 'package:operation_001/lesson_navigator.dart';
import 'package:operation_001/models/lesson_block.dart';
import 'package:operation_001/novena_combo.dart';
import 'package:operation_001/novena_detail_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:operation_001/screens/saints_directory_screen.dart';
import 'package:operation_001/theme_tokens.dart';
import 'package:operation_001/widgets/app_toast.dart';
import 'package:operation_001/widgets/arch_window_frame.dart';
import 'package:operation_001/widgets/folio_lesson_card.dart';
// import 'package:operation_001/widgets/manuscript_folio_card.dart'; // Uncomment to switch card style
// import 'package:operation_001/widgets/open_book_spread_card.dart'; // Uncomment to switch card style
// import 'package:operation_001/widgets/prayer_booklet_card.dart'; // Uncomment to switch card style (BookletLessonCard)
import 'package:operation_001/widgets/saint_of_the_day_card.dart';

const List<String> _kEthiopicFallbacks = [
  'Noto Sans Ethiopic',
  'Abyssinica SIL',
  'Kefa',
];

class NovenaSection extends StatefulWidget {
  final VoidCallback? onNovenaChanged;

  const NovenaSection({super.key, this.onNovenaChanged});

  static final List<NovenaCombo> spiritualLessons = [
    NovenaCombo(
      text: 'The Trinity: One God in Three Persons',
      titleAm: 'ቅድስት ሥላሴ፦ በሦስት አካላት አንድ አምላክ',
      imagePath: 'assets/Catechism/ethio_holy.jpg',
      category: 'Catechism',
      tags: ['Trinity', 'God', 'Creed'],
      jsonAsset: 'assets/json/lessons/trinity_one_god_three_persons.json',
    ),
    NovenaCombo(
      text: 'The Incarnation and Redemption',
      titleAm: 'ሥጋ መልበስና ቤዛነት',
      imagePath: 'assets/Catechism/The Incarnation and Redemption.jpg',
      category: 'Catechism',
      tags: ['Jesus', 'Salvation', 'Incarnation'],
      jsonAsset: 'assets/json/lessons/incarnation_and_redemption.json',
    ),
    NovenaCombo(
      text: 'The Apostles’ Creed: Summary of Faith',
      titleAm: 'የሐዋርያት ጸሎተ ሃይማኖት፦ የእምነት ማጠቃለያ',
      imagePath: 'assets/Catechism/the apostles creed.jpg',
      category: 'Catechism',
      tags: ['Creed', 'Faith', 'Doctrine'],
      jsonAsset: 'assets/json/lessons/apostles_creed_summary_of_faith.json',
    ),
    NovenaCombo(
      text: 'The Ten Commandments: God’s Moral Law',
      titleAm: 'አሥርቱ ትእዛዛት፦ የእግዚአብሔር የሥነ ምግባር ሕግ',
      imagePath: 'assets/Catechism/the ten commandments.jpg',
      category: 'Catechism',
      tags: ['Commandments', 'Morality', 'Law'],
      jsonAsset: 'assets/json/lessons/ten_commandments_gods_moral_law.json',
    ),
    NovenaCombo(
      text: 'The Beatitudes: Path to True Happiness',
      titleAm: 'ብፅዕናዎች፦ ወደ እውነተኛ ደስታ የሚወስድ መንገድ',
      imagePath: 'assets/Catechism/the beatitudes.jpg',
      category: 'Catechism',
      tags: ['Beatitudes', 'Jesus', 'Virtue'],
      jsonAsset: 'assets/json/lessons/beatitudes_path_to_true_happiness.json',
    ),
    NovenaCombo(
      text: 'Moral Conscience & Free Will',
      titleAm: 'የሥነ ምግባር ኅሊናና ነጻ ፈቃድ',
      imagePath: 'assets/Catechism/Moral Conscience & Free Will.jpg',
      category: 'Catechism',
      tags: ['Conscience', 'Morality', 'Truth'],
      jsonAsset: 'assets/json/lessons/moral_conscience_and_free_will.json',
    ),
    NovenaCombo(
      text: 'The Four Last Things: Death & Judgment',
      titleAm: 'አራቱ የመጨረሻ ነገሮች፦ ሞትና ፍርድ',
      imagePath: 'assets/Catechism/the four last things org.jpg',
      category: 'Catechism',
      jsonAsset: 'assets/json/lessons/four_last_things_death_and_judgment.json',
      tags: ['Eschatology', 'Heaven', 'Hell'],
    ),
    NovenaCombo(
      text: 'The Virtues: Theological & Cardinal',
      titleAm: 'ምግባራት፦ መለኮታዊና ዋነኛ',
      imagePath: 'assets/Catechism/The Virtues Theological  Cardinal.jpg',
      category: 'Catechism',
      jsonAsset: 'assets/json/lessons/virtues_theological_and_cardinal.json',
      tags: ['Virtues', 'Faith', 'Hope', 'Charity'],
    ),
    NovenaCombo(
      text: 'The Precepts of the Church',
      titleAm: 'የቤተ ክርስቲያን ትእዛዛት',
      imagePath: 'assets/Catechism/The Precepts of the Church.jpg',
      category: 'Catechism',
      jsonAsset: 'assets/json/lessons/precepts_of_the_church.json',
      tags: ['Church', 'Laws', 'Duty'],
    ),
    NovenaCombo(
      text: 'Prayer & The Our Father Breakdown',
      titleAm: 'ጸሎትና የአባታችን ሆይ ማብራሪያ',
      imagePath: 'assets/Catechism/Prayer and The our father breakdown.jpg',
      category: 'Catechism',
      jsonAsset: 'assets/json/lessons/prayer_and_our_father_breakdown.json',
      tags: ['Prayer', 'Lord\'s Prayer', 'Gospel'],
    ),
    NovenaCombo(
      text: 'The Divinity of Christ',
      titleAm: 'የክርስቶስ አምላክነት',
      imagePath: 'assets/Dogma/The Divinity of Christ.webp',
      category: 'Dogma',
      tags: ['Jesus', 'Divinity', 'Christology'],
      jsonAsset: 'assets/json/lessons/divinity_of_christ.json',
    ),
    NovenaCombo(
      text: 'The Real Presence in the Eucharist',
      titleAm: 'በቅዱስ ቁርባን ውስጥ እውነተኛ መገኘት',
      imagePath: 'assets/Dogma/The Real Presence in the Eucharist.jpg',
      category: 'Dogma',
      tags: ['Eucharist', 'Real Presence', 'Sacrament'],
      jsonAsset: 'assets/json/lessons/real_presence_in_the_eucharist.json',
    ),
    NovenaCombo(
      text: 'Divine Motherhood of Mary (Theotokos)',
      titleAm: 'የማርያም እመ አምላክነት (ቴዎቶኮስ)',
      imagePath: 'assets/Dogma/Theotokos.jpg',
      category: 'Dogma',
      tags: ['Mary', 'Theotokos', 'Marian Dogma'],
      jsonAsset: 'assets/json/lessons/divine_motherhood_of_mary.json',
    ),
    NovenaCombo(
      text: 'The Perpetual Virginity of Mary',
      titleAm: 'የማርያም ዘላለማዊ ድንግልና',
      imagePath: 'assets/Dogma/Perpetual Virginity of Mary.jpg',
      category: 'Dogma',
      tags: ['Mary', 'Virginity', 'Marian Dogma'],
      jsonAsset: 'assets/json/lessons/perpetual_virginity_of_mary.json',
    ),
    NovenaCombo(
      text: 'The Immaculate Conception of Mary',
      titleAm: 'የማርያም ንጽሕት ጽንሰት',
      imagePath: 'assets/Dogma/The Immaculate Conception of Mary.jpg',
      category: 'Dogma',
      tags: ['Mary', 'Immaculate Conception', 'Grace'],
      jsonAsset: 'assets/json/lessons/immaculate_conception_of_mary.json',
    ),
    NovenaCombo(
      text: 'The Assumption of Mary into Heaven',
      titleAm: 'የማርያም ወደ ሰማይ ዕርገት',
      imagePath: 'assets/Dogma/The Assumption of Mary into Heaven.jpg',
      category: 'Dogma',
      tags: ['Mary', 'Assumption', 'Heaven'],
      jsonAsset: 'assets/json/lessons/assumption_of_mary.json',
    ),
    NovenaCombo(
      text: 'Papal Infallibility & Church Authority',
      titleAm: 'የርእሰ ሊቃነ ጳጳሳት የማይሳሳትነትና የቤተ ክርስቲያን ሥልጣን',
      imagePath: 'assets/Dogma/Papal Infallibility & Church Authority.jpg',
      category: 'Dogma',
      tags: ['Pope', 'Magisterium', 'Authority'],
      jsonAsset:
          'assets/json/lessons/papal_infallibility_and_church_authority.json',
    ),
    NovenaCombo(
      text: 'Original Sin and Human Nature',
      titleAm: 'የመጀመሪያው ኃጢአትና የሰው ተፈጥሮ',
      imagePath: 'assets/Dogma/Original Sin and Human Nature.jpg',
      category: 'Dogma',
      tags: ['Sin', 'Grace', 'Humanity'],
      jsonAsset: 'assets/json/lessons/original_sin_and_human_nature.json',
    ),
    NovenaCombo(
      text: 'Salvation through Jesus Christ',
      titleAm: 'በኢየሱስ ክርስቶስ የሚገኝ ድኅነት',
      imagePath: 'assets/Dogma/Salvation through Jesus Christ.jpg',
      category: 'Dogma',
      tags: ['Salvation', 'Cross', 'Grace'],
      jsonAsset: 'assets/json/lessons/salvation_through_jesus_christ.json',
    ),
    NovenaCombo(
      text: 'The Resurrection of the Body',
      titleAm: 'የሥጋ ትንሣኤ',
      imagePath: 'assets/Dogma/The resurrection of the body (2).jpg',
      category: 'Dogma',
      tags: ['Resurrection', 'Eschatology', 'Hope'],
      jsonAsset: 'assets/json/lessons/resurrection_of_the_body.json',
    ),
    NovenaCombo(
      text: 'Sacred Heart Apparition to St. Margaret Mary',
      titleAm: 'የቅዱስ ልብ መገለጥ ለቅድስት ማርጋሬት ማርያም',
      imagePath:
          'assets/Marian & Sacred Apparitions/Sacred Heart Apparition to St. Margaret Mary.jpg',
      category: 'Apparitions',
      tags: ['Sacred Heart', 'Jesus', 'Revelation'],
      jsonAsset:
          'assets/json/lessons/sacred_heart_apparition_to_st_margaret_mary.json',
    ),
    NovenaCombo(
      text: 'Our Lady of Guadalupe (Mexico, 1531)',
      titleAm: 'የጓዳሉፔ እመቤታችን (ሜክሲኮ፣ 1531)',
      imagePath: 'assets/Marian & Sacred Apparitions/Our Lady of Guadalupe.jpg',
      category: 'Apparitions',
      tags: ['Guadalupe', 'Mary', 'Apparition'],
      jsonAsset: 'assets/json/lessons/our_lady_of_guadalupe_mexico_1531.json',
    ),
    NovenaCombo(
      text: 'Our Lady of the Miraculous Medal (France, 1830)',
      titleAm: 'የተአምራዊ ሜዳሊያ እመቤታችን (ፈረንሳይ፣ 1830)',
      imagePath:
          'assets/Marian & Sacred Apparitions/our lady of miracles medal.jpg',
      category: 'Apparitions',
      tags: ['Miraculous Medal', 'Mary', 'Medal'],
      jsonAsset:
          'assets/json/lessons/our_lady_of_the_miraculous_medal_france_1830.json',
    ),
    NovenaCombo(
      text: 'Our Lady of Lourdes (France, 1858)',
      titleAm: 'የሉርድ እመቤታችን (ፈረንሳይ፣ 1858)',
      imagePath: 'assets/Marian & Sacred Apparitions/Our Lady of Lourdes.jpg',
      category: 'Apparitions',
      tags: ['Lourdes', 'Mary', 'Healing'],
      jsonAsset: 'assets/json/lessons/our_lady_of_lourdes_france_1858.json',
    ),
    NovenaCombo(
      text: 'Our Lady, Undoer of Knots (Germany, 1700)',
      titleAm: 'ቋጠሮ ፈቺዋ እመቤታችን (ጀርመን፣ 1700)',
      imagePath:
          'assets/Marian & Sacred Apparitions/Our Lady, Undoer of Knots.jpg',
      category: 'Apparitions',
      tags: ['Undoer of Knots', 'Mary', 'Devotion'],
      jsonAsset:
          'assets/json/lessons/our_lady_undoer_of_knots_germany_1700.json',
    ),
    NovenaCombo(
      text: 'Our Lady of Fátima (Portugal, 1917)',
      titleAm: 'የፋጢማ እመቤታችን (ፖርቱጋል፣ 1917)',
      imagePath: 'assets/Marian & Sacred Apparitions/our lady of fatima.jpg',
      category: 'Apparitions',
      tags: ['Fatima', 'Rosary', 'Apparition'],
      jsonAsset: 'assets/json/lessons/our_lady_of_fatima_portugal_1917.json',
    ),
    NovenaCombo(
      text: 'Divine Mercy Apparition to St. Faustina',
      titleAm: 'የመለኮታዊ ምሕረት መገለጥ ለቅድስት ፎስቲና',
      imagePath:
          'assets/Marian & Sacred Apparitions/Divine Mercy Apparition to St. Faustina.jpg',
      category: 'Apparitions',
      tags: ['Divine Mercy', 'Jesus', 'St Faustina'],
      jsonAsset:
          'assets/json/lessons/divine_mercy_apparition_to_st_faustina.json',
    ),
    NovenaCombo(
      text: 'Our Lady of Loreto (Italy, Holy House)',
      titleAm: 'የሎሬቶ እመቤታችን (ጣሊያን፣ ቅዱስ ቤት)',
      imagePath: 'assets/Marian & Sacred Apparitions/our lady of loreto.jpg',
      category: 'Apparitions',
      tags: ['Loreto', 'Mary', 'Holy House'],
      jsonAsset: 'assets/json/lessons/our_lady_of_loreto_holy_house_italy.json',
    ),
    NovenaCombo(
      text: 'Our Lady of Mount Carmel & the Scapular (England, 1251)',
      titleAm: 'የቀርሜሎስ ተራራ እመቤታችንና ስካፑላር (እንግሊዝ፣ 1251)',
      imagePath: 'assets/Marian & Sacred Apparitions/our lady of scapular.jpg',
      category: 'Apparitions',
      tags: ['Mount Carmel', 'Scapular', 'Mary', 'Apparition'],
      jsonAsset:
          'assets/json/lessons/our_lady_of_mount_carmel_scapular_england_1251.json',
    ),
    NovenaCombo(
      text: 'Our Lady of the Rosary (Pompei & Lepanto)',
      titleAm: 'የቅዱስ መቁጠሪያ እመቤታችን (ፖምፔይና ሌፓንቶ)',
      imagePath: 'assets/Marian & Sacred Apparitions/our lady of rosary.jpg',
      category: 'Apparitions',
      tags: ['Rosary', 'Mary', 'Victories'],
      jsonAsset:
          'assets/json/lessons/our_lady_of_the_rosary_pompeii_and_lepanto.json',
    ),
    NovenaCombo(
      text: 'Our Lady, Help of Christians (Don Bosco Devotion)',
      titleAm: 'የክርስቲያኖች ረዳት እመቤታችን (የዶን ቦስኮ ጸሎት)',
      imagePath: 'assets/Marian & Sacred Apparitions/our lady of help.jpg',
      category: 'Apparitions',
      tags: ['Help of Christians', 'Mary', 'Protection'],
      jsonAsset: 'assets/json/lessons/our_lady_help_of_christians.json',
    ),
    NovenaCombo(
      text: 'Advent: Preparation & Hope',
      titleAm: 'አድቬንት፦ ዝግጅትና ተስፋ',
      imagePath: 'assets/Liturgical Year/advent.jpg',
      category: 'Liturgical',
      jsonAsset: 'assets/json/lessons/advent_preparation_and_hope.json',
      tags: ['Advent', 'Season', 'Hope'],
    ),
    NovenaCombo(
      text: 'Christmas: The Word Made Flesh',
      titleAm: 'ገና፦ ቃል ሥጋ ሆነ',
      imagePath: 'assets/Liturgical Year/christmas.jpg',
      category: 'Liturgical',
      jsonAsset: 'assets/json/lessons/christmas_the_word_made_flesh.json',
      tags: ['Christmas', 'Incarnation', 'Nativity'],
    ),
    NovenaCombo(
      text: 'Epiphany & Baptism of the Lord',
      titleAm: 'ኤጲፋንያና የጌታ ጥምቀት',
      imagePath: 'assets/Liturgical Year/Baptism.jpg',
      category: 'Liturgical',
      jsonAsset: 'assets/json/lessons/epiphany_and_baptism_of_the_lord.json',
      tags: ['Epiphany', 'Magi', 'Baptism'],
    ),
    NovenaCombo(
      text: 'Lent: Conversion & Fasting',
      titleAm: 'ዐቢይ ጾም፦ ልብ መመለስና ጾም',
      imagePath: 'assets/Liturgical Year/Lent.jpg',
      category: 'Liturgical',
      jsonAsset: 'assets/json/lessons/lent_conversion_and_fasting.json',
      tags: ['Lent', 'Fasting', 'Penance'],
    ),
    NovenaCombo(
      text: 'Ash Wednesday',
      titleAm: 'የዐመድ ረቡዕ',
      imagePath: 'assets/Liturgical Year/Ash Wednesday.jpg',
      category: 'Liturgical',
      jsonAsset: 'assets/json/lessons/ash_wednesday.json',
      tags: ['Ash Wednesday', 'Lent', 'Repentance'],
    ),
    NovenaCombo(
      text: 'Holy Thursday & Good Friday: Lord\'s Passion',
      titleAm: 'ጸሎተ ሐሙስና ስቅለት፦ የጌታ ሕማማት',
      imagePath: 'assets/Liturgical Year/Good Friday.jpg',
      category: 'Liturgical',
      jsonAsset: 'assets/json/lessons/holy_thursday_and_good_friday.json',
      tags: ['Holy Week', 'Passion', 'Cross'],
    ),
    NovenaCombo(
      text: 'Easter Season: He Is Risen!',
      titleAm: 'የትንሣኤ ወቅት፦ ተነሥቷል!',
      imagePath: 'assets/Liturgical Year/He is Risen.jpg',
      category: 'Liturgical',
      jsonAsset: 'assets/json/lessons/easter_season_he_is_risen.json',
      tags: ['Easter', 'Resurrection', 'Victory'],
    ),
    NovenaCombo(
      text: 'Pentecost: Descent of the Holy Spirit',
      titleAm: 'ጰንጠቆስጤ፦ የመንፈስ ቅዱስ መውረድ',
      imagePath:
          'assets/Liturgical Year/Pentecost Descent of the Holy Spirit.jpg',
      category: 'Liturgical',
      jsonAsset:
          'assets/json/lessons/pentecost_descent_of_the_holy_spirit.json',
      tags: ['Pentecost', 'Holy Spirit', 'Church'],
    ),
    NovenaCombo(
      text: 'Ordinary Time: Daily Discipleship',
      titleAm: 'የዘወትር ወቅት፦ ዕለታዊ ደቀ መዝሙርነት',
      imagePath: 'assets/Liturgical Year/discipleship.jpg',
      category: 'Liturgical',
      jsonAsset: 'assets/json/lessons/ordinary_time_daily_discipleship.json',
      tags: ['Ordinary Time', 'Growth', 'Discipleship'],
    ),
    NovenaCombo(
      text: 'Solemnity of Christ the King',
      titleAm: 'የክርስቶስ ንጉሥ በዓል',
      imagePath: 'assets/Liturgical Year/christ the king.jpg',
      category: 'Liturgical',
      jsonAsset: 'assets/json/lessons/solemnity_of_christ_the_king.json',
      tags: ['Christ the King', 'Solemnity', 'Kingdom'],
    ),
    NovenaCombo(
      text: 'The Holy Mass Explained',
      titleAm: 'የቅዱስ ቅዳሴ ማብራሪያ',
      imagePath: 'assets/Devotions & Sacraments/holy mass.jpg',
      category: 'Devotions',
      jsonAsset: 'assets/json/lessons/holy_mass_explained.json',
      tags: ['Mass', 'Eucharist', 'Liturgy'],
    ),
    NovenaCombo(
      text: 'Sacrament of Reconciliation',
      titleAm: 'ምስጢረ ንስሐ',
      imagePath: 'assets/Devotions & Sacraments/reconcillation.jpg',
      category: 'Devotions',
      jsonAsset: 'assets/json/lessons/sacrament_of_reconciliation.json',
      tags: ['Confession', 'Sacrament', 'Forgiveness'],
    ),
    NovenaCombo(
      text: 'Sacrament of Marriage',
      titleAm: 'ምስጢረ ተክሊል',
      imagePath: 'assets/Devotions & Sacraments/The Sacrament Of Marriage.jpg',
      category: 'Devotions',
      jsonAsset: 'assets/json/lessons/sacrament_of_marriage.json',
      tags: ['Marriage', 'Family', 'Sacrament'],
    ),
    NovenaCombo(
      text: 'Sacraments of Baptism & Confirmation',
      titleAm: 'ምስጢረ ጥምቀትና ምስጢረ ሜሮን',
      imagePath: 'assets/Devotions & Sacraments/baptism and confirmation.jpg',
      category: 'Devotions',
      jsonAsset: 'assets/json/lessons/baptism_and_confirmation.json',
      tags: ['Baptism', 'Confirmation', 'Sacrament'],
    ),
    NovenaCombo(
      text: 'Anointing of the Sick & Holy Orders',
      titleAm: 'የሕሙማን ቅባትና ምስጢረ ክህነት',
      imagePath: 'assets/Devotions & Sacraments/holy order.jpg',
      category: 'Devotions',
      jsonAsset: 'assets/json/lessons/anointing_and_holy_orders.json',
      tags: ['Anointing', 'Priesthood', 'Sacrament'],
    ),
    NovenaCombo(
      text: 'Eucharistic Adoration & Holy Hour',
      titleAm: 'የቅዱስ ቁርባን ስግደትና ቅዱስ ሰዓት',
      imagePath: 'assets/Devotions & Sacraments/Adoration.jpg',
      category: 'Devotions',
      jsonAsset: 'assets/json/lessons/eucharistic_adoration.json',
      tags: ['Adoration', 'Monstrance', 'Prayer'],
    ),
    NovenaCombo(
      text: 'Stations of the Cross',
      titleAm: 'የመስቀል መንገድ',
      imagePath: 'assets/Devotions & Sacraments/stations o the cross.jpg',
      category: 'Devotions',
      jsonAsset: 'assets/json/lessons/stations_of_the_cross.json',
      tags: ['Stations', 'Passion', 'Lent'],
    ),
    NovenaCombo(
      text: 'Scapulars',
      titleAm: 'ስካፑላሮች',
      imagePath: 'assets/Devotions & Sacraments/scapular.jpg',
      category: 'Devotions',
      jsonAsset: 'assets/json/lessons/scapulars.json',
      tags: ['Sacramentals', 'Scapular', 'Devotion'],
    ),
    NovenaCombo(
      text: 'Catechism of the Catholic Church (Vatican Archive)',
      imagePath: 'assets/vatican png.jpg',
      category: 'Online Resources',
      isOnline: true,
      webUrl: 'https://www.vatican.va/archive/ENG0015/_INDEX.HTM',
      tags: ['Vatican', 'Catechism', 'CCC'],
    ),
    NovenaCombo(
      text: 'Papal Encyclicals & Vatican Documents',
      imagePath: 'assets/ethiopian/apostles creed.jpg',
      category: 'Online Resources',
      isOnline: true,
      webUrl: 'https://www.vatican.va/content/vatican/en.html',
      tags: ['Vatican', 'Pope', 'Documents'],
    ),
    NovenaCombo(
      text: 'USCCB Daily Mass Readings & Bible',
      imagePath:
          'assets/United_States_Conference_of_Catholic_Bishops.svg (1).webp',
      category: 'Online Resources',
      isOnline: true,
      webUrl: 'https://www.usccb.org/bible/readings',
      tags: ['USCCB', 'Readings', 'Bible'],
    ),
    NovenaCombo(
      text: 'Catholic Answers Q&A Library',
      imagePath: 'assets/CA.png',
      category: 'Online Resources',
      isOnline: true,
      webUrl: 'https://www.catholic.com',
      tags: ['Apologetics', 'Questions', 'Catholic Answers'],
    ),
    NovenaCombo(
      text: 'EWTN Catholic Library & Saints Wisdom',
      imagePath: 'assets/EWTN.jpeg',
      category: 'Online Resources',
      isOnline: true,
      webUrl: 'https://www.ewtn.com/catholicism/library',
      tags: ['EWTN', 'Library', 'Saints'],
    ),
    NovenaCombo(
      text: 'Word on Fire Daily Articles & Reflections',
      imagePath: 'assets/bible reading.jpg',
      category: 'Online Resources',
      isOnline: true,
      webUrl: 'https://www.wordonfire.org',
      tags: ['Word on Fire', 'Articles', 'Theology'],
    ),
    NovenaCombo(
      text: 'New Advent Patristics & Catholic Encyclopedia',
      imagePath: 'assets/church interior.jpeg',
      category: 'Online Resources',
      isOnline: true,
      webUrl: 'https://www.newadvent.org',
      tags: ['New Advent', 'Encyclopedia', 'Fathers'],
    ),
    NovenaCombo(
      text: 'Catholic Social Teaching Guidelines (USCCB)',
      imagePath: 'assets/holy family.jpg',
      category: 'Online Resources',
      isOnline: true,
      webUrl:
          'https://www.usccb.org/beliefs-and-teachings/what-we-believe/catholic-social-teaching',
      tags: ['Social Teaching', 'Justice', 'USCCB'],
    ),
    NovenaCombo(
      text: 'Liturgy of the Hours (Universalis / Divine Office)',
      imagePath: 'assets/morning offering.jpg',
      category: 'Online Resources',
      isOnline: true,
      webUrl: 'https://universalis.com',
      tags: ['Liturgy of Hours', 'Breviary', 'Prayer'],
    ),
    NovenaCombo(
      text: 'Vatican News & Global Catholic Updates',
      imagePath: 'assets/vatican png.jpg',
      category: 'Online Resources',
      isOnline: true,
      webUrl: 'https://www.vaticannews.va/en.html',
      tags: ['News', 'Vatican', 'Global'],
    ),
  ];

  static const List<NovenaCombo> novenaTitles = [
    NovenaCombo(
      text: 'Divine Mercy Chaplet',
      imagePath: 'assets/img_3.png',
      category: 'Novena',
    ),
    NovenaCombo(
      text: 'Novena to the Sacred Heart of Jesus',
      imagePath: 'assets/SacredHeart.jpg',
      category: 'Novena',
    ),
    NovenaCombo(
      text: 'Arch Angel Michael',
      imagePath: 'assets/Michael.jpg',
      category: 'Novena',
    ),
    NovenaCombo(
      text: 'Holy Trinity',
      imagePath: 'assets/Trinity.jpg',
      category: 'Novena',
    ),
    NovenaCombo(
      text: 'Pentecost',
      imagePath: 'assets/Pentecost.jpg',
      category: 'Novena',
    ),
    NovenaCombo(
      text: 'Pope Leo',
      imagePath: 'assets/Leo.jpg',
      category: 'Novena',
    ),
    NovenaCombo(
      text: 'Novena to Our Lady of Loreto',
      imagePath: 'assets/Marian & Sacred Apparitions/our lady of loreto.jpg',
      category: 'Novena',
    ),
    NovenaCombo(
      text: 'Novena to Our Lady of Lourdes',
      imagePath: 'assets/Marian & Sacred Apparitions/Our Lady of Lourdes.jpg',
      category: 'Novena',
    ),
  ];

  @override
  State<NovenaSection> createState() => _NovenaSectionState();
}

class _NovenaSectionState extends State<NovenaSection> {
  String selectedCategory = 'All';
  final ScrollController _lessonsScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    SaintOfTheDayController.instance.initialize();
  }

  @override
  void dispose() {
    _lessonsScrollController.dispose();
    super.dispose();
  }

  static const List<String> categories = [
    'All',
    'Catechism',
    'Dogma',
    'Saints',
    'Apparitions',
    'Liturgical',
    'Devotions',
    'Online Resources',
  ];

  static const Map<String, String> categoryAmharicMap = {
    'All': 'ሁሉም',
    'Catechism': 'ቀኖና ትምህርት',
    'Dogma': 'ዶግማ',
    'Saints': 'ቅዱሳን',
    'Apparitions': 'ተአምራት',
    'Liturgical': 'ሥርዓተ ጸሎት',
    'Devotions': 'ዕለታዊ ጸሎቶች',
    'Online Resources': 'የድረ-ገጽ ምንጮች',
  };

  List<NovenaCombo> get spiritualLessons => NovenaSection.spiritualLessons;
  List<NovenaCombo> get novenaTitles => NovenaSection.novenaTitles;

  List<NovenaCombo> get filteredLessons {
    if (selectedCategory == 'All') return spiritualLessons;
    return spiritualLessons
        .where((item) => item.category == selectedCategory)
        .toList();
  }

  Future<void> _handleItemTap(BuildContext context, NovenaCombo item) async {
    final url = item.webUrl;
    if (item.isOnline && url != null && url.isNotEmpty) {
      final uri = Uri.tryParse(url);
      if (uri == null) return;

      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        final l10n = AppLocalizations.of(context);
        AppToast.error(context, l10n.couldNotOpenLink(item.text));
      }
      return;
    }

    final isLesson = spiritualLessons.contains(item);
    if (isLesson) {
      await _openLessonDetail(context, item);
    } else {
      await _openNovenaDetail(context, item);
    }
  }

  Future<void> _openLessonDetail(BuildContext context, NovenaCombo item) async {
    await LessonNavigator.open(context, item);
  }

  Future<void> _openNovenaDetail(BuildContext context, NovenaCombo item) async {
    // FIXED: Removed the invalid 'storyText' parameter
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NovenaDetailScreen(
          title: item.text,
          novenaImage: item.imagePath,
          days: NovenaData.getDaysForTitle(item.text),
        ),
      ),
    );

    widget.onNovenaChanged?.call();
  }

  double _novenaRowHeight(BuildContext context, {required bool isAmharic}) {
    final textScaler = MediaQuery.textScalerOf(context);
    final titleLineHeight = isAmharic ? 1.5 : 1.3;
    final twoLinesTitleHeight = 2 * textScaler.scale(12.0 * titleLineHeight);
    return 162.0 + 8.0 + twoLinesTitleHeight + 14.0;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayedLessons = filteredLessons;
    final previewNovenas = novenaTitles.take(4).toList();

    return ListenableBuilder(
      listenable: LanguageController.instance,
      builder: (context, child) {
        final isAmharic = LanguageController.instance.isAmharic;
        final l10n = AppLocalizations.of(context);
        final lessonsRowH = folioRowHeight(context, isAmharic: isAmharic);
        final novenaRowH = _novenaRowHeight(context, isAmharic: isAmharic);
        final novenaTitleH =
            2 *
            MediaQuery.textScalerOf(
              context,
            ).scale(12.0 * (isAmharic ? 1.5 : 1.3));

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // SPIRITUAL LESSONS SECTION
            Container(
              width: double.infinity,
              color: theme.colorScheme.surface,
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            isAmharic ? 'መንፈሳዊ ትምህርቶች' : 'Spiritual Lessons',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onSurface,
                              fontFamilyFallback: isAmharic
                                  ? _kEthiopicFallbacks
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: () {
                            if (selectedCategory == 'Saints') {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const SaintsDirectoryScreen(),
                                ),
                              );
                              return;
                            }
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => SeeAllGridPage(
                                  title: isAmharic
                                      ? 'መንፈሳዊ ትምህርቶች'
                                      : 'Spiritual Lessons',
                                  items: filteredLessons,
                                  cardHeight: 220,
                                  onItemTap: (item) =>
                                      _handleItemTap(context, item),
                                ),
                              ),
                            );
                          },
                          icon: Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: theme.colorScheme.primary,
                          ),
                          label: Text(
                            selectedCategory == 'Saints'
                                ? (isAmharic ? 'ማውጫውን ክፈት' : 'Open Directory')
                                : (isAmharic ? 'ሁሉንም ይመልከቱ' : 'See All'),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                              fontFamilyFallback: isAmharic
                                  ? _kEthiopicFallbacks
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // CATEGORY FILTER CHIPS
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final cat = categories[index];
                        final isSelected = selectedCategory == cat;
                        final labelText = isAmharic
                            ? (categoryAmharicMap[cat] ?? cat)
                            : cat;

                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(
                              labelText,
                              style: TextStyle(
                                fontFamilyFallback: isAmharic
                                    ? _kEthiopicFallbacks
                                    : null,
                              ),
                            ),
                            selected: isSelected,
                            selectedColor:
                                theme.colorScheme.surfaceContainerHigh,
                            backgroundColor:
                                theme.colorScheme.surfaceContainerLow,
                            side: BorderSide(
                              color: isSelected
                                  ? theme.colorScheme.primary.withValues(
                                      alpha: 0.55,
                                    )
                                  : theme.colorScheme.outlineVariant,
                            ),
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontFamilyFallback: isAmharic
                                  ? _kEthiopicFallbacks
                                  : null,
                            ),
                            onSelected: (selected) {
                              if (selected && selectedCategory != cat) {
                                setState(() {
                                  selectedCategory = cat;
                                });
                                if (_lessonsScrollController.hasClients) {
                                  _lessonsScrollController.animateTo(
                                    0,
                                    duration: const Duration(milliseconds: 250),
                                    curve: Curves.easeOut,
                                  );
                                }
                              }
                            },
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 15),

                  if (selectedCategory == 'Saints')
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const SaintsDirectoryScreen(),
                            ),
                          );
                        },
                        child: ListenableBuilder(
                          listenable: SaintOfTheDayController.instance,
                          builder: (context, child) {
                            final todaySaint = SaintOfTheDayController
                                .instance
                                .primaryTodaySaint;
                            return SaintOfDayCard(saint: todaySaint);
                          },
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      height: lessonsRowH,
                      child: displayedLessons.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                child: Text(
                                  l10n.noLessonsInCategory,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: theme.colorScheme.outline,
                                    fontStyle: FontStyle.italic,
                                    fontFamilyFallback: isAmharic
                                        ? _kEthiopicFallbacks
                                        : null,
                                  ),
                                ),
                              ),
                            )
                          : ListView.builder(
                              controller: _lessonsScrollController,
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: FolioCardSpec.rowHorizontalPadding,
                              ),
                              itemCount: displayedLessons.length + 1,
                              itemBuilder: (context, index) {
                                if (index == displayedLessons.length) {
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      right: FolioCardSpec.cardSpacing,
                                    ),
                                    child: FolioSeeAllCard(
                                      seeAllText: isAmharic
                                          ? 'ሁሉንም ይመልከቱ'
                                          : 'See All',
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                SeeAllGridPage(
                                                  title: isAmharic
                                                      ? 'መንፈሳዊ ትምህርቶች'
                                                      : 'Spiritual Lessons',
                                                  items: filteredLessons,
                                                  cardHeight: 220,
                                                  onItemTap: (item) =>
                                                      _handleItemTap(
                                                        context,
                                                        item,
                                                      ),
                                                ),
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                }

                                final pray = displayedLessons[index];
                                final categoryLabel = isAmharic
                                    ? (_NovenaSectionState
                                              .categoryAmharicMap[pray
                                              .category] ??
                                          pray.category)
                                    : pray.category;

                                return Padding(
                                  padding: const EdgeInsets.only(
                                    right: FolioCardSpec.cardSpacing,
                                  ),
                                  child: RepaintBoundary(
                                    child: FolioLessonCard(
                                      onTap: () =>
                                          _handleItemTap(context, pray),
                                      isAmharic: isAmharic,
                                      isOnline: pray.isOnline,
                                      ethiopicFallbacks: _kEthiopicFallbacks,
                                      category: localized(
                                        categoryLabel,
                                        pray.categoryAm,
                                      ),
                                      title: localized(pray.text, pray.titleAm),
                                      imagePath: pray.imagePath,
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 26),

            // NOVENA SECTION
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      isAmharic ? 'የኖቬና ጸሎቶች' : 'Novena',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                        fontFamilyFallback: isAmharic
                            ? _kEthiopicFallbacks
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SeeAllGridPage(
                            title: isAmharic
                                ? 'የካቶሊክ ኖቬና ጸሎቶች'
                                : 'Catholic Novenas',
                            items: novenaTitles,
                            cardHeight: 140,
                            onItemTap: (item) =>
                                _openNovenaDetail(context, item),
                          ),
                        ),
                      );
                    },
                    icon: Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: theme.colorScheme.primary,
                    ),
                    label: Text(
                      isAmharic ? 'ሁሉንም ይመልከቱ' : 'See All',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                        fontFamilyFallback: isAmharic
                            ? _kEthiopicFallbacks
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: novenaRowH,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                itemCount: previewNovenas.length,
                itemBuilder: (context, index) {
                  final item = previewNovenas[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 12.0),
                    child: ArchWindowFrame(
                      onTap: () => _handleItemTap(context, item),
                      image: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            item.imagePath,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  color: context.cs.surfaceContainerHighest,
                                  child: Icon(
                                    Icons.image_not_supported_rounded,
                                    color: context.cs.onSurface.withValues(
                                      alpha: 0.4,
                                    ),
                                  ),
                                ),
                          ),
                          if (item.isOnline) const _OnlineIndicatorBadge(),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 8),
                          SizedBox(
                            height: novenaTitleH,
                            child: Center(
                              child: Text(
                                item.text,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    (context.tt.bodyMedium ?? const TextStyle())
                                        .copyWith(
                                          fontSize: 12,
                                          height: isAmharic ? 1.5 : 1.3,
                                          fontWeight: FontWeight.w600,
                                          color: context.cs.onSurface,
                                          fontFamilyFallback: isAmharic
                                              ? _kEthiopicFallbacks
                                              : null,
                                        ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }
}

class _OnlineIndicatorBadge extends StatelessWidget {
  const _OnlineIndicatorBadge();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Positioned(
      top: 8,
      right: 8,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withValues(alpha: 0.88),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withValues(alpha: 0.18),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Icon(
          Icons.open_in_new_rounded,
          size: 14,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

class SeeAllGridPage extends StatelessWidget {
  final String title;
  final List<NovenaCombo> items;
  final double cardHeight;
  final Function(NovenaCombo) onItemTap;

  const SeeAllGridPage({
    super.key,
    required this.title,
    required this.items,
    required this.cardHeight,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: LanguageController.instance,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(title),
            backgroundColor: theme.colorScheme.surface,
            foregroundColor: theme.colorScheme.onSurface,
            elevation: 0,
            scrolledUnderElevation: 2,
          ),
          body: GridView.builder(
            padding: const EdgeInsets.all(16),
            physics: const BouncingScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.75,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return InkWell(
                borderRadius: BorderRadius.circular(15),
                onTap: () => onItemTap(item),
                child: Column(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: theme.colorScheme.shadow.withValues(
                                alpha: 0.1,
                              ),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: Image.asset(
                                item.imagePath,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                      color: theme
                                          .colorScheme
                                          .surfaceContainerHighest,
                                      child: Icon(
                                        Icons.image_not_supported_rounded,
                                        color: theme.colorScheme.onSurface
                                            .withValues(alpha: 0.4),
                                      ),
                                    ),
                              ),
                            ),
                            if (item.isOnline) const _OnlineIndicatorBadge(),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      localized(item.text, item.titleAm),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
