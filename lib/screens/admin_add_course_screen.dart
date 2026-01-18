import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../providers/courses_provider.dart';
import '../providers/auth_provider.dart';
import '../models/course.dart';

class AdminAddCourseScreen
    extends StatefulWidget {
  const AdminAddCourseScreen({
    super.key,
  });

  @override
  State<AdminAddCourseScreen>
  createState() =>
      _AdminAddCourseScreenState();
}

class _AdminAddCourseScreenState
    extends
        State<AdminAddCourseScreen> {
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _instructor =
      TextEditingController();
  final _color =
      TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      context.read<CourseProvider>().loadCourses(auth.userId);
    });
  }

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _instructor.dispose();
    _color.dispose();
    super.dispose();
  }

  Future<void> _saveCourse() async {
    final code = _code.text.trim();
    final name = _name.text.trim();
    final instructor =
        _instructor.text.trim();
    final color = _color.text.trim();

    if (code.isEmpty ||
        name.isEmpty ||
        instructor.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            'املأ كل الحقول المطلوبة',
          ),
        ),
      );
      return;
    }

      setState(() => _isLoading = true);

    try {
      await FirebaseFirestore.instance
          .collection('courses')
          .doc(code)
          .set({
            'code': code,
            'name': name,
            'instructor': instructor,
            'color': color.isEmpty ? '#2196F3' : color,
          });

      // Reload courses
      final auth = context.read<AuthProvider>();
      context.read<CourseProvider>().loadCourses(auth.userId);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text('تم بنجاح ✅'),
          backgroundColor: Colors.green,
          duration: Duration(
            seconds: 2,
          ),
        ),
      );

      // (اختياري) تفريغ الحقول بعد الحفظ
      _code.clear();
      _name.clear();
      _instructor.clear();
      _color.clear();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(
          content: Text('خطأ: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(
        () => _isLoading = false,
      );
    }
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(8),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(8),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: Colors.blue,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(
            16,
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment
                    .start,
            children: [
              const Text(
                'أضف مادة',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
              const SizedBox(
                height: 24,
              ),

              // Course Code
              const Text(
                'كود المادة *',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _code,
                decoration:
                    _inputDecoration(
                      hint:
                          'e.g. CS101',
                      icon: Icons.code,
                    ),
              ),
              const SizedBox(
                height: 24,
              ),

              // Course Name
              const Text(
                'اسم المادة*',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _name,
                decoration:
                    _inputDecoration(
                      hint:
                          'e.g. Introduction to Programming',
                      icon: Icons.book,
                    ),
              ),
              const SizedBox(
                height: 24,
              ),

              // Instructor
              const Text(
                'دكتور /معيد المادة *',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _instructor,
                decoration:
                    _inputDecoration(
                      hint:
                          'e.g. Dr. Ahmed',
                      icon:
                          Icons.person,
                    ),
              ),
              const SizedBox(
                height: 24,
              ),

              // Color (Optional)
              const Text(
                'اللون (اختياري)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  Color currentColor = Colors.blue;
                  if (_color.text.isNotEmpty) {
                    try {
                      currentColor = Color(int.parse(_color.text.replaceFirst('#', '0xff')));
                    } catch (e) {
                      currentColor = Colors.blue;
                    }
                  }
                  
                  final pickedColor = await showDialog<Color>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('اختر اللون'),
                      content: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Common colors
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _buildColorOption(context, Colors.blue, '#2196F3'),
                                _buildColorOption(context, Colors.red, '#F44336'),
                                _buildColorOption(context, Colors.green, '#4CAF50'),
                                _buildColorOption(context, Colors.orange, '#FF9800'),
                                _buildColorOption(context, Colors.purple, '#9C27B0'),
                                _buildColorOption(context, Colors.teal, '#009688'),
                                _buildColorOption(context, Colors.pink, '#E91E63'),
                                _buildColorOption(context, Colors.indigo, '#3F51B5'),
                                _buildColorOption(context, Colors.amber, '#FFC107'),
                                _buildColorOption(context, Colors.cyan, '#00BCD4'),
                                _buildColorOption(context, Colors.deepOrange, '#FF5722'),
                                _buildColorOption(context, Colors.lime, '#CDDC39'),
                              ],
                            ),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('إلغاء'),
                        ),
                      ],
                    ),
                  );
                  
                  if (pickedColor != null) {
                    setState(() {
                      _color.text = '#${pickedColor.value.toRadixString(16).substring(2).toUpperCase()}';
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: _color.text.isNotEmpty
                                  ? (() {
                                      try {
                                        return Color(int.parse(_color.text.replaceFirst('#', '0xff')));
                                      } catch (e) {
                                        return Colors.blue;
                                      }
                                    })()
                                  : Colors.blue,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _color.text.isEmpty ? 'اختر اللون' : _color.text,
                            style: TextStyle(
                              fontSize: 14,
                              color: _color.text.isEmpty ? Colors.grey : Colors.black,
                            ),
                          ),
                        ],
                      ),
                      const Icon(Icons.color_lens, color: Colors.blue),
                    ],
                  ),
                ),
              ),
              const SizedBox(
                height: 32,
              ),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed:
                      _isLoading
                          ? null
                          : _saveCourse,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                            8,
                          ),
                    ),
                  ),
                  child:
                      _isLoading
                          ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth:
                                  2,
                              color:
                                  Colors
                                      .white,
                            ),
                          )
                          : const Text(
                            'حفظ المادة',
                            style: TextStyle(
                              fontSize:
                                  16,
                              fontWeight:
                                  FontWeight
                                      .w600,
                              color:
                                  Colors
                                      .white,
                            ),
                          ),
                ),
              ),
              const SizedBox(
                height: 12,
              ),

              // Cancel Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: () {
                    _code.clear();
                    _name.clear();
                    _instructor.clear();
                    _color.clear();
                  },
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                            8,
                          ),
                    ),
                  ),
                  child: const Text(
                    'إلغاء',
                  ),
                ),
              ),
              const SizedBox(height: 32),
              
              // Courses List Section
              const Text(
                'إدارة المواد',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Consumer<CourseProvider>(
                builder: (context, courseProvider, _) {
                  final courses = courseProvider.courses;
                  if (courses.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Text(
                          'لا توجد مواد',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: courses.map((course) {
                      return _buildCourseCard(context, course);
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCourseCard(BuildContext context, Course course) {
    final color = Color(int.parse(course.color.replaceFirst('#', '0xff')));
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                course.code.substring(0, 1),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.code,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  course.name,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  course.instructor,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue.shade600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.blue),
            onPressed: () => _showEditCourseDialog(context, course),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _showDeleteCourseDialog(context, course),
          ),
        ],
      ),
    );
  }

  Widget _buildColorOption(BuildContext context, Color color, String hexCode) {
    return GestureDetector(
      onTap: () => Navigator.pop(context, color),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Center(
          child: Text(
            hexCode,
            style: const TextStyle(fontSize: 8, color: Colors.white),
          ),
        ),
      ),
    );
  }

  void _showEditCourseDialog(BuildContext context, Course course) {
    final codeController = TextEditingController(text: course.code);
    final nameController = TextEditingController(text: course.name);
    final instructorController = TextEditingController(text: course.instructor);
    final colorController = TextEditingController(text: course.color);
    
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('تعديل المادة'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: codeController,
                      decoration: const InputDecoration(labelText: 'كود المادة', border: OutlineInputBorder()),
                      enabled: false, // Code cannot be changed as it's the document ID
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'اسم المادة', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: instructorController,
                      decoration: const InputDecoration(labelText: 'المحاضر', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    const Text('اللون', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        Color currentColor = Colors.blue;
                        if (colorController.text.isNotEmpty) {
                          try {
                            currentColor = Color(int.parse(colorController.text.replaceFirst('#', '0xff')));
                          } catch (e) {
                            currentColor = Colors.blue;
                          }
                        }
                        
                        final pickedColor = await showDialog<Color>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('اختر اللون'),
                            content: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text('الألوان الشائعة'),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      _buildColorOption(dialogContext, Colors.blue, '#2196F3'),
                                      _buildColorOption(dialogContext, Colors.red, '#F44336'),
                                      _buildColorOption(dialogContext, Colors.green, '#4CAF50'),
                                      _buildColorOption(dialogContext, Colors.orange, '#FF9800'),
                                      _buildColorOption(dialogContext, Colors.purple, '#9C27B0'),
                                      _buildColorOption(dialogContext, Colors.teal, '#009688'),
                                      _buildColorOption(dialogContext, Colors.pink, '#E91E63'),
                                      _buildColorOption(dialogContext, Colors.indigo, '#3F51B5'),
                                      _buildColorOption(dialogContext, Colors.amber, '#FFC107'),
                                      _buildColorOption(dialogContext, Colors.cyan, '#00BCD4'),
                                      _buildColorOption(dialogContext, Colors.deepOrange, '#FF5722'),
                                      _buildColorOption(dialogContext, Colors.lime, '#CDDC39'),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dialogContext),
                                child: const Text('إلغاء'),
                              ),
                            ],
                          ),
                        );
                        
                        if (pickedColor != null) {
                          setDialogState(() {
                            colorController.text = '#${pickedColor.value.toRadixString(16).substring(2).toUpperCase()}';
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: colorController.text.isNotEmpty
                                        ? (() {
                                            try {
                                              return Color(int.parse(colorController.text.replaceFirst('#', '0xff')));
                                            } catch (e) {
                                              return Colors.blue;
                                            }
                                          })()
                                        : Colors.blue,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.grey.shade300),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  colorController.text.isEmpty ? 'اختر اللون' : colorController.text,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: colorController.text.isEmpty ? Colors.grey : Colors.black,
                                  ),
                                ),
                              ],
                            ),
                            const Icon(Icons.color_lens, color: Colors.blue),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إلغاء'),
                ),
                TextButton(
                  onPressed: () async {
                    final auth = context.read<AuthProvider>();
                    final courseProvider = context.read<CourseProvider>();
                    await courseProvider.updateCourse(course.id, {
                      'name': nameController.text.trim(),
                      'instructor': instructorController.text.trim(),
                      'color': colorController.text.trim().isEmpty ? '#2196F3' : colorController.text.trim(),
                    });
                    await courseProvider.loadCourses(auth.userId);
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم تحديث المادة'), backgroundColor: Colors.green),
                      );
                    }
                  },
                  child: const Text('حفظ'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDeleteCourseDialog(BuildContext context, Course course) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف المادة'),
        content: Text('هل أنت متأكد من حذف "${course.name}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              final auth = context.read<AuthProvider>();
              final courseProvider = context.read<CourseProvider>();
              await courseProvider.deleteCourse(course.id, auth.userId);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم حذف المادة'), backgroundColor: Colors.green),
                );
              }
            },
            child: const Text(
              'حذف',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
