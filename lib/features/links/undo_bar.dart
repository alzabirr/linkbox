import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/tokens.dart';
import '../../app/theme/typography.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/bold_card.dart';
import '../../core/widgets/motion_switcher.dart';
import '../../l10n/app_localizations.dart';
import 'links_providers.dart';

/// "Deleted 3 links · Undo" with a line that shrinks over 5 s (29).
class UndoBar extends ConsumerWidget {
  const UndoBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(undoDeleteProvider);
    return MotionSwitcher(
      panel: true,
      child: pending == null
          ? const SizedBox.shrink()
          : _Bar(key: ObjectKey(pending), pending: pending),
    );
  }
}

class _Bar extends ConsumerWidget {
  const _Bar({super.key, required this.pending});

  final PendingDelete pending;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    return Semantics(
      liveRegion: true,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: BorderRadius.circular(AppShape.rCard),
          border: t.isDark
              ? Border.all(color: t.outline, width: AppShape.stroke)
              : null,
          boxShadow: AppShadows.hard(AppShadows.offMd, t.accent),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: AppIcon(
                        AppIcons.trash,
                        size: 16,
                        strokeWidth: 2.6,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l.deletedLinks(pending.ids.length),
                      style: AppText.body(
                        15,
                        weight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  BoldCard(
                    height: 44,
                    fill: AppColors.sun,
                    outline: AppColors.white,
                    radius: AppShape.rSmall,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    onTap: ref.read(undoDeleteProvider.notifier).undo,
                    semanticLabel: l.undo,
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        l.undo,
                        style: AppText.body(
                          15,
                          weight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Progress line: full → empty over the Undo window.
            RepaintBoundary(
              child: ColoredBox(
                color: AppColors.inkTrack,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 1, end: 0),
                  duration: Duration(
                    milliseconds:
                        (UndoDelete.window.inMilliseconds -
                                DateTime.now()
                                    .difference(pending.startedAt)
                                    .inMilliseconds)
                            .clamp(0, UndoDelete.window.inMilliseconds),
                  ),
                  child: const SizedBox(
                    width: double.infinity,
                    height: 5,
                    child: ColoredBox(color: AppColors.sun),
                  ),
                  builder: (context, v, child) => Transform.scale(
                    scaleX: v,
                    scaleY: 1,
                    alignment: Alignment.centerLeft,
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
