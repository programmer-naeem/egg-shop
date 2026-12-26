part of '../view/settings_page.dart';

class _DriveCard extends ConsumerWidget {
  const _DriveCard({required this.status});

  final BackupStatusEntity status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = context.locale;
    final space = context.dimensions.space;
    final isWorking = ref.watch(backupActionsProvider).isLoading;
    final actions = ref.read(backupActionsProvider.notifier);
    final lastSyncedAt = status.lastSyncedAt;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHeading(
            icon: Icons.cloud_upload_outlined,
            title: locale.driveTitle,
          ),
          Gap(space.s8),
          if (!status.isDriveSupported)
            BodyText(locale.driveUnsupported)
          else ...[
            BodyText(locale.driveExplanation),
            Gap(space.s8),
            if (lastSyncedAt != null) ...[
              BodySmallText.muted(
                locale.driveLastSynced(context.format.dateTime(lastSyncedAt)),
              ),
              _SyncState(isSynced: !status.hasUnsyncedChanges),
            ],
            Gap(space.s12),
            ToneButton(
              label: locale.driveSyncNow,
              icon: Icons.sync,
              tone: context.color.dukan,
              isLoading: isWorking && actions.task == .sync,
              onPressed: actions.syncWithDrive,
            ),
            if (status.isDriveConnected)
              TextButton(
                onPressed: isWorking ? null : actions.disconnectDrive,
                child: Text(locale.driveDisconnect),
              ),
          ],
        ],
      ),
    );
  }
}

class _SyncState extends StatelessWidget {
  const _SyncState({required this.isSynced});

  final bool isSynced;

  @override
  Widget build(BuildContext context) {
    final status = context.color.status;
    final color = isSynced ? status.success : status.warning;

    return Row(
      children: [
        Icon(
          isSynced ? Icons.cloud_done_outlined : Icons.cloud_queue,
          size: context.dimensions.size.iconMedium,
          color: color,
        ),
        Gap(context.dimensions.space.s8),
        Expanded(
          child: BodyStrongText(
            isSynced
                ? context.locale.driveUpToDate
                : context.locale.driveHasChanges,
            color: color,
          ),
        ),
      ],
    );
  }
}
