import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/theme/colors.dart';
import '../../../core/constants/route_constants.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../core/widgets/gradient_button.dart';

class AddLessonScreen extends StatefulWidget {
  final String courseId;
  final String courseTitle;
  final Map<String, dynamic>? lessonData; // For editing

  const AddLessonScreen({
    super.key,
    required this.courseId,
    required this.courseTitle,
    this.lessonData,
  });

  @override
  State<AddLessonScreen> createState() => _AddLessonScreenState();
}

class _AddLessonScreenState extends State<AddLessonScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _durationController = TextEditingController();
  final _chapterNumberController = TextEditingController();

  String? _selectedChapter;
  String? _selectedTopic;
  String? _videoUrl;
  String? _summaryText;
  bool _hasSummary = false;
  bool _hasQuiz = false;
  bool _isRestricted = true; // Content protection enabled by default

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
    _videoUrl = data['videoUrl'];
    _summaryText = data['summary'];
    _hasSummary = data['hasSummary'] ?? false;
    _hasQuiz = data['hasQuiz'] ?? false;
    _isRestricted = data['isRestricted'] ?? true;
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
        title: Text(widget.lessonData == null ? 'Add Lesson' : 'Edit Lesson'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                        labelText: 'Duration (minutes) *',
                        hintText: 'Enter lesson duration',
                        prefixIcon: Icon(Icons.access_time),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter duration';
                        }
                        return null;
                      },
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

              // Video Content
              Text(
                'Video Content',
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
                      initialValue: _videoUrl,
                      decoration: const InputDecoration(
                        labelText: 'Video URL *',
                        hintText: 'Enter video URL or upload file',
                        prefixIcon: Icon(Icons.video_library),
                      ),
                      onChanged: (value) {
                        _videoUrl = value;
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter video URL or upload file';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        // TODO: Upload video file
                        final result = await FilePicker.platform.pickFiles(
                          type: FileType.video,
                        );
                        if (result != null &&
                            result.files.single.path != null) {
                          setState(() {
                            _videoUrl = result.files.single.path;
                          });
                        }
                      },
                      icon: const Icon(Icons.upload_file),
                      label: Text('Upload Video File',
                          style: GoogleFonts.poppins()),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Summary & Quiz
              Text(
                'Additional Content',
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
                        'Add Summary',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      value: _hasSummary,
                      onChanged: (value) {
                        setState(() {
                          _hasSummary = value;
                        });
                      },
                      activeColor: AppColors.primary,
                    ),
                    if (_hasSummary) ...[
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: TextFormField(
                          initialValue: _summaryText,
                          maxLines: 5,
                          decoration: const InputDecoration(
                            labelText: 'Lesson Summary',
                            hintText: 'Enter lesson summary',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (value) {
                            _summaryText = value;
                          },
                        ),
                      ),
                    ],
                    const Divider(height: 1),
                    SwitchListTile(
                      title: Text(
                        'Add Quiz',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Text(
                        'Create quiz for this lesson',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      value: _hasQuiz,
                      onChanged: (value) {
                        setState(() {
                          _hasQuiz = value;
                        });
                      },
                      activeColor: AppColors.primary,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Content Protection
              PremiumCard(
                padding: EdgeInsets.zero,
                child: SwitchListTile(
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
              ),

              const SizedBox(height: 32),

              // Save Button
              GradientButton(
                text:
                    widget.lessonData == null ? 'Add Lesson' : 'Update Lesson',
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _saveLesson();
                  }
                },
                width: double.infinity,
              ),
              if (_hasQuiz) ...[
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      RouteConstants.createQuiz,
                      arguments: {
                        'lessonId':
                            'lesson_${DateTime.now().millisecondsSinceEpoch}',
                        'lessonTitle': _titleController.text,
                        'courseId': widget.courseId,
                      },
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: Text(
                    'Create Quiz',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _saveLesson() {
    // TODO: Save to Firestore
    final lessonData = {
      'courseId': widget.courseId,
      'title': _titleController.text,
      'description': _descriptionController.text,
      'duration': int.tryParse(_durationController.text) ?? 0,
      'chapterNumber': int.tryParse(_chapterNumberController.text) ?? 0,
      'chapter': _selectedChapter,
      'topic': _selectedTopic,
      'videoUrl': _videoUrl,
      'summary': _summaryText,
      'hasSummary': _hasSummary,
      'hasQuiz': _hasQuiz,
      'isRestricted': _isRestricted,
      'createdAt': DateTime.now().toIso8601String(),
    };

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.lessonData == null
            ? 'Lesson added successfully'
            : 'Lesson updated successfully'),
        backgroundColor: AppColors.success,
      ),
    );

    Navigator.of(context).pop(lessonData);
  }
}
