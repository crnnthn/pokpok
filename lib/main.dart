import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'router.dart';
import 'services/profile_service.dart';
import 'package:go_router/go_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Supabase.initialize(
    url: 'https://omunlddspqedsqmdncpm.supabase.co',
    publishableKey: 'sb_publishable_Aq-j6F2NTh1owY3q_NiCFg_Z2JVaEPR',
  );

  final supabase = Supabase.instance.client;

  if (supabase.auth.currentSession == null) {
    await supabase.auth.signInAnonymously();
  }
  final hasProfile = await ProfileService().profileExists();
  debugPrint('Joueur connecté : ${supabase.auth.currentUser?.id}');
  debugPrint('Profil trouvé : $hasProfile');

  final router = createRouter(
    hasProfile ? '/home' : '/profile',
  );

  runApp(MainApp(router: router));
}

class MainApp extends StatelessWidget {
  final GoRouter router;

  const MainApp({
    super.key,
    required this.router,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: router,
    );
  }
}
