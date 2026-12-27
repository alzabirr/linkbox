import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../../app/theme/typography.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/bold_button.dart';
import '../../core/widgets/bold_card.dart';
import '../../core/widgets/mascot.dart';
import '../../l10n/app_localizations.dart';
import '../settings/theme_settings.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});
  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

enum _Stage {
  lost,
  buried,
  intro,
  share,
  choose,
  pick,
  confirm,
  saved,
  detail,
  privacy,
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  var stage = _Stage.lost;
  Timer? _advance;
  @override
  void dispose() {
    _advance?.cancel();
    super.dispose();
  }

  void _finish() {
    ref.read(onboardingDoneProvider.notifier).set(true);
    context.go(Routes.links);
  }

  void _move(int delta) {
    _advance?.cancel();
    final index = stage.index + delta;
    if (index == _Stage.values.length) {
      _finish();
      return;
    }
    if (index >= 0) setState(() => stage = _Stage.values[index]);
    if (stage == _Stage.saved) {
      _advance = Timer(const Duration(milliseconds: 1650), () {
        if (mounted) _move(1);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final reduce = AppMotion.reduce(context);
    final (title, body, button) = switch (stage) {
      _Stage.lost => (l.obLost, l.obLostBody, l.obMe),
      _Stage.buried => (l.obBuried, l.obBuriedBody, l.obBetter),
      _Stage.intro => (l.ob1Title, l.ob1Body, l.obShow),
      _Stage.share ||
      _Stage.choose ||
      _Stage.pick ||
      _Stage.confirm ||
      _Stage.saved ||
      _Stage.detail => ('', '', null),
      _Stage.privacy => (l.ob3Title, l.ob3Body, l.startSaving),
    };
    final demo = stage.index >= _Stage.share.index && stage != _Stage.privacy;
    final duration = reduce ? Duration.zero : const Duration(milliseconds: 320);
    return PopScope(
      canPop: stage == _Stage.lost,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && stage != _Stage.lost) {
          _move(stage == _Stage.detail ? -2 : -1);
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: (demo ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
            .copyWith(statusBarColor: Colors.transparent),
        child: Theme(
          data: AppTheme.light(context.tokens.accent),
          child: Scaffold(
            body: demo
                ? _ReelDemo(
                    stage: stage,
                    onBack: () => _move(stage == _Stage.detail ? -2 : -1),
                    onNext: () => _move(1),
                    onSkip: _finish,
                  )
                : AnimatedContainer(
                    duration: duration,
                    color: switch (stage) {
                      _Stage.intro => const Color(0xFFF0E6D1),
                      _Stage.privacy => const Color(0xFFE7E0F1),
                      _ => AppColors.paper,
                    },
                    child: SafeArea(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 64,
                                      child: stage == _Stage.lost
                                          ? null
                                          : IconButton(
                                              tooltip: l.back,
                                              onPressed: () => _move(-1),
                                              icon: const AppIcon(
                                                AppIcons.back,
                                              ),
                                            ),
                                    ),
                                    Expanded(
                                      child: Semantics(
                                        label: l.stepOf(
                                          stage.index + 1,
                                          _Stage.values.length,
                                        ),
                                        child: Row(
                                          children: [
                                            for (final step in _Stage.values)
                                              Expanded(
                                                child: AnimatedContainer(
                                                  duration: duration,
                                                  margin:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 2,
                                                      ),
                                                  height: 7,
                                                  decoration: BoxDecoration(
                                                    color:
                                                        step.index <=
                                                            stage.index
                                                        ? AppColors.ink
                                                        : AppColors.ink
                                                              .withValues(
                                                                alpha: .14,
                                                              ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          6,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 72,
                                      height: 48,
                                      child: stage == _Stage.privacy
                                          ? null
                                          : TextButton(
                                              onPressed: _finish,
                                              child: Text(
                                                l.skip,
                                                style: AppText.body(
                                                  14,
                                                  weight: FontWeight.w700,
                                                  color: AppColors.ink,
                                                ),
                                              ),
                                            ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: CustomScrollView(
                                  key: ValueKey(stage),
                                  slivers: [
                                    SliverFillRemaining(
                                      hasScrollBody: false,
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          22,
                                          16,
                                          22,
                                          24,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            Semantics(
                                              header: true,
                                              liveRegion: true,
                                              child: Text(
                                                title,
                                                textAlign: TextAlign.center,
                                                style: AppText.display(
                                                  36,
                                                  height:
                                                      l.localeName.startsWith(
                                                        'bn',
                                                      )
                                                      ? 1.22
                                                      : 1.07,
                                                  letterSpacing: -.8,
                                                  color: AppColors.ink,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 12),
                                            Text(
                                              body,
                                              textAlign: TextAlign.center,
                                              style: AppText.body(
                                                17,
                                                height: 1.45,
                                                color: AppColors.ink,
                                              ),
                                            ),
                                            const SizedBox(height: 20),
                                            Expanded(
                                              child: Center(
                                                child: TweenAnimationBuilder<double>(
                                                  duration: duration,
                                                  curve: Curves.easeOutCubic,
                                                  tween: Tween(
                                                    begin: reduce ? 1 : 0,
                                                    end: 1,
                                                  ),
                                                  builder:
                                                      (context, v, child) =>
                                                          Transform.translate(
                                                            offset: Offset(
                                                              0,
                                                              20 * (1 - v),
                                                            ),
                                                            child: Opacity(
                                                              opacity: v,
                                                              child: child,
                                                            ),
                                                          ),
                                                  child: ExcludeSemantics(
                                                    child: SizedBox(
                                                      height:
                                                          stage ==
                                                              _Stage.privacy
                                                          ? 340
                                                          : 378,
                                                      child: FittedBox(
                                                        child: SizedBox(
                                                          width: 390,
                                                          height: 420,
                                                          child: switch (stage) {
                                                            _Stage.lost =>
                                                              _ScatteredLinks(
                                                                l,
                                                              ),
                                                            _Stage.buried =>
                                                              _BuriedLinks(l),
                                                            _Stage.intro =>
                                                              _FindLinkArt(l),
                                                            _ =>
                                                              const _PrivateArt(),
                                                          },
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            if (button != null) ...[
                                              const SizedBox(height: 18),
                                              BoldButton(
                                                label: button,
                                                expand: true,
                                                kind: BoldButtonKind.sun,
                                                trailingIcon:
                                                    AppIcons.arrowRight,
                                                onPressed: () => _move(1),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

const _reelImage = 'assets/onboarding/noodles.webp';

/// Resolve the missing recipe from the previous two scenes.
class _FindLinkArt extends StatelessWidget {
  const _FindLinkArt(this.l);
  final AppLocalizations l;
  @override
  Widget build(BuildContext context) {
    final reduce = AppMotion.reduce(context);
    final letters = l.obQuery.characters;
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        duration: reduce ? Duration.zero : const Duration(milliseconds: 1550),
        tween: Tween(begin: reduce ? 1 : 0, end: 1),
        builder: (context, t, result) {
          final count = (letters.length * const Interval(.05, .46).transform(t))
              .round();
          final reveal = const Interval(
            .42,
            .72,
            curve: Curves.easeOutCubic,
          ).transform(t);
          final pop = const Interval(
            .68,
            1,
            curve: Curves.easeOutBack,
          ).transform(t);
          return Stack(
            children: [
              Positioned(
                top: 18,
                left: 24,
                right: 24,
                child: BoldCard(
                  fill: AppColors.surface,
                  radius: 32,
                  shadow: 3,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      const AppIcon(AppIcons.search, size: 25),
                      const SizedBox(width: 12),
                      Text(
                        letters.take(count).toString(),
                        style: AppText.body(21, weight: FontWeight.w700),
                      ),
                      if (t < .6)
                        Container(width: 2, height: 22, color: AppColors.ink),
                      const Spacer(),
                      const AppIcon(AppIcons.close, size: 18),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 111,
                left: 24,
                right: 24,
                child: Opacity(
                  opacity: reveal,
                  child: Transform.translate(
                    offset: Offset(0, 20 * (1 - reveal)),
                    child: result,
                  ),
                ),
              ),
              const Positioned(
                top: 286,
                left: 55,
                child: BlinkingMascot(size: 140),
              ),
              Positioned(
                left: 188,
                top: 306,
                child: Transform.scale(
                  scale: pop,
                  alignment: Alignment.bottomLeft,
                  child: Transform.rotate(
                    angle: -.08,
                    child: BoldCard(
                      fill: AppColors.mint,
                      radius: 21,
                      shadow: 3,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Text(l.obFound, style: AppText.display(21)),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        child: BoldCard(
          fill: AppColors.surface,
          shadow: 5,
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Image.asset(
                  _reelImage,
                  width: 106,
                  height: 126,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const AppIcon(AppIcons.play, size: 14),
                        const SizedBox(width: 6),
                        Text(
                          l.obSample,
                          style: AppText.body(
                            14,
                            color: const Color(0xff54504c),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(l.obRecipe, style: AppText.display(24, height: 1.12)),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: boldBox(
                        fill: AppColors.cream,
                        outline: AppColors.ink,
                        radius: 12,
                        stroke: 1.5,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const AppIcon(AppIcons.folder, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            l.obRecipes,
                            style: AppText.body(15, weight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrivateArt extends StatelessWidget {
  const _PrivateArt();

  @override
  Widget build(BuildContext context) {
    Widget row(Color c) => Container(
      height: 54,
      decoration: boldBox(fill: c, outline: AppColors.ink, radius: 12),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 112,
          top: 26,
          child: Container(
            width: 166,
            height: 300,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(34),
              border: Border.all(color: AppColors.ink, width: 3),
              boxShadow: AppShadows.hard(AppShadows.offXl, AppColors.ink),
            ),
            child: Column(
              children: [
                Container(
                  width: 50,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(height: 10),
                row(AppColors.pink),
                const SizedBox(height: 10),
                row(AppColors.sky),
                const SizedBox(height: 10),
                row(AppColors.sun),
              ],
            ),
          ),
        ),
        Positioned(
          left: 230,
          top: 200,
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.ink, width: 3),
              boxShadow: AppShadows.hard(AppShadows.offMd, AppColors.ink),
            ),
            child: const Center(
              child: AppIcon(
                AppIcons.lock,
                size: 44,
                strokeWidth: 2.2,
                color: AppColors.ink,
                fill: AppColors.surface,
              ),
            ),
          ),
        ),
        const Positioned(
          left: 30,
          top: 240,
          child: Mascot(MascotMood.sleepy, size: 130),
        ),
      ],
    );
  }
}

// Local vector marks keep the tutorial usable before the first network request.
const _sources = [
  (
    'Chrome',
    14.0,
    34.0,
    -.12,
    '''<circle cx="16" cy="16" r="16" fill="#fbbc04"/><path d="M2.14 8A16 16 0 0 1 30 8H16L9 20Z" fill="#ea4335"/><path d="M2.14 8A16 16 0 0 0 16 32L23 20H9Z" fill="#34a853"/><circle cx="16" cy="16" r="7.5" fill="#4285f4" stroke="white" stroke-width="2"/>''',
  ),
  (
    'Instagram',
    213.0,
    13.0,
    .12,
    '''<defs><linearGradient id="i" x1="0" y1="1" x2=".7" y2="0"><stop stop-color="#ffbf36"/><stop offset=".5" stop-color="#fa2563"/><stop offset="1" stop-color="#8044dd"/></linearGradient></defs><rect width="32" height="32" rx="8" fill="url(#i)"/><g fill="none" stroke="white" stroke-width="2.4"><rect x="5" y="5" width="22" height="22" rx="7"/><circle cx="16" cy="16" r="5.5"/></g><circle cx="23" cy="9" r="1.6" fill="white"/>''',
  ),
  (
    'TikTok',
    233.0,
    96.0,
    -.09,
    '''<rect width="32" height="32" rx="7"/><path d="M14 16a5 5 0 1 0 4 5V6q1 7 8 7" stroke="#10eaef" stroke-width="4" fill="none"/><path d="M15 17a5 5 0 1 0 4 5V7q1 7 8 7" stroke="white" stroke-width="3.5" fill="none"/>''',
  ),
  (
    'X',
    12.0,
    183.0,
    .09,
    '''<rect width="32" height="32" rx="7"/><path d="M6 6H12L26 26H20Z M6 26L14 17 M18 14L25 6" stroke="white" stroke-width="2" fill="none"/>''',
  ),
  (
    'Facebook',
    21.0,
    342.0,
    -.09,
    '''<rect width="32" height="32" rx="7" fill="#1877f2"/><path fill="white" d="M14 32V20H9V15H14V11Q14 4 21 4H25V9H22Q20 9 20 12V15H25L24 20H20V32Z"/>''',
  ),
  (
    'YouTube',
    211.0,
    328.0,
    .13,
    '''<rect y="5" width="32" height="22" rx="6" fill="#ff0033"/><path d="M13 11L22 16L13 21Z" fill="white"/>''',
  ),
  (
    'Reddit',
    219.0,
    169.0,
    -.13,
    '''<circle cx="16" cy="16" r="16" fill="#ff4500"/><path d="M16 13L18 6L24 7" stroke="white" stroke-width="1.5" fill="none"/><circle cx="24" cy="7" r="2" fill="white"/><g fill="white"><ellipse cx="16" cy="19" rx="11" ry="7.5"/><circle cx="6" cy="16" r="3"/><circle cx="26" cy="16" r="3"/></g><g fill="#ff4500"><circle cx="12" cy="18" r="2"/><circle cx="20" cy="18" r="2"/></g><path d="M12 22Q16 25 20 22" stroke="#ff4500" fill="none"/>''',
  ),
];

class _ScatteredLinks extends StatelessWidget {
  const _ScatteredLinks(this.l);
  final AppLocalizations l;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    duration: AppMotion.reduce(context)
        ? Duration.zero
        : const Duration(milliseconds: 1250),
    tween: Tween(begin: 0, end: 1),
    builder: (context, t, child) => Stack(
      children: [
        Positioned(
          left: 61,
          top: 102,
          child: Transform.rotate(angle: -.07, child: _RecipeCard(l)),
        ),
        for (final (i, source) in _sources.indexed)
          Positioned(
            left: source.$2,
            top: source.$3,
            child: Builder(
              builder: (context) {
                final v = Curves.easeOutBack.transform(
                  ((t - i * .085) / .47).clamp(0.0, 1.0),
                );
                return Transform.translate(
                  offset: Offset(
                    (120 - source.$2) * (1 - v),
                    (180 - source.$3) * (1 - v),
                  ),
                  child: Transform.rotate(
                    angle: source.$4 * v,
                    child: Transform.scale(
                      scale: v,
                      child: BoldCard(
                        fill: AppColors.surface,
                        shadow: 3,
                        radius: 14,
                        stroke: 1.8,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.string(
                              '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">${source.$5}</svg>',
                              width: 32,
                              height: 32,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              source.$1,
                              style: AppText.body(
                                15,
                                weight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const AppIcon(AppIcons.link, size: 14),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        const Positioned(
          left: 20,
          top: 105,
          child: Mascot(MascotMood.confused, size: 81),
        ),
      ],
    ),
  );
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard(this.l);
  final AppLocalizations l;
  @override
  Widget build(BuildContext context) => BoldCard(
    width: 264,
    fill: AppColors.surface,
    shadow: 5,
    padding: const EdgeInsets.all(12),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            _reelImage,
            width: 240,
            height: 124,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 9),
        Text(
          l.obRecipe,
          style: AppText.display(20, height: 1.2),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(l.obSample, style: AppText.body(14, color: AppColors.ink)),
      ],
    ),
  );
}

class _BuriedLinks extends StatelessWidget {
  const _BuriedLinks(this.l);
  final AppLocalizations l;
  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      for (var i = 3; i >= 1; i--)
        Transform.translate(
          offset: Offset(0, 23.0 * i),
          child: Transform.rotate(
            angle: i.isOdd ? .09 : -.09,
            child: BoldCard(
              width: 264,
              height: 218,
              fill: [
                AppColors.white,
                AppColors.pink,
                AppColors.sky,
                AppColors.mint,
              ][i],
              child: const SizedBox(),
            ),
          ),
        ),
      Transform.rotate(angle: -.06, child: _RecipeCard(l)),
      Positioned(
        top: 148,
        child: TweenAnimationBuilder<double>(
          duration: AppMotion.reduce(context)
              ? Duration.zero
              : const Duration(milliseconds: 850),
          tween: Tween(begin: 0, end: 1),
          builder: (context, t, child) => Transform.rotate(
            angle: -.15,
            child: Transform.scale(
              scale: Curves.easeOutBack.transform(
                ((t - .55) / .45).clamp(0.0, 1.0),
              ),
              child: child,
            ),
          ),
          child: BoldCard(
            fill: AppColors.paper,
            outline: const Color(0xffb52b41),
            radius: 8,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Text(
              l.obUnopened,
              style: AppText.display(24, color: const Color(0xffb52b41)),
            ),
          ),
        ),
      ),
      const Positioned(
        right: 10,
        bottom: 28,
        child: Mascot(MascotMood.sleepy, size: 112),
      ),
    ],
  );
}

/// Local practice session. Never launches a share intent or writes a link.
class _ReelDemo extends StatelessWidget {
  const _ReelDemo({
    required this.stage,
    required this.onNext,
    required this.onBack,
    required this.onSkip,
  });
  final _Stage stage;
  final VoidCallback onNext, onBack, onSkip;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final first = stage == _Stage.share;
    final reduce = AppMotion.reduce(context);
    final duration = reduce ? Duration.zero : const Duration(milliseconds: 370);
    return Stack(
      fit: StackFit.expand,
      children: [
        TweenAnimationBuilder<double>(
          duration: reduce ? Duration.zero : const Duration(milliseconds: 1400),
          tween: Tween(begin: 1, end: 1.06),
          curve: Curves.easeOut,
          builder: (context, v, child) =>
              Transform.scale(scale: v, child: child),
          child: Image.asset(
            _reelImage,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black87,
                Colors.transparent,
                Colors.transparent,
                Colors.black,
              ],
              stops: [0, .29, .57, 1],
            ),
          ),
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 16, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Align(
                    alignment: Alignment.centerRight,
                    child: AppIcon(
                      AppIcons.heart,
                      size: 30,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 18,
                        backgroundColor: AppColors.sun,
                        child: AppIcon(AppIcons.food, color: AppColors.ink),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l.obSample,
                          style: AppText.body(
                            16,
                            color: Colors.white,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l.obRecipe,
                    style: AppText.display(25, color: Colors.white),
                  ),
                  Text(l.obTime, style: AppText.body(15, color: Colors.white)),
                  if (first)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: onNext,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                l.obTapShare,
                                style: AppText.body(
                                  17,
                                  weight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            TweenAnimationBuilder<double>(
                              duration: reduce
                                  ? Duration.zero
                                  : const Duration(milliseconds: 1350),
                              tween: Tween(begin: 0, end: 1),
                              builder: (context, v, child) => Container(
                                width: 60,
                                height: 60,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.sun,
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.sun.withValues(
                                        alpha: .22,
                                      ),
                                      spreadRadius: reduce
                                          ? 0
                                          : 8 * (1 - (v * 3 % 1)),
                                    ),
                                  ],
                                ),
                                child: child,
                              ),
                              child: const AppIcon(
                                AppIcons.plane,
                                size: 30,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 76),
                ],
              ),
            ),
          ),
        ),
        if (!first) const ColoredBox(color: Colors.black54),
        SafeArea(
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: l.back,
                    onPressed: onBack,
                    icon: const AppIcon(AppIcons.back, color: Colors.white),
                  ),
                  Expanded(
                    child: Semantics(
                      label: l.stepOf(stage.index + 1, _Stage.values.length),
                      child: Row(
                        children: [
                          for (final step in _Stage.values)
                            Expanded(
                              child: AnimatedContainer(
                                duration: duration,
                                height: 5,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(6),
                                  color: step.index <= stage.index
                                      ? AppColors.sun
                                      : Colors.white38,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: onSkip,
                    child: Text(
                      l.skip,
                      style: AppText.body(
                        14,
                        color: Colors.white,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              if (first || stage == _Stage.choose)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Text(
                    first ? l.obReel : l.obChoose,
                    textAlign: TextAlign.center,
                    style: AppText.body(
                      17,
                      color: Colors.white,
                      weight: FontWeight.w800,
                    ),
                  ),
                ),
              if (!first)
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey(
                          stage == _Stage.confirm ? _Stage.pick : stage,
                        ),
                        duration: duration,
                        curve: Curves.easeOutCubic,
                        tween: Tween(begin: 1, end: 0),
                        builder: (context, v, child) => FractionalTranslation(
                          translation: Offset(0, v),
                          child: child,
                        ),
                        child: Material(
                          color: AppColors.paper,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(28),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: SingleChildScrollView(
                            child: _Spotlight(
                              stage: stage,
                              builder: (target) => Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  12,
                                  20,
                                  26,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 5,
                                      decoration: BoxDecoration(
                                        color: Colors.black26,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    ...sheet(l, reduce, target),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> sheet(AppLocalizations l, bool reduce, GlobalKey target) {
    Widget heading(String value) => Semantics(
      header: true,
      liveRegion: true,
      child: Text(
        value,
        textAlign: TextAlign.center,
        style: AppText.display(25, height: 1.2),
      ),
    );
    const gap = SizedBox(height: 16);
    final thumb = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset(_reelImage, width: 58, height: 58, fit: BoxFit.cover),
    );
    final summary = Row(
      children: [
        thumb,
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.obSample, style: AppText.body(14)),
              Text(l.obRecipe, style: AppText.display(20)),
            ],
          ),
        ),
      ],
    );
    switch (stage) {
      case _Stage.choose:
        return [
          summary,
          const Divider(height: 32),
          heading(l.obSharing),
          gap,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const ExcludeSemantics(
                child: CircleAvatar(
                  backgroundColor: Color(0xffe0e1df),
                  child: AppIcon(AppIcons.mail, color: Colors.black54),
                ),
              ),
              Flexible(
                child: BoldCard(
                  key: target,
                  fill: AppColors.surface,
                  shadow: 0,
                  semanticLabel: l.obChoose,
                  onTap: onNext,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: Column(
                    children: [
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.paper,
                          borderRadius: BorderRadius.all(Radius.circular(14)),
                        ),
                        child: Mascot(MascotMood.happy, size: 60),
                      ),
                      Text(
                        l.appTitle,
                        style: AppText.body(17, weight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ),
              const ExcludeSemantics(
                child: CircleAvatar(
                  backgroundColor: Color(0xffe0e1df),
                  child: AppIcon(AppIcons.copy, color: Colors.black54),
                ),
              ),
            ],
          ),
        ];
      case _Stage.pick:
      case _Stage.confirm:
        final picked = stage == _Stage.confirm;
        return [
          heading(l.obSaveTo),
          gap,
          summary,
          const Divider(height: 28),
          for (final (name, icon, color) in [
            (l.obRecipes, AppIcons.food, AppColors.sun),
            (l.obTravel, AppIcons.plane, AppColors.sky),
            (l.obHome, AppIcons.home, AppColors.pink),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: name == l.obRecipes
                  ? BoldCard(
                      key: picked ? null : target,
                      fill: picked ? AppColors.cream : AppColors.white,
                      shadow: picked ? 0 : 3,
                      selected: picked,
                      onTap: picked ? null : onNext,
                      semanticLabel: l.obPick,
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const AppIcon(AppIcons.food),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              name,
                              style: AppText.body(17, weight: FontWeight.w800),
                            ),
                          ),
                          if (picked)
                            const AppIcon(AppIcons.check)
                          else
                            Flexible(
                              child: Text(
                                l.obPick,
                                style: AppText.body(
                                  14,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    )
                  : ExcludeSemantics(
                      child: Opacity(
                        opacity: .52,
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: color,
                                child: AppIcon(
                                  icon,
                                  size: 19,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(name, style: AppText.body(16)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
          gap,
          Column(
            key: picked ? target : null,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 30,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: picked
                      ? Text(
                          l.obNowSave,
                          style: AppText.body(14, weight: FontWeight.w800),
                        )
                      : null,
                ),
              ),
              AnimatedOpacity(
                opacity: picked ? 1 : .35,
                duration: reduce
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                child: BoldButton(
                  label: picked ? l.obSaveRecipe : l.saveLink,
                  kind: BoldButtonKind.sun,
                  expand: true,
                  onPressed: picked ? onNext : null,
                ),
              ),
            ],
          ),
        ];
      case _Stage.saved:
        return [
          const SizedBox(width: double.infinity, height: 60),
          TweenAnimationBuilder<double>(
            duration: reduce
                ? Duration.zero
                : const Duration(milliseconds: 680),
            curve: Curves.elasticOut,
            tween: Tween(begin: 0, end: 1),
            builder: (context, v, child) =>
                Transform.scale(scale: v, child: child),
            child: const CircleAvatar(
              radius: 54,
              backgroundColor: AppColors.mint,
              child: AppIcon(AppIcons.check, size: 62, color: AppColors.ink),
            ),
          ),
          gap,
          heading(l.obSaved),
          gap,
          Text(l.obRecipes, style: AppText.body(18)),
          const SizedBox(height: 58),
        ];
      case _Stage.detail:
        return [
          heading(l.obDetail),
          gap,
          BoldCard(
            fill: Colors.white,
            shadow: 3,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    _reelImage,
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                gap,
                Text(l.obRecipe, style: AppText.display(22)),
                Text(l.obTime, style: AppText.body(15)),
                gap,
                Row(
                  children: [
                    const AppIcon(AppIcons.folder, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l.obRecipes,
                        style: AppText.body(16, weight: FontWeight.w700),
                      ),
                    ),
                    const AppIcon(AppIcons.check),
                  ],
                ),
              ],
            ),
          ),
          gap,
          Text(l.obSavedBody, style: AppText.body(16, height: 1.4)),
          gap,
          BoldButton(
            label: l.next,
            kind: BoldButtonKind.sun,
            expand: true,
            onPressed: onNext,
          ),
        ];
      default:
        return [];
    }
  }
}

/// Paint in the scroll content's coordinates so the opening follows the
/// actual control, even after a locale, font size or viewport change.
class _Spotlight extends StatefulWidget {
  const _Spotlight({required this.stage, required this.builder});
  final _Stage stage;
  final Widget Function(GlobalKey) builder;
  @override
  State<_Spotlight> createState() => _SpotlightState();
}

class _SpotlightState extends State<_Spotlight> {
  final panel = GlobalKey();
  final target = GlobalKey();
  @override
  void initState() {
    super.initState();
    reveal();
  }

  @override
  void didUpdateWidget(_Spotlight oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stage != widget.stage) reveal();
  }

  void reveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final control = target.currentContext;
      if (control != null) {
        Scrollable.ensureVisible(
          control,
          alignment: .65,
          duration: AppMotion.reduce(context)
              ? Duration.zero
              : const Duration(milliseconds: 250),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final guided =
        widget.stage == _Stage.choose ||
        widget.stage == _Stage.pick ||
        widget.stage == _Stage.confirm;
    final child = widget.builder(target);
    if (!guided) return child;
    final reduce = AppMotion.reduce(context);
    return TweenAnimationBuilder<double>(
      key: ValueKey(widget.stage),
      duration: reduce ? Duration.zero : const Duration(milliseconds: 1150),
      tween: Tween(begin: reduce ? 1 : 0, end: 1),
      builder: (context, t, content) => CustomPaint(
        key: panel,
        foregroundPainter: _FocusMask(panel, target, t),
        child: content,
      ),
      child: child,
    );
  }
}

class _FocusMask extends CustomPainter {
  const _FocusMask(this.panel, this.target, this.t);
  final GlobalKey panel, target;
  final double t;
  @override
  bool? hitTest(Offset position) => false;
  @override
  void paint(Canvas c, Size size) {
    final root = panel.currentContext?.findRenderObject();
    final control = target.currentContext?.findRenderObject();
    if (root is! RenderBox || control is! RenderBox || !control.hasSize) return;
    final rect =
        control.localToGlobal(Offset.zero, ancestor: root) & control.size;
    final enter = Curves.easeOut.transform((t * 4).clamp(0.0, 1.0));
    final pulse = 1 - ((t * 3 % 1) * 2 - 1).abs();
    final hole = RRect.fromRectAndRadius(
      rect.inflate(7),
      const Radius.circular(22),
    );
    final mask = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(hole);
    c.drawPath(
      mask,
      Paint()..color = Colors.black.withValues(alpha: .52 * enter),
    );
    c.drawRRect(
      hole.inflate(1 + pulse * 3),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 + pulse * 2
        ..color = AppColors.sun.withValues(alpha: enter * (.65 + .35 * pulse)),
    );
  }

  @override
  bool shouldRepaint(_FocusMask old) => true;
}
