part of '../view/home_page.dart';

/// Shows only when the books have not been copied off the phone lately.
class _BackupReminder extends ConsumerWidget {
  const _BackupReminder();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(homeBackupStatusProvider).value;
    final now = ref.watch(clockProvider)();
    if (status == null || !status.needsReminder(now)) {
      return const SizedBox.shrink();
    }

    final space = context.dimensions.space;
    final color = context.color.status.warning;

    return Padding(
      padding: EdgeInsets.only(bottom: space.s12),
      child: SurfaceCard(
        color: context.color.status.warningTint,
        onTap: () => context.goNamed(Routes.settings.name),
        padding: EdgeInsets.all(space.s12),
        child: Row(
          children: [
            Icon(Icons.shield_outlined, color: color),
            Gap(space.s12),
            Expanded(child: BodySmallText(context.locale.backupReminder)),
            Icon(Icons.chevron_right, color: color),
          ],
        ),
      ),
    );
  }
}
