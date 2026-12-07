import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets.dart';
import 'auth_screens.dart';

const _members = ['Ana', 'Ben', 'Carla', 'You'];

class Expense {
  final String title;
  final double amount;
  final String date;
  final String paidBy;
  const Expense(this.title, this.amount, this.date, this.paidBy);

  bool get paidByMe => paidBy == 'You';
  double get share => amount / _members.length;
  String get impact =>
      paidByMe ? 'You lent ${peso(amount - share)}' : 'You owe ${peso(share)}';
  Color get impactColor => paidByMe ? AppColors.primary : AppColors.owe;
}

const _expenses = [
  Expense('Groceries', 2000, 'Nov 28', 'Ben'),
  Expense('Water bill', 1200, 'Nov 20', 'Ana'),
  Expense('Electric bill', 3200, 'Nov 15', 'You'),
];

/// Main screen for regular users: bottom navigation with 4 tabs.
class UserShell extends StatefulWidget {
  const UserShell({super.key});

  @override
  State<UserShell> createState() => _UserShellState();
}

class _UserShellState extends State<UserShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const GroupsScreen(),
      AddExpenseScreen(onSaved: () => setState(() => _index = 3)),
      const BalancesScreen(),
      const HistoryScreen(),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _index, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.groups_outlined), label: 'Groups'),
          NavigationDestination(
              icon: Icon(Icons.add_circle_outline), label: 'Add Expense'),
          NavigationDestination(icon: Icon(Icons.swap_horiz), label: 'Balances'),
          NavigationDestination(icon: Icon(Icons.history), label: 'History'),
        ],
      ),
    );
  }
}

class GroupsScreen extends StatelessWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void open() => openPage(context, const GroupDetailScreen());
    return Body(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const PageTitle('Your groups'),
            LinkButton('Log out', () => logout(context)),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Overall balance',
                  style: TextStyle(color: Colors.white, fontSize: 13)),
              SizedBox(height: 4),
              Text('You are owed ₱1,280.00',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        RowCard(
            title: 'Room 204',
            subtitle: '4 members',
            trailing: 'You are owed ₱1,600.00',
            onTap: open),
        RowCard(
            title: 'Dorm Block C',
            subtitle: '3 members',
            trailing: 'You owe ₱320.00',
            trailingColor: AppColors.owe,
            onTap: open),
        RowCard(
            title: 'Apartment Mates',
            subtitle: '5 members',
            trailing: 'Settled up',
            trailingColor: AppColors.muted,
            onTap: open),
        const Spacer(),
        PrimaryButton(
            '+ New group', () => openPage(context, const NewGroupScreen())),
      ],
    );
  }
}

class NewGroupScreen extends StatefulWidget {
  const NewGroupScreen({super.key});

  @override
  State<NewGroupScreen> createState() => _NewGroupScreenState();
}

class _NewGroupScreenState extends State<NewGroupScreen> {
  final _name = TextEditingController();
  final _member = TextEditingController();
  final List<String> _added = ['You'];

  @override
  void dispose() {
    _name.dispose();
    _member.dispose();
    super.dispose();
  }

  void _addMember() {
    final n = _member.text.trim();
    if (n.isEmpty) return;
    setState(() {
      _added.add(n);
      _member.clear();
    });
  }

  void _create() {
    if (_name.text.trim().isEmpty) {
      showSnack(context, 'Enter a group name');
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          body: SafeArea(
            child: GroupDetailScreen(
                name: _name.text.trim(), memberNames: List.of(_added)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Body(
      children: [
        const BackRow(),
        const PageTitle('New group'),
        AppField(label: 'Group name', hint: 'e.g. Room 204', controller: _name),
        AppField(
            label: 'Add member',
            hint: 'Enter a roommate name',
            controller: _member),
        Align(
            alignment: Alignment.centerLeft,
            child: LinkButton('+ Add to group', _addMember)),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Members',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [for (final m in _added) Chip(label: Text(m))],
              ),
            ],
          ),
        ),
        const Spacer(),
        PrimaryButton('Create group', _create),
      ],
    );
  }
}

