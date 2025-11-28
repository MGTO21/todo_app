import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/task.dart';
import '../providers/tasks_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/add_task_sheet.dart';
import '../widgets/task_tile.dart';
import '../l10n/app_localizations.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final tabs = [
      _TaskList(title: t.today, tasks: ref.watch(todayTasksProvider)),
      _TaskList(title: t.upcoming, tasks: ref.watch(upcomingTasksProvider)),
      _TaskList(title: t.all, tasks: ref.watch(tasksProvider)),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text([t.today, t.upcoming, t.all][_index]),
        actions: [
          IconButton(
            tooltip: t.toggleTheme,
            icon: Icon(
              ref.watch(themeModeProvider) == ThemeMode.dark
                  ? Icons.dark_mode
                  : Icons.light_mode,
            ),
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
          ),
          IconButton(
            tooltip: t.toggleLang,
            icon: const Icon(Icons.language),
            onPressed: () => ref.read(localeProvider.notifier).toggle(),
          ),
        ],
      ),
      body: PageTransitionSwitcher(
        duration: const Duration(milliseconds: 350),
        reverse: false,
        transitionBuilder: (child, primary, secondary) => SharedAxisTransition(
          animation: primary,
          secondaryAnimation: secondary,
          transitionType: SharedAxisTransitionType.horizontal,
          child: child,
        ),
        child: tabs[_index],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.today_outlined),
            selectedIcon: const Icon(Icons.today),
            label: t.today,
          ),
          NavigationDestination(
            icon: const Icon(Icons.upcoming_outlined),
            selectedIcon: const Icon(Icons.upcoming),
            label: t.upcoming,
          ),
          NavigationDestination(
            icon: const Icon(Icons.list_alt_outlined),
            selectedIcon: const Icon(Icons.list_alt),
            label: t.all,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          HapticFeedback.lightImpact();
          await showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const AddTaskSheet(),
          );
        },
        label: Text(t.newTask),
        icon: const Icon(Icons.add),
      ),
    );
  }
}

class _TaskList extends ConsumerWidget {
  final String title;
  final List<Task> tasks;
  const _TaskList({required this.title, required this.tasks});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (tasks.isEmpty) {
      final t = AppLocalizations.of(context);
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_outlined, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              '${t.noTasksIn} "$title"',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(t.addFirstTask),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemBuilder: (c, i) => TaskTile(task: tasks[i]),
      separatorBuilder: (c, i) => const SizedBox(height: 6),
      itemCount: tasks.length,
    );
  }
}
