
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../models/student_module.dart';
import '../viewmodels/module_viewmodel.dart';

class ModuleRegistrationScreen extends StatefulWidget {
  const ModuleRegistrationScreen({super.key});

  @override
  State<ModuleRegistrationScreen> createState() =>
      _ModuleRegistrationScreenState();
}

class _ModuleRegistrationScreenState
    extends State<ModuleRegistrationScreen> {
  // The four modules available for registration.
  final List<Map<String, String>> _availableModules = [
    {
      'code': 'TPG316C',
      'name': 'Technical Programming III',
      'description':
          'Advanced programming concepts and practical development.',
    },
    {
      'code': 'SOD316C',
      'name': 'Software Engineering',
      'description':
          'Software development principles and project management.',
    },
    {
      'code': 'CMN316C',
      'name': 'Communication Networks',
      'description':
          'Computer networks and communication technologies.',
    },
    {
      'code': 'ITS316C',
      'name': 'Information Technology',
      'description': 'Information technology concepts and applications.',
    },
  ];

  // Track which module is currently being processed.
  final Set<String> _processingCodes = {};

  @override
  void initState() {
    super.initState();

    // Load this student's registered modules when the screen opens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ModuleViewModel>().loadModules();
      }
    });
  }

  // Display a message to the student.
  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : AppColors.primary,
      ),
    );
  }

  // Register a selected module.
  Future<void> _registerModule(Map<String, String> module) async {
    final code = module['code']!;

    setState(() => _processingCodes.add(code));

    final viewModel = context.read<ModuleViewModel>();

    final success = await viewModel.registerModule(
      moduleCode: code,
      moduleName: module['name']!,
    );

    if (!mounted) return;

    setState(() => _processingCodes.remove(code));

    if (success) {
      _showMessage('${module['name']} registered successfully!');
    } else {
      _showMessage(
        viewModel.errorMessage ?? 'Could not register this module.',
        isError: true,
      );
    }
  }

  // Ask for confirmation before removing a registration.
  Future<void> _confirmRemoval(StudentModule module) async {
    final shouldRemove = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: const Text('Remove Module'),
          content: Text(
            'Are you sure you want to remove ${module.moduleName} '
            'from your registered modules?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Remove',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );

    if (shouldRemove != true || !mounted) return;

    setState(() => _processingCodes.add(module.moduleCode));

    final viewModel = context.read<ModuleViewModel>();
    final success = await viewModel.removeModule(module.id);

    if (!mounted) return;

    setState(() => _processingCodes.remove(module.moduleCode));

    if (success) {
      _showMessage('${module.moduleName} removed successfully.');
    } else {
      _showMessage(
        viewModel.errorMessage ?? 'Could not remove this module.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ModuleViewModel>(
      builder: (context, moduleViewModel, child) {
        final registeredModules = moduleViewModel.modules;

        return Stack(
          fit: StackFit.expand,
          children: [
            // Module Registration background image.
            Image.asset(
              'assets/images/module_registration_background.png',
              fit: BoxFit.cover,
            ),

            // Dark overlay keeps text and cards readable.
            Container(
              color: Colors.black.withValues(alpha: 0.68),
            ),

            // Existing Module Registration content.
            RefreshIndicator(
              color: AppColors.primary,
              onRefresh: moduleViewModel.loadModules,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Screen heading.
                    const Text(
                      'Module Registration',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Register and manage your academic modules.',
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Registration summary.
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.menu_book,
                            color: AppColors.lightPurple,
                            size: 32,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Your Registered Modules',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  '${registeredModules.length} of '
                                  '${_availableModules.length} modules registered',
                                  style: TextStyle(
                                    color: Colors.grey.shade400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${registeredModules.length}',
                            style: const TextStyle(
                              color: AppColors.lightPurple,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    const Text(
                      'Available Modules',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Show loading indicator while fetching registrations.
                    if (moduleViewModel.isLoading &&
                        registeredModules.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                      )

                    // Show an error if loading failed.
                    else if (moduleViewModel.errorMessage != null &&
                        registeredModules.isEmpty)
                      Center(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Colors.redAccent,
                              size: 36,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              moduleViewModel.errorMessage!,
                              style: const TextStyle(
                                color: Colors.redAccent,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: moduleViewModel.loadModules,
                              child: const Text('Try Again'),
                            ),
                          ],
                        ),
                      )

                    // Display the four available modules.
                    else
                      ..._availableModules.map((module) {
                        final code = module['code']!;

                        final StudentModule? registration =
                            registeredModules.cast<StudentModule?>().firstWhere(
                                  (item) => item?.moduleCode == code,
                                  orElse: () => null,
                                );

                        final isRegistered = registration != null;
                        final isProcessing =
                            _processingCodes.contains(code);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isRegistered
                                  ? AppColors.primary.withValues(alpha: 0.65)
                                  : Colors.white.withValues(alpha: 0.08),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(
                                        alpha: 0.15,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.menu_book,
                                      color: AppColors.lightPurple,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          module['name']!,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          code,
                                          style: const TextStyle(
                                            color: AppColors.lightPurple,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isRegistered)
                                    const Icon(
                                      Icons.check_circle,
                                      color: Colors.greenAccent,
                                    ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              Text(
                                module['description']!,
                                style: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontSize: 13,
                                ),
                              ),

                              const SizedBox(height: 16),

                              SizedBox(
                                width: double.infinity,
                                child: isRegistered
                                    ? OutlinedButton.icon(
                                        onPressed: isProcessing
                                            ? null
                                            : () => _confirmRemoval(
                                                  registration,
                                                ),
                                        icon: const Icon(
                                          Icons.remove_circle_outline,
                                        ),
                                        label: const Text(
                                          'Remove Registration',
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.redAccent,
                                        ),
                                      )
                                    : ElevatedButton.icon(
                                        onPressed: isProcessing
                                            ? null
                                            : () => _registerModule(module),
                                        icon: isProcessing
                                            ? const SizedBox(
                                                width: 16,
                                                height: 16,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: Colors.white,
                                                ),
                                              )
                                            : const Icon(Icons.add),
                                        label: Text(
                                          isProcessing
                                              ? 'Processing...'
                                              : 'Register Module',
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primary,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 13,
                                          ),
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        );
                      }),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
