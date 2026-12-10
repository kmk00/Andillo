import 'package:andillo/features/gamification/data/gamification_repository.dart';
import 'package:andillo/features/gamification/domain/gamification_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The currently equipped mascot, if any. Used by the progress screen and the
/// home companion so purchased art appears on a real surface.
final FutureProvider<ShopItemState?> equippedMascotProvider =
    FutureProvider.autoDispose<ShopItemState?>(
      (ref) => ref
          .watch(gamificationRepositoryProvider)
          .equippedItem(ShopItemKind.mascot),
    );
