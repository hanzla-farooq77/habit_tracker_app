import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habit_tracker_app/constants/widgets/fluttertoast.dart';
import 'package:habit_tracker_app/features/MainScreen/model/habit_model.dart';

import '../provider/habit_provider.dart';

class AddHabitScreen extends ConsumerStatefulWidget {
  const AddHabitScreen({super.key});

  @override
  ConsumerState<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends ConsumerState<AddHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _frequency = 'Daily';
  final List<String> _weekDays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  final Set<String> _selectedDays = {};

  final List<Map<String, dynamic>> _iconOptions = [
    {'name': 'water_drop_outlined', 'icon': Icons.water_drop_outlined},
    {'name': 'fitness_center', 'icon': Icons.fitness_center},
    {'name': 'book_outlined', 'icon': Icons.book_outlined},
    {'name': 'bedtime_outlined', 'icon': Icons.bedtime_outlined},
    {'name': 'self_improvement', 'icon': Icons.self_improvement},
    {'name': 'restaurant_outlined', 'icon': Icons.restaurant_outlined},
  ];
  int _selectedIconIndex = 0;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        title: Text(
          'Add New Habit',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: colors.onSurface,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Habit name',
                style: GoogleFonts.inter(textStyle: theme.textTheme.labelSmall),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _titleController,
                style: GoogleFonts.inter(),
                decoration: InputDecoration(
                  hintText: 'e.g. Drink water',
                  hintStyle: GoogleFonts.inter(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a habit name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              Text(
                'Description (optional)',
                style: GoogleFonts.inter(textStyle: theme.textTheme.labelSmall),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                style: GoogleFonts.inter(),
                decoration: InputDecoration(
                  hintText: 'e.g. 8 glasses a day',
                  hintStyle: GoogleFonts.inter(),
                ),
              ),

              const SizedBox(height: 24),

              Text(
                'Icon',
                style: GoogleFonts.inter(textStyle: theme.textTheme.labelSmall),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(_iconOptions.length, (index) {
                  final isSelected = _selectedIconIndex == index;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedIconIndex = index),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? colors.primary.withOpacity(0.15)
                            : colors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? colors.primary : colors.outline,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Icon(
                        _iconOptions[index]['icon'],
                        color: isSelected
                            ? colors.primary
                            : colors.onSurfaceVariant,
                        size: 20,
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 24),

              Text(
                'Frequency',
                style: GoogleFonts.inter(textStyle: theme.textTheme.labelSmall),
              ),
              const SizedBox(height: 10),
              Row(
                children: ['Daily', 'Weekly', 'Custom'].map((freq) {
                  final isSelected = _frequency == freq;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _frequency = freq),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected ? colors.primary : colors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? colors.primary
                                  : colors.outline,
                            ),
                          ),
                          child: Text(
                            freq,
                            style: GoogleFonts.inter(
                              color: isSelected
                                  ? colors.onPrimary
                                  : colors.onSurface,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              if (_frequency == 'Custom') ...[
                const SizedBox(height: 16),
                Text(
                  'Select days',
                  style: GoogleFonts.inter(textStyle: theme.textTheme.labelSmall),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _weekDays.map((day) {
                    final isSelected = _selectedDays.contains(day);
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selectedDays.remove(day);
                          } else {
                            _selectedDays.add(day);
                          }
                        });
                      },
                      child: Container(
                        width: 44,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? colors.primary.withOpacity(0.15)
                              : colors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? colors.primary : colors.outline,
                          ),
                        ),
                        child: Text(
                          day,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? colors.primary
                                : colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],

              const SizedBox(height: 36),

              Consumer(
                builder: (BuildContext context, WidgetRef ref, Widget? child) {
                  return SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          final newHabit = HabitModel(
                            id: DateTime.now().millisecondsSinceEpoch
                                .toString(),
                            title: _titleController.text.toString(),
                            description:
                            _descriptionController.text.toString(),
                            createdAt: DateTime.now(),
                            lastModified: DateTime.now(),
                            iconName: _iconOptions[_selectedIconIndex]['name'],
                            frequency: _frequency, // ADD KIYA
                            customDays: _frequency == 'Custom'
                                ? _selectedDays.toList()
                                : [], // ADD KIYA
                          );
                          await ref
                              .read(habitListProvider.notifier)
                              .addHabit(newHabit);
                          SimpleToast.success("Habit Added");
                          if (context.mounted) Navigator.pop(context);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Create Habit',
                        style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}