import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// A row added to or removed from one of the user's item lists, possibly on
/// another device.
class ItemChange {
  const ItemChange.added(this.itemId) : isAdded = true;

  const ItemChange.removed(this.itemId) : isAdded = false;

  final bool isAdded;

  /// Null when the server did not say which item it was. The list has to be
  /// loaded again in that case.
  final String? itemId;
}

/// Listens to a table with `user_id` and `item_id` columns.
Stream<ItemChange> watchItemChanges(
  SupabaseClient client, {
  required String table,
  required String userId,
}) {
  final filter = PostgresChangeFilter(
    type: PostgresChangeFilterType.eq,
    column: 'user_id',
    value: userId,
  );

  return channelStream<ItemChange>(
    client.channel('$table:$userId'),
    (channel, add) => channel
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: table,
          filter: filter,
          callback: (payload) =>
              add(ItemChange.added(payload.newRecord['item_id'] as String?)),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.delete,
          schema: 'public',
          table: table,
          filter: filter,
          callback: (payload) {
            // Supabase cannot filter deletions, so those of other users can
            // arrive here too.
            final owner = payload.oldRecord['user_id'];
            if (owner != null && owner != userId) return;
            add(ItemChange.removed(payload.oldRecord['item_id'] as String?));
          },
        ),
  );
}

/// Turns a realtime channel into a stream that subscribes on listen and
/// unsubscribes on cancel.
Stream<T> channelStream<T>(
  RealtimeChannel channel,
  RealtimeChannel Function(RealtimeChannel channel, void Function(T) add) bind,
) {
  late final StreamController<T> controller;
  controller = StreamController<T>(
    onListen: () => bind(channel, (event) {
      if (!controller.isClosed) controller.add(event);
    }).subscribe(),
    onCancel: () async {
      await channel.unsubscribe();
    },
  );
  return controller.stream;
}
