import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart'; // ✅ new import

// --- वीडियो डेटा मॉडल ---
class VideoItem {
  final String id;
  String title;
  final DateTime date;
  final File videoFile;
  String? thumbnailPath;

  VideoItem({
    required this.id,
    required this.title,
    required this.date,
    required this.videoFile,
    this.thumbnailPath,
  });
}

// --- मुख्य विजेट ---
class VideoUploadsSection extends StatefulWidget {
  const VideoUploadsSection({super.key});

  @override
  State<VideoUploadsSection> createState() => _VideoUploadsSectionState();
}

class _VideoUploadsSectionState extends State<VideoUploadsSection> {
  final ImagePicker _picker = ImagePicker();
  final List<VideoItem> _videos = [];
  int _newVideoCounter = 1;

  // --- लॉजिक फंक्शन्स ---
  Future<String?> _generateThumbnail(String videoPath) async {
    final tempDir = await getTemporaryDirectory();
    return await VideoThumbnail.thumbnailFile(
      video: videoPath,
      thumbnailPath: tempDir.path,
      imageFormat: ImageFormat.JPEG,
      quality: 100,
    );
  }

  Future<void> _addVideo() async {
    final XFile? pickedFile = await _picker.pickVideo(source: ImageSource.gallery);
    if (pickedFile != null) {
      final videoFile = File(pickedFile.path);
      final thumbnailPath = await _generateThumbnail(videoFile.path);

      final newVideo = VideoItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: 'New Video. $_newVideoCounter'.tr(),
        date: DateTime.now(),
        videoFile: videoFile,
        thumbnailPath: thumbnailPath,
      );

      setState(() {
        _videos.insert(0, newVideo);
        _newVideoCounter++;
      });
    }
  }

  void _deleteVideo(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Confirm Deletion'.tr(),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFFFFC533),
            )),
        content: Text('Are you sure you want to delete this video?'.tr()),
        actions: [
          TextButton(
            child: Text('Cancel'.tr()),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          TextButton(
            child: Text('Delete'.tr(), style: TextStyle(color: Colors.red)),
            onPressed: () {
              setState(() => _videos.removeWhere((item) => item.id == id));
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    );
  }

  void _editVideo(String id) async {
    final item = _videos.firstWhere((video) => video.id == id);
    final TextEditingController titleController = TextEditingController(text: item.title);

    final String? newTitle = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          backgroundColor: Colors.white,
          elevation: 2,
          shadowColor: Colors.orangeAccent,
          title: Text('Edit Image Title'.tr(),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFFFFC533),
            ),),
          content: TextField(
            controller: titleController,
            autofocus: true,
            decoration: InputDecoration(hintText: 'Enter new title'.tr()),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel'.tr(),style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Save'.tr(),style: TextStyle(
                color: Color(0xFFFFC533),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              )),
              onPressed: () {
                Navigator.of(context).pop(titleController.text);
              },
            ),
          ],
        );
      },
    );

    if (newTitle != null && newTitle.isNotEmpty) {
      setState(() {
        final index = _videos.indexWhere((video) => video.id == id);
        _videos[index].title = newTitle;
      });
    }
  }

  // --- मुख्य UI ---
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${'Videos'.tr()} (${_videos.length})',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            ElevatedButton.icon(
              onPressed: _addVideo,
              icon: const Icon(Icons.add, size: 20),
              label: Text('Add Video'.tr()),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFFFD700),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _videos.isEmpty
              ? Center(
            child: Text(
              "Greeting Text".tr(),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          )
              : GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.8,
            ),
            itemCount: _videos.length,
            itemBuilder: (context, index) {
              return _buildVideoCard(_videos[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildVideoCard(VideoItem item) {
    String formattedDate = "${item.date.year}-${item.date.month.toString().padLeft(2, '0')}-${item.date.day.toString().padLeft(2, '0')}";

    return Card(
      color: Colors.white,
      elevation: 2.5,
      shadowColor:  Colors.orangeAccent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color:Color(0xFFFFD700), width: 0.8),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(context,
            MaterialPageRoute(builder: (_) => VideoPlayerScreen(videoFile: item.videoFile)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[900],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: item.thumbnailPath != null
                          ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(File(item.thumbnailPath!), fit: BoxFit.cover),
                      )
                          : const Center(child: Icon(Icons.videocam_outlined, size: 50, color: Colors.white60)),
                    ),
                    const Center(child: Icon(Icons.play_circle_fill, color: Colors.white70, size: 40)),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildActionButton(Icons.edit, () => _editVideo(item.id)),
                          const SizedBox(width: 4),
                          _buildActionButton(Icons.delete, () => _deleteVideo(item.id)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text(formattedDate, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, VoidCallback onPressed) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.8), shape: BoxShape.circle),
        child: Icon(icon, size: 18, color: icon == Icons.delete ? Colors.red : Colors.black87),
      ),
    );
  }
}

