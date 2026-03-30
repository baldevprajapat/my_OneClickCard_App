import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';
import 'package:visiting_card/SnackbarPro/app_snackbar.dart';
import 'package:visiting_card/services/api_service.dart';

// --- वीडियो डेटा मॉडल ---
class VideoItem {
  final String id;
  final String cardId;
  String title;
  final DateTime date;
  final File? videoFile; // 🔴 CHANGE: Made nullable (Local)
  final String? videoUrl; // 🔴 CHANGE: Added for API URL
  String? thumbnailPath;

  VideoItem({
    required this.id,
    required this.cardId,
    required this.title,
    required this.date,
    this.videoFile,
    this.videoUrl,
    this.thumbnailPath,
  });

  // 🔴 CHANGE: Factory to parse API JSON
  factory VideoItem.fromJson(Map<String, dynamic> json, String currentCardId) {
    return VideoItem(
      id: json['id'].toString(),
      cardId: currentCardId,
      title: json['title'] ?? 'Untitled Video',
      date: DateTime.parse(json['created_at']),
      videoUrl: json['video_path'], // API returns full URL
      videoFile: null,
    );
  }
}

// --- मुख्य विजेट ---
class VideoUploadsSection extends StatefulWidget {
  final String? selectedCardId;
  final List<dynamic>? apiVideos; // 🔴 CHANGE: Accept API data from parent
  final VoidCallback onRefresh;

  const VideoUploadsSection({
    super.key,
    required this.selectedCardId,
    this.apiVideos, // 🔴 CHANGE
    required this.onRefresh, // 😎 CHANGE
  });

  @override
  State<VideoUploadsSection> createState() => _VideoUploadsSectionState();
}

