// lib/constants/apptheme/widgets/dark_mode_switch.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../apptheme/provider/theme_provider.dart';


class DarkModeSwitch extends ConsumerWidget {
  const DarkModeSwitch({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appThemeState = ref.watch(appThemeStateNotifier);

    return Switch(
      value: appThemeState.isDarkModeEnabled,
      onChanged: (enabled) {
        if (enabled) {
          ref.read(appThemeStateNotifier).setDarkTheme();
        } else {
          ref.read(appThemeStateNotifier).setLightTheme();
        }
      },
    );
  }
}