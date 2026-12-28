
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../viewmodels/progress_viewmodel.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  @override
  void initState() {
    super.initState();

    // Load the student's saved progress when the screen opens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProgressViewModel>().loadProgress();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProgressViewModel>(
      builder: (context, progress, child) {
        // Display a loading indicator while Supabase loads the data.
        if (progress.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.primary,
            ),
          );
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            // Progress screen background image.
            Image.asset(
              'assets/images/progress_background.png',
              fit: BoxFit.cover,
            ),

            // Dark overlay keeps progress information easy to read.
            Container(
              color: Colors.black.withValues(alpha: 0.68),
            ),

            // Existing progress content.
            SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'My Progress',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Track your academic performance and learning goals.',
                    style: TextStyle(color: Colors.white60),
                  ),
                  const SizedBox(height: 20),

                  // Display database errors when an operation fails.
                  if (progress.errorMessage != null)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.redAccent.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Text(
                        progress.errorMessage!,
                        style: const TextStyle(
                          color: Colors.redAccent,
                        ),
                      ),
                    ),

                  // OVERALL PROGRESS
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.gradientStart,
                          AppColors.gradientEnd,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Overall Academic Progress',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${(progress.overallProgress * 100).round()}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 38,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 15),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: progress.overallProgress,
                            minHeight: 10,
                            backgroundColor: Colors.white24,
                            valueColor:
                                const AlwaysStoppedAnimation<Color>(
                              AppColors.lightPurple,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Keep working towards your academic goals!',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // STUDY STATISTICS
                  const Text(
                    'Study Statistics',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),

                  Wrap(
                    spacing: 15,
                    runSpacing: 15,
                    children: [
                      _StatCard(
                        title: 'Study Hours',
                        value: '${progress.studyHours} hrs',
                        icon: Icons.access_time,
                      ),
                      _StatCard(
                        title: 'Tasks Completed',
                        value: '${progress.tasksCompleted}',
                        icon: Icons.task_alt,
                      ),
                      _StatCard(
                        title: 'Current Streak',
                        value: '${progress.currentStreak} days',
                        icon: Icons.local_fire_department,
                      ),
                      _StatCard(
                        title: 'Study Sessions',
                        value: '${progress.studySessions}',
                        icon: Icons.menu_book,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // PROGRESS ACTIONS
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            await progress.addStudyHours(1);
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Add Study Hour'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            _showLogSessionDialog(context);
                          },
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Log Session'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // MODULE PROGRESS
                  const Text(
                    'Module Progress',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),

                  _ModuleProgressCard(
                    module: 'Technical Programming III',
                    code: 'TPG316C',
                    progress: progress.moduleProgress['TPG316C'] ?? 0,
                    onChanged: (value) {
                      progress.updateModuleProgress('TPG316C', value);
                    },
                  ),
                  _ModuleProgressCard(
                    module: 'Software Engineering',
                    code: 'SOD316C',
                    progress: progress.moduleProgress['SOD316C'] ?? 0,
                    onChanged: (value) {
                      progress.updateModuleProgress('SOD316C', value);
                    },
                  ),
                  _ModuleProgressCard(
                    module: 'Communication Networks',
                    code: 'CMN316C',
                    progress: progress.moduleProgress['CMN316C'] ?? 0,
                    onChanged: (value) {
                      progress.updateModuleProgress('CMN316C', value);
                    },
                  ),
                  _ModuleProgressCard(
                    module: 'Information Technology',
                    code: 'ITS316C',
                    progress: progress.moduleProgress['ITS316C'] ?? 0,
                    onChanged: (value) {
                      progress.updateModuleProgress('ITS316C', value);
                    },
                  ),

                  const SizedBox(height: 30),

                  // COMPLETED TASKS
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Recently Completed',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _showAddTaskDialog(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Add Task'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),

                  if (progress.completedTasks.isEmpty)
                    const Text(
                      'No completed tasks yet.',
                      style: TextStyle(color: Colors.white60),
                    )
                  else
                    ...progress.completedTasks.map(
                      (task) => _buildCompletedTask(
                        task,
                        progress,
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // --------------------------------------------------
  // LOG STUDY SESSION
  // --------------------------------------------------

  // Ask the student how many minutes they studied.
  Future<void> _showLogSessionDialog(
    BuildContext context,
  ) async {
    // Get the ViewModel before opening the asynchronous dialog.
    final progressViewModel = context.read<ProgressViewModel>();

    final durationController = TextEditingController(text: '30');
    String? validationError;

    final duration = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.card,
              title: const Text(
                'Log Study Session',
                style: TextStyle(color: Colors.white),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'How many minutes did you study?',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: durationController,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Enter minutes',
                      suffixText: 'minutes',
                      errorText: validationError,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final minutes = int.tryParse(
                      durationController.text.trim(),
                    );

                    if (minutes == null || minutes <= 0) {
                      setDialogState(() {
                        validationError =
                            'Enter a valid duration greater than zero.';
                      });
                      return;
                    }

                    Navigator.pop(dialogContext, minutes);
                  },
                  child: const Text('Save Session'),
                ),
              ],
            );
          },
        );
      },
    );

    durationController.dispose();

    // Stop if the screen was closed or the dialog was cancelled.
    if (!mounted || duration == null) return;

    await progressViewModel.recordStudySession(
      durationMinutes: duration,
    );
  }

  // --------------------------------------------------
  // ADD COMPLETED TASK
  // --------------------------------------------------

  // Add a completed task to the database.
  Future<void> _showAddTaskDialog(BuildContext context) async {
    // Get the ViewModel before opening the asynchronous dialog.
    final progressViewModel = context.read<ProgressViewModel>();

    final controller = TextEditingController();

    final task = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: const Text(
            'Add Completed Task',
            style: TextStyle(color: Colors.white),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Enter task name',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, controller.text);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    // Stop if the screen was closed or the dialog was cancelled.
    if (!mounted || task == null) return;

    await progressViewModel.addCompletedTask(task);
  }

  // --------------------------------------------------
  // COMPLETED TASK ITEM
  // --------------------------------------------------

  // Display a completed task with an option to delete it.
  Widget _buildCompletedTask(
    String title,
    ProgressViewModel progress,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle,
            color: AppColors.lightPurple,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: Colors.white),
            ),
          ),
          IconButton(
            tooltip: 'Remove task',
            onPressed: () {
              progress.removeCompletedTask(title);
            },
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.redAccent,
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// STUDY STATISTICS CARD
// --------------------------------------------------

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 190,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppColors.lightPurple,
            size: 27,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// MODULE PROGRESS CARD
// --------------------------------------------------

class _ModuleProgressCard extends StatefulWidget {
  final String module;
  final String code;
  final double progress;
  final ValueChanged<double> onChanged;

  const _ModuleProgressCard({
    required this.module,
    required this.code,
    required this.progress,
    required this.onChanged,
  });

  @override
  State<_ModuleProgressCard> createState() =>
      _ModuleProgressCardState();
}

class _ModuleProgressCardState extends State<_ModuleProgressCard> {
  late double _sliderValue;

  @override
  void initState() {
    super.initState();
    _sliderValue = widget.progress.clamp(0.0, 1.0);
  }

  @override
  void didUpdateWidget(covariant _ModuleProgressCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Keep the slider synchronized with the saved database value.
    if (oldWidget.progress != widget.progress) {
      _sliderValue = widget.progress.clamp(0.0, 1.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.module,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${(_sliderValue * 100).round()}%',
                style: const TextStyle(
                  color: AppColors.lightPurple,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            widget.code,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 10),
          Slider(
            value: _sliderValue,
            min: 0,
            max: 1,
            activeColor: AppColors.primary,
            inactiveColor: Colors.white12,

            // Update the visible slider while the student drags it.
            onChanged: (value) {
              setState(() {
                _sliderValue = value;
              });
            },

            // Save to Supabase once the student releases the slider.
            onChangeEnd: widget.onChanged,
          ),
        ],
      ),
    );
  }
}
