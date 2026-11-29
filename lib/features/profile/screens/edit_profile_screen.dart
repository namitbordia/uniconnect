import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    this.initialName,
    this.initialCourse,
    this.initialBio,
  });

  final String? initialName;
  final String? initialCourse;
  final String? initialBio;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.initialName ?? 'Alex Morgan',
  );
  late final _courseController = TextEditingController(
    text: widget.initialCourse ?? 'Computer Science · Year 2',
  );
  late final _bioController = TextEditingController(
    text:
        widget.initialBio ??
        'Curious builder, coffee enthusiast, and campus explorer.',
  );

  @override
  void dispose() {
    _nameController.dispose();
    _courseController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Center(
              child: CircleAvatar(
                radius: 42,
                backgroundColor: Color(0xFFE0E7FF),
                child: Icon(Icons.person, color: Color(0xFF4F46E5), size: 40),
              ),
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    maxLength: 80,
                    decoration: const InputDecoration(labelText: 'Name'),
                    validator: (value) {
                      final length = value?.trim().length ?? 0;
                      return length < 1 || length > 80
                          ? 'Enter a name between 1 and 80 characters.'
                          : null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _courseController,
                    maxLength: 120,
                    decoration: const InputDecoration(
                      labelText: 'Course and year',
                    ),
                    validator: (value) => (value?.trim().length ?? 0) > 120
                        ? 'Course must be at most 120 characters.'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _bioController,
                    maxLines: 3,
                    maxLength: 140,
                    decoration: const InputDecoration(labelText: 'About me'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: const Text('Save changes')),
          ],
        ),
      ),
    );
  }

  void _save() {
    final name = _nameController.text.trim();
    if (!_formKey.currentState!.validate()) return;
    context.pop({
      'name': name,
      'course': _courseController.text.trim(),
      'bio': _bioController.text.trim(),
    });
  }
}
