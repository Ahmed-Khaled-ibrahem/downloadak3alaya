import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../providers/profile/profile_provider.dart';

class AppWrapper extends ConsumerStatefulWidget {
  const AppWrapper({super.key, required this.child});

  final Widget child;

  @override
  AppWrapperState createState() => AppWrapperState();
}

class AppWrapperState extends ConsumerState<AppWrapper> {
  StreamSubscription? _authSubscription;

  @override
  void initState() {
    super.initState();
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final event = data.event;
      final session = data.session;
      if (kDebugMode) {
        print('Event: $event');
      }
      if (session != null) {
        ref.refresh(myProfileProvider);
        if (kDebugMode) {
          print('User logged in: ${session.user.email}');
        }
      } else {
        if (kDebugMode) {
          print('User logged out');
        }
      }
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isNotDesktop = MediaQuery.of(context).size.width < 1024;
    return InteractiveViewer(
      scaleEnabled: isNotDesktop,
      trackpadScrollCausesScale: true,
      panEnabled: isNotDesktop,
      child: widget.child,
    );
  }
}
