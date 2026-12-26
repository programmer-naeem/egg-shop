part of '../view/settings_page.dart';

class _LanguageCard extends ConsumerWidget {
  const _LanguageCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(localizationProvider);

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHeading(icon: Icons.language, title: context.locale.language),
          Gap(context.dimensions.space.s12),
          SegmentedButton<Locale>(
            segments: [
              for (final locale in AppLocalizations.supportedLocales)
                ButtonSegment(
                  value: locale,
                  label: Text(
                    context.locale.getLanguageName(locale.languageCode),
                  ),
                ),
            ],
            selected: {current},
            onSelectionChanged: (selection) => ref
                .read(localizationProvider.notifier)
                .changeLocale(selection.single),
          ),
        ],
      ),
    );
  }
}