class _VideoUploadsSectionState extends State<VideoUploadsSection> {
  final ImagePicker _picker = ImagePicker();
  final List<VideoItem> _videos = []; // Mix of Local and API
  List<VideoItem> _filteredVideos = [];
  int _newVideoCounter = 1;
  bool _isLoadingThumbnails = false;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _loadApiVideos(); // 🔴 CHANGE: Load data on init
  }

  @override
  void didUpdateWidget(covariant VideoUploadsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 🔴 CHANGE: Reload if card changes or API data changes
    if (oldWidget.selectedCardId != widget.selectedCardId ||
        oldWidget.apiVideos != widget.apiVideos) {
      _loadApiVideos();
    }
  }

  // 🔴 CHANGE: Process API Data
  void _loadApiVideos() async {
    if (widget.selectedCardId == null) {
      setState(() {
        _videos.clear();
        _filteredVideos.clear();
      });
      return;
    }

    // Keep local uploads? For now, we reset to keep it synced with API
    // If you want to keep local uploads while switching cards, logic needs to be complex.
    // Here we assume a fresh load per card.
    _videos.clear();

    if (widget.apiVideos != null) {
      for (var json in widget.apiVideos!) {
        _videos.add(VideoItem.fromJson(json, widget.selectedCardId!));
      }
    }

    _filterVideos();

    // Generate thumbnails for API videos (Async)
    _generateThumbnailsForList();
  }

  Future<void> _generateThumbnailsForList() async {
    for (var video in _videos) {
      if (video.thumbnailPath == null) {
        String? path;
        if (video.videoFile != null) {
          path = await _generateThumbnail(video.videoFile!.path);
        } else if (video.videoUrl != null) {
          // 🔴 CHANGE: Generate thumbnail from URL
          path = await _generateThumbnail(video.videoUrl!);
        }

        if (path != null && mounted) {
          setState(() {
            video.thumbnailPath = path;
          });
        }
      }
    }
  }

  Future<String?> _generateThumbnail(String videoPath) async {
    try {
      final tempDir = await getTemporaryDirectory();
      return await VideoThumbnail.thumbnailFile(
        video: videoPath,
        thumbnailPath: tempDir.path,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 200, // Optimize size
        quality: 75,
      );
    } catch (e) {
      debugPrint("Error generating thumbnail: $e");
      return null;
    }
  }

  Future<void> _addVideo() async {
    if (widget.selectedCardId == null) {
      AppSnackBar.show(
          context,
          message: 'Please select a card first',
        type: ContentType.warning,
      );
      return;
    }

    final XFile? pickedFile =
        await _picker.pickVideo(source: ImageSource.gallery);
    if (pickedFile != null) {
      final videoFile = File(pickedFile.path);
      // Generate thumbnail immediately for local file
      final thumbnailPath = await _generateThumbnail(videoFile.path);

      final newVideo = VideoItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        cardId: widget.selectedCardId!,
        title: 'New Video $_newVideoCounter'.tr(),
        date: DateTime.now(),
        videoFile: videoFile,
        thumbnailPath: thumbnailPath,
      );
      setState(() => _isUploading = true); // Show loader

      File file = File(pickedFile.path);

      // Call API
      final response =
          await ApiService.uploadMedia(file, widget.selectedCardId!, 'video');

      setState(() => _isUploading = false); // disable loader

      setState(() {
        _videos.insert(0, newVideo);
        _newVideoCounter++;
        _filterVideos();
      });
      if (response['status'] == true) {
        AppSnackBar.show(
          context,
          message: 'Video uploaded successfully!',
          type: ContentType.success,
        );

        // Refresh Parent Data
        widget.onRefresh();
      } else {
        AppSnackBar.show(
          context,
          message: response['message'] ?? 'Upload failed',
          type: ContentType.failure,
        );
      }
    }
  }

  void _filterVideos() {
    setState(() {
      _filteredVideos = _videos.where((video) {
        return widget.selectedCardId == null
            ? true
            : video.cardId == widget.selectedCardId;
      }).toList();
    });
  }

  void _deleteVideo(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Confirm Deletion'.tr(),
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFFFFC533))),
        content: Text('Are you sure you want to delete this video?'.tr()),
        actions: [
          TextButton(
            child: Text('Cancel'.tr()),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          TextButton(
            child:
                Text('Delete'.tr(), style: const TextStyle(color: Colors.red)),
            onPressed: () async {
              setState(() => _videos.removeWhere((item) => item.id == id));
              _filterVideos();
              Navigator.of(ctx).pop();
              //Call API to delete video
              final response = await ApiService.deleteItem(id, 'video');

              if (response['status'] == true) {
                setState(() => _videos.removeWhere((item) => item.id == id));
                _filterVideos();

                AppSnackBar.show(
                  context,
                  message: 'Video deleted!'.tr(),
                  type: ContentType.success,
                );
                // Notify parent to refresh list (optional, but good practice)
                widget.onRefresh();
              } else {
                AppSnackBar.show(
                  context,
                  message: response['message'] ?? 'Failed to delete',
                  type: ContentType.failure,
                );
              }
            },
          ),
        ],
      ),
    );
  }

  void _editVideo(String id) async {
    final item = _videos.firstWhere((video) => video.id == id);
    final TextEditingController titleController =
        TextEditingController(text: item.title);

    final String? newTitle = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Text('Edit Video Title'.tr(),
              style: const TextStyle(color: Color(0xFFFFC533))),
          content: TextField(
            controller: titleController,
            autofocus: true,
            decoration: InputDecoration(hintText: 'Enter new title'.tr()),
          ),
          actions: <Widget>[
            TextButton(
                child: Text('Cancel'.tr()),
                onPressed: () => Navigator.of(context).pop()),
            TextButton(
                child: Text('Save'.tr(),
                    style: const TextStyle(color: Color(0xFFFFC533))),
                onPressed: () =>
                    Navigator.of(context).pop(titleController.text)),
          ],
        );
      },
    );
    if (newTitle != null && newTitle.isNotEmpty && newTitle != item.title) {

      //Call API
      final response = await ApiService.editMediaTitle(id, 'video', newTitle);

      if (response['status'] == true) {
        setState(() {
          item.title = newTitle;
        });
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        AppSnackBar.show(
            context,
            message: response['message'] ?? 'Title updated!',
            type: ContentType.success,
        );
      } else {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        AppSnackBar.show(
            context,
            message: response['message'] ?? 'Failed to update',
            type: ContentType.failure,
        );
      }
    }
  }

  // --- UI ---
  @override
  Widget build(BuildContext context) {
    // Show upload loader overlay or replace body
    if (_isUploading) {
      return const Center(
          child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Color(0xFFFFD700)),
          SizedBox(height: 10),
          Text("Uploading Video (This may take time)...")
        ],
      ));
    }
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${'Videos'.tr()} (${_filteredVideos.length})',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            ElevatedButton.icon(
              onPressed: _addVideo,
              icon: const Icon(Icons.add, size: 20, color: Colors.black),
              label: Text('Add Video'.tr()),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD700),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _filteredVideos.isEmpty
              ? Center(
                  child: Text(
                    "No videos found. Add one!".tr(),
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
                  itemCount: _filteredVideos.length,
                  itemBuilder: (context, index) {
                    return _buildVideoCard(_filteredVideos[index]);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildVideoCard(VideoItem item) {
    String formattedDate =
        "${item.date.year}-${item.date.month.toString().padLeft(2, '0')}-${item.date.day.toString().padLeft(2, '0')}";

    return Card(
      color: Colors.white,
      elevation: 2.5,
      shadowColor: Colors.orangeAccent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFFFD700), width: 0.8),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          // 🔴 CHANGE: Handle both Local File and Network URL
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => VideoPlayerScreen(
                    videoFile: item.videoFile, videoUrl: item.videoUrl)),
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
                      // 🔴 CHANGE: Show generated thumbnail or placeholder
                      child: item.thumbnailPath != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(File(item.thumbnailPath!),
                                  fit: BoxFit.cover),
                            )
                          : const Center(
                              child: CircularProgressIndicator(
                                  color: Colors.white)),
                    ),
                    const Center(
                        child: Icon(Icons.play_circle_fill,
                            color: Colors.white70, size: 40)),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildActionButton(
                              Icons.edit, () => _editVideo(item.id)),
                          const SizedBox(width: 4),
                          _buildActionButton(
                              Icons.delete, () => _deleteVideo(item.id)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(item.title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text(formattedDate,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12)),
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
        decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.8), shape: BoxShape.circle),
        child: Icon(icon,
            size: 18,
            color: icon == Icons.delete ? Colors.red : Colors.black87),
      ),
    );
  }
}

