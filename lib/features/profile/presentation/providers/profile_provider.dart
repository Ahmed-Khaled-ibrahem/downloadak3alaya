import 'package:downloadak3alaya/core/formatters/phone.dart';
import 'package:downloadak3alaya/features/auth/presentation/providers/auth_provider.dart';
import 'package:downloadak3alaya/features/profile/data/profiles_repository.dart';
import 'package:downloadak3alaya/features/profile/domain/profile_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final myProfileProvider =
    AsyncNotifierProvider<MyProfileNotifier, ProfileModel?>(
      MyProfileNotifier.new,
    );

/// The profile of the signed-in user, or null when nobody is signed in.
class MyProfileNotifier extends AsyncNotifier<ProfileModel?> {
  @override
  Future<ProfileModel?> build() async {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return null;
    return ref.watch(profilesRepositoryProvider).fetchById(userId);
  }

  Future<void> save({String? name, String? phone}) async {
    final repository = ref.read(profilesRepositoryProvider);
    await repository.update(
      id: ref.requireUserId(),
      name: name,
      // Always saved in the same form, however it was typed.
      phone: phone == null ? null : egyptianMobile(phone) ?? phone,
    );
    ref.invalidateSelf();
  }
}

final profileByIdProvider = FutureProvider.autoDispose
    .family<ProfileModel?, String>(
      (ref, id) => ref.watch(profilesRepositoryProvider).fetchById(id),
    );
