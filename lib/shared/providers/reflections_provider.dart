import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/shared_providers.dart';

// Model
class Reflection {
  final String id;
  final String note;
  final String? moodTag;
  final DateTime reflectionDate;

  Reflection({
    required this.id,
    required this.note,
    this.moodTag,
    required this.reflectionDate,
  });

  factory Reflection.fromJson(Map<String, dynamic> json) {
    return Reflection(
      id: json['id'],
      note: json['note'],
      moodTag: json['mood_tag'],
      reflectionDate: DateTime.parse(json['reflection_date']),
    );
  }
}

// Controller / Notifier
class ReflectionsNotifier extends AsyncNotifier<List<Reflection>> {
  @override
  Future<List<Reflection>> build() async {
    return _fetchReflections();
  }

  Future<List<Reflection>> _fetchReflections() async {
    final supabase = ref.watch(supabaseClientProvider);
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      // Local demo data for unauthenticated state
      return [
        Reflection(
          id: 'demo1',
          note: 'Bugün çok bereketli geçti. Sabah namazına tam vaktinde kalktım.',
          moodTag: 'Huzur',
          reflectionDate: DateTime.now(),
        ),
      ];
    }

    try {
      final response = await supabase
          .from('reflections')
          .select()
          .eq('user_id', user.id)
          .order('reflection_date', ascending: false);
          
      return (response as List).map((e) => Reflection.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Notlar yüklenirken bir hata oluştu');
    }
  }

  Future<void> addReflection(String note, String? moodTag) async {
    final supabase = ref.watch(supabaseClientProvider);
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      // Offline mode append
      final prev = state.value ?? [];
      state = AsyncData([
         Reflection(id: DateTime.now().millisecondsSinceEpoch.toString(), note: note, moodTag: moodTag, reflectionDate: DateTime.now()),
         ...prev,
      ]);
      return;
    }

    try {
      state = const AsyncLoading(); // UI loading animation
      await supabase.from('reflections').insert({
        'user_id': user.id,
        'note': note,
        'mood_tag': moodTag,
        'reflection_date': DateTime.now().toIso8601String(),
      });
      ref.invalidateSelf();
      await future; // Wait for rebuild
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
    }
  }
}

final reflectionsProvider = AsyncNotifierProvider<ReflectionsNotifier, List<Reflection>>(() {
  return ReflectionsNotifier();
});
