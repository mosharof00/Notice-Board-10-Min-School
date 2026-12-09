import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/l10n/locale_keys.g.dart';
import '../core/widgets/state_message_view.dart';
import 'router.dart';

class RouteNotFoundScreen extends StatelessWidget {
  const RouteNotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StateMessageView(
        icon: Icons.explore_off_outlined,
        title: context.tr(LocaleKeys.errors_page_not_found),
        action: FilledButton(
          onPressed: () => context.go(AppRoutes.notices),
          child: Text(context.tr(LocaleKeys.errors_back_home)),
        ),
      ),
    );
  }
}
