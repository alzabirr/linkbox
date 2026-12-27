import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/tokens.dart';
import '../../app/theme/typography.dart';
import '../../core/models/collection_item.dart';
import '../../core/models/link_item.dart';
import '../../core/providers.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/bold_button.dart';
import '../../core/widgets/bold_chip.dart';
import '../../core/widgets/bold_search_field.dart';
import '../../core/widgets/icon_box.dart';
import '../../core/widgets/link_card.dart';
import '../../core/widgets/link_tile.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/scene_art.dart';
import '../../core/widgets/motion_switcher.dart';
import '../../l10n/app_localizations.dart';
import '../../app/router.dart';
import '../collections/move_sheet.dart';
import 'add_link_sheet.dart';
import 'favorites.dart';
import 'link_actions.dart';
import 'link_menu_sheet.dart';
import 'quick_look_sheet.dart';
import 'selection_bars.dart';
import 'sort_sheet.dart';
import 'links_providers.dart';

/// Links tab: grid (01) or list (02).
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final view = ref.watch(homeViewModeProvider);
    final links = ref.watch(homeLinksProvider);
    final collections = ref.watch(collectionsProvider).value ?? const [];
    final filter = ref.watch(homeCollectionFilterProvider);
    final total = ref.watch(linkCountProvider).value;
    final isGrid = view == ViewMode.grid;
    final selecting = ref.watch(selectionProvider).isNotEmpty;
    final items = favoritesFirst(
      links.value ?? const <LinkItem>[],
      ref.watch(favoritesProvider),
    );

    // Opened from the share overlay: /links?open=<id> → Quick look.
    final open = int.tryParse(
      GoRouterState.of(context).uri.queryParameters['open'] ?? '',
    );
    if (open != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        context.go(Routes.links);
        showQuickLook(context, open);
      });
    }

    if (total == 0) {
      return const SafeArea(bottom: false, child: _EmptyState());
    }

    final chips = _CollectionChips(
      collections: collections,
      selected: filter,
      allLabel: l.chipAll,
      onSelect: ref.read(homeCollectionFilterProvider.notifier).select,
    );
    final header = _LinksHeader(
      chips: chips,
      isGrid: isGrid,
      onSort: () => showSortSheet(context, ref),
      onToggle: ref.read(homeViewModeProvider.notifier).toggle,
      onSearch: () => context.push(Routes.search),
    );

    return PopScope(
      canPop: !selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) ref.read(selectionProvider.notifier).clear();
      },
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (selecting) ...[
                  SelectionTopBar(visible: items),
                  const SizedBox(height: 4),
                ],
                Expanded(
                  child: MotionSwitcher(
                    child: CustomScrollView(
                      key: ValueKey(view),
                      slivers: [
                        if (!selecting)
                          SliverPersistentHeader(
                            pinned: true,
                            delegate: header,
                          ),
                        if (items.isEmpty && links.hasValue)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: _NoLinksHere(text: l.emptyCollection),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(
                              16,
                              14,
                              18,
                              _bottomPadding,
                            ),
                            sliver: isGrid
                                ? _LinkGrid(
                                    links: items,
                                    collections: collections,
                                  )
                                : _LinkList(
                                    links: items,
                                    collections: collections,
                                  ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (selecting)
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: SelectionToolbar(visible: items),
              )
            else
              Positioned(
                right: 18,
                bottom: 18,
                child: BoldButton(
                  label: l.addLink,
                  icon: AppIcons.plus,
                  size: BoldButtonSize.fab,
                  onPressed: () =>
                      showAddLinkSheet(context, collectionId: filter),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The scroll position drives both the search handoff and the pinned filters.
class _LinksHeader extends SliverPersistentHeaderDelegate {
  _LinksHeader({
    required this.chips,
    required this.isGrid,
    required this.onSort,
    required this.onToggle,
    required this.onSearch,
  });

  final Widget chips;
  final bool isGrid;
  final VoidCallback onSort;
  final VoidCallback onToggle;
  final VoidCallback onSearch;

  static const _toolbar = 20 + AppSizes.iconBox + 6;
  static const _searchSpace = 12 + AppSizes.searchHeight;
  static const _lift = 10.0;
  @override
  double get minExtent => maxExtent - _searchSpace;
  @override
  double get maxExtent => _toolbar + _searchSpace + _CollectionChips.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final l = AppLocalizations.of(context);
    final progress = (shrinkOffset / _searchSpace).clamp(0.0, 1.0);
    final compact = progress >= .5;
    final fade = AppMotion.reduce(context)
        ? (compact ? 1.0 : 0.0)
        : Curves.easeInOut.transform(progress);
    return ColoredBox(
      color: context.tokens.background,
      child: Stack(
        children: [
          Positioned(
            top: 20 - _lift * progress,
            left: 20,
            right: 16,
            height: AppSizes.iconBox,
            child: Row(
              children: [
                Expanded(
                  child: ExcludeSemantics(
                    excluding: compact,
                    child: Opacity(
                      opacity: 1 - fade,
                      child: Semantics(
                        header: true,
                        child: Text(
                          l.homeTitle,
                          style: context.text.headlineLarge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ),
                IconBox(
                  icon: AppIcons.sort,
                  tooltip: l.sortTooltip,
                  onPressed: onSort,
                ),
                const SizedBox(width: 8),
                IconBox(
                  icon: isGrid ? AppIcons.list : AppIcons.grid,
                  iconSize: isGrid ? 22 : 20,
                  tooltip: isGrid ? l.switchToList : l.switchToGrid,
                  kind: IconBoxKind.sun,
                  onPressed: onToggle,
                ),
                if (fade > 0)
                  Align(
                    widthFactor: fade,
                    child: Transform.scale(
                      scale: fade,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: IgnorePointer(
                          ignoring: !compact,
                          child: Opacity(
                            opacity: fade,
                            child: IconBox(
                              icon: AppIcons.search,
                              tooltip: l.searchLabel,
                              onPressed: onSearch,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (fade < 1)
            Positioned(
              left: 16,
              right: 16,
              bottom: _CollectionChips.height + 10 * progress,
              height: _searchSpace,
              child: Transform.scale(
                scale: 1 - progress,
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: IgnorePointer(
                    ignoring: compact,
                    child: Opacity(
                      opacity: 1 - fade,
                      child: BoldSearchField(
                        hint: l.searchHint,
                        clearLabel: l.clearSearch,
                        readOnly: true,
                        onTap: onSearch,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Positioned(left: 0, right: 0, bottom: 5 * progress, child: chips),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_LinksHeader oldDelegate) => true;
}

class _CollectionChips extends StatelessWidget {
  static const height = 56.0;

  const _CollectionChips({
    required this.collections,
    required this.selected,
    required this.allLabel,
    required this.onSelect,
  });

  final List<CollectionItem> collections;
  final int? selected;
  final String allLabel;
  final ValueChanged<int?> onSelect;

  @override
  Widget build(BuildContext context) {
    final background = context.tokens.background;
    // The end padding keeps the first and last chips outside the fades.
    const edge = 16.0;
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false, overscroll: false),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(edge, 11, edge, 1),
              itemCount: collections.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, index) {
                final item = index == 0 ? null : collections[index - 1];
                return BoldChip(
                  label: item?.name ?? allLabel,
                  color: item?.color,
                  selected: selected == item?.id,
                  onTap: () => onSelect(item?.id),
                );
              },
            ),
          ),
          for (final side in [Alignment.centerLeft, Alignment.centerRight])
            Align(
              alignment: side,
              child: IgnorePointer(
                child: SizedBox(
                  width: edge,
                  height: height,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: side,
                        end: -side,
                        colors: [
                          background,
                          background,
                          background.withValues(alpha: 0),
                        ],
                        stops: const [0, .35, 1],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Shared helpers for both views.
mixin _LinkViewHelpers {
  List<CollectionItem> get collections;

  String? collectionName(LinkItem link) {
    for (final c in collections) {
      if (c.id == link.collectionId) return c.name;
    }
    return null;
  }

  String? kindLabel(AppLocalizations l, LinkKind kind) => switch (kind) {
    LinkKind.video => l.kindVideo,
    LinkKind.article => l.kindArticle,
    LinkKind.post => l.kindPost,
    LinkKind.other => null,
  };

  /// Quick look, open or copy, as chosen in Settings.
  void open(BuildContext context, WidgetRef ref, LinkItem link) =>
      LinkActions.tap(context, ref, link);
}

// Leaves room under the last row for the Add link button.
const _bottomPadding = 18.0 + AppSizes.fabHeight + 24;

class _LinkGrid extends ConsumerWidget with _LinkViewHelpers {
  const _LinkGrid({required this.links, required this.collections});

  final List<LinkItem> links;
  @override
  final List<CollectionItem> collections;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final rows = (links.length / 2).ceil();
    final favorites = ref.watch(favoritesProvider);
    final selected = ref.watch(selectionProvider);
    final selecting = selected.isNotEmpty;
    final sel = ref.read(selectionProvider.notifier);

    Widget card(LinkItem link) => LinkCard(
      key: ValueKey(link.id),
      seed: link.url,
      title: favorites.contains(favoriteKey(link))
          ? '★ ${link.displayTitle}'
          : link.displayTitle,
      domain: link.domain,
      number: l.linkNumber(link.id.toString().padLeft(3, '0')),
      collectionTag: collectionName(link),
      kindLabel: kindLabel(l, link.kind),
      kind: link.kind,
      imageUrl: link.imageUrl,
      imageFile: link.customImagePath,
      state: switch (link.fetchStatus) {
        FetchStatus.ok => LinkCardState.normal,
        FetchStatus.pending => LinkCardState.loading,
        FetchStatus.failed => LinkCardState.failed,
      },
      noPreviewLabel: l.noPreview,
      retryLabel: l.tryAgain,
      loadingLabel: l.gettingPreview,
      selecting: selecting,
      selected: selected.contains(link.id),
      onTap: selecting
          ? () => sel.toggle(link.id)
          : () => open(context, ref, link),
      onLongPress: selecting ? null : () => sel.start(link.id),
      onRetry: () => ref.read(linkRepositoryProvider).retry(link.id),
    );

    return SliverList.separated(
      itemCount: rows,
      separatorBuilder: (_, _) => const SizedBox(height: AppSizes.gridGap),
      itemBuilder: (context, row) {
        final a = links[row * 2];
        final b = row * 2 + 1 < links.length ? links[row * 2 + 1] : null;
        // Cards in a row share the same height, like the CSS grid.
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: card(a)),
              const SizedBox(width: AppSizes.gridGap),
              Expanded(child: b == null ? const SizedBox() : card(b)),
            ],
          ),
        );
      },
    );
  }
}

class _LinkList extends ConsumerWidget with _LinkViewHelpers {
  const _LinkList({required this.links, required this.collections});

  final List<LinkItem> links;
  @override
  final List<CollectionItem> collections;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final favorites = ref.watch(favoritesProvider);
    final selected = ref.watch(selectionProvider);
    final selecting = selected.isNotEmpty;
    final sel = ref.read(selectionProvider.notifier);
    return SliverList.separated(
      itemCount: links.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSizes.listGap),
      itemBuilder: (context, i) {
        final link = links[i];
        final name = collectionName(link);
        final tile = LinkTile(
          key: ValueKey(link.id),
          seed: link.url,
          title: favorites.contains(favoriteKey(link))
              ? '★ ${link.displayTitle}'
              : link.displayTitle,
          subtitle: name == null
              ? link.domain
              : l.linkSubtitle(link.domain, name),
          kind: link.kind,
          imageUrl: link.imageUrl,
          imageFile: link.customImagePath,
          moreLabel: l.moreOptions,
          selecting: selecting,
          selected: selected.contains(link.id),
          onTap: selecting
              ? () => sel.toggle(link.id)
              : () => open(context, ref, link),
          onLongPress: selecting ? null : () => sel.start(link.id),
          onMore: () => showLinkMenu(context, link),
        );
        if (selecting) return tile;
        Widget hint(bool move) => Container(
          alignment: move
              ? AlignmentDirectional.centerStart
              : AlignmentDirectional.centerEnd,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: move ? AppColors.grape : AppColors.danger,
            borderRadius: BorderRadius.circular(AppShape.rCard),
          ),
          child: AppIcon(
            move ? AppIcons.moveTo : AppIcons.trash,
            color: AppColors.ink,
          ),
        );
        return Dismissible(
          key: ValueKey(favoriteKey(link)),
          background: hint(true),
          secondaryBackground: hint(false),
          confirmDismiss: (direction) async {
            if (direction == DismissDirection.startToEnd) {
              await showMoveSheet(
                context,
                linkIds: [link.id],
                currentCollectionId: link.collectionId,
              );
            } else {
              await LinkActions.delete(
                context,
                ref.read(undoDeleteProvider.notifier),
                [link.id],
              );
            }
            // The repository stream owns removal and Undo.
            return false;
          },
          child: tile,
        );
      },
    );
  }
}

/// No links at all (simple version of 05; the full screen comes in M6).
/// First launch / no links yet (05).
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    Widget card(double angle, Color c) => Transform.rotate(
      angle: angle * 3.14159 / 180,
      child: Container(
        width: 92,
        height: 120,
        decoration: boldBox(fill: c, outline: t.outline, radius: 16),
      ),
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Column(
        children: [
          ExcludeSemantics(
            child: SizedBox(
              width: 300,
              height: 280,
              child: Stack(
                children: [
                  Positioned(left: 6, top: 40, child: card(-14, AppColors.sky)),
                  Positioned(
                    right: 6,
                    top: 30,
                    child: card(12, AppColors.pink),
                  ),
                  Positioned(
                    left: 32,
                    top: 196,
                    child: Container(
                      width: 236,
                      height: 14,
                      decoration: BoxDecoration(
                        color: t.sandDeep,
                        borderRadius: const BorderRadius.all(
                          Radius.elliptical(118, 7),
                        ),
                      ),
                    ),
                  ),
                  const Positioned(
                    left: 55,
                    top: 16,
                    child: Mascot(MascotMood.hug, size: 190),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Semantics(
            header: true,
            child: Text(
              l.emptyTitle,
              textAlign: TextAlign.center,
              style: AppText.display(
                40,
                height: 1.02,
                letterSpacing: -1,
                color: t.text,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l.emptyBody,
            textAlign: TextAlign.center,
            style: AppText.body(16, height: 1.5, color: t.muted),
          ),
          const SizedBox(height: 26),
          Row(
            children: [
              Expanded(
                flex: 10,
                child: BoldButton(
                  label: l.importShort,
                  kind: BoldButtonKind.secondary,
                  size: BoldButtonSize.cta,
                  weight: FontWeight.w700,
                  expand: true,
                  onPressed: () => context.push(Routes.data),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 16,
                child: BoldButton(
                  label: l.addFirstLink,
                  icon: AppIcons.plus,
                  size: BoldButtonSize.cta,
                  expand: true,
                  onPressed: () => showAddLinkSheet(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            l.emptyFootnote,
            textAlign: TextAlign.center,
            style: AppText.body(13, weight: FontWeight.w600, color: t.muted),
          ),
        ],
      ),
    );
  }
}

class _NoLinksHere extends StatelessWidget {
  const _NoLinksHere({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.only(bottom: _bottomPadding),
      child: Text(text, style: AppText.body(15, color: context.tokens.muted)),
    ),
  );
}
