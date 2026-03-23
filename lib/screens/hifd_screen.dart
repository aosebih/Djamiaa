import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/student_model.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../utils/constants.dart';

class HifdScreen extends StatefulWidget {
  final Student? student;
  const HifdScreen({super.key, this.student});

  @override
  State<HifdScreen> createState() => _HifdScreenState();
}

class _HifdScreenState extends State<HifdScreen> {
  List<Map<String, dynamic>> _sessions = [];
  bool _isLoading = true;
  bool _showAddSession = false;
  Student? _selectedStudent;
  List<Student> _allStudents = [];
  
  final _juzController = TextEditingController();
  final _pageController = TextEditingController();
  final _notesController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _selectedStudent = widget.student;
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    if (_selectedStudent != null) {
      await _loadSessions();
    } else {
      _allStudents = await DatabaseHelper().getAllStudents();
    }
    setState(() => _isLoading = false);
  }

  Future<void> _loadSessions() async {
    final db = await DatabaseHelper().database;
    final sessions = await db.query(
      'hifd_sessions',
      where: 'student_id = ?',
      whereArgs: [_selectedStudent!.id],
      orderBy: 'date DESC',
    );
    setState(() {
      _sessions = sessions;
    });
  }

  Future<void> _addSession() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      final db = await DatabaseHelper().database;
      await db.insert('hifd_sessions', {
        'student_id': _selectedStudent!.id,
        'date': DateTime.now().toIso8601String(),
        'juz_number': int.parse(_juzController.text),
        'page_number': int.parse(_pageController.text),
        'notes': _notesController.text,
        'status': 1,
      });
      
      if (int.parse(_juzController.text) > _selectedStudent!.juzCompleted) {
        final updatedStudent = Student(
          id: _selectedStudent!.id,
          registrationNumber: _selectedStudent!.registrationNumber,
          fullName: _selectedStudent!.fullName,
          birthDate: _selectedStudent!.birthDate,
          phone: _selectedStudent!.phone,
          address: _selectedStudent!.address,
          schoolId: _selectedStudent!.schoolId,
          level: _selectedStudent!.level,
          juzCompleted: int.parse(_juzController.text),
          isExcellent: _selectedStudent!.isExcellent,
          isCompleted: _selectedStudent!.isCompleted,
          enrollmentDate: _selectedStudent!.enrollmentDate,
          guardianName: _selectedStudent!.guardianName,
          guardianPhone: _selectedStudent!.guardianPhone,
        );
        await DatabaseHelper().updateStudent(updatedStudent);
        setState(() {
          _selectedStudent = updatedStudent;
        });
      }
      
      _juzController.clear();
      _pageController.clear();
      _notesController.clear();
      setState(() => _showAddSession = false);
      await _loadSessions();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إضافة جلسة الحفظ بنجاح')),
        );
      }
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedStudent != null 
            ? 'تتبع حفظ - ${_selectedStudent!.fullName}' 
            : 'تتبع الحفظ'),
        actions: [
          if (_selectedStudent != null)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                setState(() => _showAddSession = !_showAddSession);
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _selectedStudent == null
              ? _buildStudentSelection()
              : _buildHifdTracking(),
    );
  }

  Widget _buildStudentSelection() {
    return _allStudents.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people, size: 80, color: Colors.grey[400]),
                const SizedBox(height: 16),
                const Text('لا يوجد طلاب', style: TextStyle(fontSize: 18)),
              ],
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _allStudents.length,
            itemBuilder: (context, index) {
              final student = _allStudents[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(student.fullName),
                  subtitle: Text('رقم التسجيل: ${student.registrationNumber}'),
                  trailing: Text('${student.juzCompleted}/30', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                  onTap: () {
                    setState(() {
                      _selectedStudent = student;
                      _loadSessions();
                    });
                  },
                ),
              );
            },
          );
  }

  Widget _buildHifdTracking() {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.greenPrimary, AppColors.greenDark]),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('تقدم الحفظ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  Text('${_selectedStudent!.juzCompleted}/30 جزء', style: const TextStyle(color: Colors.white)),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: _selectedStudent!.juzCompleted / 30,
                backgroundColor: Colors.white.withAlpha(77),
                color: Colors.white,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ),
        if (_showAddSession)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  CustomTextField(label: 'رقم الجزء', controller: _juzController, keyboardType: TextInputType.number, isRequired: true),
                  const SizedBox(height: 12),
                  CustomTextField(label: 'رقم الصفحة', controller: _pageController, keyboardType: TextInputType.number, isRequired: true),
                  const SizedBox(height: 12),
                  CustomTextField(label: 'ملاحظات', controller: _notesController, maxLines: 2),
                  const SizedBox(height: 16),
                  CustomButton(text: 'حفظ', onPressed: _addSession, isLoading: _isLoading),
                ],
              ),
            ),
          ),
        Expanded(
          child: _sessions.isEmpty
              ? const Center(child: Text('لا توجد جلسات حفظ بعد'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _sessions.length,
                  itemBuilder: (context, index) {
                    final session = _sessions[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text('الجزء ${session['juz_number']} - الصفحة ${session['page_number']}'),
                        subtitle: Text(DateFormat('yyyy-MM-dd').format(DateTime.parse(session['date']))),
                        trailing: const Icon(Icons.check_circle, color: Colors.green),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