class GroupDetailScreen extends StatelessWidget {
  final String name;
  final List<String> memberNames;
  const GroupDetailScreen(
      {super.key,
      this.name = 'Room 204',
      this.memberNames = const ['Ana', 'Ben', 'Carla', 'You']});

  @override
  Widget build(BuildContext context) {
    final isDemo = name == 'Room 204';
    return Body(
      children: [
        const BackRow(label: 'Groups'),
        PageTitle(name),
        Muted('${memberNames.length} members · ${memberNames.join(', ')}'),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Muted('Your balance'),
              const SizedBox(height: 4),
              Text(isDemo ? 'You are owed ₱1,600.00' : 'Settled up',
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
            ],
          ),
        ),
        RowCard(
            title: 'Total spent',
            subtitle: isDemo ? '3 expenses' : 'No expenses yet',
            trailing: isDemo ? '₱6,400.00' : '₱0.00'),
        const Spacer(),
        PrimaryButton(
          'Add expense',
          () => openPage(
              context,
              AddExpenseScreen(
                  showBack: true, onSaved: () => Navigator.pop(context))),
        ),
        PrimaryButton(
          'View who owes whom',
          () => openPage(context, const BalancesScreen(showBack: true)),
          color: AppColors.text,
        ),
        Center(
          child: LinkButton('View history',
              () => openPage(context, const HistoryScreen(showBack: true))),
        ),
      ],
    );
  }
}

class AddExpenseScreen extends StatefulWidget {
  final VoidCallback onSaved;
  final bool showBack;
  const AddExpenseScreen(
      {super.key, required this.onSaved, this.showBack = false});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _desc = TextEditingController();
  final _amount = TextEditingController();
  final Set<String> _selected = {..._members};
  String _paidBy = 'You';

  double get _total => double.tryParse(_amount.text.replaceAll(',', '')) ?? 0;
  double get _share => _selected.isEmpty ? 0 : _total / _selected.length;

  @override
  void dispose() {
    _desc.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (_desc.text.trim().isEmpty || _total <= 0 || _selected.isEmpty) {
      showSnack(context, 'Enter a description, an amount, and at least one member');
      return;
    }
    // TODO: save the expense to the database.
    showSnack(context, 'Expense saved');
    _desc.clear();
    _amount.clear();
    setState(() {});
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    return Body(
      children: [
        if (widget.showBack) const BackRow(),
        const PageTitle('Add expense'),
        const Muted('Group: Room 204'),
        AppField(
            label: 'Description',
            hint: 'e.g. Internet – December',
            controller: _desc),
        AppField(
          label: 'Amount (₱)',
          hint: '0.00',
          controller: _amount,
          keyboard: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Muted('Paid by'),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final m in _members)
                  ChoiceChip(
                    label: Text(m),
                    selected: _paidBy == m,
                    selectedColor: AppColors.tint,
                    onSelected: (_) => setState(() => _paidBy = m),
                  ),
              ],
            ),
          ],
        ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Split equally between',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              for (final m in _members)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: AppColors.primary,
                  value: _selected.contains(m),
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      _selected.add(m);
                    } else {
                      _selected.remove(m);
                    }
                  }),
                  title: Text(m),
                  secondary: Text(
                    peso(_selected.contains(m) ? _share : 0),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
        ),
        const Spacer(),
        PrimaryButton('Save expense', _save),
      ],
    );
  }
}

class BalancesScreen extends StatelessWidget {
  final bool showBack;
  const BalancesScreen({super.key, this.showBack = false});