// ✅ नया वीडियो प्लेयर स्क्रीन
class VideoPlayerScreen extends StatefulWidget {
  final File videoFile;
  const VideoPlayerScreen({super.key, required this.videoFile});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _controller;
  bool _isMuted = false;
  double _currentVolume = 1.0; // वॉल्यूम के लिए स्टेट वेरिएबल
  bool _showVolumeSlider = false; // वॉल्यूम स्लाइडर को दिखाने/छिपाने के लिए स्टेट वेरिएबल

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(widget.videoFile)
      ..initialize().then((_) {
        setState(() {});
        _controller.setVolume(_currentVolume); // आरंभीकरण पर वॉल्यूम सेट करें
        _controller.play();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
      if (_isMuted) {
        _controller.setVolume(0);
      } else {
        _controller.setVolume(_currentVolume > 0 ? _currentVolume : 0.5); // अगर पिछला वॉल्यूम 0 था, तो डिफ़ॉल्ट पर सेट करें
      }
      _showVolumeSlider = !_isMuted; // अनम्यूट होने पर स्लाइडर दिखाएं
    });
  }

  void _seekForward() {
    final newPosition = _controller.value.position + const Duration(seconds: 10);
    _controller.seekTo(newPosition);
  }

  void _seekBackward() {
    final newPosition = _controller.value.position - const Duration(seconds: 10);
    _controller.seekTo(newPosition);
  }

  void _onVolumeChanged(double volume) {
    setState(() {
      _currentVolume = volume;
      _controller.setVolume(_currentVolume);
      _isMuted = _currentVolume == 0; // अगर वॉल्यूम 0 है तो म्यूट करें
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text("Video Player".tr()),
        backgroundColor: Colors.black,
      ),
      body: Center(
        child: _controller.value.isInitialized
            ? AspectRatio(
          aspectRatio: _controller.value.aspectRatio,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              VideoPlayer(_controller),
              _buildControlsOverlay(),
            ],
          ),
        )
            : const CircularProgressIndicator(color: Colors.amber),
      ),
    );
  }

  Widget _buildControlsOverlay() {
    return Positioned.fill(
      child: Stack(
        children: <Widget>[
          GestureDetector(
            onTap: () {
              setState(() {
                _controller.value.isPlaying ? _controller.pause() : _controller.play();
              });
            },
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              color: Colors.black.withOpacity(0.5),
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  VideoProgressIndicator(
                    _controller,
                    allowScrubbing: true,
                    colors: const VideoProgressColors(playedColor: Colors.amber, bufferedColor: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      ValueListenableBuilder(
                        valueListenable: _controller,
                        builder: (context, VideoPlayerValue value, child) {
                          return Text(
                            "${_formatDuration(value.position)} / ${_formatDuration(value.duration)}",
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          );
                        },
                      ),
                      Row(
                        children: [
                          IconButton(icon: const Icon(Icons.replay_10, color: Colors.white, size: 28), onPressed: _seekBackward),
                          IconButton(
                            icon: Icon(_controller.value.isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 36),
                            onPressed: () {
                              setState(() {
                                _controller.value.isPlaying ? _controller.pause() : _controller.play();
                              });
                            },
                          ),
                          IconButton(icon: const Icon(Icons.forward_10, color: Colors.white, size: 28), onPressed: _seekForward),
                          // Stack को Column से बदलें
                          Column(
                            mainAxisSize: MainAxisSize.min, // कंटेंट को फिट करने के लिए
                            children: [
                              IconButton(
                                icon: Icon(_isMuted ? Icons.volume_off : Icons.volume_up, color: Colors.white, size: 28),
                                onPressed: () {
                                  setState(() {
                                    _showVolumeSlider = !_showVolumeSlider;
                                    if (!_showVolumeSlider && _isMuted) { // अगर स्लाइडर छिपा है और म्यूट है
                                      _toggleMute(); // तो अनम्यूट करें
                                    } else if (_showVolumeSlider && !_isMuted && _controller.value.volume == 0) {
                                      // यदि स्लाइडर दिखाया गया है, अनम्यूट है, लेकिन वॉल्यूम 0 है, तो म्यूट टॉगल करें
                                      _toggleMute();
                                    } else if (!_showVolumeSlider && !_isMuted){
                                      _toggleMute();
                                    }
                                  });
                                }
                              ),
                              if (_showVolumeSlider && !_isMuted)
                                SizedBox(
                                  height: 100, // स्लाइडर की ऊंचाई
                                  width: 30,   // स्लाइडर की चौड़ाई (पतला बनाने के लिए)
                                  child: RotatedBox( // स्लाइडर को वर्टिकल करने के लिए
                                    quarterTurns: 3, // 270 डिग्री घुमाएं
                                    child: SliderTheme(
                                      data: SliderTheme.of(context).copyWith(
                                        thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8.0), // थंब का आकार थोड़ा बढ़ाएं
                                        overlayShape: RoundSliderOverlayShape(overlayRadius: 16.0),
                                        activeTrackColor: Color(0xFFFFD700),
                                        inactiveTrackColor: Colors.grey,
                                        thumbColor: Color(0xFFFFD700),
                                      ),
                                      child: Slider(
                                        value: _currentVolume,
                                        min: 0.0,
                                        max: 1.0,
                                        onChanged: _onVolumeChanged,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
