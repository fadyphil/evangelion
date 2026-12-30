import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/user_role.dart';
import 'package:evangelion/core/navigation/app_routes.dart';
import 'package:evangelion/core/navigation/role_access.dart';
import 'package:evangelion/features/servant/presentation/servant_l10n.dart';
import 'package:evangelion/features/servant/presentation/widgets/servant_hub_card.dart';
import 'package:evangelion/features/servant/presentation/widgets/servant_hub_masthead.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

enum ServantHubEntry {
  report(
    UserCapability.viewServantReport,
    AppRoutes.servantReport,
    ServantHubCardStyle.hero,
    Icons.groups_outlined,
  ),

  schedule(
    UserCapability.scheduleReading,
    AppRoutes.servantSchedule,
    ServantHubCardStyle.duty,
    Icons.menu_book_outlined,
  ),

  questions(
    UserCapability.manageQuestions,
    AppRoutes.servantQuestions,
    ServantHubCardStyle.duty,
    Icons.quiz_outlined,
  ),

  reader(
    UserCapability.readOwnReading,
    AppRoutes.home,
    ServantHubCardStyle.exit,
    Icons.auto_stories_outlined,
  );

  const ServantHubEntry(this.capability, this.route, this.style, this.icon);

  final UserCapability capability;

  final String route;

  final ServantHubCardStyle style;

  final IconData icon;

  String title(AppLocalizations strings) => switch (this) {
    ServantHubEntry.report => strings.servantHubReportTitle,
    ServantHubEntry.schedule => strings.servantHubScheduleTitle,
    ServantHubEntry.questions => strings.servantHubQuestionsTitle,
    ServantHubEntry.reader => strings.servantHubReaderTitle,
  };

  String blurb(AppLocalizations strings) => switch (this) {
    ServantHubEntry.report => strings.servantHubReportBlurb,
    ServantHubEntry.schedule => strings.servantHubScheduleBlurb,
    ServantHubEntry.questions => strings.servantHubQuestionsBlurb,
    ServantHubEntry.reader => strings.servantHubReaderBlurb,
  };
}

@RoutePage()
class ServantHomePage extends StatelessWidget {
  const ServantHomePage({super.key, this.roleAccess, this.today});

  final RoleAccess? roleAccess;

  final DateTime Function()? today;

  static const double groupGap = EvaSpacing.xxl;

  static const double dutyGap = EvaSpacing.md;

  static const double bottomGap = EvaSpacing.xxl;

  @override
  Widget build(BuildContext context) {
    final RoleAccess access = roleAccess ?? getIt<RoleAccess>();

    final UserRole role = access.role;
    final AppLocalizations strings = context.l10n;

    final List<ServantHubEntry> granted = <ServantHubEntry>[
      for (final ServantHubEntry entry in ServantHubEntry.values)
        if (access.allowsRole(role, entry.capability)) entry,
    ];

    return NeuralScaffold(
      scrollable: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(height: EvaSpacing.md),
          ServantHubMasthead(
            title: strings.servantHubTitle,
            roleLabel: switch (role) {
              UserRole.adminServant => strings.servantHubRoleAdmin,
              UserRole.viewerServant => strings.servantHubRoleViewer,

              UserRole.kid => strings.servantHubRoleReader,
            },
            dayLabel: servantDayLabel(context, (today ?? DateTime.now)()),
          ),

          for (final ServantHubCardStyle style in ServantHubCardStyle.values)
            ..._group(context, style, granted, strings),
          const SizedBox(height: bottomGap),
        ],
      ),
    );
  }

  List<Widget> _group(
    BuildContext context,
    ServantHubCardStyle style,
    List<ServantHubEntry> granted,
    AppLocalizations strings,
  ) {
    final List<ServantHubEntry> entries = <ServantHubEntry>[
      for (final ServantHubEntry entry in granted)
        if (entry.style == style) entry,
    ];
    if (entries.isEmpty) return const <Widget>[];

    return switch (style) {
      ServantHubCardStyle.hero => <Widget>[
        const SizedBox(height: groupGap),
        for (final ServantHubEntry entry in entries)
          _card(context, entry, strings),
      ],
      ServantHubCardStyle.duty => <Widget>[
        const SizedBox(height: groupGap),

        EvaSectionHeader(label: strings.servantHubDutiesLabel),
        for (int i = 0; i < entries.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: dutyGap),
          _card(context, entries[i], strings),
        ],
      ],
      ServantHubCardStyle.exit => <Widget>[
        const SizedBox(height: groupGap),

        const HairlineDivider(),
        for (final ServantHubEntry entry in entries)
          _card(context, entry, strings),
      ],
    };
  }

  Widget _card(
    BuildContext context,
    ServantHubEntry entry,
    AppLocalizations strings,
  ) => ServantHubCard(
    style: entry.style,
    title: entry.title(strings),
    description: entry.blurb(strings),
    icon: entry.icon,
    onTap: () => _open(context, entry.route),
  );

  void _open(BuildContext context, String route) {
    context.router.pushPath<void>(route);
  }
}
