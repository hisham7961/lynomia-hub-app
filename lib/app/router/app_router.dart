/// الموجّه (§15) — go_router: إعادة توجيه مصادقة، روابط عميقة `/m/*` و`/app/*`،
/// شاشة تحديث حاجبة، وقشرتان بحسب نمط الحساب الخادمي (§10 §12):
/// الداخلي خمس وجهات، والعميل قشرة بوابته — ولا يعبر أحدهما لقشرة الآخر.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_envelope.dart';
import '../../core/links/deep_link.dart';
import '../../core/ui/async_view.dart';
import '../../core/ui/context_x.dart';
import '../../features/activation/activation_screen.dart';
import '../../features/approvals/approval_sheet.dart';
import '../../features/approvals/approvals_screen.dart';
import '../../features/ask/ask_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/channels/channel_screens.dart';
import '../../features/home/home_screen.dart';
import '../../features/inventory/inventory_screens.dart';
import '../../features/launch/launch_gate_screen.dart';
import '../../features/members/client_members_screen.dart';
import '../../features/messages/messages_screens.dart';
import '../../features/modules/module_list_screen.dart';
import '../../features/my_work/my_work_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/law/law_forms.dart';
import '../../features/law/law_panels.dart';
import '../../features/law/law_rules.dart';
import '../../features/law/law_screens.dart';
import '../../features/ops/books_audit_screens.dart';
import '../../features/ops/books_screens.dart';
import '../../features/ops/changes_screens.dart';
import '../../features/ops/decisions_screens.dart';
import '../../features/ops/finance_screens.dart';
import '../../features/ops/companies_screen.dart';
import '../../features/ops/compliance_screens.dart';
import '../../features/ops/continuity_screens.dart';
import '../../features/ops/customers_screens.dart';
import '../../features/ops/evidence_form.dart';
import '../../features/ops/flow_screens.dart';
import '../../features/ops/ops_screens.dart';
import '../../features/ops/outlook_screen.dart';
import '../../features/ops/reports_screens.dart';
import '../../features/ops/plan_review_form.dart';
import '../../features/ops/plans_screens.dart';
import '../../features/ops/sales_screens.dart';
import '../../features/ops/stock_screens.dart';
import '../../features/ops/workforce_screens.dart';
import '../../features/portal/client_home_screen.dart';
import '../../features/portal/client_shell.dart';
import '../../features/portal/portal_screens.dart';
import '../../features/portal/ticket_screens.dart';
import '../../features/profile/account_screen.dart';
import '../../features/profile/diagnostics_screen.dart';
import '../../features/profile/pins_screen.dart';
import '../../features/profile/sessions_screen.dart';
import '../../features/records/record_form_screen.dart';
import '../../features/records/record_screen.dart';
import '../../features/saved/saved_screen.dart';
import '../../features/scanner/scanner_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/shell/app_shell.dart';
import '../../features/tracking/tracking_screen.dart';
import '../../features/workday/agenda_screen.dart';
import '../../features/workday/custody_screen.dart';
import '../../features/workday/reports_screen.dart';
import '../../features/workday/workday_screen.dart';
import '../../features/workspaces/domains_screen.dart';
import '../bootstrap/launch_controller.dart';
import '../di/app_scope.dart';

/// رابط سجل قانوني ⇐ شاشته: الطلب ورقته، وغيره سجله.
String _canonical(BuildContext context, GoRouterState state) => DeepTarget(
  module: state.pathParameters['module']!,
  id: state.pathParameters['id']!,
).routePath;

