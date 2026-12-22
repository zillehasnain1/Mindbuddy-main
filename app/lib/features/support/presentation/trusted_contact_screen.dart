import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/buttons/app_buttons.dart';
import '../../../shared/cards/app_card.dart';
import '../../../shared/cards/app_message.dart';
import '../../../shared/cards/app_scaffold.dart';
import '../../../shared/forms/app_text_field.dart';
import '../data/trusted_contact_repository.dart';
import '../domain/trusted_contact.dart';

/// Choosing the one person the app will help you reach (spec §7.12, §7.13).
///
/// The screen says plainly what the app does and does not do with this: it
/// stays on the phone, it is never uploaded, and the app never messages anyone
/// by itself. That last point matters — a student must not worry that adding
/// somebody here means that person will be told things.
class TrustedContactScreen extends ConsumerStatefulWidget {
  const TrustedContactScreen({super.key});

  @override
  ConsumerState<TrustedContactScreen> createState() =>
      _TrustedContactScreenState();
}

class _TrustedContactScreenState extends ConsumerState<TrustedContactScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();

  bool _loaded = false;
  bool _saved = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _fill(TrustedContact? contact) {
    if (_loaded) return;
    _loaded = true;
    if (contact == null) return;
    _name.text = contact.name;
    _phone.text = contact.phone;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final existing = ref.watch(trustedContactProvider);

    existing.whenData(_fill);

    return AppScaffold(
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.trustedContactTitle, style: context.text.displaySmall),
          const SizedBox(height: AppSpace.sm),
          Text(
            l.trustedContactBody,
            style: context.text.bodyLarge?.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: AppSpace.md),

          AppCard(
            color: colors.mood(Mood.calm).tint,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lock_outline_rounded, size: 18, color: colors.safe),
                const SizedBox(width: AppSpace.xs),
                Expanded(
                  child: Text(
                    l.trustedContactPrivacy,
                    style: context.text.bodyMedium?.copyWith(color: colors.ink),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md),

          if (existing.isLoading && !_loaded)
            const AppLoadingBlock(height: 120)
          else ...[
            AppTextField(
              label: l.trustedContactName,
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpace.sm),
            AppTextField(
              label: l.trustedContactPhone,
              controller: _phone,
              keyboardType: TextInputType.phone,
              helpText: l.trustedContactPhoneHelp,
              errorText: _error,
            ),
            const SizedBox(height: AppSpace.md),
            AppButton(label: l.actionSave, onPressed: _save),
            if (existing.value != null) ...[
              const SizedBox(height: AppSpace.xs),
              AppButton(
                label: l.trustedContactRemove,
                tone: AppButtonTone.quiet,
                icon: Icons.delete_outline_rounded,
                onPressed: _remove,
              ),
            ],
            if (_saved) ...[
              const SizedBox(height: AppSpace.sm),
              AppMessage(
                text: l.trustedContactSaved,
                tone: AppMessageTone.done,
              ),
            ],
          ],
          const SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final contact = TrustedContact(
      name: _name.text.trim(),
      phone: _phone.text.trim(),
    );

    if (!contact.isUsable || contact.dialDigits.length < 7) {
      setState(() {
        _error = AppLocalizations.of(context).trustedContactInvalid;
        _saved = false;
      });
      return;
    }

    await ref.read(trustedContactRepositoryProvider).save(contact);
    ref.invalidate(trustedContactProvider);

    if (!mounted) return;
    setState(() {
      _error = null;
      _saved = true;
    });
  }

  Future<void> _remove() async {
    await ref.read(trustedContactRepositoryProvider).clear();
    ref.invalidate(trustedContactProvider);

    if (!mounted) return;
    _name.clear();
    _phone.clear();
    setState(() {
      _saved = false;
      _error = null;
    });
  }
}
