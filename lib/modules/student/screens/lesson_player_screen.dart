import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../../../core/theme/colors.dart';
import '../../../core/constants/route_constants.dart';
import '../../../core/services/screenshot_service.dart';

class LessonPlayerScreen extends StatefulWidget {
  final String lessonId;

  const LessonPlayerScreen({
    super.key,
    required this.lessonId,
  });

  @override
  State<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends State<LessonPlayerScreen> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
    // Prevent screenshots (content protection)
    _enableScreenshotBlock();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
      DeviceOrientation.portraitUp,
    ]);
  }

  Future<void> _enableScreenshotBlock() async {
    // Enable screenshot blocking for content protection
    await ScreenshotService.enableScreenshotBlock();
  }

  Future<void> _initializePlayer() async {
    // TODO: Load actual video URL from lesson model
    // For now, using a placeholder URL
    try {
      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(
            'https://sample-videos.com/video123/mp4/720/big_buck_bunny_720p_1mb.mp4'),
      );

      await _videoPlayerController!.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController!,
        autoPlay: true,
        looping: false,
        allowFullScreen: true,
        allowMuting: true,
        showControls: true,
        aspectRatio: _videoPlayerController!.value.aspectRatio,
        // Disable downloads - content protection
        allowPlaybackSpeedChanging:
            false, // Disable speed controls that might be used for downloading
        errorBuilder: (context, errorMessage) {
          return Center(
            child: Text(
              'Error loading video: $errorMessage',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          );
        },
      );

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading video: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    // Disable screenshot block when leaving lesson
    ScreenshotService.disableScreenshotBlock();

    _chewieController?.dispose();
    _videoPlayerController?.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Lesson ${widget.lessonId}',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.summarize, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pushNamed(RouteConstants.lessonSummary);
            },
          ),
          IconButton(
            icon: const Icon(Icons.quiz, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pushNamed(RouteConstants.quiz);
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Chewie(controller: _chewieController!),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        color: Colors.black,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pushNamed(RouteConstants.lessonSummary);
              },
              icon: const Icon(Icons.summarize),
              label: Text(
                'Summary',
                style: GoogleFonts.poppins(),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pushNamed(RouteConstants.quiz);
              },
              icon: const Icon(Icons.quiz),
              label: Text(
                'Take Quiz',
                style: GoogleFonts.poppins(),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
