part of '../view/settings_page.dart';

class _ShopNameCard extends ConsumerWidget {
  const _ShopNameCard();

  Future<void> _change(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _ShopNameDialog(current: current),
    );
    if (name == null || !context.mounted) return;
    await ref.read(shopNameProvider.notifier).save(name);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(shopNameProvider).value ?? '';

    return SurfaceCard(
      onTap: () => _change(context, ref, name),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _CardHeading(
                  icon: Icons.badge_outlined,
                  title: context.locale.shopName,
                ),
              ),
              Icon(Icons.edit_outlined, color: context.color.primary.strong),
            ],
          ),
          Gap(context.dimensions.space.s8),
          BodyText(name.isEmpty ? context.locale.shopNameExplanation : name),
        ],
      ),
    );
  }
}

class _ShopNameDialog extends StatefulWidget {
  const _ShopNameDialog({required this.current});

  final String current;

  @override
  State<_ShopNameDialog> createState() => _ShopNameDialogState();
}

class _ShopNameDialogState extends State<_ShopNameDialog> {
  late final _name = TextEditingController(text: widget.current);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _onSave() => Navigator.of(context).pop(_name.text);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.locale.shopName),
      content: TextField(
        controller: _name,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        onSubmitted: (_) => _onSave(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.locale.cancel),
        ),
        TextButton(onPressed: _onSave, child: Text(context.locale.save)),
      ],
    );
  }
}
