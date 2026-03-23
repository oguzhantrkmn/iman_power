import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/shared_providers.dart';

// Zikir Preset Modeli
class DhikrPreset {
  final String id;
  final String name;
  final String? arabicText;
  final int targetCount;

  DhikrPreset({required this.id, required this.name, this.arabicText, required this.targetCount});

  factory DhikrPreset.fromJson(Map<String, dynamic> json) {
    return DhikrPreset(
      id: json['id'],
      name: json['name'],
      arabicText: json['arabic_text'],
      targetCount: json['target_count'],
    );
  }
}

// Zikir Sistem Presets Listesi (Supabase'den çekilir)
final dhikrPresetsProvider = FutureProvider<List<DhikrPreset>>((ref) async {
  final supabase = ref.watch(supabaseClientProvider);
  
  try {
    final response = await supabase
        .from('dhikr_presets')
        .select('*')
        .order('sort_order', ascending: true);
        
    return (response as List).map((e) => DhikrPreset.fromJson(e)).toList();
  } catch (e) {
    // Çevrimdışıysak veya Supabase kurulu değilse sistem varsayılanları
    return [
      DhikrPreset(id: '1', name: 'Sübhanallah', arabicText: 'سُبْحَانَ اللّٰهِ', targetCount: 33),
      DhikrPreset(id: '2', name: 'Elhamdülillah', arabicText: 'اَلْحَمْدُ لِلّٰهِ', targetCount: 33),
      DhikrPreset(id: '3', name: 'Allahü Ekber', arabicText: 'اَللّٰهُ أَكْبَرُ', targetCount: 33),
      DhikrPreset(id: '4', name: 'Serbest Zikir', arabicText: '', targetCount: 9999),
    ];
  }
});

class DhikrState {
  final DhikrPreset? currentPreset;
  final int count;

  DhikrState({this.currentPreset, this.count = 0});

  DhikrState copyWith({DhikrPreset? currentPreset, int? count}) {
    return DhikrState(
      currentPreset: currentPreset ?? this.currentPreset,
      count: count ?? this.count,
    );
  }
}

class DhikrNotifier extends StateNotifier<DhikrState> {
  DhikrNotifier() : super(DhikrState());

  void setPreset(DhikrPreset preset) {
    state = state.copyWith(currentPreset: preset, count: 0);
  }

  void increment() {
    state = state.copyWith(count: state.count + 1);
  }

  void reset() {
    state = state.copyWith(count: 0);
  }
}

final dhikrProvider = StateNotifierProvider<DhikrNotifier, DhikrState>((ref) {
  return DhikrNotifier();
});

// Ayarlar: Titreşim
final hapticFeedbackProvider = StateProvider<bool>((ref) => true);
