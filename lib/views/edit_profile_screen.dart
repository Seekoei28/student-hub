
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../viewmodels/student_viewmodel.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers manage the text displayed inside each form field.
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _studentNumberController;
  late final TextEditingController _courseController;
  late final TextEditingController _yearController;

  @override
  void initState() {
    super.initState();

    // Start with empty fields while the profile loads from Supabase.
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _studentNumberController = TextEditingController();
    _courseController = TextEditingController();
    _yearController = TextEditingController();

    // Load the profile after the screen has been initialized.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProfile();
    });
  }

  // Retrieve the logged-in student's profile from Supabase.
  Future<void> _loadProfile() async {
    final viewModel = context.read<StudentViewModel>();

    final success = await viewModel.fetchStudentProfile();

    // Avoid updating the screen if it has already been closed.
    if (!mounted) return;

    if (success && viewModel.student != null) {
      final student = viewModel.student!;

      // Put the information from Supabase into the form fields.
      _nameController.text = student.fullName;
      _emailController.text = student.email;
      _studentNumberController.text = student.studentNumber;
      _courseController.text = student.course;
      _yearController.text = student.academicYear.toString();
    } else {
      // Tell the user if the profile could not be retrieved.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            viewModel.errorMessage ?? 'Unable to load your profile.',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    // Release controllers when this screen is removed.
    _nameController.dispose();
    _emailController.dispose();
    _studentNumberController.dispose();
    _courseController.dispose();
    _yearController.dispose();

    super.dispose();
  }

  // Validate and save the updated profile to Supabase.
  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final viewModel = context.read<StudentViewModel>();

    // Save the editable fields to the logged-in user's database record.
    final success = await viewModel.saveStudentProfile(
      fullName: _nameController.text.trim(),
      studentNumber: _studentNumberController.text.trim(),
      course: _courseController.text.trim(),
      academicYear: int.parse(_yearController.text.trim()),
    );

    // Check that this screen is still active before using its context.
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Student profile saved successfully!'),
        ),
      );

      // Return to the previous screen after saving.
      Navigator.pop(context);
    } else {
      // Display the actual error returned by Supabase.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            viewModel.errorMessage ?? 'Unable to save your profile.',
          ),
        ),
      );
    }
  }

  // Reusable form field to keep the design consistent.
  Widget _buildField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        readOnly: readOnly,
        style: TextStyle(
          color: readOnly ? Colors.white54 : Colors.white,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white60),
          filled: true,
          fillColor: AppColors.card,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.white12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: AppColors.primary,
              width: 2,
            ),
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter your $label';
          }

          if (label == 'Email' &&
              !RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                  .hasMatch(value.trim())) {
            return 'Enter a valid email address';
          }

          if (label == 'Academic Year') {
            final year = int.tryParse(value.trim());

            if (year == null || year < 1 || year > 10) {
              return 'Enter a valid academic year';
            }
          }

          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Listen for loading changes from the StudentViewModel.
    final viewModel = context.watch<StudentViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: Colors.white,
        title: const Text('Edit Student Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Personal Information',
                style: TextStyle(
                  color: AppColors.lightPurple,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 22),

              // Show progress while retrieving or saving profile data.
              if (viewModel.isLoading)
                const LinearProgressIndicator(
                  color: AppColors.primary,
                ),

              const SizedBox(height: 15),

              _buildField(
                'Full Name',
                _nameController,
              ),

              // Email is read-only because login email changes
              // must be handled through Supabase Authentication.
              _buildField(
                'Email',
                _emailController,
                keyboardType: TextInputType.emailAddress,
                readOnly: true,
              ),

              _buildField(
                'Student Number',
                _studentNumberController,
              ),

              _buildField(
                'Course',
                _courseController,
              ),

              _buildField(
                'Academic Year',
                _yearController,
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 15),

              // Disable saving while a database operation is running.
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: viewModel.isLoading ? null : _saveProfile,
                  icon: viewModel.isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save),
                  label: Text(
                    viewModel.isLoading
                        ? 'Please wait...'
                        : 'Save Profile',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
