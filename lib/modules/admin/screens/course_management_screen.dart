import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/colors.dart';
import '../../../core/constants/route_constants.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../models/course_model.dart';
import '../../student/screens/course_detail_screen.dart';

class CourseManagementScreen extends StatefulWidget {
  const CourseManagementScreen({super.key});

  @override
  State<CourseManagementScreen> createState() => _CourseManagementScreenState();
}

class _CourseManagementScreenState extends State<CourseManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _filterStatus = 'all'; // all, published, unpublished, pending

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Course Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.of(context)
                  .pushNamed(RouteConstants.createCourse)
                  .then((result) {
                if (result != null) {
                  // Refresh course list
                  setState(() {});
                }
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and Filter
          PremiumCard(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search courses...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              setState(() {
                                _searchController.clear();
                              });
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: AppColors.background,
                  ),
                  onChanged: (value) {
                    setState(() {});
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _filterStatus,
                        decoration: InputDecoration(
                          labelText: 'Status',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: AppColors.background,
                        ),
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('All')),
                          DropdownMenuItem(
                            value: 'published',
                            child: Text('Published'),
                          ),
                          DropdownMenuItem(
                            value: 'unpublished',
                            child: Text('Unpublished'),
                          ),
                          DropdownMenuItem(
                            value: 'pending',
                            child: Text('Pending Approval'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _filterStatus = value;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Course List
          Expanded(
            child: _buildCourseList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCourseList() {
    final demoCourses = _getDemoCourses();

    if (demoCourses.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.menu_book_outlined,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No courses found',
              style: GoogleFonts.poppins(
                fontSize: 18,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: demoCourses.length,
      itemBuilder: (context, index) {
        final course = demoCourses[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: PremiumCard(
            padding: const EdgeInsets.all(16),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => CourseDetailScreen(course: course),
                ),
              );
            },
            child: Row(
              children: [
                // Course Image
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: AppColors.lightGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: course.imageUrl != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            course.imageUrl!,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Center(
                          child: Icon(
                            Icons.school,
                            size: 32,
                            color: AppColors.primary.withOpacity(0.5),
                          ),
                        ),
                ),
                const SizedBox(width: 16),
                // Course Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course.title,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        course.teacherName,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: course.isPublished
                                  ? Colors.green.withOpacity(0.1)
                                  : Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              course.isPublished ? 'Published' : 'Draft',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: course.isPublished
                                    ? Colors.green
                                    : Colors.orange,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '\$${course.price.toStringAsFixed(2)}',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Actions
                PopupMenuButton(
                  icon: const Icon(Icons.more_vert),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      child: Row(
                        children: [
                          const Icon(Icons.edit, size: 20),
                          const SizedBox(width: 8),
                          Text('Edit', style: GoogleFonts.poppins()),
                        ],
                      ),
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          RouteConstants.editCourse,
                          arguments: {
                            'id': course.id,
                            'title': course.title,
                            'description': course.description,
                            'price': course.price,
                            'discountPrice': course.discountPrice,
                            'medium': course.metadata?['medium'],
                            'class': course.metadata?['class'],
                            'board': course.metadata?['board'],
                            'category': course.metadata?['category'],
                            'isPublished': course.isPublished,
                            'isRestricted':
                                course.metadata?['isRestricted'] ?? true,
                          },
                        );
                      },
                    ),
                    PopupMenuItem(
                      child: Row(
                        children: [
                          const Icon(Icons.menu_book, size: 20),
                          const SizedBox(width: 8),
                          Text('Manage Lessons', style: GoogleFonts.poppins()),
                        ],
                      ),
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          RouteConstants.lessonManagement,
                          arguments: {
                            'courseId': course.id,
                            'courseTitle': course.title,
                          },
                        );
                      },
                    ),
                    PopupMenuItem(
                      child: Row(
                        children: [
                          Icon(
                            course.isPublished
                                ? Icons.visibility_off
                                : Icons.visibility,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            course.isPublished ? 'Unpublish' : 'Publish',
                            style: GoogleFonts.poppins(),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      child: Row(
                        children: [
                          const Icon(Icons.delete,
                              size: 20, color: AppColors.error),
                          const SizedBox(width: 8),
                          Text(
                            'Delete',
                            style: GoogleFonts.poppins(color: AppColors.error),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<CourseModel> _getDemoCourses() {
    final allCourses = List.generate(10, (index) {
      return CourseModel(
        id: 'course_$index',
        title: 'Course ${index + 1}',
        description: 'Course description ${index + 1}',
        teacherId: 'teacher_${index % 3}',
        teacherName: 'Teacher ${index % 3 + 1}',
        price: 20.0 + (index * 5),
        duration: 120 + (index * 30),
        totalLessons: 10 + (index % 5),
        lessons: List.generate(10 + (index % 5), (i) => 'lesson_$i'),
        isPublished: index % 3 == 0,
        createdAt: DateTime.now().subtract(Duration(days: index)),
      );
    });

    // Filter by status
    var filtered = allCourses;
    if (_filterStatus == 'published') {
      filtered = allCourses.where((c) => c.isPublished).toList();
    } else if (_filterStatus == 'unpublished') {
      filtered = allCourses.where((c) => !c.isPublished).toList();
    }

    // Filter by search
    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      filtered = filtered.where((course) {
        return course.title.toLowerCase().contains(query) ||
            course.teacherName.toLowerCase().contains(query);
      }).toList();
    }

    return filtered;
  }
}
