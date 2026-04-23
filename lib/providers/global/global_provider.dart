import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../model/global_variables_model.dart';
import '../../repo/global_repo.dart';

final globalVariablesProvider = FutureProvider<GlobalVariablesModel>((ref) async {
  return await GlobalRepository.fetchGlobal();
});
