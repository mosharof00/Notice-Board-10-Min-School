import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/widgets/state_message_view.dart';
import '../../../settings/presentation/widgets/settings_sheet.dart';

/// The notice board. Phase 1 shell: header and settings only; the list,
/// filters and states arrive in phase 4.
class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr(LocaleKeys.notices_title)),
        actions: [
          IconButton(
            tooltip: context.tr(LocaleKeys.settings_title),
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => showSettingsSheet(context),
          ),
        ],
      ),
      body: StateMessageView(
        icon: Icons.campaign_outlined,
        title: context.tr(LocaleKeys.states_empty_title),
        message: context.tr(LocaleKeys.states_empty_message),
      ),
    );
  }
}
