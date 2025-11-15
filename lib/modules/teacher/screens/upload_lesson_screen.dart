import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/services/auth_service.dart';

class UploadLessonScreen extends StatefulWidget {
  final String? courseId; // Optional: if uploading to specific course
  final Map<String, dynamic>? lessonData; // For editing existing lesson

  const UploadLessonScreen({
    super.key,
    this.courseId,
    this.lessonData,
  });

  @override
  State<UploadLessonScreen> createState() => _UploadLessonScreenState();
}

class _UploadLessonScreenState extends State<UploadLessonScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _durationController = TextEditingController();
  final _chapterNumberController = TextEditingController();

  String? _selectedCourse;
  String? _selectedChapter;
  String? _selectedTopic;

  String? _videoFilePath;
  String? _pdfFilePath;
  String? _summaryFilePath;
  String? _summaryText;

  bool _hasVideo = false;
  bool _hasPDF = false;
  bool _hasSummary = false;
  bool _isUploading = false;

  final List<String> _topics = [
    'Algebra',
    'Geometry',
    'Calculus',
    'Trigonometry',
    'Statistics',
    'Other'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.lessonData != null) {
      _loadLessonData();
    }
  }

  void _loadLessonData() {
    final data = widget.lessonData!;
    _titleController.text = data['title'] ?? '';
    _descriptionController.text = data['description'] ?? '';
    _durationController.text = data['duration']?.toString() ?? '';
    _chapterNumberController.text = data['chapterNumber']?.toString() ?? '';
    _selectedChapter = data['chapter'];
    _selectedTopic = data['topic'];
    _hasVideo = data['hasVideo'] ?? false;
    _hasPDF = data['hasPDF'] ?? false;
    _hasSummary = data['hasSummary'] ?? false;
    _videoFilePath = data['videoUrl'];
    _pdfFilePath = data['pdfUrl'];
    _summaryText = data['summary'];
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    _chapterNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            Text(widget.lessonData == null ? 'Upload Lesson' : 'Edit Lesson'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info Banner
              PremiumCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Your uploads will be reviewed by Publish Admin before publishing.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Lesson Information
              Text(
                'Lesson Information',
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
                      value: _selectedCourse,
                      decoration: const InputDecoration(
                        labelText: 'Select Course *',
                        prefixIcon: Icon(Icons.book),
                      ),
                      items: List.generate(5, (i) => 'Course ${i + 1}')
                          .map((course) {
                        return DropdownMenuItem(
                          value: course,
                          child: Text(course),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedCourse = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select a course';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Lesson Title *',
                        hintText: 'Enter lesson title',
                        prefixIcon: Icon(Icons.title),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter lesson title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description *',
                        hintText: 'Enter lesson description',
                        prefixIcon: Icon(Icons.description),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter lesson description';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _durationController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Duration (minutes)',
                        hintText: 'Enter lesson duration',
                        prefixIcon: Icon(Icons.access_time),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Chapter & Topic Tagging
              Text(
                'Chapter & Topic Tagging',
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
                      controller: _chapterNumberController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Chapter Number *',
                        hintText: 'Enter chapter number',
                        prefixIcon: Icon(Icons.numbers),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter chapter number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedChapter,
                      decoration: const InputDecoration(
                        labelText: 'Chapter Name',
                        prefixIcon: Icon(Icons.book),
                      ),
                      items: List.generate(20, (i) => 'Chapter ${i + 1}')
                          .map((chapter) {
                        return DropdownMenuItem(
                          value: chapter,
                          child: Text(chapter),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedChapter = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedTopic,
                      decoration: const InputDecoration(
                        labelText: 'Topic *',
                        prefixIcon: Icon(Icons.label),
                      ),
                      items: _topics.map((topic) {
                        return DropdownMenuItem(
                          value: topic,
                          child: Text(topic),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedTopic = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select topic';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Content Upload
              Text(
                'Content Upload',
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
                    // Video Upload
                    SwitchListTile(
                      title: Text(
                        'Upload Video',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      value: _hasVideo,
                      onChanged: (value) {
                        setState(() {
                          _hasVideo = value;
                          if (!value) _videoFilePath = null;
                        });
                      },
                      activeColor: AppColors.primary,
                    ),
                    if (_hasVideo) ...[
                      const SizedBox(height: 12),
                      _buildFileUploadButton(
                        'Upload Video File',
                        Icons.video_library,
                        _videoFilePath,
                        () async {
                          final result = await FilePicker.platform.pickFiles(
                            type: FileType.video,
                          );
                          if (result != null &&
                              result.files.single.path != null) {
                            setState(() {
                              _videoFilePath = result.files.single.path;
                            });
                          }
                        },
                      ),
                    ],
                    const Divider(height: 24),
                    // PDF Upload
                    SwitchListTile(
                      title: Text(
                        'Upload PDF',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      value: _hasPDF,
                      onChanged: (value) {
                        setState(() {
                          _hasPDF = value;
                          if (!value) _pdfFilePath = null;
                        });
                      },
                      activeColor: AppColors.primary,
                    ),
                    if (_hasPDF) ...[
                      const SizedBox(height: 12),
                      _buildFileUploadButton(
                        'Upload PDF File',
                        Icons.picture_as_pdf,
                        _pdfFilePath,
                        () async {
                          final result = await FilePicker.platform.pickFiles(
                            type: FileType.custom,
                            allowedExtensions: ['pdf'],
                          );
                          if (result != null &&
                              result.files.single.path != null) {
                            setState(() {
                              _pdfFilePath = result.files.single.path;
                            });
                          }
                        },
                      ),
                    ],
                    const Divider(height: 24),
                    // Summary Upload
                    SwitchListTile(
                      title: Text(
                        'Upload Summary',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      value: _hasSummary,
                      onChanged: (value) {
                        setState(() {
                          _hasSummary = value;
                          if (!value) {
                            _summaryFilePath = null;
                            _summaryText = null;
                          }
                        });
                      },
                      activeColor: AppColors.primary,
                    ),
                    if (_hasSummary) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildFileUploadButton(
                              'Upload Summary File',
                              Icons.upload_file,
                              _summaryFilePath,
                              () async {
                                final result =
                                    await FilePicker.platform.pickFiles(
                                  type: FileType.custom,
                                  allowedExtensions: ['txt', 'pdf', 'doc'],
                                );
                                if (result != null &&
                                    result.files.single.path != null) {
                                  setState(() {
                                    _summaryFilePath = result.files.single.path;
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                _showSummaryTextDialog();
                              },
                              icon: const Icon(Icons.text_fields),
                              label: Text('Or Type Text',
                                  style: GoogleFonts.poppins()),
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Important Note
              PremiumCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.warning_amber, color: Colors.orange),
                        const SizedBox(width: 8),
                        Text(
                          'Important',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '• Your lesson will be submitted for review\n'
                      '• Publish Admin will review and approve/reject\n'
                      '• You will be notified once the status changes\n'
                      '• You cannot publish directly',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Submit Button
              GradientButton(
                text: _isUploading
                    ? 'Uploading...'
                    : (widget.lessonData == null
                        ? 'Submit for Review'
                        : 'Update Lesson'),
                onPressed: _isUploading
                    ? null
                    : () {
                        if (_formKey.currentState!.validate()) {
                          if (!_hasVideo && !_hasPDF) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content:
                                    Text('Please upload either a video or PDF'),
                                backgroundColor: AppColors.error,
                              ),
                            );
                            return;
                          }
                          _uploadLesson();
                        }
                      },
                width: double.infinity,
                isLoading: _isUploading,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFileUploadButton(
    String label,
    IconData icon,
    String? filePath,
    VoidCallback onPressed,
  ) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(
        filePath != null ? 'File Selected' : label,
        style: GoogleFonts.poppins(),
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12),
        side: BorderSide(
          color: filePath != null ? Colors.green : AppColors.primary,
        ),
      ),
    );
  }

  void _showSummaryTextDialog() {
    final summaryController = TextEditingController(text: _summaryText);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Enter Summary Text',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: TextField(
          controller: summaryController,
          maxLines: 10,
          decoration: InputDecoration(
            hintText: 'Type your lesson summary here...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          GradientButton(
            text: 'Save',
            onPressed: () {
              setState(() {
                _summaryText = summaryController.text;
              });
              Navigator.of(context).pop();
            },
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          ),
        ],
      ),
    );
  }

  void _uploadLesson() async {
    setState(() {
      _isUploading = true;
    });

    // TODO: Upload files to Firebase Storage
    // TODO: Save lesson data to Firestore with status: 'pending'

    // Simulate upload delay
    await Future.delayed(const Duration(seconds: 2));

    final lessonData = {
      'courseId': widget.courseId ?? _selectedCourse,
      'title': _titleController.text,
      'description': _descriptionController.text,
      'duration': int.tryParse(_durationController.text) ?? 0,
      'chapterNumber': int.tryParse(_chapterNumberController.text) ?? 0,
      'chapter': _selectedChapter,
      'topic': _selectedTopic,
      'videoUrl': _videoFilePath,
      'pdfUrl': _pdfFilePath,
      'summaryUrl': _summaryFilePath,
      'summaryText': _summaryText,
      'hasVideo': _hasVideo,
      'hasPDF': _hasPDF,
      'hasSummary': _hasSummary,
      'status': 'pending', // Always pending - needs Admin approval
      'teacherId': AuthService().currentUser?.uid,
      'teacherName': AuthService().currentUser?.displayName ?? 'Teacher',
      'submittedAt': DateTime.now().toIso8601String(),
    };

    setState(() {
      _isUploading = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.lessonData == null
              ? 'Lesson submitted for review successfully!'
              : 'Lesson updated successfully!'),
          backgroundColor: AppColors.success,
          action: SnackBarAction(
            label: 'View Status',
            textColor: Colors.white,
            onPressed: () {
              Navigator.of(context).pushNamed('/teacher/upload-status');
            },
          ),
        ),
      );

      Navigator.of(context).pop(lessonData);
    }
  }
}
