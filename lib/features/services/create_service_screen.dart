import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:skillswap/core/models/service_model.dart';
import 'package:skillswap/core/theme/app_theme.dart';
import 'package:skillswap/features/services/widgets/service_card.dart';

class CreateServiceScreen extends StatefulWidget {
  const CreateServiceScreen({
    super.key,
    this.embedded = false,
    this.onPublished,
  });

  final bool embedded;
  final VoidCallback? onPublished;

  @override
  State<CreateServiceScreen> createState() => _CreateServiceScreenState();
}

class _CreateServiceScreenState extends State<CreateServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _deliveryController = TextEditingController(text: '2');
  String _category = 'Programming';
  String _complexity = 'Standard Session';
  bool _generating = false;
  bool _saving = false;

  static const _categories = ['Programming', 'Tutoring', 'Projects', 'Design'];
  static const _complexities = [
    'Quick Task',
    'Standard Session',
    'Full Project',
  ];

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
        const SnackBar(
          content: Text('Enter a service title first so AI can tailor it'),
        ),
      );
      return;
    }
    setState(() => _generating = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final basePrice = switch (_complexity) {
      'Quick Task' => 10.0,
      'Standard Session' => 20.0,
      _ => 35.0,
    };
    final categoryAdjustment = switch (_category) {
      'Projects' => 10.0,
      'Design' => 5.0,
      'Tutoring' => 0.0,
      _ => 5.0,
    };
    final recommendedDays = switch (_complexity) {
      'Quick Task' => 1,
      'Standard Session' => 2,
      _ => 4,
    };
    final price = basePrice + categoryAdjustment;

    final categoryDeliverables = switch (_category) {
      'Tutoring' =>
        '- Live 1-on-1 interactive explanation tailored to "$title"\n'
            '- Step-by-step practice problems and exam tips\n'
            '- Summary notes & cheat-sheet PDF after the session',
      'Projects' =>
        '- Clean, modular architecture and well-commented code for "$title"\n'
            '- Setup README, environment instructions, and test verification\n'
            '- 15-minute handoff walkthrough so you can present confidently',
      'Design' =>
        '- High-fidelity Figma screens & clickable prototype for "$title"\n'
            '- Consistent typography, color tokens, and auto-layout\n'
            '- Developer-ready exported assets and handoff link',
      _ =>
        '- Root-cause debugging and clean implementation for "$title"\n'
            '- Edge-case verification and complexity/code-quality notes\n'
            '- One revision and clear walkthrough of every change',
    };

    final description =
        'Service: $title\n\n'
        'Deliverables:\n'
        '$categoryDeliverables\n\n'
        'Student Guarantee:\n'
        '- Fast campus turnaround, transparent pricing, and supportive peer mentoring.';

    if (!mounted) return;
    setState(() {
      _descriptionController.text = description;
      _priceController.text = price.toStringAsFixed(2);
      _deliveryController.text = '$recommendedDays';
      _generating = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('AI generated description, price & delivery time!'),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() => _saving = true);
    try {
      final profile = await FirebaseFirestore.instance
          .collection('Users')
          .doc(user.uid)
          .get();
      final profileData = profile.data();
      await FirebaseFirestore.instance.collection('Services').add({
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'category': _category,
        'price': double.parse(_priceController.text),
        'providerId': user.uid,
        'providerName':
            profileData?['name'] as String? ??
            user.displayName ??
            'SkillSwap Student',
        'specialization':
            profileData?['specialization'] as String? ?? 'Computer Science',
        'providerYear': profileData?['universityYear'] as String? ?? 'Year 3',
        'deliveryDays': int.parse(_deliveryController.text),
        'rating': 5.0,
        'imageUrl': '',
        'createdAt': Timestamp.now(),
      });
      if (!mounted) return;
      _titleController.clear();
      _descriptionController.clear();
      _priceController.clear();
      _deliveryController.text = '2';
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Service published to SkillSwap!')),
      );
      if (widget.onPublished != null) {
        widget.onPublished!();
      } else {
        Navigator.pop(context);
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message ?? 'Unable to publish service.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userName = Firebase.apps.isEmpty
        ? 'You'
        : FirebaseAuth.instance.currentUser?.displayName ?? 'You';
    final previewPrice = double.tryParse(_priceController.text) ?? 20.0;
    final previewDays = int.tryParse(_deliveryController.text) ?? 2;
    final previewTitle = _titleController.text.trim().isEmpty
        ? 'Your CS Skill Title'
        : _titleController.text.trim();

    final previewService = ServiceModel(
      id: 'preview',
      title: previewTitle,
      description: _descriptionController.text,
      category: _category,
      price: previewPrice,
      providerId: '',
      providerName: userName,
      specialization: 'CS',
      deliveryDays: previewDays,
      rating: 5.0,
      imageUrl: '',
    );

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.embedded,
        title: const Text('Post a CS Skill'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primary.withValues(alpha: 0.1),
                      AppTheme.secondary.withValues(alpha: 0.08),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppTheme.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          color: AppTheme.primary,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'AI Listing Assistant',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.deepSlate,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Enter your skill title, category & complexity — AI will write deliverables and suggest a student-friendly price.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.mutedSlate,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _titleController,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Service Title',
                        hintText: 'e.g. Fix Python & Data Structures Bugs',
                      ),
                      validator: (value) => (value?.trim().isEmpty ?? true)
                          ? 'Title is required'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _category,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                            ),
                            items: _categories
                                .map(
                                  (value) => DropdownMenuItem(
                                    value: value,
                                    child: Text(value),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _category = value ?? _category),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _complexity,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Complexity',
                            ),
                            items: _complexities
                                .map(
                                  (value) => DropdownMenuItem(
                                    value: value,
                                    child: Text(value),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) => setState(
                              () => _complexity = value ?? _complexity,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _generating ? null : _generateWithAi,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: _generating
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.auto_awesome, size: 18),
                        label: Text(
                          _generating
                              ? 'AI is crafting your listing...'
                              : 'Generate Description & Price',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 7,
                decoration: const InputDecoration(
                  labelText: 'Service Description & Deliverables',
                  alignLabelWithHint: true,
                ),
                validator: (value) => (value?.trim().isEmpty ?? true)
                    ? 'Description is required'
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      onChanged: (_) => setState(() {}),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Price (USD)',
                        prefixText: '\$ ',
                      ),
                      validator: (value) {
                        final price = double.tryParse(value ?? '');
                        return price == null || price <= 0
                            ? 'Enter a valid price'
                            : null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _deliveryController,
                      onChanged: (_) => setState(() {}),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Delivery Days',
                        suffixText: 'days',
                      ),
                      validator: (value) {
                        final days = int.tryParse(value ?? '');
                        return days == null || days <= 0 ? 'Enter days' : null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Live Card Preview',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Center(
                child: SizedBox(
                  width: 225,
                  height: 256,
                  child: ServiceCard(
                    service: previewService,
                    onTap: () {},
                    onAddToCart: () {},
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Publish Service'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