// ✅ नया वीडियो प्लेयर स्क्रीन (Updated for URL support)
class VideoPlayerScreen extends StatefulWidget {
  final File? videoFile; // 🔴 CHANGE: Optional
  final String? videoUrl; // 🔴 CHANGE: New parameter

  const VideoPlayerScreen({super.key, this.videoFile, this.videoUrl});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _controller;
  bool _isMuted = false;
  double _currentVolume = 1.0;
  bool _showVolumeSlider = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    // 🔴 CHANGE: Initialize controller based on File or URL
    if (widget.videoFile != null) {
      _controller = VideoPlayerController.file(widget.videoFile!);
    } else if (widget.videoUrl != null) {
      _controller =
          VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl!));
    } else {
      return; // Error case
    }

    _controller.initialize().then((_) {
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        _controller.setVolume(_currentVolume);
        _controller.play();
      }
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
        _controller.setVolume(_currentVolume > 0 ? _currentVolume : 0.5);
      }
      _showVolumeSlider = !_isMuted;
    });
  }

  void _seekForward() {
    final newPosition =
        _controller.value.position + const Duration(seconds: 10);
    _controller.seekTo(newPosition);
  }

  void _seekBackward() {
    final newPosition =
        _controller.value.position - const Duration(seconds: 10);
    _controller.seekTo(newPosition);
  }

  void _onVolumeChanged(double volume) {
    setState(() {
      _currentVolume = volume;
      _controller.setVolume(_currentVolume);
      _isMuted = _currentVolume == 0;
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
        title: Text("Video Player".tr(),
            style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: _isInitialized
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
    // ... (Your existing controls code remains exactly the same, no changes needed in logic)
    // Just keeping it brief here to save space, but copy-paste your existing UI logic for controls.
    return Positioned.fill(
      child: Stack(
        children: <Widget>[
          GestureDetector(
            onTap: () {
              setState(() {
                _controller.value.isPlaying
                    ? _controller.pause()
                    : _controller.play();
              });
            },
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              color: Colors.black.withOpacity(0.5),
              padding:
                  const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  VideoProgressIndicator(
                    _controller,
                    allowScrubbing: true,
                    colors: const VideoProgressColors(
                        playedColor: Colors.amber, bufferedColor: Colors.grey),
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
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12),
                          );
                        },
                      ),
                      Row(
                        children: [
                          IconButton(
                              icon: const Icon(Icons.replay_10,
                                  color: Colors.white, size: 28),
                              onPressed: _seekBackward),
                          IconButton(
                            icon: Icon(
                                _controller.value.isPlaying
                                    ? Icons.pause
                                    : Icons.play_arrow,
                                color: Colors.white,
                                size: 36),
                            onPressed: () {
                              setState(() {
                                _controller.value.isPlaying
                                    ? _controller.pause()
                                    : _controller.play();
                              });
                            },
                          ),
                          IconButton(
                              icon: const Icon(Icons.forward_10,
                                  color: Colors.white, size: 28),
                              onPressed: _seekForward),
                          // Stack को Column से बदलें
                          Column(
                            mainAxisSize:
                                MainAxisSize.min, // कंटेंट को फिट करने के लिए
                            children: [
                              IconButton(
                                  icon: Icon(
                                      _isMuted
                                          ? Icons.volume_off
                                          : Icons.volume_up,
                                      color: Colors.white,
                                      size: 28),
                                  onPressed: () {
                                    setState(() {
                                      _showVolumeSlider = !_showVolumeSlider;
                                      if (!_showVolumeSlider && _isMuted) {
                                        // अगर स्लाइडर छिपा है और म्यूट है
                                        _toggleMute(); // तो अनम्यूट करें
                                      } else if (_showVolumeSlider &&
                                          !_isMuted &&
                                          _controller.value.volume == 0) {
                                        // यदि स्लाइडर दिखाया गया है, अनम्यूट है, लेकिन वॉल्यूम 0 है, तो म्यूट टॉगल करें
                                        _toggleMute();
                                      } else if (!_showVolumeSlider &&
                                          !_isMuted) {
                                        _toggleMute();
                                      }
                                    });
                                  }),
                              if (_showVolumeSlider && !_isMuted)
                                SizedBox(
                                  height: 100, // स्लाइडर की ऊंचाई
                                  width:
                                      30, // स्लाइडर की चौड़ाई (पतला बनाने के लिए)
                                  child: RotatedBox(
                                    // स्लाइडर को वर्टिकल करने के लिए
                                    quarterTurns: 3, // 270 डिग्री घुमाएं
                                    child: SliderTheme(
                                      data: SliderTheme.of(context).copyWith(
                                        thumbShape: const RoundSliderThumbShape(
                                            enabledThumbRadius:
                                                8.0), // थंब का आकार थोड़ा बढ़ाएं
                                        overlayShape:
                                            const RoundSliderOverlayShape(
                                                overlayRadius: 16.0),
                                        activeTrackColor:
                                            const Color(0xFFFFD700),
                                        inactiveTrackColor: Colors.grey,
                                        thumbColor: const Color(0xFFFFD700),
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
