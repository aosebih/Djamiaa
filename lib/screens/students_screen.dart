import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/database_helper.dart';
import '../models/student_model.dart';
import '../models/school_model.dart';
import '../utils/constants.dart';
import '../utils/pdf_helper.dart';
import 'student_details.dart';
import 'add_edit_student.dart';

class StudentsScreen extends StatefulWidget {
  final int? schoolId;
  const StudentsScreen({super.key, this.schoolId});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  List<Student> _students = [];
  List<School> _schools = [];
  bool _isLoading = true;

  // Filter states
  int? _selectedSchoolId;
  bool? _filterExcellent;
  bool? _filterCompleted;
  String? _selectedLevel;
  final List<String> _levels = ['أولى', 'ثانية', 'ثالثة', 'رابعة', 'خامسة'];

  @override
  void initState() {
    super.initState();
    _selectedSchoolId = widget.schoolId;
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final db = DatabaseHelper();
    
    final schools = await db.getAllSchools();
    final students = await db.getFilteredStudents(
      schoolId: _selectedSchoolId,
      isExcellent: _filterExcellent,
      isCompleted: _filterCompleted,
      level: _selectedLevel,
    );
    
    setState(() {
      _schools = schools;
      _students = students;
      _isLoading = false;
    });
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('تصفية الطلاب', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  
                  // School Filter
                  DropdownButtonFormField<int>(
                    value: _selectedSchoolId,
                    decoration: const InputDecoration(labelText: 'المدرسة'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('الكل')),
                      ..._schools.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))),
                    ],
                    onChanged: (val) => setSheetState(() => _selectedSchoolId = val),
                  ),
                  const SizedBox(height: 16),

                  // Status Filters
                  CheckboxListTile(
                    title: const Text('متميز'),
                    value: _filterExcellent ?? false,
                    onChanged: (val) => setSheetState(() => _filterExcellent = val),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
                  CheckboxListTile(
                    title: const Text('خاتم'),
                    value: _filterCompleted ?? false,
                    onChanged: (val) => setSheetState(() => _filterCompleted = val),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 16),

                  // Level Filter
                  DropdownButtonFormField<String>(
                    value: _selectedLevel,
                    decoration: const InputDecoration(labelText: 'المستوى'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('الكل')),
                      ..._levels.map((l) => DropdownMenuItem(value: l, child: Text(l))),
                    ],
                    onChanged: (val) => setSheetState(() => _selectedLevel = val),
                  ),
                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            _loadData();
                            Navigator.pop(context);
                          },
                          child: const Text('تطبيق التصفية'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      TextButton(
                        onPressed: () {
                          setSheetState(() {
                            _selectedSchoolId = null;
                            _filterExcellent = null;
                            _filterCompleted = null;
                            _selectedLevel = null;
                          });
                        },
                        child: const Text('إعادة تعيين'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('قائمة الطلاب'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterSheet,
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: _students.isEmpty 
              ? null 
              : () => PdfHelper.generateStudentsPdf(_students, 'قائمة الطلاب المصفاة'),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _students.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _students.length,
                  itemBuilder: (context, index) {
                    final student = _students[index];
                    return _buildStudentCard(student);
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddEditStudent(schoolId: _selectedSchoolId)),
          );
          if (result == true) _loadData();
        },
        backgroundColor: AppColors.greenPrimary,
        child: const Icon(Icons.person_add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_outline, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'لا يوجد طلاب يطابقون البحث',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentCard(Student student) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.greenPrimary.withOpacity(0.1),
          child: const Icon(Icons.person, color: AppColors.greenPrimary),
        ),
        title: Text(
          student.fullName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('رقم التسجيل: ${student.registrationNumber}'),
            Row(
              children: [
                if (student.isExcellent) _buildSmallBadge('متميز', Colors.orange),
                if (student.isCompleted) ...[
                  const SizedBox(width: 4),
                  _buildSmallBadge('خاتم', Colors.green),
                ],
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.copy, size: 18, color: Colors.grey),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: student.registrationNumber));
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ الرقم')));
              },
            ),
            const Icon(Icons.chevron_right, color: AppColors.greenPrimary),
          ],
        ),
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => StudentDetails(student: student),
            ),
          );
          if (result == true) _loadData();
        },
      ),
    );
  }

  Widget _buildSmallBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}
