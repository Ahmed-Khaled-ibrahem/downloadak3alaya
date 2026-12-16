import 'package:downloadak3alaya/core/config/env.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The only place that touches the global client. Repositories receive it
/// through this provider, so tests can replace it.
final supabaseProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

Future<void> initializeSupabase() => Supabase.initialize(
  url: Env.supabaseUrl,
  publishableKey: Env.supabasePublishableKey,
);
