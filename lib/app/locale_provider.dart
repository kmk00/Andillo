import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// `null` means: follow the operating system locale.
final NotifierProvider<LocaleController, Locale?> localeProvider =
    NotifierProvider<LocaleController, Locale?>(LocaleController.new);

class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() => null;

  Locale? get locale => state;

  set locale(Locale? value) => state = value;
}
