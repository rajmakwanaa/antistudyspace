import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/focus_provider.dart';

/// Wraps the FocusRunningScreen to listen for app lifecycle changes
/// and forward them to the FocusTimerNotifier.
class FocusLifecycleWrapper extends ConsumerStatefulWidget {
  final Widget child;
  const FocusLifecycleWrapper({super.key, required this.child});

  @override
  ConsumerState<FocusLifecycleWrapper> createState() => _FocusLifecycleWrapperState();
}

class _FocusLifecycleWrapperState extends ConsumerState<FocusLifecycleWrapper>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    ref.read(focusTimerProvider.notifier).onAppLifecycleChanged(state);
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
