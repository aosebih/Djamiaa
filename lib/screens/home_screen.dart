import 'package:flutter/material.dart';
import '../widgets/custom_card.dart';
import '../utils/constants.dart';
import 'schools_screen.dart';
import 'students_screen.dart';
import 'hifd_screen.dart';
import 'lessons_screen.dart';
import '../database/database_helper.dart';
import 'student_details.dart';
import 'add_edit_student.dart';
import '../models/student_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _totalStudents = 0;
  int _totalSchools = 0;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    final db = DatabaseHelper();
    final totalStudents = await db.getTotalStudents();
    final totalSchools = await db.getTotalSchools();

    if (mounted) {
      setState(() {
        _totalStudents = totalStudents;
        _totalSchools = totalSchools;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 80,
        title: const Column(
          children: [
            Text(AppStrings.appName, style: TextStyle(fontSize: 18)),
            Text(
              AppStrings.branch,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.normal),
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadStatistics,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.greenPrimary.withAlpha(13),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.mosque, size: 50, color: AppColors.greenPrimary),
                    SizedBox(height: 12),
                    Text(
                      'نظام إدارة الطلاب والدروس',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.greenPrimary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Statistics
              Row(
                children: [
                  Expanded(
                    child: CustomCard(
                      icon: Icons.school,
                      title: 'المدارس',
                      value: '$_totalSchools',
                      color: AppColors.greenPrimary,
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const SchoolsScreen())).then((_) => _loadStatistics());
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomCard(
                      icon: Icons.people,
                      title: 'الطلاب',
                      value: '$_totalStudents',
                      color: AppColors.greenLight,
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const StudentsScreen())).then((_) => _loadStatistics());
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Practical Quick Actions
              const Align(
                alignment: Alignment.centerRight,
                child: Text('إجراءات سريعة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 16),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.4,
                children: [
                  _buildActionBtn(
                    icon: Icons.person_add_alt_1,
                    label: 'إضافة طالب',
                    color: Colors.orange.shade50,
                    iconColor: Colors.orange.shade700,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddEditStudent())).then((_) => _loadStatistics()),
                  ),
                  _buildActionBtn(
                    icon: Icons.menu_book,
                    label: 'دروس الشيخ',
                    color: Colors.blue.shade50,
                    iconColor: Colors.blue.shade700,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const LessonsScreen())),
                  ),
                  _buildActionBtn(
                    icon: Icons.auto_graph,
                    label: 'تتبع الحفظ',
                    color: Colors.teal.shade50,
                    iconColor: Colors.teal.shade700,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HifdScreen())),
                  ),
                  _buildActionBtn(
                    icon: Icons.search,
                    label: 'بحث سريع',
                    color: Colors.purple.shade50,
                    iconColor: Colors.purple.shade700,
                    onTap: () => showSearch(context: context, delegate: StudentSearchDelegate()),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionBtn({required IconData icon, required String label, required Color color, required Color iconColor, required VoidCallback onTap}) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 30, color: iconColor),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(color: iconColor, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class StudentSearchDelegate extends SearchDelegate {
  @override
  List<Widget>? buildActions(BuildContext context) => [IconButton(icon: const Icon(Icons.clear), onPressed: () => query = '')];
  @override
  Widget? buildLeading(BuildContext context) => IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => close(context, null));
  @override
  Widget buildResults(BuildContext context) => _buildSearchResults(context);
  @override
  Widget buildSuggestions(BuildContext context) => _buildSearchResults(context);

  Widget _buildSearchResults(BuildContext context) {
    return FutureBuilder<List<Student>>(
      future: DatabaseHelper().searchStudents(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('لا توجد نتائج'));

        final students = snapshot.data!;
        return ListView.builder(
          itemCount: students.length,
          itemBuilder: (context, index) {
            final s = students[index];
            return ListTile(
              title: Text(s.fullName),
              subtitle: Text(s.registrationNumber),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => StudentDetails(student: s))),
            );
          },
        );
      },
    );
  }
}
