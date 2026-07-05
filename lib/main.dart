import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://ucbngdcgyprzoclkvujf.supabase.co',
    publishableKey: 'sb_publishable_JlEUWQ-AeNyQagSiRfkSaQ__gQxf0dB',
  );

  runApp(const App());
}

