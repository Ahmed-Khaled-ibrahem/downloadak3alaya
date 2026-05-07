import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/global_variables_model.dart';

class GlobalRepository {
  static Future<GlobalVariablesModel> fetchGlobal() async {
    debugPrint('[Database] Fetching global settings...');
    final response = await Supabase.instance.client
        .from('global')
        .select()
        .order('id')
        .limit(1)
        .maybeSingle();

    return GlobalVariablesModel.fromJson(response);
  }

  static Future<void> updateGlobal(GlobalVariablesModel global) async {
    if (kDebugMode) {
      print('[Database]  Updating global settings...');
    }
    await Supabase.instance.client.from('global').upsert(global.toUpdate());
  }
}
