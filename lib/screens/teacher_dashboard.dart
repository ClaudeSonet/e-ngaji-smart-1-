import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  final _db = FirebaseFirestore.instance;
  String? _selectedClassId;
  bool _tab = false; // false = siswa, true = ranking

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Guru'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _selectedClassId == null ? _showCreateClassDialog : null,
            tooltip: 'Buat Kelas Baru',
          ),
        ],
      ),
      body: _selectedClassId == null ? _buildClassesList() : _buildClassDetail(),
      floatingActionButton: _selectedClassId != null
          ? FloatingActionButton(
              onPressed: _showAddStudentDialog,
              child: const Icon(Icons.person_add),
            )
          : null,
    );
  }

  /// Daftar kelas
  Widget _buildClassesList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _db.collection('classes').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final classes = snapshot.data?.docs ?? [];

        return classes.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.school, size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text('Belum ada kelas', style: TextStyle(fontSize: 18, color: Colors.grey)),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text('Buat Kelas Pertama'),
                      onPressed: _showCreateClassDialog,
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: classes.length,
                itemBuilder: (context, i) {
                  final classData = classes[i].data() as Map<String, dynamic>;
                  final classId = classes[i].id;
                  final className = classData['name'] ?? 'Kelas Tak Bernama';
                  final studentCount = classData['student_count'] ?? 0;

                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text((i + 1).toString()),
                      ),
                      title: Text(className, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      subtitle: Text('$studentCount siswa'),
                      trailing: PopupMenuButton(
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            child: const Text('Kelola'),
                            onTap: () {
                              setState(() => _selectedClassId = classId);
                            },
                          ),
                          PopupMenuItem(
                            child: const Text('Hapus'),
                            onTap: () => _deleteClass(classId),
                          ),
                        ],
                      ),
                      onTap: () {
                        setState(() => _selectedClassId = classId);
                      },
                    ),
                  );
                },
              );
      },
    );
  }

  /// Detail kelas dengan siswa & ranking
  Widget _buildClassDetail() {
    return StreamBuilder<DocumentSnapshot>(
      stream: _db.collection('classes').doc(_selectedClassId).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Kelas tidak ditemukan'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() => _selectedClassId = null);
                  },
                  child: const Text('Kembali'),
                ),
              ],
            ),
          );
        }

        final classData = snapshot.data!.data() as Map<String, dynamic>;
        final className = classData['name'] ?? 'Kelas';

        return Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              color: Theme.of(context).primaryColor,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () {
                      setState(() => _selectedClassId = null);
                    },
                  ),
                  Expanded(
                    child: Text(
                      className,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),

            // Tab selector
            Padding(
              padding: const EdgeInsets.all(12),
              child: SegmentedButton<bool>(
                segments: const <ButtonSegment<bool>>[
                  ButtonSegment<bool>(label: Text('Siswa'), value: false),
                  ButtonSegment<bool>(label: Text('Ranking'), value: true),
                ],
                selected: <bool>{_tab},
                onSelectionChanged: (Set<bool> newSelection) {
                  setState(() {
                    _tab = newSelection.first;
                  });
                },
              ),
            ),

            // Content
            Expanded(
              child: _tab ? _buildRankingTab() : _buildStudentTab(),
            ),
          ],
        );
      },
    );
  }

  /// Tab daftar siswa
  Widget _buildStudentTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: _db.collection('classes').doc(_selectedClassId).collection('students').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final students = snapshot.data?.docs ?? [];

        return students.isEmpty
            ? const Center(child: Text('Belum ada siswa di kelas ini'))
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: students.length,
                itemBuilder: (context, i) {
                  final studentData = students[i].data() as Map<String, dynamic>;
                  final studentId = students[i].id;
                  final studentName = studentData['name'] ?? 'Siswa $i';
                  final email = studentData['email'] ?? '';

                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(studentName.substring(0, 1).toUpperCase()),
                      ),
                      title: Text(studentName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(email),
                      trailing: PopupMenuButton(
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            child: const Text('Lihat Progress'),
                            onTap: () => _showStudentProgress(studentName),
                          ),
                          PopupMenuItem(
                            child: const Text('Hapus'),
                            onTap: () => _removeStudent(studentId),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
      },
    );
  }

  /// Tab leaderboard/ranking
  Widget _buildRankingTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: _db
          .collection('classes')
          .doc(_selectedClassId)
          .collection('students')
          .orderBy('avg_score', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final students = snapshot.data?.docs ?? [];

        return students.isEmpty
            ? const Center(child: Text('Belum ada data ranking'))
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: students.length,
                itemBuilder: (context, i) {
                  final studentData = students[i].data() as Map<String, dynamic>;
                  final studentName = studentData['name'] ?? 'Siswa $i';
                  final avgScore = (studentData['avg_score'] as num?)?.toInt() ?? 0;
                  final submissionCount = studentData['submission_count'] ?? 0;

                  // Medal untuk top 3
                  final medal = i == 0 ? '🥇' : i == 1 ? '🥈' : i == 2 ? '🥉' : '${i + 1}';

                  return Card(
                    color: i < 3 ? Colors.amber[50] : null,
                    child: ListTile(
                      leading: Text(
                        medal,
                        style: const TextStyle(fontSize: 24),
                      ),
                      title: Text(studentName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('$submissionCount submission'),
                      trailing: Text(
                        '$avgScore',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                    ),
                  );
                },
              );
      },
    );
  }

  /// Dialog buat kelas baru
  void _showCreateClassDialog() {
    final nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Buat Kelas Baru'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(hintText: 'Nama Kelas'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Nama kelas tidak boleh kosong')),
                );
                return;
              }

              await _db.collection('classes').add({
                'name': nameController.text.trim(),
                'student_count': 0,
                'created_at': FieldValue.serverTimestamp(),
              });

              if (!mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Kelas berhasil dibuat')),
              );
            },
            child: const Text('Buat'),
          ),
        ],
      ),
    );
  }

  /// Dialog tambah siswa
  void _showAddStudentDialog() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Siswa'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(hintText: 'Nama Siswa'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(hintText: 'Email'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.trim().isEmpty || emailController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Semua field harus diisi')),
                );
                return;
              }

              await _db
                  .collection('classes')
                  .doc(_selectedClassId)
                  .collection('students')
                  .add({
                'name': nameController.text.trim(),
                'email': emailController.text.trim(),
                'avg_score': 0,
                'submission_count': 0,
                'added_at': FieldValue.serverTimestamp(),
              });

              // Update student count
              await _db.collection('classes').doc(_selectedClassId).update({
                'student_count': FieldValue.increment(1),
              });

              if (!mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Siswa ditambahkan')),
              );
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  /// Tampilkan progress siswa
  void _showStudentProgress(String studentName) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Progress $studentName',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text('5', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    Text('Submission'),
                  ],
                ),
                Column(
                  children: [
                    Text('82', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green)),
                    Text('Rata-rata Score'),
                  ],
                ),
                Column(
                  children: [
                    Text('Al-Fatiha', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    Text('Surah Terakhir'),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Hapus kelas
  Future<void> _deleteClass(String classId) async {
    await _db.collection('classes').doc(classId).delete();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Kelas dihapus')),
    );
  }

  /// Hapus siswa
  Future<void> _removeStudent(String studentId) async {
    await _db
        .collection('classes')
        .doc(_selectedClassId)
        .collection('students')
        .doc(studentId)
        .delete();

    await _db.collection('classes').doc(_selectedClassId).update({
      'student_count': FieldValue.increment(-1),
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Siswa dihapus')),
    );
  }
}
