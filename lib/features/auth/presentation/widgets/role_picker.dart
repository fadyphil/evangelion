import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/user_role.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class RolePicker extends StatelessWidget {
  const RolePicker({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final UserRole selected;

  final ValueChanged<UserRole> onChanged;

  static String labelFor(AppLocalizations strings, UserRole role) =>
      switch (role) {
        UserRole.kid => strings.authRoleKid,
        UserRole.viewerServant => strings.authRoleServant,
        UserRole.adminServant => strings.authRoleAdmin,
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;
    return SegmentedControl<UserRole>(
      values: UserRole.values,
      selected: selected,
      labelOf: (UserRole role) => labelFor(strings, role),

      semanticLabel: strings.authRoleLabel,

      wide: true,
      onChanged: onChanged,
    );
  }
}
