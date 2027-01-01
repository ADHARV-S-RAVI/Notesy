import 'package:flutter/material.dart';
import '../data/account.dart';
import '../library_controller.dart';
import 'design.dart';
import 'profile.dart';
import 'subjects.dart';

class Shell extends StatefulWidget {
  const Shell({
    super.key,
    required this.model,
    required this.accounts,
    required this.user,
    required this.configError,
  });
  final LibraryController model;
  final Accounts? accounts;
  final Identity? user;
  final bool configError;
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int index = 0;
  void select(int i) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => index = i);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: IndexedStack(
            index: index,
            children: [
              _Home(widget.model, select),
              Subjects(model: widget.model),
              const _Info(
                Icons.auto_awesome_outlined,
                'AI Search',
                'Study answers and semantic search are planned for a later release. No notes are being sent to AI.',
              ),
              const _Info(
                Icons.inbox_outlined,
                'Inbox',
                'Your inbox is empty. Document imports and WhatsApp sharing are not available in this build.',
              ),
              _Settings(widget),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: NavigationBar(
      height: MediaQuery.textScalerOf(context).scale(1) > 1.3 ? 92 : 76,
      selectedIndex: index,
      onDestinationSelected: select,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.folder_open_rounded),
          selectedIcon: Icon(Icons.folder_rounded),
          label: 'Subjects',
        ),
        NavigationDestination(
          icon: Icon(Icons.auto_awesome_outlined),
          selectedIcon: Icon(Icons.auto_awesome),
          label: 'AI Search',
        ),
        NavigationDestination(
          icon: Icon(Icons.inbox_outlined),
          selectedIcon: Icon(Icons.inbox),
          label: 'Inbox',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings),
          label: 'Settings',
        ),
      ],
    ),
  );
}

class _Home extends StatelessWidget {
  const _Home(this.model, this.select);
  final LibraryController model;
  final ValueChanged<int> select;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final hour = DateTime.now().hour;
    final period = hour < 12
        ? 'morning'
        : hour < 18
        ? 'afternoon'
        : 'evening';
    final count = model.subjects.length;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Flexible(
              child: FittedBox(fit: BoxFit.scaleDown, child: Wordmark()),
            ),
            IconButton(
              tooltip: 'Profile',
              onPressed: () => select(4),
              icon: CircleAvatar(
                backgroundColor: sun,
                child: Text(
                  model.name.characters.first.toUpperCase(),
                  style: const TextStyle(
                    color: ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Text(
          'Good $period,',
          style: t.textTheme.titleMedium!.copyWith(
            color: t.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w400,
          ),
        ),
        Text(model.name, style: t.textTheme.headlineLarge),
        const SizedBox(height: 20),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            color: grape,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 10, 18),
            child: Row(
              children: [
                Expanded(
                  child: DefaultTextStyle(
                    style: t.textTheme.bodyMedium!.copyWith(
                      color: Colors.white,
                      fontSize: 15,
                      height: 1.45,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'My library',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -.7,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text('$count ${count == 1 ? 'subject' : 'subjects'}'),
                        const Text('0 documents'),
                      ],
                    ),
                  ),
                ),
                if (MediaQuery.textScalerOf(context).scale(1) <= 1.3)
                  BookArt(
                    width: (MediaQuery.sizeOf(context).width * .36).clamp(
                      80,
                      170,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(child: Text('Subjects', style: t.textTheme.titleLarge)),
            if (count > 0)
              TextButton(
                onPressed: () => select(1),
                child: const Text('View all'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (count > 0) ...[
          LayoutBuilder(
            builder: (context, box) => Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final subject in model.subjects.take(4))
                  SizedBox(
                    width:
                        box.maxWidth < 320 ||
                            MediaQuery.textScalerOf(context).scale(1) > 1.3
                        ? box.maxWidth
                        : (box.maxWidth - 12) / 2,
                    child: SubjectCard(model: model, subject: subject),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        FilledButton.icon(
          onPressed: () => editSubject(context, model),
          icon: const Icon(Icons.add),
          label: Text(count == 0 ? 'Add your first subject' : 'New subject'),
        ),
        const SizedBox(height: 28),
        Text('Study activity', style: t.textTheme.titleLarge),
        const SizedBox(height: 12),
        Material(
          color: t.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(20),
          child: const Column(
            children: [
              ListTile(
                leading: Icon(Icons.note_add_outlined),
                title: Text('Recently added'),
                subtitle: Text('No documents yet'),
              ),
              ListTile(
                leading: Icon(Icons.history),
                title: Text('Recently opened'),
                subtitle: Text('No reading history'),
              ),
              ListTile(
                leading: Icon(Icons.star_outline_rounded),
                title: Text('Favourites'),
                subtitle: Text('No starred notes'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Info extends StatelessWidget {
  const _Info(this.icon, this.title, this.message);
  final IconData icon;
  final String title, message;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          CircleAvatar(
            radius: 38,
            backgroundColor: lilac,
            child: Icon(icon, color: ink, size: 34),
          ),
          const SizedBox(height: 20),
          Text(title, style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 10),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

class _Settings extends StatelessWidget {
  const _Settings(this.shell);
  final Shell shell;
  @override
  Widget build(BuildContext context) {
    final model = shell.model;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Settings', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 24),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(model.name),
          subtitle: Text(shell.user?.email ?? 'Device profile'),
          trailing: const Icon(Icons.edit_outlined),
          onTap: () => showDialog<void>(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Edit profile'),
              content: SingleChildScrollView(
                child: NameForm(model: model, edit: true),
              ),
            ),
          ),
        ),
        if (shell.accounts != null)
          AccountAction(
            accounts: shell.accounts!,
            signedIn: shell.user != null,
          ),
        if (shell.configError) const Text('Account connection unavailable.'),
        const Divider(height: 36),
        Text('Appearance', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          children: [
            for (final mode in ThemeMode.values)
              ChoiceChip(
                label: Text(switch (mode) {
                  ThemeMode.system => 'System',
                  ThemeMode.light => 'Light',
                  ThemeMode.dark => 'Dark',
                }),
                selected: model.mode == mode,
                onSelected: (_) async {
                  try {
                    await model.setProfile(model.name, mode);
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Could not save theme.')),
                      );
                    }
                  }
                },
              ),
          ],
        ),
        const Divider(height: 36),
        Text(
          'Storage & privacy',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        const Text(
          'On this device only. Library sync, AI processing and automatic imports are off. Uninstalling will erase local data.',
        ),
        const SizedBox(height: 14),
        const Text(
          'Anyone using this device can open the device profile. Account libraries are kept separate.',
        ),
      ],
    );
  }
}
