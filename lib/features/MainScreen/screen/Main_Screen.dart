import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habit_tracker_app/constants/utils/utils_provider.dart';
import 'package:habit_tracker_app/constants/widgets/fluttertoast.dart';
import 'package:habit_tracker_app/features/MainScreen/screen/add_habit.dart';
import '../../../constants/apptheme/provider/theme_provider.dart';
import '../../UserProfile/screen/userprofile.dart';
import '../../authentication/provider/authentication_provider.dart';
import '../../authentication/screens/loginscreen.dart';
import '../provider/habit_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final utils = ref.read(UtilsProvider);
    final habitsAsync = ref.watch(habitListProvider);
    final allHabits = habitsAsync.value ?? [];
    final todayHabits = allHabits
        .where((habit) => utils.shouldShowToday(habit))
        .toList();
    final completedCount = todayHabits
        .where((h) => utils.isCompletedToday(h))
        .length;
    final pendingCount = todayHabits.length - completedCount;
    final completionRate = todayHabits.isEmpty
        ? 0.0
        : (completedCount / todayHabits.length) * 100;

    final homeScreen = SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          utils.getGreeting(),
                          style: GoogleFonts.inter(
                            textStyle: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          utils.getUserName(),
                          style: GoogleFonts.poppins(
                            textStyle: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProfileScreen(),
                        ),
                      );
                    },
                    child: CircleAvatar(
                      radius: 22,
                      backgroundColor: colors.primary.withOpacity(0.12),
                      child: Icon(Icons.person_outline, color: colors.primary),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: colors.outline),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.checklist_rounded,
                            color: colors.primary,
                            size: 22,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${allHabits.length}',
                            style: GoogleFonts.poppins(
                              textStyle: theme.textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Total habits',
                            style: GoogleFonts.inter(
                              textStyle: theme.textTheme.labelSmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: colors.outline),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.local_fire_department_rounded,
                            color: colors.secondary,
                            size: 22,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${utils.calculateOverallStreak(allHabits)}',
                            style: GoogleFonts.poppins(
                              textStyle: theme.textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Day streak',
                            style: GoogleFonts.inter(
                              textStyle: theme.textTheme.labelSmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
              child: Consumer(
                builder: (BuildContext context, WidgetRef ref, Widget? child) {
                  return TextButton(
                    onPressed: () async {
                      ref.watch(habitListProvider.notifier).build();
                    },
                    child: Text("Click Here To Load Your Data"),
                  );
                },
              ),
            ),
          ),

          if (todayHabits.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 40,
                ),
                child: Center(
                  child: Text(
                    'Add Your Habit',
                    style: GoogleFonts.inter(
                      textStyle: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final habit = todayHabits[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: colors.outline),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: colors.primary.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            utils.getIconFromName(habit.iconName),
                            color: colors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                habit.title,
                                style: GoogleFonts.poppins(
                                  textStyle: theme.textTheme.bodyLarge
                                      ?.copyWith(fontWeight: FontWeight.w500),
                                ),
                              ),
                              if (habit.description.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  habit.description,
                                  style: GoogleFonts.inter(
                                    textStyle: theme.textTheme.bodySmall
                                        ?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Checkbox(
                          value: utils.isCompletedToday(habit),
                          activeColor: colors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          onChanged: (v) {
                            ref
                                .read(habitListProvider.notifier)
                                .toggleCompletion(habit);
                          },
                        ),
                      ],
                    ),
                  );
                }, childCount: todayHabits.length),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 90)),
        ],
      ),
    );

    final statsScreen = todayHabits.isEmpty
        ? Center(
            child: Text(
              'No habits to track today',
              style: GoogleFonts.inter(
                textStyle: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          )
        : SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  "Today's Progress",
                  style: GoogleFonts.poppins(
                    textStyle: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 220,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 3,
                          centerSpaceRadius: 60,
                          sections: [
                            PieChartSectionData(
                              value: completedCount.toDouble(),
                              color: colors.primary,
                              title: '',
                              radius: 45,
                            ),
                            PieChartSectionData(
                              value: pendingCount.toDouble(),
                              color: colors.surfaceContainerHighest,
                              title: '',
                              radius: 45,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${completionRate.toStringAsFixed(0)}%',
                            style: GoogleFonts.poppins(
                              textStyle: theme.textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Text(
                            'Completed',
                            style: GoogleFonts.inter(
                              textStyle: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Completed ($completedCount)',
                          style: GoogleFonts.inter(
                            textStyle: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 20),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Pending ($pendingCount)',
                          style: GoogleFonts.inter(
                            textStyle: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );

    final settingsScreen = LayoutBuilder(
      builder: (context, constraints) {
        final appThemeState = ref.watch(appThemeStateNotifier);
        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: constraints.maxWidth > 500
                ? 500
                : constraints.maxWidth * 0.95,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const SizedBox(height: 50),

                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        secondary: const Icon(Icons.dark_mode_outlined),
                        title: Text("Dark Mode", style: GoogleFonts.poppins()),
                        subtitle: Text(
                          "Switch between light and dark theme",
                          style: GoogleFonts.inter(),
                        ),
                        value: appThemeState.isDarkModeEnabled,
                        activeColor: colors.primary,
                        onChanged: (enabled) {
                          if (enabled) {
                            ref.read(appThemeStateNotifier).setDarkTheme();
                          } else {
                            ref.read(appThemeStateNotifier).setLightTheme();
                          }
                        },
                      ),

                      Divider(height: 1, color: colors.outline),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    leading: Icon(Icons.logout_rounded, color: colors.error),
                    title: Text(
                      "Logout",
                      style: GoogleFonts.poppins(
                        textStyle: TextStyle(
                          color: colors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: colors.error,
                    ),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Text("Logout", style: GoogleFonts.poppins()),
                          content: Text(
                            "Are you sure you want to logout?",
                            style: GoogleFonts.inter(),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text("Cancel", style: GoogleFonts.inter()),
                            ),
                            Consumer(
                              builder:
                                  (
                                    BuildContext context,
                                    WidgetRef ref,
                                    Widget? child,
                                  ) {
                                    final auth = ref.read(
                                      AuthenticationProvider,
                                    );
                                    return FilledButton(
                                      onPressed: () async {
                                        Navigator.pop(context);
                                        await auth.logout();
                                        SimpleToast.show("LoggedOut");
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => LoginScreen(),
                                          ),
                                        );
                                        SimpleToast.show("Logged Out");
                                      },
                                      child: Text(
                                        "Logout",
                                        style: GoogleFonts.poppins(),
                                      ),
                                    );
                                  },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 30),

                Center(
                  child: Text(
                    "Habit Tracker v1.0.0",
                    style: GoogleFonts.inter(
                      textStyle: theme.textTheme.bodySmall,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    final data = ref.watch(habitListProvider);
    final editHabitsScreen = data.when(
      data: (habits) {
        if (habits.isEmpty) {
          return Center(
            child: Text(
              "No habits found",
              style: GoogleFonts.inter(
                textStyle: const TextStyle(fontSize: 16),
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: habits.length,
          itemBuilder: (context, index) {
            final habit = habits[index];

            return Card(
              margin: const EdgeInsets.only(bottom: 14),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                leading: CircleAvatar(
                  backgroundColor: colors.primary.withOpacity(.12),
                  child: Icon(
                    utils.getIconFromName(habit.iconName),
                    color: colors.primary,
                  ),
                ),
                title: Text(
                  habit.title,
                  style: GoogleFonts.poppins(
                    textStyle: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    habit.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(),
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: "Edit Habit",
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        final titleController = TextEditingController(
                          text: habit.title,
                        );
                        final descriptionController = TextEditingController(
                          text: habit.description,
                        );

                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: Text(
                              "Edit Habit",
                              style: GoogleFonts.poppins(),
                            ),
                            content: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextField(
                                    controller: titleController,
                                    decoration: const InputDecoration(
                                      labelText: "Title",
                                      border: OutlineInputBorder(),
                                    ),
                                    style: GoogleFonts.inter(),
                                  ),
                                  const SizedBox(height: 16),
                                  TextField(
                                    controller: descriptionController,
                                    maxLines: 3,
                                    decoration: const InputDecoration(
                                      labelText: "Description",
                                      border: OutlineInputBorder(),
                                    ),
                                    style: GoogleFonts.inter(),
                                  ),
                                ],
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(
                                  "Cancel",
                                  style: GoogleFonts.inter(),
                                ),
                              ),
                              FilledButton(
                                onPressed: () async {
                                  final newTitle = titleController.text.trim();
                                  final newDescription = descriptionController
                                      .text
                                      .trim();

                                  if (newTitle.isEmpty) {
                                    SimpleToast.show("Title cannot be empty");
                                    return;
                                  }

                                  await ref
                                      .read(habitListProvider.notifier)
                                      .updateHabit(
                                        habit,
                                        newTitle: newTitle,
                                        newDescription: newDescription,
                                      );

                                  Navigator.pop(context);
                                  SimpleToast.success("Habit Updated");
                                },
                                child: Text(
                                  "Update",
                                  style: GoogleFonts.poppins(),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    IconButton(
                      tooltip: "Delete Habit",
                      icon: Icon(Icons.delete_outline, color: colors.error),
                      onPressed: () async {
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (_) =>
                              const Center(child: CircularProgressIndicator()),
                        );

                        try {
                          await ref
                              .read(habitListProvider.notifier)
                              .deleteHabit(habit.id);

                          Navigator.pop(context);

                          SimpleToast.success("Habit Deleted");
                        } catch (e) {
                          Navigator.pop(context);

                          SimpleToast.error("Failed to delete habit");
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) =>
          Center(child: Text(error.toString(), style: GoogleFonts.inter())),
    );
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: IndexedStack(
        index: _selectedIndex,
        children: [homeScreen, statsScreen, editHabitsScreen, settingsScreen],
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddHabitScreen(),
                  ),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        backgroundColor: colors.surface,
        indicatorColor: colors.primary.withOpacity(0.12),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: colors.primary),
            label: 'Home',
          ),
          NavigationDestination(
            icon: const Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart, color: colors.primary),
            label: 'Stats',
          ),
          NavigationDestination(
            icon: const Icon(Icons.task_alt_outlined),
            selectedIcon: Icon(Icons.bar_chart, color: colors.primary),
            label: 'All Habits',
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings, color: colors.primary),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
