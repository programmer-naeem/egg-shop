part of '../view/settings_page.dart';

class _BackupFileCard extends ConsumerWidget {
  const _BackupFileCard({required this.status});

  final BackupStatusEntity status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = context.locale;
    final space = context.dimensions.space;
    final tone = context.color.dukan;
    final isWorking = ref.watch(backupActionsProvider).isLoading;
    final actions = ref.read(backupActionsProvider.notifier);
    final lastExportedAt = status.lastExportedAt;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHeading(icon: Icons.save_alt, title: locale.backupFileTitle),
          Gap(space.s8),
          BodyText(locale.backupFileExplanation),
          if (lastExportedAt != null) ...[
            Gap(space.s8),
            BodySmallText.muted(
              locale.backupFileLast(context.format.dateTime(lastExportedAt)),
            ),
          ],
          Gap(space.s12),
          Row(
            children: [
              Expanded(
                child: ToneButton.tinted(
                  label: locale.backupFileSave,
                  icon: Icons.download,
                  tone: tone,
                  isLoading: isWorking && actions.task == .saveFile,
                  onPressed: actions.saveFile,
                ),
              ),
              Gap(space.s12),
              Expanded(
                child: ToneButton.tinted(
                  label: locale.backupFileShare,
                  icon: Icons.share,
                  tone: tone,
                  isLoading: isWorking && actions.task == .shareFile,
                  onPressed: actions.shareFile,
                ),
              ),
            ],
          ),
          Gap(space.s12),
          OutlinedButton.icon(
            onPressed: isWorking ? null : actions.importFile,
            icon: const Icon(Icons.restore),
            label: Text(locale.importFile),
          ),
          Gap(space.s8),
          BodySmallText.muted(locale.importExplanation),
        ],
      ),
    );
  }
}
