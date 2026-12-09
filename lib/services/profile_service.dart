import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  Future<void> createProfile({
    required String nickname,
    required String emoji,
  }) async {
    final supabase = Supabase.instance.client;
    final player = supabase.auth.currentUser;

    if (player == null) {
      throw StateError('Aucun joueur connecté.');
    }

    await supabase.from('player').upsert({
      'id_player': player.id,
      'nickname': nickname.trim(),
      'profil_icon': emoji,
    });
  }

  Future<bool> profileExists() async {
    final supabase = Supabase.instance.client;
    final player = supabase.auth.currentUser;

    if (player == null) {
      throw StateError('Aucun joueur connecté.');
    }

    final profile = await supabase
        .from('player')
        .select('id_player')
        .eq('id_player', player.id)
        .maybeSingle();

    return profile != null;
  }
}