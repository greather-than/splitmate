import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets.dart';
import 'auth_screens.dart';

class UserAccount {
  final String name;
  final String group;
  bool active;
  UserAccount(this.name, this.group, {this.active = true});
}

/// Main screen for admins: bottom navigation with 4 items.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const AdminDashboardScreen(),
      const AdminGroupsScreen(),
      const AdminReportsScreen(),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _index, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) {
          if (i == 3) {
            logout(context);
          } else {
            setState(() => _index = i);
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'Users'),
          NavigationDestination(icon: Icon(Icons.groups_outlined), label: 'Groups'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Reports'),
          NavigationDestination(icon: Icon(Icons.logout), label: 'Log out'),
        ],
      ),
    );
  }
}

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _users = [
    UserAccount('Mia Santos', 'Room 204'),
    UserAccount('Ana Reyes', 'Room 204'),
    UserAccount('Ben Cruz', 'Dorm Block C'),
    UserAccount('Carla Lim', 'Room 204'),
  ];

  @override
  Widget build(BuildContext context) {
    return Body(
      children: [
        const PageTitle('Admin dashboard'),
        const Muted('Signed in as Administrator'),
        const Row(
          children: [
            StatCard('12', 'Users'),
            SizedBox(width: 10),
            StatCard('5', 'Groups'),
            SizedBox(width: 10),
            StatCard('48', 'Expenses'),
          ],
        ),
        const Text('Manage users',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        for (final u in _users)
          RowCard(
            title: u.name,
            subtitle: 'User · ${u.group}',
            trailing: u.active ? 'Manage' : 'Disabled',
            trailingColor: u.active ? AppColors.primary : AppColors.owe,
            onTap: () async {
              await openPage(context, AdminUserScreen(account: u));
              setState(() {});
            },
          ),
      ],
    );
  }
}

class AdminUserScreen extends StatelessWidget {
  final UserAccount account;
  const AdminUserScreen({super.key, required this.account});

  @override
  Widget build(BuildContext context) {
    return Body(
      children: [
        const BackRow(label: 'Users'),
        PageTitle(account.name),
        AppCard(
          child: Column(
            children: [
              const KeyValueRow('Role', 'User'),
              KeyValueRow('Group', account.group),
              KeyValueRow('Status', account.active ? 'Active' : 'Disabled',
                  color: account.active ? AppColors.primary : AppColors.owe),
            ],
          ),
        ),
        const Spacer(),
        PrimaryButton(
          account.active ? 'Disable account' : 'Enable account',
          () {
            // TODO: update is_active in the database.
            account.active = !account.active;
            Navigator.pop(context);
          },
          color: account.active ? AppColors.danger : AppColors.primary,
        ),
        Center(child: LinkButton('Cancel', () => Navigator.pop(context))),
      ],
    );
  }
}

class AdminGroupsScreen extends StatelessWidget {
  const AdminGroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Body(
      children: [
        PageTitle('All groups'),
        Muted('5 groups across the app'),
        RowCard(
            title: 'Room 204',
            subtitle: '4 members · 3 expenses',
            trailing: '₱6,400.00'),
        RowCard(
            title: 'Dorm Block C',
            subtitle: '3 members · 2 expenses',
            trailing: '₱2,100.00'),
        RowCard(
            title: 'Apartment Mates',
            subtitle: '5 members · 4 expenses',
            trailing: '₱5,300.00'),
      ],
    );
  }
}

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Body(
      children: [
        PageTitle('Reports'),
        Row(
          children: [
            StatCard('₱13,800', 'Total spent'),
            SizedBox(width: 10),
            StatCard('48', 'Expenses'),
          ],
        ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Most active groups',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              SizedBox(height: 8),
              KeyValueRow('Apartment Mates', '4 expenses', color: AppColors.primary),
              KeyValueRow('Room 204', '3 expenses', color: AppColors.primary),
              KeyValueRow('Dorm Block C', '2 expenses', color: AppColors.primary),
            ],
          ),
        ),
      ],
    );
  }
}
