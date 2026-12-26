import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/link_item.dart';
import '../../core/providers.dart';

final favoritesProvider = NotifierProvider<Favorites, Set<String>>(
  Favorites.new,
);

String favoriteKey(LinkItem link) =>
    '${link.id}:${link.createdAt.microsecondsSinceEpoch}';

class Favorites extends Notifier<Set<String>> {
  static const _key = 'favorite_link_keys';
  @override
  Set<String> build() =>
      ref.watch(sharedPrefsProvider).getStringList(_key)?.toSet() ?? {};

  Future<void> toggle(LinkItem link) async {
    final key = favoriteKey(link);
    final next = {...state};
    if (!next.remove(key)) next.add(key);
    state = next;
    HapticFeedback.selectionClick();
    await ref.read(sharedPrefsProvider).setStringList(_key, next.toList());
  }
}

List<LinkItem> favoritesFirst(List<LinkItem> links, Set<String> favorites) {
  if (favorites.isEmpty) return links;
  final pinned = <LinkItem>[];
  final rest = <LinkItem>[];
  for (final link in links) {
    (favorites.contains(favoriteKey(link)) ? pinned : rest).add(link);
  }
  return pinned..addAll(rest);
}