  @override
  Widget build(BuildContext context) {
    return Body(
      children: [
        if (showBack) const BackRow(),
        const PageTitle('Who owes whom'),
        const Muted('Room 204 · Total spent ₱6,400.00 · ₱1,600.00 each'),
        const RowCard(
            title: 'Carla pays You',
            subtitle: 'Settle to clear balance',
            trailing: '₱1,600.00',
            trailingColor: AppColors.owe),
        const RowCard(
            title: 'Ana pays Ben',
            subtitle: 'Settle to clear balance',
            trailing: '₱400.00',
            trailingColor: AppColors.owe),
        const AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Net balances',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              SizedBox(height: 8),
              KeyValueRow('You', '+₱1,600.00', color: AppColors.primary),
              KeyValueRow('Ben', '+₱400.00', color: AppColors.primary),
              KeyValueRow('Ana', '−₱400.00', color: AppColors.owe),
              KeyValueRow('Carla', '−₱1,600.00', color: AppColors.owe),
            ],
          ),
        ),
        const Spacer(),
        PrimaryButton('Mark as paid',
            () => openPage(context, const PaymentDoneScreen())),
      ],
    );
  }
}

class PaymentDoneScreen extends StatelessWidget {
  const PaymentDoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Body(
      children: [
        const Spacer(),
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
                color: AppColors.primary, shape: BoxShape.circle),
            child: const Icon(Icons.check, color: Colors.white, size: 40),
          ),
        ),
        const Center(child: PageTitle('Payment recorded')),
        const Center(child: Muted('Carla paid You ₱1,600.00')),
        const Spacer(),
        PrimaryButton('Back to balances', () => Navigator.pop(context)),
        Center(
          child: LinkButton('Go to groups',
              () => Navigator.popUntil(context, (route) => route.isFirst)),
        ),
      ],
    );
  }
}

class HistoryScreen extends StatefulWidget {
  final bool showBack;
  const HistoryScreen({super.key, this.showBack = false});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _mineOnly = false;

  @override
  Widget build(BuildContext context) {
    final shown = _expenses.where((e) => !_mineOnly || e.paidByMe).toList();
    ChoiceChip chip(String label, bool mine) => ChoiceChip(
          label: Text(label),
          selected: _mineOnly == mine,
          showCheckmark: false,
          selectedColor: AppColors.primary,
          labelStyle: TextStyle(
            color: _mineOnly == mine ? Colors.white : AppColors.text,
            fontWeight: FontWeight.w600,
          ),
          onSelected: (_) => setState(() => _mineOnly = mine),
        );

    return Body(
      children: [
        if (widget.showBack) const BackRow(),
        const PageTitle('History'),
        Row(children: [chip('All', false), const SizedBox(width: 8), chip('Paid by me', true)]),
        for (final e in shown)
          RowCard(
            title: '${e.title} · ${peso(e.amount)}',
            subtitle: '${e.date} · Paid by ${e.paidBy}',
            trailing: e.impact,
            trailingColor: e.impactColor,
            onTap: () => openPage(context, ExpenseDetailScreen(expense: e)),
          ),
      ],
    );
  }
}

class ExpenseDetailScreen extends StatelessWidget {
  final Expense expense;
  const ExpenseDetailScreen({super.key, required this.expense});

  Future<void> _delete(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete expense?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      // TODO: delete the expense from the database.
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Expense deleted')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Body(
      children: [
        const BackRow(label: 'History'),
        PageTitle(expense.title),
        Muted('${expense.date} · Paid by ${expense.paidBy} · Room 204'),
        Text(peso(expense.amount),
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Split equally',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              for (final m in _members) KeyValueRow(m, peso(expense.share)),
            ],
          ),
        ),
        const Spacer(),
        PrimaryButton(
          'Edit expense',
          () => openPage(
              context,
              AddExpenseScreen(
                  showBack: true, onSaved: () => Navigator.pop(context))),
        ),
        PrimaryButton('Delete expense', () => _delete(context),
            color: AppColors.danger),
      ],
    );
  }
}
