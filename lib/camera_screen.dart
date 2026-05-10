import 'package:camera_app/results_screen.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'main.dart'; // To get the cameras list
import 'image_processor.dart';
import 'video_player_screen.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  _CameraScreenState createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;

  bool _isPhotoMode = true; // True for Photo, False for Video
  bool _isRecording = false;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    // Dispose the old controller if it exists
    if (_controller != null) {
      await _controller!.dispose();
    }

    // Create a new controller with settings based on the current mode
    final camera = cameras.first;
    _controller = CameraController(
      camera,
      _isPhotoMode ? ResolutionPreset.high : ResolutionPreset.medium,
      enableAudio: !_isPhotoMode, // Enable audio only for video mode
    );

    // Initialize the controller and update the state
    _initializeControllerFuture = _controller!.initialize();
    if (mounted) {
      setState(() {});
    }
  }

  void _onModeChanged(bool isPhoto) {
    if (_isPhotoMode == isPhoto)
      return; // Do nothing if mode is already selected
    if (_isRecording) {
      // If recording, stop before switching
      _stopVideoRecording();
    }
    setState(() {
      _isPhotoMode = isPhoto;
    });
    _initializeCamera();
  }

  Future<void> _takePicture() async {
    if (_isProcessing || !_controller!.value.isInitialized) return;
    setState(() {
      _isProcessing = true;
    });

    try {
      final imageFile = await _controller!.takePicture();
      final processedPath = await ImageProcessor.processImageToGreyscale(
        imageFile.path,
      );

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(imagePath: processedPath),
        ),
      );
    } catch (e) {
      print("Error taking picture: $e");
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  Future<void> _startVideoRecording() async {
    if (_isRecording || !_controller!.value.isInitialized) return;

    try {
      await _controller!.startVideoRecording();
      setState(() {
        _isRecording = true;
      });
    } catch (e) {
      print("Error starting video recording: $e");
    }
  }

  Future<void> _stopVideoRecording() async {
    if (!_isRecording) return;

    try {
      final videoFile = await _controller!.stopVideoRecording();
      setState(() {
        _isRecording = false;
      });

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VideoPlayerScreen(videoPath: videoFile.path),
        ),
      );
    } catch (e) {
      print("Error stopping video recording: $e");
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Stack(
              children: [
                Center(child: CameraPreview(_controller!)),
                _buildControls(),
              ],
            );
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }

  Widget _buildControls() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        color: Colors.black.withOpacity(0.5),
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildModeSwitcher(),
            const SizedBox(height: 20),
            _buildActionButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildModeSwitcher() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () => _onModeChanged(true),
          child: Text(
            'PHOTO',
            style: TextStyle(
              color: _isPhotoMode ? Colors.yellow : Colors.white,
              fontWeight: _isPhotoMode ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        const SizedBox(width: 30),
        GestureDetector(
          onTap: () => _onModeChanged(false),
          child: Text(
            'VIDEO',
            style: TextStyle(
              color: !_isPhotoMode ? Colors.yellow : Colors.white,
              fontWeight: !_isPhotoMode ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton() {
    final action = _isPhotoMode
        ? _takePicture
        : (_isRecording ? _stopVideoRecording : _startVideoRecording);
    final icon = _isPhotoMode
        ? Icons.camera_alt
        : (_isRecording ? Icons.stop : Icons.videocam);
    final color = _isRecording ? Colors.red : Colors.white;

    return GestureDetector(
      onTap: action,
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 4),
        ),
        child: Center(
          child: _isProcessing
              ? const CircularProgressIndicator(color: Colors.white)
              : Icon(icon, color: color, size: 35),
        ),
      ),
    );
  }
}
