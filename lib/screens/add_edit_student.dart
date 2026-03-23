import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/student_model.dart';
import '../models/school_model.dart';
import '../database/database_helper.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';

class AddEditStudent extends StatefulWidget {
  final Student? student;
  final int? schoolId;
  const AddEditStudent({super.key, this.student, this.schoolId});

  @override
  State<AddEditStudent> createState() => _AddEditStudentState();
}

class _AddEditStudentState extends State<AddEditStudent> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _regNumController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _levelController = TextEditingController();
  final _juzController = TextEditingController();
  final _guardianNameController = TextEditingController();
  final _guardianPhoneController = TextEditingController();

  DateTime _birthDate = DateTime.now().subtract(const Duration(days: 365 * 10));
  DateTime _enrollmentDate = DateTime.now();
  int? _selectedSchoolId;
  bool _isExcellent = false;
  bool _isCompleted = false;
  List<School> _schools = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSchools();
    if (widget.student != null) {
      _nameController.text = widget.student!.fullName;
      _regNumController.text = widget.student!.registrationNumber;
      _phoneController.text = widget.student!.phone;
      _addressController.text = widget.student!.address;
      _levelController.text = widget.student!.level;
      _juzController.text = widget.student!.juzCompleted.toString();
      _guardianNameController.text = widget.student!.guardianName ?? '';
      _guardianPhoneController.text = widget.student!.guardianPhone ?? '';
      _birthDate = widget.student!.birthDate;
      _enrollmentDate = widget.student!.enrollmentDate;
      _selectedSchoolId = widget.student!.schoolId;
      _isExcellent = widget.student!.isExcellent;
      _isCompleted = widget.student!.isCompleted;
    } else {
      _selectedSchoolId = widget.schoolId;
      _regNumController.text = _generateRandomId();
    }
  }

  String _generateRandomId() {
    final random = Random();
    final year = DateTime.now().year.toString().substring(2);
    final num = random.nextInt(9000) + 1000;
    return '$year$num';
  }

  Future<void> _loadSchools() async {
    final schools = await DatabaseHelper().getAllSchools();
    setState(() {
      _schools = schools;
      if (_selectedSchoolId == null && schools.isNotEmpty) {
        _selectedSchoolId = schools.first.id;
      }
    });
  }

  Future<void> _selectDate(BuildContext context, bool isBirthDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isBirthDate ? _birthDate : _enrollmentDate,
      firstDate: DateTime(1990),
      lastDate: DateTime(2101),
      locale: const Locale('en'), // Ensure numbers are English
    );
    if (picked != null) {
      setState(() {
        if (isBirthDate) _birthDate = picked;
        else _enrollmentDate = picked;
      });
    }
  }

  Future<void> _saveStudent() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSchoolId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى اختيار مدرسة')));
      return;
    }

    setState(() => _isLoading = true);

    final student = Student(
      id: widget.student?.id,
      registrationNumber: _regNumController.text.trim(),
      fullName: _nameController.text.trim(),
      birthDate: _birthDate,
      phone: _phoneController.text.trim(),
      address: _addressController.text.trim(),
      schoolId: _selectedSchoolId!,
      level: _levelController.text.trim(),
      juzCompleted: int.tryParse(_juzController.text) ?? 0,
      isExcellent: _isExcellent,
      isCompleted: _isCompleted,
      enrollmentDate: _enrollmentDate,
      guardianName: _guardianNameController.text.trim(),
      guardianPhone: _guardianPhoneController.text.trim(),
    );

    final db = DatabaseHelper();
    if (widget.student == null) await db.insertStudent(student);
    else await db.updateStudent(student);

    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.student == null ? 'إضافة طالب' : 'تعديل طالب')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'الاسم الكامل', prefixIcon: Icon(Icons.person)),
                validator: (v) => v!.isEmpty ? 'مطلوب' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _regNumController,
                readOnly: true,
                decoration: const InputDecoration(labelText: 'رقم التسجيل', prefixIcon: Icon(Icons.numbers)),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _selectedSchoolId,
                decoration: const InputDecoration(labelText: 'المدرسة', prefixIcon: Icon(Icons.school)),
                items: _schools.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))).toList(),
                onChanged: (val) => setState(() => _selectedSchoolId = val),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDate(context, true),
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'تاريخ الميلاد', prefixIcon: Icon(Icons.cake)),
                        child: Text(DateFormat('yyyy-MM-dd', 'en').format(_birthDate)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _levelController,
                      decoration: const InputDecoration(labelText: 'المستوى', prefixIcon: Icon(Icons.grade)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text('تصنيف الطالب', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.greenPrimary)),
              CheckboxListTile(
                title: const Text('متميز'),
                value: _isExcellent,
                onChanged: (val) => setState(() => _isExcellent = val ?? false),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              CheckboxListTile(
                title: const Text('خاتم'),
                value: _isCompleted,
                onChanged: (val) => setState(() => _isCompleted = val ?? false),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const Divider(height: 40),
              TextFormField(
                controller: _juzController,
                decoration: const InputDecoration(labelText: 'الأجزاء المحفوظة', prefixIcon: Icon(Icons.book)),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'رقم الهاتف', prefixIcon: Icon(Icons.phone)),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 32),
              CustomButton(text: 'حفظ', onPressed: _saveStudent, isLoading: _isLoading),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
