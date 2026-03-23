import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/shared_providers.dart';

class ContentCardModel {
  final String id;
  final String contentType; // 'dua', 'ayet', 'hadis'
  final String title;
  final String? arabicText;
  final String translation;
  final String? source;
  final String? category;
  final bool isFavorite;

  ContentCardModel({
    required this.id,
    required this.contentType,
    required this.title,
    this.arabicText,
    required this.translation,
    this.source,
    this.category,
    this.isFavorite = false,
  });

  factory ContentCardModel.fromJson(Map<String, dynamic> json, bool isFav) {
    return ContentCardModel(
      id: json['id'],
      contentType: json['content_type'],
      title: json['title'],
      arabicText: json['arabic_text'],
      translation: json['translation'],
      source: json['source'],
      category: json['category'],
      isFavorite: isFav,
    );
  }
}

// Get raw contents from Supabase
final contentCardsProvider = FutureProvider<List<ContentCardModel>>((ref) async {
  final supabase = ref.watch(supabaseClientProvider);
  final user = ref.watch(currentUserProvider);

  try {
    // Check connection/online status by making simple query
    final response = await supabase
        .from('content_cards')
        .select('*')
        .eq('is_active', true)
        .order('sort_order', ascending: true);

    List favData = [];
    if (user != null) {
      favData = await supabase
          .from('user_favorites')
          .select('content_card_id')
          .eq('user_id', user.id);
    }
    
    final favIds = favData.map((e) => e['content_card_id']).toSet();

    return (response as List).map((e) => ContentCardModel.fromJson(e, favIds.contains(e['id']))).toList();
  } catch (e) {
    // Offline local fallback
    return [
      ContentCardModel(id: '1', contentType: 'dua', title: 'Sabah Duası', translation: 'Sabaha eriştik, mülk de (her şey) Allah\'a aittir.', arabicText: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ', category: 'Günün Duası'),
      ContentCardModel(id: '2', contentType: 'ayet', title: 'İnşirah Suresi 5-6', translation: 'Elbette zorlukla beraber bir kolaylık vardır. Gerçekten, zorlukla beraber bir kolaylık daha vardır.', arabicText: 'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا\nإِنَّ مَعَ الْعُسْرِ يُسْرًا', category: 'Motivasyon', isFavorite: true),
      ContentCardModel(id: '3', contentType: 'hadis', title: 'Güzel Ahlak', translation: 'Sizin en hayırlılarınız ahlakça en güzel olanlarınızdır.', source: 'Buhârî, Menâkıb, 23', category: 'Ahlak'),
      ContentCardModel(id: '4', contentType: 'dua', title: 'Zorluk Anında', translation: 'Allah bize yeter, O ne güzel vekildir.', arabicText: 'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ', category: 'Sığınma', isFavorite: true),
      ContentCardModel(id: '5', contentType: 'ayet', title: 'Bakara Suresi 152', translation: 'Öyleyse beni anın ki ben de sizi anayım.', arabicText: 'فَاذْكُرُونِي أَذْكُرْكُمْ', category: 'Zikir'),
      ContentCardModel(id: '6', contentType: 'hadis', title: 'Niyetin Önemi', translation: 'Ameller niyetlere göredir.', source: 'Buhârî, Bed\'ü\'l-Vahy, 1', category: 'Niyet'),
      ContentCardModel(id: '7', contentType: 'dua', title: 'Akşam Duası', translation: 'Ey Rabbim! Bu gecenin ve ondan sonrakilerin hayrını senden isterim.', arabicText: 'رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ اللَّيْلَةِ', category: 'Günün Duası'),
      ContentCardModel(id: '8', contentType: 'ayet', title: 'Bakara 286', translation: 'Allah hiçbir kimseye gücünün yettiğinden fazlasını yüklemez.', arabicText: 'لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا', category: 'Huzur', isFavorite: true),
      ContentCardModel(id: '9', contentType: 'hadis', title: 'Şükür', translation: 'İnsanlara teşekkür etmeyen, Allah\'a da şükretmez.', source: 'Tirmizî, Birr, 35', category: 'Şükür'),
    ];
  }
});
