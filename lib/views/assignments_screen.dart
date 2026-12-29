
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/assignment.dart';
import '../viewmodels/assignment_viewmodel.dart';

// StudentHub theme colours.
const Color _backgroundColor = Color(0xFF0B0B16);
const Color _cardColor = Color(0xFF1A1A2E);
const Color _primaryColor = Color(0xFF873BFF);
const Color _lightPurple = Color(0xFFC084FC);

class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({super.key});

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  @override
  void initState() {
    super.initState();

    // Load this student's assignments from Supabase.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AssignmentViewModel>().loadAssignments();
      }
    });
  }

  // Available modules registered in StudentHub.
  static const Map<String, String> _modules = {
    'TPG316C': 'Technical Programming III',
    'SOD316C': 'Software Engineering',
    'CMN316C': 'Communication Networks',
    'ITS316C': 'Information Technology',
  };

  // Convert database status values into readable labels.
  String _statusLabel(String status) {
    switch (status) {
      case 'in_progress':
        return 'In Progress';
      case 'submitted':
        return 'Submitted';
      default:
        return 'Pending';
    }
  }

  // Format a date without requiring an additional package.
  String _formatDate(DateTime? date) {
    if (date == null) return 'No due date';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  // Open the form used to add or edit an assignment.
  Future<void> _showAssignmentDialog({
    Assignment? assignment,
  }) async {
    final titleController = TextEditingController(
      text: assignment?.title ?? '',
    );

    final descriptionController = TextEditingController(
      text: assignment?.description ?? '',
    );

    String? selectedModule = assignment?.moduleCode;
    String selectedStatus = assignment?.status ?? 'pending';
    DateTime? selectedDate = assignment?.dueDate;

    final viewModel = context.read<AssignmentViewModel>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: _cardColor,
              title: Text(
                assignment == null
                    ? 'Add Assignment'
                    : 'Edit Assignment',
                style: const TextStyle(color: Colors.white),
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: titleController,
                        style: const TextStyle(color: Colors.white),
                        decoration: _inputDecoration('Assignment title'),
                      ),
                      const SizedBox(height: 16),

                      TextField(
                        controller: descriptionController,
                        maxLines: 3,
                        style: const TextStyle(color: Colors.white),
                        decoration: _inputDecoration('Description'),
                      ),
                      const SizedBox(height: 16),

                      DropdownButtonFormField<String>(
                        initialValue: selectedModule,
                        dropdownColor: _cardColor,
                        style: const TextStyle(color: Colors.white),
                        decoration: _inputDecoration('Select module'),
                        items: _modules.entries.map((entry) {
                          return DropdownMenuItem<String>(
                            value: entry.key,
                            child: Text(
                              '${entry.key} - ${entry.value}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            selectedModule = value;
                          });
                        },
                      ),
                      const SizedBox(height: 16),

                      // Select the assignment deadline.
                      OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate ?? DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                            builder: (context, child) {
                              return Theme(
                                data: ThemeData.dark().copyWith(
                                  colorScheme: const ColorScheme.dark(
                                    primary: _primaryColor,
                                    surface: _cardColor,
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );

                          if (picked != null) {
                            setDialogState(() {
                              selectedDate = picked;
                            });
                          }
                        },
                        icon: const Icon(Icons.calendar_month),
                        label: Text(
                          selectedDate == null
                              ? 'Choose due date'
                              : 'Due: ${_formatDate(selectedDate)}',
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _lightPurple,
                          side: const BorderSide(color: _primaryColor),
                          minimumSize: const Size(double.infinity, 48),
                        ),
                      ),

                      // Status can be changed when editing.
                      if (assignment != null) ...[
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: selectedStatus,
                          dropdownColor: _cardColor,
                          style: const TextStyle(color: Colors.white),
                          decoration: _inputDecoration('Assignment status'),
                          items: const [
                            DropdownMenuItem(
                              value: 'pending',
                              child: Text('Pending'),
                            ),
                            DropdownMenuItem(
                              value: 'in_progress',
                              child: Text('In Progress'),
                            ),
                            DropdownMenuItem(
                              value: 'submitted',
                              child: Text('Submitted'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() {
                                selectedStatus = value;
                              });
                            }
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    if (titleController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter an assignment title.'),
                        ),
                      );
                      return;
                    }

                    // Capture the messenger before awaiting Supabase.
                    final messenger =
                        ScaffoldMessenger.of(dialogContext);

                    bool success;

                    if (assignment == null) {
                      success = await viewModel.addAssignment(
                        title: titleController.text,
                        description: descriptionController.text,
                        moduleCode: selectedModule,
                        dueDate: selectedDate,
                      );
                    } else {
                      success = await viewModel.updateAssignment(
                        assignmentId: assignment.id,
                        title: titleController.text,
                        description: descriptionController.text,
                        moduleCode: selectedModule,
                        dueDate: selectedDate,
                        status: selectedStatus,
                      );
                    }

                    if (!mounted || !dialogContext.mounted) return;

                    if (success) {
                      Navigator.pop(dialogContext);

                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            assignment == null
                                ? 'Assignment added successfully!'
                                : 'Assignment updated successfully!',
                          ),
                        ),
                      );
                    } else {
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            viewModel.errorMessage ??
                                'Something went wrong.',
                          ),
                        ),
                      );
                    }
                  },
                  child: Text(
                    assignment == null ? 'Add' : 'Save Changes',
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    // Dispose the form controllers after the dialog closes.
    titleController.dispose();
    descriptionController.dispose();
  }

  // Ask for confirmation before deleting an assignment.
  Future<void> _deleteAssignment(Assignment assignment) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _cardColor,
          title: const Text(
            'Delete Assignment?',
            style: TextStyle(color: Colors.white),
          ),
          content: Text(
            'Are you sure you want to delete "${assignment.title}"?',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    final success = await context
        .read<AssignmentViewModel>()
        .deleteAssignment(assignment.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Assignment deleted successfully.'
              : 'Unable to delete assignment.',
        ),
      ),
    );
  }

  // Shared input styling for the assignment form.
  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      filled: true,
      fillColor: _backgroundColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.white24),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _primaryColor),
      ),
    );
  }

  // Display a colour based on assignment status.
  Color _statusColor(String status) {
    switch (status) {
      case 'submitted':
        return Colors.green;
      case 'in_progress':
        return Colors.orange;
      default:
        return _lightPurple;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAssignmentDialog(),
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Assignment'),
      ),

      // Background image and existing assignment content.
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Custom Assignments background.
          Image.asset(
            'assets/images/assignment_background.png',
            fit: BoxFit.cover,
          ),

          // Dark overlay to keep text readable.
          Container(
            color: Colors.black.withValues(alpha: 0.68),
          ),

          // Existing assignments functionality.
          Consumer<AssignmentViewModel>(
            builder: (context, viewModel, child) {
              final assignments = viewModel.assignments;

              return RefreshIndicator(
                color: _primaryColor,
                onRefresh: viewModel.loadAssignments,
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    const Text(
                      'Assignments',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Manage your coursework and keep track of deadlines.',
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 24),

                    // Assignment summary cards.
                    Row(
                      children: [
                        Expanded(
                          child: _summaryCard(
                            'Active',
                            viewModel.activeAssignmentsCount,
                            Icons.assignment_outlined,
                            _lightPurple,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _summaryCard(
                            'Submitted',
                            viewModel.submittedAssignmentsCount,
                            Icons.task_alt,
                            Colors.greenAccent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    if (viewModel.isLoading)
                      const Padding(
                        padding: EdgeInsets.all(40),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: _primaryColor,
                          ),
                        ),
                      )
                    else if (viewModel.errorMessage != null)
                      _errorSection(viewModel)
                    else if (assignments.isEmpty)
                      _emptySection()
                    else ...[
                      Text(
                        'Your Assignments (${assignments.length})',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      ...assignments.map(
                        (assignment) => _assignmentCard(assignment),
                      ),
                      const SizedBox(height: 80),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Small summary card showing assignment totals.
  Widget _summaryCard(
    String title,
    int count,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 12),
          Text(
            count.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  // Card showing one assignment and its actions.
  Widget _assignmentCard(Assignment assignment) {
    final moduleName = _modules[assignment.moduleCode] ??
        assignment.moduleCode ??
        'No module selected';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  assignment.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert,
                  color: Colors.white70,
                ),
                color: _cardColor,
                onSelected: (value) {
                  if (value == 'edit') {
                    _showAssignmentDialog(assignment: assignment);
                  } else if (value == 'delete') {
                    _deleteAssignment(assignment);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Text(
                      'Edit',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Delete',
                      style: TextStyle(color: Colors.redAccent),
                    ),
                  ),
                ],
              ),
            ],
          ),

          if (assignment.description != null &&
              assignment.description!.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              assignment.description!,
              style: const TextStyle(color: Colors.white70),
            ),
          ],

          const SizedBox(height: 14),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _infoChip(
                Icons.book_outlined,
                moduleName,
                _lightPurple,
              ),
              _infoChip(
                Icons.calendar_today,
                _formatDate(assignment.dueDate),
                Colors.orangeAccent,
              ),
              _infoChip(
                Icons.circle,
                _statusLabel(assignment.status),
                _statusColor(assignment.status),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Small information label used inside assignment cards.
  Widget _infoChip(
    IconData icon,
    String label,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // Displayed when the student has no assignments yet.
  Widget _emptySection() {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 50,
        horizontal: 20,
      ),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.assignment_outlined,
            size: 55,
            color: _lightPurple,
          ),
          SizedBox(height: 16),
          Text(
            'No assignments yet',
            style: TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Add your first assignment to start tracking your coursework.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  // Display loading errors with a retry option.
  Widget _errorSection(AssignmentViewModel viewModel) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline,
            color: Colors.redAccent,
            size: 40,
          ),
          const SizedBox(height: 12),
          const Text(
            'Could not load assignments',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            viewModel.errorMessage ?? 'An unexpected error occurred.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: viewModel.loadAssignments,
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
