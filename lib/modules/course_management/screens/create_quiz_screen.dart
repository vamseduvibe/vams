import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../core/widgets/gradient_button.dart';

class CreateQuizScreen extends StatefulWidget {
  final String lessonId;
  final String lessonTitle;
  final String courseId;

  const CreateQuizScreen({
    super.key,
    required this.lessonId,
    required this.lessonTitle,
    required this.courseId,
  });

  @override
  State<CreateQuizScreen> createState() => _CreateQuizScreenState();
}

class _CreateQuizScreenState extends State<CreateQuizScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _timeLimitController = TextEditingController();

  List<QuestionModel> _questions = [];
  int _passingScore = 60;
  bool _allowRetake = true;

  @override
  void initState() {
    super.initState();
    _titleController.text = 'Quiz for ${widget.lessonTitle}';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _timeLimitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Quiz'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Quiz Information
              Text(
                'Quiz Information',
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
                        labelText: 'Quiz Title *',
                        prefixIcon: Icon(Icons.title),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter quiz title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        prefixIcon: Icon(Icons.description),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _timeLimitController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Time Limit (minutes)',
                              prefixIcon: Icon(Icons.access_time),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            initialValue: _passingScore.toString(),
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Passing Score (%)',
                              prefixIcon: Icon(Icons.star),
                            ),
                            onChanged: (value) {
                              setState(() {
                                _passingScore = int.tryParse(value) ?? 60;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: Text(
                        'Allow Retake',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      value: _allowRetake,
                      onChanged: (value) {
                        setState(() {
                          _allowRetake = value;
                        });
                      },
                      activeColor: AppColors.primary,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Questions Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Questions (${_questions.length})',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      _addQuestion();
                    },
                    icon: const Icon(Icons.add),
                    label: Text('Add Question', style: GoogleFonts.poppins()),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (_questions.isEmpty)
                PremiumCard(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.quiz_outlined,
                          size: 64,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No questions yet',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add your first question to get started',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...List.generate(_questions.length, (index) {
                  return _buildQuestionCard(index);
                }),

              const SizedBox(height: 32),

              // Save Button
              GradientButton(
                text: 'Create Quiz',
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    if (_questions.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please add at least one question'),
                          backgroundColor: AppColors.error,
                        ),
                      );
                      return;
                    }
                    _saveQuiz();
                  }
                },
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionCard(int index) {
    final question = _questions[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: PremiumCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Q${index + 1}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: question.question,
                    decoration: const InputDecoration(
                      hintText: 'Enter question',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (value) {
                      question.question = value;
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    setState(() {
                      _questions.removeAt(index);
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Options:',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            ...List.generate(question.options.length, (optIndex) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Radio<int>(
                      value: optIndex,
                      groupValue: question.correctAnswer,
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            question.correctAnswer = value;
                          });
                        }
                      },
                    ),
                    Expanded(
                      child: TextFormField(
                        initialValue: question.options[optIndex],
                        decoration: InputDecoration(
                          hintText: 'Option ${optIndex + 1}',
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                        onChanged: (value) {
                          question.options[optIndex] = value;
                        },
                      ),
                    ),
                  ],
                ),
              );
            }),
            TextButton(
              onPressed: () {
                setState(() {
                  question.options.add('');
                });
              },
              child: Text(
                'Add Option',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addQuestion() {
    setState(() {
      _questions.add(QuestionModel(
        question: '',
        options: ['', '', '', ''],
        correctAnswer: 0,
      ));
    });
  }

  void _saveQuiz() {
    // TODO: Save to Firestore
    final quizData = {
      'lessonId': widget.lessonId,
      'courseId': widget.courseId,
      'title': _titleController.text,
      'description': _descriptionController.text,
      'timeLimit': int.tryParse(_timeLimitController.text) ?? 0,
      'passingScore': _passingScore,
      'allowRetake': _allowRetake,
      'questions': _questions
          .map((q) => {
                'question': q.question,
                'options': q.options,
                'correctAnswer': q.correctAnswer,
              })
          .toList(),
      'createdAt': DateTime.now().toIso8601String(),
    };

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Quiz created successfully'),
        backgroundColor: AppColors.success,
      ),
    );

    Navigator.of(context).pop(quizData);
  }
}

class QuestionModel {
  String question;
  List<String> options;
  int correctAnswer;

  QuestionModel({
    required this.question,
    required this.options,
    required this.correctAnswer,
  });
}
