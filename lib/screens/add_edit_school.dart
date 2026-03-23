import 'package:flutter/material.dart';
import '../models/school_model.dart';
import '../database/database_helper.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';

class AddEditSchool extends StatefulWidget {
  final School? school;
  const AddEditSchool({super.key, this.school});

  @override
  State<AddEditSchool> createState() => _AddEditSchoolState();
}

class _AddEditSchoolState extends State<AddEditSchool> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _principalController = TextEditingController();
  final _managerController = TextEditingController();
  final _addressController = TextEditingController();
  String _type = 'boys';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.school != null) {
      _nameController.text = widget.school!.name;
      _principalController.text = widget.school!.principal;
      _managerController.text = widget.school!.manager;
      _addressController.text = widget.school!.address;
      _type = widget.school!.type;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _principalController.dispose();
    _managerController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _saveSchool() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final school = School(
      id: widget.school?.id,
      name: _nameController.text.trim(),
      type: _type,
      principal: _principalController.text.trim(),
      manager: _managerController.text.trim(),
      address: _addressController.text.trim(),
      createdAt: widget.school?.createdAt ?? DateTime.now(),
      studentCount: widget.school?.studentCount ?? 0,
    );

    final db = DatabaseHelper();
    if (widget.school == null) {
      await db.insertSchool(school);
    } else {
      await db.updateSchool(school);
    }

    if (mounted) {
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.success), backgroundColor: AppColors.success),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.school == null ? 'إضافة مدرسة' : 'تعديل مدرسة'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: AppStrings.schoolName,
                  prefixIcon: Icon(Icons.school),
                ),
                validator: (value) => value == null || value.isEmpty ? 'يرجى إدخال اسم المدرسة' : null,
              ),
              const SizedBox(height: 20),
              const Text('نوع المدرسة', style: TextStyle(fontWeight: FontWeight.bold)),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text(AppStrings.boys),
                      value: 'boys',
                      groupValue: _type,
                      onChanged: (value) => setState(() => _type = value!),
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<String>(
                      title: const Text(AppStrings.girls),
                      value: 'girls',
                      groupValue: _type,
                      onChanged: (value) => setState(() => _type = value!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _principalController,
                decoration: const InputDecoration(
                  labelText: 'اسم الشيخ / المدير',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) => value == null || value.isEmpty ? 'يرجى إدخال اسم الشيخ' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _managerController,
                decoration: const InputDecoration(
                  labelText: 'المسير / المسؤول',
                  prefixIcon: Icon(Icons.manage_accounts),
                ),
                validator: (value) => value == null || value.isEmpty ? 'يرجى إدخال اسم المسير' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: AppStrings.addressSchool,
                  prefixIcon: Icon(Icons.location_on),
                ),
                maxLines: 2,
                validator: (value) => value == null || value.isEmpty ? 'يرجى إدخال العنوان' : null,
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: AppStrings.save,
                onPressed: _saveSchool,
                isLoading: _isLoading,
                icon: Icons.save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
