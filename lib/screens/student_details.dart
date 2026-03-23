import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/student_model.dart';
import '../models/school_model.dart';
import '../widgets/custom_button.dart';
import '../utils/constants.dart';
import 'add_edit_student.dart';
import 'hifd_screen.dart';

class StudentDetails extends StatefulWidget {
  final Student student;
  const StudentDetails({super.key, required this.student});

  @override
  State<StudentDetails> createState() => _StudentDetailsState();
}

class _StudentDetailsState extends State<StudentDetails> {
  School? _school;
  bool _isLoading = true;
  int _attendanceCount = 0;
  int _hifdSessionsCount = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final db = DatabaseHelper();
    final school = await db.getSchoolById(widget.student.schoolId);
    final attendance = await db.getStudentAttendanceCount(widget.student.id!);
    final hifdSessions = await db.getStudentHifdSessionsCount(widget.student.id!);
    
    setState(() {
      _school = school;
      _attendanceCount = attendance;
      _hifdSessionsCount = hifdSessions;
      _isLoading = false;
    });
  }

  Future<void> _deleteStudent() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف الطالب ${widget.student.fullName}؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DatabaseHelper().deleteStudent(widget.student.id!);
      if (mounted) Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.student.fullName),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => AddEditStudent(student: widget.student)));
              if (result == true && mounted) _loadData();
            },
          ),
          IconButton(icon: const Icon(Icons.delete), onPressed: _deleteStudent),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildProfileHeader(),
                  const SizedBox(height: 20),
                  _buildStatsSection(),
                  const SizedBox(height: 20),
                  _buildInfoSection(),
                  const SizedBox(height: 20),
                  if (widget.student.guardianName != null && widget.student.guardianName!.isNotEmpty)
                    _buildGuardianSection(),
                  const SizedBox(height: 20),
                  _buildHifdSection(),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.greenLight,
            child: Icon(Icons.person, size: 50, color: Colors.white),
          ),
          const SizedBox(height: 16),
          Text(widget.student.fullName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.student.isExcellent) _buildBadge('متميز', Colors.orange),
              if (widget.student.isCompleted) ...[
                const SizedBox(width: 8),
                _buildBadge('خاتم', Colors.green),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: color)),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }

  Widget _buildStatsSection() {
    return Row(
      children: [
        Expanded(child: _buildStatCard('جلسات الحفظ', '$_hifdSessionsCount', Icons.history, Colors.blue)),
        const SizedBox(width: 12),
        Expanded(child: _buildStatCard('حضور الدروس', '$_attendanceCount', Icons.event_available, Colors.purple)),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withOpacity(0.2))),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('المعلومات الشخصية', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.greenPrimary)),
          const Divider(),
          _buildInfoRow(Icons.numbers, 'رقم التسجيل', widget.student.registrationNumber, copyable: true),
          _buildInfoRow(Icons.school, 'المدرسة', _school?.name ?? '...'),
          _buildInfoRow(Icons.grade, 'المستوى', widget.student.level),
          _buildInfoRow(Icons.cake, 'تاريخ الميلاد', DateFormat('yyyy-MM-dd', 'en').format(widget.student.birthDate)),
          _buildInfoRow(Icons.phone, 'رقم الهاتف الشخصي', widget.student.phone, copyable: true),
        ],
      ),
    );
  }

  Widget _buildGuardianSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('معلومات ولي الأمر', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.greenPrimary)),
          const Divider(),
          _buildInfoRow(Icons.family_restroom, 'اسم ولي الأمر', widget.student.guardianName ?? ''),
          _buildInfoRow(Icons.phone_android, 'رقم هاتف ولي الأمر', widget.student.guardianPhone ?? '', copyable: true),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, {bool copyable = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: Colors.grey[600])),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
          if (copyable && value.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.copy, size: 16),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم نسخ $label')));
              },
            ),
        ],
      ),
    );
  }

  Widget _buildHifdSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('تقدم الحفظ', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('${widget.student.juzCompleted}/30 جزء'),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(value: widget.student.juzCompleted / 30, backgroundColor: Colors.grey[200], color: AppColors.greenPrimary, minHeight: 8, borderRadius: BorderRadius.circular(4)),
          const SizedBox(height: 16),
          CustomButton(
            text: 'تتبع الحفظ',
            icon: Icons.timeline,
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => HifdScreen(student: widget.student))).then((_) => _loadData()),
          ),
        ],
      ),
    );
  }
}
