import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/lesson_model.dart';
import '../models/student_model.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';

class AddEditLesson extends StatefulWidget {
  final Lesson? lesson;
  const AddEditLesson({super.key, this.lesson});

  @override
  State<AddEditLesson> createState() => _AddEditLessonState();
}

class _AddEditLessonState extends State<AddEditLesson> {
  final _formKey = GlobalKey<FormState>();
  final _bookController = TextEditingController();
  final _timeController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  List<Student> _allStudents = [];
  List<int> _selectedStudentIds = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadStudents();
    if (widget.lesson != null) {
      _bookController.text = widget.lesson!.bookName;
      _timeController.text = widget.lesson!.startTime;
      _selectedDate = widget.lesson!.date;
      _selectedStudentIds = List.from(widget.lesson!.attendeeIds);
    }
  }

  Future<void> _loadStudents() async {
    final students = await DatabaseHelper().getAllStudents();
    setState(() => _allStudents = students);
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _saveLesson() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final lesson = Lesson(
      id: widget.lesson?.id,
      date: _selectedDate,
      startTime: _timeController.text,
      bookName: _bookController.text,
      attendeeIds: _selectedStudentIds,
    );

    if (widget.lesson == null) {
      await DatabaseHelper().insertLesson(lesson);
    } else {
      await DatabaseHelper().updateLesson(lesson);
    }
    
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.lesson == null ? 'إضافة درس جديد' : 'تعديل درس')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _bookController,
                decoration: const InputDecoration(labelText: 'اسم الكتاب / الدرس', prefixIcon: Icon(Icons.book)),
                validator: (v) => v!.isEmpty ? 'مطلوب' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _selectDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'التاريخ', prefixIcon: Icon(Icons.calendar_today)),
                        child: Text(DateFormat('yyyy-MM-dd').format(_selectedDate)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _timeController,
                      decoration: const InputDecoration(labelText: 'وقت البدء', prefixIcon: Icon(Icons.access_time)),
                      validator: (v) => v!.isEmpty ? 'مطلوب' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text('الطلاب الحاضرون', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.greenPrimary)),
              const SizedBox(height: 8),
              Container(
                height: 300,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListView.builder(
                  itemCount: _allStudents.length,
                  itemBuilder: (context, index) {
                    final student = _allStudents[index];
                    return CheckboxListTile(
                      title: Text(student.fullName),
                      subtitle: Text(student.registrationNumber),
                      value: _selectedStudentIds.contains(student.id),
                      onChanged: (val) {
                        setState(() {
                          if (val == true) {
                            if (student.id != null) _selectedStudentIds.add(student.id!);
                          } else {
                            _selectedStudentIds.remove(student.id);
                          }
                        });
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 32),
              CustomButton(text: 'حفظ التعديلات', onPressed: _saveLesson, isLoading: _isLoading),
            ],
          ),
        ),
      ),
    );
  }
}
