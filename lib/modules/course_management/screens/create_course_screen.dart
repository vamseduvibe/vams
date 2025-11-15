import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/services/auth_service.dart';

class CreateCourseScreen extends StatefulWidget {
  final bool isEditMode;
  final Map<String, dynamic>? courseData; // For editing existing course

  const CreateCourseScreen({
    super.key,
    this.isEditMode = false,
    this.courseData,
  });

  @override
  State<CreateCourseScreen> createState() => _CreateCourseScreenState();
}

class _CreateCourseScreenState extends State<CreateCourseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _discountPriceController = TextEditingController();

  String? _selectedMedium; // English, Hindi, etc.
  String? _selectedClass; // Class 1-12
  String? _selectedBoard; // CBSE, State, ICSE, etc.
  String? _selectedCategory;
  bool _isPublished = false;
  bool _isRestricted = true; // No download/screenshot by default

  final List<String> _mediums = [
    'English',
    'Hindi',
    'Marathi',
    'Gujarati',
    'Tamil',
    'Telugu',
    'Other'
  ];
  final List<String> _classes = [
    'Class 1',
    'Class 2',
    'Class 3',
    'Class 4',
    'Class 5',
    'Class 6',
    'Class 7',
    'Class 8',
    'Class 9',
    'Class 10',
    'Class 11',
    'Class 12'
  ];
  final List<String> _boards = [
    'CBSE',
    'State Board',
    'ICSE',
    'IGCSE',
    'IB',
    'Other'
  ];
  final List<String> _categories = [
    'Mathematics',
    'Science',
    'English',
    'Social Studies',
    'Computer Science',
    'Languages',
    'Other'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.isEditMode && widget.courseData != null) {
      _loadCourseData();
    }
  }

  void _loadCourseData() {
    final data = widget.courseData!;
    _titleController.text = data['title'] ?? '';
    _descriptionController.text = data['description'] ?? '';
    _priceController.text = data['price']?.toString() ?? '';
    _discountPriceController.text = data['discountPrice']?.toString() ?? '';
    _selectedMedium = data['medium'];
    _selectedClass = data['class'];
    _selectedBoard = data['board'];
    _selectedCategory = data['category'];
    _isPublished = data['isPublished'] ?? false;
    _isRestricted = data['isRestricted'] ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _discountPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final isAdmin = authService.currentUser?.email?.contains('admin') ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditMode ? 'Edit Course' : 'Create Course'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Course Information
              Text(
                'Course Information',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              PremiumCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Course Title *',
                        hintText: 'Enter course title',
                        prefixIcon: Icon(Icons.title),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter course title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Description *',
                        hintText: 'Enter course description',
                        prefixIcon: Icon(Icons.description),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter course description';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Medium, Class, Board Selection
              Text(
                'Course Details',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              PremiumCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      value: _selectedMedium,
                      decoration: const InputDecoration(
                        labelText: 'Medium *',
                        prefixIcon: Icon(Icons.language),
                      ),
                      items: _mediums.map((medium) {
                        return DropdownMenuItem(
                          value: medium,
                          child: Text(medium),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedMedium = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select medium';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedClass,
                      decoration: const InputDecoration(
                        labelText: 'Class *',
                        prefixIcon: Icon(Icons.class_),
                      ),
                      items: _classes.map((cls) {
                        return DropdownMenuItem(
                          value: cls,
                          child: Text(cls),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedClass = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select class';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedBoard,
                      decoration: const InputDecoration(
                        labelText: 'Board *',
                        prefixIcon: Icon(Icons.school),
                      ),
                      items: _boards.map((board) {
                        return DropdownMenuItem(
                          value: board,
                          child: Text(board),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedBoard = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select board';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Category *',
                        prefixIcon: Icon(Icons.category),
                      ),
                      items: _categories.map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedCategory = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select category';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Pricing
              Text(
                'Pricing',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              PremiumCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Price (₹) *',
                        hintText: 'Enter course price',
                        prefixIcon: Icon(Icons.currency_rupee),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter price';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Please enter a valid number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _discountPriceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Discount Price (₹)',
                        hintText: 'Enter discounted price (optional)',
                        prefixIcon: Icon(Icons.local_offer),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Settings
              Text(
                'Settings',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              PremiumCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      title: Text(
                        'Content Protection',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Text(
                        'Enable screenshot blocking and download prevention',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      value: _isRestricted,
                      onChanged: (value) {
                        setState(() {
                          _isRestricted = value;
                        });
                      },
                      activeColor: AppColors.primary,
                    ),
                    const Divider(height: 1),
                    if (isAdmin)
                      SwitchListTile(
                        title: Text(
                          'Publish Course',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(
                          'Make course visible to students',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        value: _isPublished,
                        onChanged: (value) {
                          setState(() {
                            _isPublished = value;
                          });
                        },
                        activeColor: AppColors.primary,
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Action Buttons
              GradientButton(
                text: widget.isEditMode ? 'Update Course' : 'Create Course',
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _saveCourse();
                  }
                },
                width: double.infinity,
              ),
              const SizedBox(height: 12),
              if (widget.isEditMode)
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                        '/course/${widget.courseData!['id']}/lessons');
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: Text(
                    'Manage Lessons',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveCourse() {
    // TODO: Save to Firestore
    final courseData = {
      'title': _titleController.text,
      'description': _descriptionController.text,
      'medium': _selectedMedium,
      'class': _selectedClass,
      'board': _selectedBoard,
      'category': _selectedCategory,
      'price': double.tryParse(_priceController.text) ?? 0.0,
      'discountPrice': double.tryParse(_discountPriceController.text),
      'isRestricted': _isRestricted,
      'isPublished': _isPublished,
      'createdBy': AuthService().currentUser?.uid,
      'createdAt': DateTime.now().toIso8601String(),
    };

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.isEditMode
            ? 'Course updated successfully'
            : 'Course created successfully'),
        backgroundColor: AppColors.success,
      ),
    );

    Navigator.of(context).pop(courseData);
  }
}


