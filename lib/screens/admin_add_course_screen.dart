import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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
            'color': color,
          });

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
              TextField(
                controller: _color,
                decoration:
                    _inputDecoration(
                      hint:
                          'e.g. #2196F3',
                      icon:
                          Icons
                              .color_lens,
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
            ],
          ),
        ),
      ),
    );
  }
}
