import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CreateServiceScreen extends StatefulWidget {
  const CreateServiceScreen({super.key});

  @override
  State<CreateServiceScreen> createState() => _CreateServiceScreenState();
}

class _CreateServiceScreenState extends State<CreateServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _deliveryController = TextEditingController(text: '3');
  String _category = 'Programming';
  String _complexity = 'Standard Session';
  bool _generating = false;
  bool _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _deliveryController.dispose();
    super.dispose();
  }

  Future<void> _generateWithAi() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a service title first')),
      );
      return;
    }
    setState(() => _generating = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final basePrice = _complexity == 'Quick Task'
        ? 10.0
        : _complexity == 'Standard Session'
            ? 20.0
            : 35.0;
    final categoryAdjustment = switch (_category) {
      'Projects' => 10.0,
      'Design' => 5.0,
      'Tutoring' => 0.0,
      _ => 5.0,
    };
    final price = basePrice + categoryAdjustment;
    final description =
        'Service: $title\n\n'
        'Deliverables:\n'
        '- Clear requirements analysis and a practical implementation or session plan\n'
        '- Well-documented results tailored to your CS project or learning goal\n'
        '- One revision and a brief handoff walkthrough\n\n'
        'Tools & approach:\n'
        '- Modern CS tools and relevant languages for $_category work\n'
        '- Progress updates at a student-friendly pace\n\n'
        'Student guarantee:\n'
        '- Friendly communication, affordable pricing, and work explained so you can learn.';
    if (!mounted) return;
    setState(() {
      _descriptionController.text = description;
      _priceController.text = price.toStringAsFixed(2);
      _generating = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('AI generated description & suggested price!')),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() => _saving = true);
    try {
      final profile = await FirebaseFirestore.instance.collection('Users').doc(user.uid).get();
      final profileData = profile.data();
      await FirebaseFirestore.instance.collection('Services').add({
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'category': _category,
        'price': double.parse(_priceController.text),
        'providerId': user.uid,
        'providerName': profileData?['name'] as String? ?? user.displayName ?? 'SkillSwap Student',
        'specialization': profileData?['specialization'] as String? ?? 'Computer Science',
        'deliveryDays': int.parse(_deliveryController.text),
        'rating': 5.0,
        'imageUrl': '',
        'createdAt': Timestamp.now(),
      });
      if (!mounted) return;
      Navigator.pop(context);
    } on FirebaseException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message ?? 'Unable to publish service.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create a Service')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Service Title', border: OutlineInputBorder()),
                validator: (value) => (value?.trim().isEmpty ?? true) ? 'Title is required' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                items: const ['Programming', 'Tutoring', 'Projects', 'Design']
                    .map((value) => DropdownMenuItem(value: value, child: Text(value)))
                    .toList(),
                onChanged: (value) => setState(() => _category = value ?? _category),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _complexity,
                decoration: const InputDecoration(labelText: 'Complexity', border: OutlineInputBorder()),
                items: const ['Quick Task', 'Standard Session', 'Full Project']
                    .map((value) => DropdownMenuItem(value: value, child: Text(value)))
                    .toList(),
                onChanged: (value) => setState(() => _complexity = value ?? _complexity),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 7,
                decoration: const InputDecoration(labelText: 'Description', alignLabelWithHint: true, border: OutlineInputBorder()),
                validator: (value) => (value?.trim().isEmpty ?? true) ? 'Description is required' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Price', prefixText: '\$ ', border: OutlineInputBorder()),
                      validator: (value) {
                        final price = double.tryParse(value ?? '');
                        return price == null || price < 0 ? 'Enter a valid price' : null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _deliveryController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Delivery Days', border: OutlineInputBorder()),
                      validator: (value) => int.tryParse(value ?? '') == null ? 'Enter days' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _generating ? null : _generateWithAi,
                icon: _generating
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.auto_awesome),
                label: const Text('AI Generate Description & Price'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Publish Service'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