GoRouter buildRouter(AppContainer c) => GoRouter(
  initialLocation: '/launch',
  refreshListenable: Listenable.merge([c.launch, c.session, c.account]),
  errorBuilder: (context, _) => Scaffold(
    appBar: AppBar(),
    body: EmptyView(
      message: context.l.errNotFound,
      action: context.l.navHome,
      onAction: () => context.go('/home'),
    ),
  ),
  redirect: (context, state) {
    final path = state.uri.path;
    final launchState = c.launch.state;

    // روابط الويب العالمية `/app/...` تُطوى على نظيرتها المحلية (§76).
    if (path.startsWith('/app/')) return foldAppPath(path);

    // تفعيل الحساب (§13) نقطة عامة تسبق الدخول — تمرّ بأي حالة إقلاع.
    if (path.startsWith('/activate/')) return null;

    final atGate = path == '/launch';
    final atLogin = path == '/login';
    final isClient = c.account.isClient;
    final atPortal = path == '/portal' || path.startsWith('/portal/');
    // الإشعارات مشتركة بين القشرتين (مسموحة لحساب العميل خادمياً).
    final shared = path == '/notifications';

    return switch (launchState) {
      LaunchReady() when atGate || atLogin => isClient ? '/portal' : '/home',
      // عزل القشرتين (§12): العميل لا يرى وجهة داخلية والداخلي لا يرى
      // البوابة — عرضٌ متسق مع الحرس الخادمي (MobilePortalGuard) لا بديلاً عنه.
      LaunchReady() when isClient && !atPortal && !shared => '/portal',
      LaunchReady() when !isClient && atPortal => '/home',
      LaunchReady() => null,
      LaunchLoggedOut() when !atLogin => '/login',
      LaunchLoggedOut() => null,
      _ when c.launch.covered => null, // تغطيها البوابة من فوقها
      _ when !atGate => '/launch',
      _ => null,
    };
  },
  routes: [
    GoRoute(
      path: '/launch',
      builder: (context, state) => const LaunchGateScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => LoginScreen(
        initialEmail: state.uri.queryParameters['email'],
        justActivated: state.uri.queryParameters['activated'] == '1',
      ),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/mywork',
              builder: (context, state) => const MyWorkScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/domains',
              builder: (context, state) => const DomainsScreen(),
              routes: [
                GoRoute(
                  path: ':domainKey',
                  builder: (context, state) => DomainDetailScreen(
                    domainKey: state.pathParameters['domainKey']!,
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/search',
              builder: (context, state) => const SearchScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/account',
              builder: (context, state) => const AccountScreen(),
              routes: [
                GoRoute(
                  path: 'sessions',
                  builder: (context, state) => const SessionsScreen(),
                ),
                GoRoute(
                  path: 'diagnostics',
                  builder: (context, state) => const DiagnosticsScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    // قشرة العميل (§12) — بيت البوابة ووجهاتها حصراً، لا وجهة داخلية.
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => ClientShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/portal',
              builder: (context, state) => const ClientHomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/portal/projects',
              builder: (context, state) => const PortalProjectsScreen(),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (context, state) =>
                      PortalProjectScreen(id: state.pathParameters['id']!),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/portal/invoices',
              builder: (context, state) => const PortalInvoicesScreen(),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (context, state) =>
                      PortalInvoiceScreen(id: state.pathParameters['id']!),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/portal/conversations',
              builder: (context, state) => const PortalConversationsScreen(),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (context, state) =>
                      PortalConversationScreen(id: state.pathParameters['id']!),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/portal/account',
              builder: (context, state) => const AccountScreen(),
              routes: [
                GoRoute(
                  path: 'sessions',
                  builder: (context, state) => const SessionsScreen(),
                ),
                GoRoute(
                  path: 'diagnostics',
                  builder: (context, state) => const DiagnosticsScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    // وجهتا بوابة تُدفعان من البيت (خارج الشريط السفلي).
    GoRoute(
      path: '/portal/engagements',
      builder: (context, state) => const PortalEngagementsScreen(),
    ),
    GoRoute(
      path: '/portal/documents',
      builder: (context, state) => const PortalDocumentsScreen(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) =>
              PortalDocumentScreen(id: state.pathParameters['id']!),
        ),
      ],
    ),
    GoRoute(
      path: '/portal/tickets',
      builder: (context, state) => const TicketsScreen(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) =>
              TicketScreen(id: state.pathParameters['id']!),
        ),
      ],
    ),
    // تفعيل حساب العميل (§13) — رابط عميق عام يسبق الدخول.
    GoRoute(
      path: '/activate/:token',
      builder: (context, state) =>
          ActivationScreen(token: state.pathParameters['token']!),
    ),
    // إدارة أعضاء العميل (§15) — للمدير الداخلي من سجل العميل.
    GoRoute(
      path: '/clients/:id/members',
      builder: (context, state) => ClientMembersScreen(
        clientId: state.pathParameters['id']!,
        clientName: state.uri.queryParameters['name'],
      ),
    ),
    // الوجهات المدفوعة بالخادم — قائمة وحدة عامة وسجل عام (§19 §76).
    GoRoute(
      path: '/m/:module',
      builder: (context, state) =>
          ModuleListScreen(module: state.pathParameters['module']!),
      routes: [
        GoRoute(
          path: 'new',
          builder: (context, state) => RecordFormScreen(
            module: state.pathParameters['module']!,
            // قيم يبدأ بها نموذج جديد، كما أرسلها الخادم.
            initial: switch (state.extra) {
              final Map<String, dynamic> m => m,
              _ => const {},
            },
          ),
        ),
        // الرابط العميق القانوني `/m/{module}/{id}[/{action}]`.
        GoRoute(path: ':id', redirect: _canonical),
        GoRoute(path: ':id/:action', redirect: _canonical),
      ],
    ),
    GoRoute(
      path: '/r/:module/:id',
      builder: (context, state) => RecordScreen(
        module: state.pathParameters['module']!,
        id: state.pathParameters['id']!,
        tab: state.uri.queryParameters['tab'],
      ),
      routes: [
        GoRoute(
          path: 'edit',
          builder: (context, state) => RecordFormScreen(
            module: state.pathParameters['module']!,
            recordId: state.pathParameters['id'],
          ),
        ),
      ],
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/messages',
      builder: (context, state) => const DmThreadsScreen(),
      routes: [
        GoRoute(
          path: ':userId',
          builder: (context, state) => DmChatScreen(
            otherUserId: state.pathParameters['userId']!,
            otherName: state.uri.queryParameters['name'] ?? '',
          ),
        ),
      ],
    ),
    GoRoute(
      path: '/approvals',
      builder: (context, state) => const ApprovalsScreen(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) =>
              ApprovalDetailScreen(id: state.pathParameters['id']!),
        ),
      ],
    ),
    // مراكز التشغيل ويوم العمل (§48 §49) — كل شاشة على نقطة خادمية قائمة.
    GoRoute(
      path: '/ops/flows',
      builder: (context, state) => const FlowsScreen(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) =>
              FlowScreen(id: state.pathParameters['id']!),
        ),
      ],
    ),
    GoRoute(
      path: '/ops/activity',
      builder: (context, state) => const ActivityScreen(),
    ),
    GoRoute(path: '/ops/team', builder: (context, state) => const TeamScreen()),
    GoRoute(path: '/ops/kpis', builder: (context, state) => const KpisScreen()),
    GoRoute(
      path: '/ops/sales',
      builder: (context, state) =>
          SalesScreen(initial: state.uri.queryParameters),
      routes: [
        GoRoute(
          path: 'evidence',
          builder: (context, state) =>
              SalesEvidenceScreen(query: state.uri.queryParameters),
        ),
      ],
    ),
    GoRoute(
      path: '/ops/books',
      builder: (context, state) =>
          BooksScreen(initial: state.uri.queryParameters),
      routes: [
        GoRoute(
          path: 'statement/:kind',
          builder: (context, state) => BooksStatementScreen(
            kind: state.pathParameters['kind']!,
            initial: state.uri.queryParameters,
          ),
        ),
        GoRoute(
          path: 'kinds',
          builder: (context, state) =>
              BooksKindsScreen(initial: state.uri.queryParameters),
        ),
        GoRoute(
          path: 'audit',
          builder: (context, state) =>
              BooksAuditScreen(initial: state.uri.queryParameters),
          routes: [
            GoRoute(
              path: ':id',
              builder: (context, state) =>
                  BooksFindingScreen(id: state.pathParameters['id']!),
            ),
          ],
        ),
        GoRoute(
          path: 'aging',
          builder: (context, state) =>
              BooksAgingScreen(initial: state.uri.queryParameters),
        ),
        GoRoute(
          path: 'lines',
          builder: (context, state) =>
              BooksLinesScreen(query: state.uri.queryParameters),
        ),
        GoRoute(
          path: 'receipts',
          builder: (context, state) =>
              BooksReceiptsScreen(query: state.uri.queryParameters),
        ),
      ],
    ),
    GoRoute(
      path: '/ops/sources',
      builder: (context, state) =>
          SourcesScreen(initial: state.uri.queryParameters),
      routes: [
        GoRoute(
          path: 'months',
          builder: (context, state) =>
              SourceMonthsScreen(query: state.uri.queryParameters),
        ),
      ],
    ),
    GoRoute(
      path: '/ops/changes',
      builder: (context, state) =>
          ChangesScreen(initial: state.uri.queryParameters),
      routes: [
        GoRoute(
          path: 'one',
          builder: (context, state) =>
              ChangeScreen(query: state.uri.queryParameters),
        ),
      ],
    ),
    GoRoute(
      path: '/ops/closing',
      builder: (context, state) =>
          ClosingScreen(initial: state.uri.queryParameters),
    ),
    GoRoute(
      path: '/ops/exchange-rates',
      builder: (context, state) => const ExchangeRatesScreen(),
    ),
    GoRoute(
      path: '/ops/law',
      builder: (context, state) => const LawScreen(),
      routes: [
        GoRoute(
          path: 'new',
          builder: (context, state) =>
              EntityForm(company: state.uri.queryParameters['company']),
        ),
        GoRoute(
          path: 'cases/:id/cost',
          builder: (context, state) => CaseCostForm(
            id: state.pathParameters['id']!,
            replaces: state.uri.queryParameters['replaces'],
          ),
        ),
        GoRoute(
          path: 'acts/:id/pay',
          builder: (context, state) => DividendPayForm(
            id: state.pathParameters['id']!,
            owner: state.uri.queryParameters['owner'],
          ),
        ),
        GoRoute(
          path: 'papers/:of/:id',
          builder: (context, state) => LawPaperScreen(
            of: state.pathParameters['of']!,
            id: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: 'companies/:id',
          builder: (context, state) =>
              LawCompanyScreen(id: state.pathParameters['id']!),
          routes: _lawFile('companies'),
        ),
        GoRoute(
          path: 'changes',
          builder: (context, state) => const LawChangesScreen(),
        ),
        GoRoute(
          path: 'entities/:id',
          builder: (context, state) => LawEntityScreen(
            id: state.pathParameters['id']!,
            on: state.uri.queryParameters['on'],
          ),
          routes: [
            GoRoute(
              path: 'rules',
              builder: (context, state) => LawRulesScreen(
                id: state.pathParameters['id']!,
                on: state.uri.queryParameters['on'],
              ),
            ),
            GoRoute(
              path: 'edit',
              builder: (context, state) =>
                  EntityForm(id: state.pathParameters['id']!),
            ),
            GoRoute(
              path: 'access',
              builder: (context, state) =>
                  LawAccessScreen(id: state.pathParameters['id']!),
            ),
            GoRoute(
              path: 'give',
              builder: (context, state) =>
                  GrantForm(id: state.pathParameters['id']!),
            ),
            ..._lawFile('entities'),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/ops/stock',
      builder: (context, state) =>
          StockScreen(initial: state.uri.queryParameters),
      routes: [
        GoRoute(
          path: 'item',
          builder: (context, state) => StockItemScreen(
            company: state.uri.queryParameters['company'] ?? '',
            item: state.uri.queryParameters['item'] ?? '',
          ),
        ),
      ],
    ),
    GoRoute(
      path: '/ops/customers',
      builder: (context, state) =>
          CustomersScreen(initial: state.uri.queryParameters),
      routes: [
        GoRoute(
          path: 'list',
          builder: (context, state) =>
              CustomerListScreen(query: state.uri.queryParameters),
        ),
      ],
    ),
    GoRoute(
      path: '/ops/reports',
      builder: (context, state) => const ReportsCenterScreen(),
      routes: [
        GoRoute(
          path: 'run/:key',
          builder: (context, state) => ReportRunScreen(
            report: state.pathParameters['key']!,
            initial: state.uri.queryParameters,
          ),
        ),
      ],
    ),
    GoRoute(
      path: '/ops/outlook',
      builder: (context, state) =>
          OutlookScreen(initial: state.uri.queryParameters),
    ),
    GoRoute(
      path: '/ops/workforce',
      builder: (context, state) => const WorkforceScreen(),
      routes: [
        GoRoute(
          path: 'tasks/:task',
          builder: (context, state) =>
              WorkforceTaskScreen(task: state.pathParameters['task']!),
        ),
        GoRoute(
          path: 'day',
          builder: (context, state) =>
              WorkforceDayScreen(day: state.uri.queryParameters['day'] ?? ''),
        ),
        GoRoute(
          path: 'learning',
          builder: (context, state) => const WorkforceLearningScreen(),
        ),
        GoRoute(
          path: 'plans/:plan',
          builder: (context, state) =>
              WorkforcePlanScreen(id: state.pathParameters['plan']!),
        ),
        GoRoute(
          path: 'voices/:module/:id',
          builder: (context, state) => WorkforceVoicesScreen(
            module: state.pathParameters['module']!,
            id: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: ':id',
          builder: (context, state) =>
              WorkforceEmployeeScreen(id: state.pathParameters['id']!),
        ),
      ],
    ),
    GoRoute(
      path: '/ops/compliance',
      builder: (context, state) =>
          ComplianceScreen(initial: state.uri.queryParameters),
      routes: [
        GoRoute(
          path: ':module/:id',
          builder: (context, state) => DutyScreen(
            module: state.pathParameters['module']!,
            id: state.pathParameters['id']!,
          ),
          routes: [
            GoRoute(
              path: 'evidence',
              builder: (context, state) => EvidenceForm(
                module: state.pathParameters['module']!,
                id: state.pathParameters['id']!,
              ),
            ),
            GoRoute(
              path: 'link',
              builder: (context, state) => EvidenceLinkForm(
                module: state.pathParameters['module']!,
                id: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/ops/continuity',
      builder: (context, state) =>
          ContinuityScreen(initial: state.uri.queryParameters),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) =>
              ContinuityPlanScreen(id: state.pathParameters['id']!),
          routes: [
            GoRoute(
              path: 'exercise',
              builder: (context, state) =>
                  ExerciseForm(plan: state.pathParameters['id']!),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/ops/companies',
      builder: (context, state) => const CompaniesScreen(),
    ),
    GoRoute(
      path: '/ops/decisions',
      builder: (context, state) => const DecisionsScreen(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) =>
              DecisionScreen(id: state.pathParameters['id']!),
        ),
      ],
    ),
    GoRoute(
      path: '/ops/plans',
      builder: (context, state) =>
          PlansScreen(initial: state.uri.queryParameters),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) =>
              PlanScreen(id: state.pathParameters['id']!),
          routes: [
            GoRoute(
              path: 'review',
              builder: (context, state) =>
                  PlanReviewForm(plan: state.pathParameters['id']!),
            ),
            GoRoute(
              path: 'versions/:number',
              builder: (context, state) => PlanVersionScreen(
                plan: state.pathParameters['id']!,
                number: state.pathParameters['number']!,
              ),
            ),
            GoRoute(
              path: 'difference',
              builder: (context, state) => PlanDifferenceScreen(
                plan: state.pathParameters['id']!,
                to: state.uri.queryParameters['to'],
              ),
            ),
            GoRoute(
              path: 'reviews/:review',
              builder: (context, state) => PlanReviewScreen(
                plan: state.pathParameters['id']!,
                id: state.pathParameters['review']!,
              ),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/ops/integrations',
      builder: (context, state) => const IntegrationsScreen(),
    ),
    GoRoute(
      path: '/ops/security',
      builder: (context, state) => const SecurityScreen(),
    ),
    GoRoute(
      path: '/workday',
      builder: (context, state) => const WorkdayScreen(),
    ),
    GoRoute(
      path: '/reports',
      builder: (context, state) => const ReportsScreen(),
    ),
    GoRoute(
      path: '/custody',
      builder: (context, state) => const CustodyScreen(),
    ),
    GoRoute(path: '/pins', builder: (context, state) => const PinsScreen()),
    GoRoute(path: '/saved', builder: (context, state) => const SavedScreen()),
    GoRoute(
      path: '/agenda',
      builder: (context, state) =>
          AgendaScreen(alerts: state.uri.queryParameters['view'] == 'alerts'),
    ),
    GoRoute(
      path: '/inventory',
      builder: (context, state) => const InventoryScreen(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) =>
              InventorySessionScreen(id: state.pathParameters['id']!),
        ),
      ],
    ),
    GoRoute(
      path: '/ask',
      builder: (context, state) =>
          AskScreen(question: state.uri.queryParameters['q']),
    ),
    GoRoute(
      path: '/channels',
      builder: (context, state) => const ChannelDirectoryScreen(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) => ChannelScreen(
            id: state.pathParameters['id']!,
            name: state.uri.queryParameters['name'] ?? '',
          ),
        ),
      ],
    ),
    GoRoute(
      path: '/scanner',
      builder: (context, state) => const ScannerScreen(),
    ),
    GoRoute(
      path: '/tracking',
      builder: (context, state) => const TrackingScreen(),
    ),
  ],
);

/// قالب مسار الشاشة الظاهرة (`/m/:module/:id`)، ولو دُفعت فوق غيرها.
String? screenTemplate(GoRouter router) {
  final all = router.routerDelegate.currentConfiguration;
  if (all.isEmpty) return null;
  final top = all.last;
  final path = top is ImperativeRouteMatch
      ? top.matches.fullPath
      : all.fullPath;
  return path.isEmpty ? null : path;
}

/// ما للكيان والشركة معاً: السجل، ونموذج الحقيقة.
List<RouteBase> _lawFile(String of) => [
  GoRoute(
    path: 'log',
    builder: (context, state) =>
        LawLogScreen(of: of, id: state.pathParameters['id']!),
  ),
  GoRoute(
    path: 'fact',
    builder: (context, state) => FactForm(
      of: of,
      id: state.pathParameters['id']!,
      query: state.uri.queryParameters,
    ),
  ),
];
