import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import '../models/church_model.dart';

class ChurchRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Seed data - 20 churches in Cairo & Giza
  static final List<Map<String, dynamic>> seedChurches = [
    {
      'name_ar': 'كنيسة السيدة العذراء بالزيتون',
      'name_en': 'Virgin Mary Church - Zeitoun',
      'denomination': 'orthodox',
      'area_ar': 'الزيتون - القاهرة',
      'area_en': 'Zeitoun - Cairo',
      'address_ar': 'شارع طومانباي، الزيتون، القاهرة',
      'address_en': 'Tomanby St, Zeitoun, Cairo',
      'phone': '0222585033',
      'latitude': 30.1290,
      'longitude': 31.3203,
      'description_ar':
          'كنيسة السيدة العذراء بالزيتون هي إحدى أشهر الكنائس القبطية الأرثوذكسية في مصر، تأسست عام 1925. تشتهر بظهور السيدة العذراء مريم عليها فوق قبابها بين عامَي 1968 و1971، وشاهد الظهور ملايين الناس من مختلف الأديان والجنسيات.',
      'description_en':
          'The Virgin Mary Church in Zeitoun is one of the most famous Coptic Orthodox churches in Egypt, founded in 1925. It is famous for the apparitions of the Virgin Mary above its domes between 1968 and 1971, witnessed by millions of people of different faiths and nationalities.',
      'is_historic': true,
      'has_miracles': true,
      'miracles_ar':
          'ظهرت السيدة العذراء مريم فوق قباب الكنيسة في أبريل 1968 ولأول مرة شاهدها عمال مسلمون ظنوا أن سيدة تريد الانتحار. استمرت الظهورات لسنوات وتم توثيقها بالصور والأفلام. صادقت عليها الكنيسة القبطية الأرثوذكسية والفاتيكان.',
      'miracles_en':
          'The Virgin Mary appeared above the church domes in April 1968, first witnessed by Muslim workers who thought a woman was attempting suicide. The apparitions continued for years and were documented with photos and films, recognized by both the Coptic Orthodox Church and the Vatican.',
      'mass_times': ['6:00 ص', '8:00 ص', '6:00 م'],
      'images': [
        'https://upload.wikimedia.org/wikipedia/commons/thumb/5/54/Our_Lady_of_Zeitoun.jpg/440px-Our_Lady_of_Zeitoun.jpg'
      ],
      'rating': 4.9,
    },
    {
      'name_ar': 'كنيسة مارجرجس بمصر القديمة',
      'name_en': 'St. George Church - Old Cairo',
      'denomination': 'orthodox',
      'area_ar': 'مصر القديمة - القاهرة',
      'area_en': 'Old Cairo - Cairo',
      'address_ar': 'شارع مارجرجس، مصر القديمة، القاهرة',
      'address_en': 'Mar Girgis St, Old Cairo, Cairo',
      'phone': '0223623946',
      'latitude': 30.0051,
      'longitude': 31.2294,
      'description_ar':
          'كنيسة مارجرجس هي إحدى أعرق الكنائس المسيحية في مصر، تقع داخل أسوار حصن بابليون الروماني. بُنيت في القرن العاشر الميلادي وأُعيد بناؤها عدة مرات. تُعدّ من أهم المزارات السياحية الدينية في القاهرة.',
      'description_en':
          'St. George Church is one of the oldest Christian churches in Egypt, located within the walls of the Roman Babylon Fortress. Built in the 10th century AD and rebuilt several times. It is one of the most important religious tourist attractions in Cairo.',
      'is_historic': true,
      'has_miracles': false,
      'miracles_ar': '',
      'miracles_en': '',
      'mass_times': ['7:00 ص', '9:00 ص'],
      'images': [],
      'rating': 4.7,
    },
    {
      'name_ar': 'الكنيسة المعلقة',
      'name_en': 'The Hanging Church',
      'denomination': 'orthodox',
      'area_ar': 'مصر القديمة - القاهرة',
      'area_en': 'Old Cairo - Cairo',
      'address_ar': 'شارع مارجرجس، مصر القديمة، القاهرة',
      'address_en': 'Mar Girgis St, Old Cairo, Cairo',
      'phone': '0223623902',
      'latitude': 30.0055,
      'longitude': 31.2290,
      'description_ar':
          'الكنيسة المعلقة أو كنيسة السيدة العذراء هي من أقدم الكنائس في مصر، بُنيت فوق البوابة الجنوبية لحصن بابليون الروماني في القرن السابع الميلادي. سُمّيت بالمعلقة لأن صحنها الرئيسي مبنيٌّ فوق برجَي البوابة القديمة.',
      'description_en':
          'The Hanging Church, or the Virgin Mary Church, is one of the oldest churches in Egypt, built over the southern gate of the Roman Babylon Fortress in the 7th century AD. It was named "hanging" because its main nave is built above the towers of the ancient gate.',
      'is_historic': true,
      'has_miracles': false,
      'miracles_ar': '',
      'miracles_en': '',
      'mass_times': ['8:00 ص', '10:00 ص'],
      'images': [],
      'rating': 4.8,
    },
    {
      'name_ar': 'كنيسة أبو سيفين بمصر القديمة',
      'name_en': 'St. Mercurius Church - Old Cairo',
      'denomination': 'orthodox',
      'area_ar': 'مصر القديمة - القاهرة',
      'area_en': 'Old Cairo - Cairo',
      'address_ar': 'مصر القديمة، القاهرة',
      'address_en': 'Old Cairo, Cairo',
      'phone': '0223626253',
      'latitude': 30.0048,
      'longitude': 31.2298,
      'description_ar':
          'كنيسة أبو سيفين أو الشهيد مرقوريوس، من أقدم كنائس مصر القديمة، تعود إلى القرن الرابع الميلادي. تضم رفات الشهيد مرقوريوس (أبو سيفين) وتُعدّ من أشهر كنائس الحارة اليهودية في مصر القديمة.',
      'description_en':
          'The Church of St. Mercurius (Abu Sefein) is one of the oldest churches in Old Cairo, dating back to the 4th century AD. It contains the relics of St. Mercurius and is considered one of the most famous churches in the Jewish Quarter of Old Cairo.',
      'is_historic': true,
      'has_miracles': false,
      'miracles_ar': '',
      'miracles_en': '',
      'mass_times': ['7:00 ص', '9:00 ص'],
      'images': [],
      'rating': 4.6,
    },
    {
      'name_ar': 'كنيسة القديس مارمرقس بالإسكندرية (فرع القاهرة - العباسية)',
      'name_en': 'St. Mark Cathedral - Abbassia',
      'denomination': 'orthodox',
      'area_ar': 'العباسية - القاهرة',
      'area_en': 'Abbassia - Cairo',
      'address_ar': 'شارع رمسيس، العباسية، القاهرة',
      'address_en': 'Ramses St, Abbassia, Cairo',
      'phone': '0222825839',
      'latitude': 30.0772,
      'longitude': 31.2948,
      'description_ar':
          'كاتدرائية القديس مارمرقس بالعباسية هي المقر الرئيسي للبابا والكنيسة القبطية الأرثوذكسية. أُسّست عام 1968 وتُعدّ أحد أبرز المعالم المعمارية الدينية في مصر. تستوعب آلاف المصلّين وتشهد الأحداث الكنسية الكبرى.',
      'description_en':
          'St. Mark Cathedral in Abbassia is the main headquarters of the Pope and the Coptic Orthodox Church. Founded in 1968, it is one of the most prominent religious architectural landmarks in Egypt, accommodating thousands of worshippers.',
      'is_historic': false,
      'has_miracles': false,
      'miracles_ar': '',
      'miracles_en': '',
      'mass_times': ['6:00 ص', '8:00 ص', '5:00 م'],
      'images': [],
      'rating': 4.8,
    },
    {
      'name_ar': 'كنيسة السيدة العذراء بمسطرد',
      'name_en': 'Virgin Mary Church - Mostorod',
      'denomination': 'orthodox',
      'area_ar': 'مسطرد - القاهرة',
      'area_en': 'Mostorod - Cairo',
      'address_ar': 'مسطرد، القاهرة',
      'address_en': 'Mostorod, Cairo',
      'phone': '0224414218',
      'latitude': 30.1633,
      'longitude': 31.2803,
      'description_ar':
          'تقع في مسطرد حيث يُقال إن العائلة المقدسة استراحت أثناء رحلتها إلى مصر. تُعدّ من أقدس البقاع التي مرّت بها العائلة المقدسة على أرض مصر، ويتوافد إليها الحجاج من جميع أنحاء العالم.',
      'description_en':
          'Located in Mostorod where the Holy Family is said to have rested during their journey to Egypt. It is considered one of the holiest places visited by the Holy Family on Egyptian soil, and pilgrims come from all over the world.',
      'is_historic': true,
      'has_miracles': true,
      'miracles_ar': 'موقع استراحة العائلة المقدسة المقدسة في رحلتها لمصر.',
      'miracles_en': 'Site where the Holy Family rested during their journey to Egypt.',
      'mass_times': ['7:00 ص', '9:00 ص'],
      'images': [],
      'rating': 4.7,
    },
    {
      'name_ar': 'كنيسة مارجرجس بسبورتنج - الإسكندرية (فرع مدينة نصر)',
      'name_en': 'St. George Church - Nasr City',
      'denomination': 'orthodox',
      'area_ar': 'مدينة نصر - القاهرة',
      'area_en': 'Nasr City - Cairo',
      'address_ar': 'شارع مكرم عبيد، مدينة نصر، القاهرة',
      'address_en': 'Makram Ebeid St, Nasr City, Cairo',
      'phone': '0222727610',
      'latitude': 30.0598,
      'longitude': 31.3424,
      'description_ar':
          'كنيسة مارجرجس بمدينة نصر، إحدى الكنائس الكبرى التي تخدم المنطقة. تتميز بمعمارها الحديث وخدماتها الروحية المتنوعة للأسر والشباب.',
      'description_en':
          'St. George Church in Nasr City is one of the large churches serving the area, known for its modern architecture and diverse spiritual services for families and youth.',
      'is_historic': false,
      'has_miracles': false,
      'miracles_ar': '',
      'miracles_en': '',
      'mass_times': ['6:00 ص', '8:00 ص', '6:00 م'],
      'images': [],
      'rating': 4.5,
    },
    {
      'name_ar': 'الكنيسة الكاثوليكية للسيدة العذراء بمصر الجديدة',
      'name_en': 'Our Lady Catholic Church - Heliopolis',
      'denomination': 'catholic',
      'area_ar': 'مصر الجديدة - القاهرة',
      'area_en': 'Heliopolis - Cairo',
      'address_ar': 'شارع الثورة، مصر الجديدة، القاهرة',
      'address_en': 'Al-Thawra St, Heliopolis, Cairo',
      'phone': '0224181900',
      'latitude': 30.0942,
      'longitude': 31.3203,
      'description_ar':
          'كنيسة كاثوليكية جميلة بمصر الجديدة، تأسست في القرن العشرين على يد الرهبان الفرنسيسكان. تتميز بطرازها المعماري الأوروبي وخدماتها الاجتماعية المتنوعة.',
      'description_en':
          'A beautiful Catholic church in Heliopolis, founded in the 20th century by Franciscan monks. Known for its European architectural style and diverse social services.',
      'is_historic': false,
      'has_miracles': false,
      'miracles_ar': '',
      'miracles_en': '',
      'mass_times': ['7:00 ص', '10:00 ص', '6:00 م'],
      'images': [],
      'rating': 4.5,
    },
    {
      'name_ar': 'الكنيسة الإنجيلية بالقاهرة - الكبرى',
      'name_en': 'Evangelical Church - Cairo',
      'denomination': 'evangelical',
      'area_ar': 'وسط البلد - القاهرة',
      'area_en': 'Downtown - Cairo',
      'address_ar': 'شارع رمسيس، وسط البلد، القاهرة',
      'address_en': 'Ramses St, Downtown, Cairo',
      'phone': '0225748659',
      'latitude': 30.0620,
      'longitude': 31.2465,
      'description_ar':
          'الكنيسة الإنجيلية المشيخية بالقاهرة، تأسست عام 1854 وتُعدّ من أوائل الكنائس الإنجيلية في مصر. لها دور بارز في خدمة المجتمع والتعليم ونشر الإنجيل.',
      'description_en':
          'The Evangelical Presbyterian Church in Cairo, founded in 1854, is one of the first evangelical churches in Egypt. It plays a prominent role in community service, education, and spreading the Gospel.',
      'is_historic': true,
      'has_miracles': false,
      'miracles_ar': '',
      'miracles_en': '',
      'mass_times': ['9:00 ص', '11:00 ص'],
      'images': [],
      'rating': 4.4,
    },
    {
      'name_ar': 'كنيسة السيدة العذراء والأنبا ابرام - الجيزة',
      'name_en': 'Virgin Mary & St. Abraham Church - Giza',
      'denomination': 'orthodox',
      'area_ar': 'الجيزة',
      'area_en': 'Giza',
      'address_ar': 'شارع الهرم، الجيزة',
      'address_en': 'Haram St, Giza',
      'phone': '0237836119',
      'latitude': 30.0131,
      'longitude': 31.1993,
      'description_ar':
          'كنيسة أثرية بالجيزة تضم رفات الأنبا ابرام أسقف الفيوم والجيزة الملقّب بـ"أب الفقراء". تُعدّ من أبرز الكنائس في محافظة الجيزة وتستقبل الحجاج على مدار العام.',
      'description_en':
          'A historic church in Giza containing the relics of Anba Abraham, Bishop of Fayoum and Giza, nicknamed "Father of the Poor." It is one of the most prominent churches in Giza Governorate, receiving pilgrims year-round.',
      'is_historic': true,
      'has_miracles': true,
      'miracles_ar': 'تُنسب للأنبا ابرام معجزات شفاء كثيرة موثّقة عند ضريحه.',
      'miracles_en': 'Many documented healing miracles are attributed to Anba Abraham at his shrine.',
      'mass_times': ['6:00 ص', '8:00 ص'],
      'images': [],
      'rating': 4.8,
    },
    {
      'name_ar': 'كنيسة مارمينا بفلمنج - الإسكندرية (فرع العجوزة)',
      'name_en': 'St. Mina Church - Agouza',
      'denomination': 'orthodox',
      'area_ar': 'العجوزة - الجيزة',
      'area_en': 'Agouza - Giza',
      'address_ar': 'شارع جامعة الدول العربية، العجوزة، الجيزة',
      'address_en': 'Arab League St, Agouza, Giza',
      'phone': '0237488920',
      'latitude': 30.0645,
      'longitude': 31.2103,
      'description_ar':
          'كنيسة مارمينا بالعجوزة، تخدم منطقة العجوزة والدقي. تتميز بخدمات التعليم المسيحي والخدمة الاجتماعية ولها تاريخ عريق في خدمة أبناء المنطقة.',
      'description_en':
          'St. Mina Church in Agouza serves the Agouza and Dokki areas. Known for its Christian education and social services, with a long history of serving the local community.',
      'is_historic': false,
      'has_miracles': false,
      'miracles_ar': '',
      'miracles_en': '',
      'mass_times': ['6:30 ص', '8:30 ص', '6:00 م'],
      'images': [],
      'rating': 4.5,
    },
    {
      'name_ar': 'الكنيسة الكاثوليكية بالمعادي',
      'name_en': 'Catholic Church - Maadi',
      'denomination': 'catholic',
      'area_ar': 'المعادي - القاهرة',
      'area_en': 'Maadi - Cairo',
      'address_ar': 'شارع النصر، المعادي، القاهرة',
      'address_en': 'Al-Nasr St, Maadi, Cairo',
      'phone': '0225161416',
      'latitude': 29.9602,
      'longitude': 31.2569,
      'description_ar':
          'كنيسة كاثوليكية بالمعادي تخدم الجالية الأجنبية والمصريين الكاثوليك في المنطقة. تُقام فيها قداسات باللغات العربية والإنجليزية والإيطالية.',
      'description_en':
          'A Catholic church in Maadi serving the foreign community and Egyptian Catholics in the area. Masses are held in Arabic, English, and Italian.',
      'is_historic': false,
      'has_miracles': false,
      'miracles_ar': '',
      'miracles_en': '',
      'mass_times': ['8:00 ص', '10:00 ص (إنجليزي)', '6:00 م'],
      'images': [],
      'rating': 4.4,
    },
    {
      'name_ar': 'الكنيسة الإنجيلية بالمعادي',
      'name_en': 'Evangelical Church - Maadi',
      'denomination': 'evangelical',
      'area_ar': 'المعادي - القاهرة',
      'area_en': 'Maadi - Cairo',
      'address_ar': 'شارع دجلة، المعادي، القاهرة',
      'address_en': 'Degla St, Maadi, Cairo',
      'phone': '0225212165',
      'latitude': 29.9620,
      'longitude': 31.2530,
      'description_ar':
          'الكنيسة الإنجيلية بالمعادي، إحدى الكنائس النشطة في جنوب القاهرة. تتميز بخدماتها للشباب والأسر ولها برامج متنوعة طوال الأسبوع.',
      'description_en':
          'The Evangelical Church in Maadi, one of the active churches in south Cairo. Known for its youth and family services with various programs throughout the week.',
      'is_historic': false,
      'has_miracles': false,
      'miracles_ar': '',
      'miracles_en': '',
      'mass_times': ['9:30 ص', '11:30 ص'],
      'images': [],
      'rating': 4.5,
    },
    {
      'name_ar': 'كنيسة القديسَين بشاي والأنبا بولا - شبرا',
      'name_en': 'St. Bishoy & St. Paul Church - Shubra',
      'denomination': 'orthodox',
      'area_ar': 'شبرا - القاهرة',
      'area_en': 'Shubra - Cairo',
      'address_ar': 'شارع شبرا، القاهرة',
      'address_en': 'Shubra St, Cairo',
      'phone': '0225872210',
      'latitude': 30.1010,
      'longitude': 31.2480,
      'description_ar':
          'كنيسة قديمة بحي شبرا، تخدم المنطقة الكثيفة بالأقباط. شبرا تُعدّ من أكثر أحياء القاهرة انتشاراً للمسيحيين وتضم عشرات الكنائس.',
      'description_en':
          'An old church in the Shubra neighborhood, serving a densely Coptic area. Shubra is one of Cairo\'s neighborhoods with the highest concentration of Christians.',
      'is_historic': false,
      'has_miracles': false,
      'miracles_ar': '',
      'miracles_en': '',
      'mass_times': ['6:00 ص', '8:00 ص', '5:30 م'],
      'images': [],
      'rating': 4.4,
    },
    {
      'name_ar': 'كنيسة مارمرقس والأنبا بيشوي - بولاق',
      'name_en': 'St. Mark & St. Bishoy Church - Bulaq',
      'denomination': 'orthodox',
      'area_ar': 'بولاق - القاهرة',
      'area_en': 'Bulaq - Cairo',
      'address_ar': 'بولاق الدكرور، القاهرة',
      'address_en': 'Bulaq Al-Dakrour, Cairo',
      'phone': '0237617850',
      'latitude': 30.0534,
      'longitude': 31.2080,
      'description_ar':
          'كنيسة تخدم منطقة بولاق الدكرور، إحدى المناطق الشعبية الكبيرة غرب القاهرة. تضم مدرسة الأحد ومركز خدمة اجتماعية نشط.',
      'description_en':
          'A church serving the Bulaq Al-Dakrour area, one of the large popular areas west of Cairo. It includes a Sunday school and an active social service center.',
      'is_historic': false,
      'has_miracles': false,
      'miracles_ar': '',
      'miracles_en': '',
      'mass_times': ['6:30 ص', '8:30 ص'],
      'images': [],
      'rating': 4.3,
    },
    {
      'name_ar': 'الكنيسة الإنجيلية بالزيتون',
      'name_en': 'Evangelical Church - Zeitoun',
      'denomination': 'evangelical',
      'area_ar': 'الزيتون - القاهرة',
      'area_en': 'Zeitoun - Cairo',
      'address_ar': 'شارع الزيتون، القاهرة',
      'address_en': 'Zeitoun St, Cairo',
      'phone': '0224024670',
      'latitude': 30.1265,
      'longitude': 31.3177,
      'description_ar':
          'الكنيسة الإنجيلية بالزيتون، لها تاريخ طويل في خدمة أبناء المنطقة. تتميز بخدماتها التعليمية والاجتماعية ولها مدرسة نهارية.',
      'description_en':
          'The Evangelical Church in Zeitoun has a long history of serving the community, known for its educational and social services with a day school.',
      'is_historic': false,
      'has_miracles': false,
      'miracles_ar': '',
      'miracles_en': '',
      'mass_times': ['9:00 ص', '11:00 ص'],
      'images': [],
      'rating': 4.3,
    },
    {
      'name_ar': 'كنيسة الملاك ميخائيل - المنيل',
      'name_en': 'Archangel Michael Church - Manial',
      'denomination': 'orthodox',
      'area_ar': 'المنيل - القاهرة',
      'area_en': 'Manial - Cairo',
      'address_ar': 'شارع المنيل، القاهرة',
      'address_en': 'Manial St, Cairo',
      'phone': '0223635710',
      'latitude': 30.0190,
      'longitude': 31.2237,
      'description_ar':
          'كنيسة الملاك ميخائيل بالمنيل، كنيسة أثرية تقع على جزيرة المنيل. تتميز بموقعها الجميل على ضفاف النيل ومعمارها القديم.',
      'description_en':
          'Archangel Michael Church in Manial is a historic church located on Manial Island, known for its beautiful location on the banks of the Nile and its ancient architecture.',
      'is_historic': true,
      'has_miracles': false,
      'miracles_ar': '',
      'miracles_en': '',
      'mass_times': ['7:00 ص', '9:00 ص'],
      'images': [],
      'rating': 4.6,
    },
    {
      'name_ar': 'كنيسة السيدة العذراء والأنبا إبرآم - إمبابة',
      'name_en': 'Virgin Mary & Anba Abraham Church - Embaba',
      'denomination': 'orthodox',
      'area_ar': 'إمبابة - الجيزة',
      'area_en': 'Embaba - Giza',
      'address_ar': 'شارع إمبابة، الجيزة',
      'address_en': 'Embaba St, Giza',
      'phone': '0237027580',
      'latitude': 30.0818,
      'longitude': 31.2067,
      'description_ar':
          'كنيسة بمنطقة إمبابة تخدم أبناء المنطقة الشعبية. لها نشاط قوي في خدمة الأسر والأطفال.',
      'description_en':
          'A church in the Embaba area serving the local community, with strong activity in family and children ministry.',
      'is_historic': false,
      'has_miracles': false,
      'miracles_ar': '',
      'miracles_en': '',
      'mass_times': ['6:00 ص', '8:00 ص'],
      'images': [],
      'rating': 4.3,
    },
    {
      'name_ar': 'الكاتدرائية الكاثوليكية - وسط القاهرة',
      'name_en': 'Catholic Cathedral - Downtown Cairo',
      'denomination': 'catholic',
      'area_ar': 'وسط البلد - القاهرة',
      'area_en': 'Downtown - Cairo',
      'address_ar': 'شارع قصر الدوبارة، وسط البلد، القاهرة',
      'address_en': 'Qasr El-Doubara St, Downtown, Cairo',
      'phone': '0227963234',
      'latitude': 30.0432,
      'longitude': 31.2345,
      'description_ar':
          'الكاتدرائية الكاثوليكية في وسط القاهرة، تاريخ طويل في خدمة الكاثوليك بمصر. تتميز بطرازها المعماري الأوروبي الفريد وخدماتها المتعددة.',
      'description_en':
          'The Catholic Cathedral in Downtown Cairo has a long history of serving Catholics in Egypt, distinguished by its unique European architectural style and multiple services.',
      'is_historic': true,
      'has_miracles': false,
      'miracles_ar': '',
      'miracles_en': '',
      'mass_times': ['7:00 ص', '10:00 ص', '7:00 م'],
      'images': [],
      'rating': 4.6,
    },
    {
      'name_ar': 'كنيسة مارجرجس والأنبا رويس - العباسية',
      'name_en': 'St. George & St. Reweis Church - Abbassia',
      'denomination': 'orthodox',
      'area_ar': 'العباسية - القاهرة',
      'area_en': 'Abbassia - Cairo',
      'address_ar': 'شارع العباسية، القاهرة',
      'address_en': 'Abbassia St, Cairo',
      'phone': '0222825900',
      'latitude': 30.0786,
      'longitude': 31.2985,
      'description_ar':
          'كنيسة العباسية تضم رفات الأنبا رويس أحد آباء الكنيسة القبطية البارزين. تقع بجوار الكاتدرائية الكبرى وتتميز بطابعها الروحي المميز.',
      'description_en':
          'Abbassia Church contains the relics of Anba Reweis, one of the prominent fathers of the Coptic Church. Located next to the Great Cathedral, known for its unique spiritual atmosphere.',
      'is_historic': true,
      'has_miracles': true,
      'miracles_ar': 'تُنسب للأنبا رويس معجزات شفاء عديدة ويتوافد إليه الحجاج من جميع أنحاء مصر.',
      'miracles_en':
          'Many healing miracles are attributed to Anba Reweis, and pilgrims come from all over Egypt.',
      'mass_times': ['6:00 ص', '8:00 ص', '5:00 م'],
      'images': [],
      'rating': 4.7,
    },
  ];

  Future<List<ChurchModel>> getAllChurches() async {
    try {
      final snapshot = await _firestore.collection('churches').get();
      if (snapshot.docs.isEmpty) {
        await _seedData();
        final newSnapshot = await _firestore.collection('churches').get();
        return newSnapshot.docs.map(ChurchModel.fromFirestore).toList();
      }
      return snapshot.docs.map(ChurchModel.fromFirestore).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<ChurchModel>> getChurchesByDenomination(String denomination) async {
    try {
      final snapshot = await _firestore
          .collection('churches')
          .where('denomination', isEqualTo: denomination)
          .get();
      return snapshot.docs.map(ChurchModel.fromFirestore).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<ChurchModel>> getHistoricChurches() async {
    try {
      final snapshot = await _firestore
          .collection('churches')
          .where('is_historic', isEqualTo: true)
          .get();
      return snapshot.docs.map(ChurchModel.fromFirestore).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<ChurchModel>> getNearestChurches(
      double lat, double lng, int limit) async {
    final all = await getAllChurches();
    for (final church in all) {
      church.distanceKm =
          Geolocator.distanceBetween(lat, lng, church.latitude, church.longitude) /
              1000;
    }
    all.sort((a, b) => (a.distanceKm ?? 0).compareTo(b.distanceKm ?? 0));
    return all.take(limit).toList();
  }

  Future<void> _seedData() async {
    final batch = _firestore.batch();
    for (final church in seedChurches) {
      final ref = _firestore.collection('churches').doc();
      batch.set(ref, church);
    }
    await batch.commit();
  }
}
