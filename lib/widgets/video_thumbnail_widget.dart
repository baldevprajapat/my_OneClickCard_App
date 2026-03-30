import 'dart:typed_data'; // 🔶 Required for Uint8List
import 'package:flutter/material.dart';
import 'package:video_thumbnail/video_thumbnail.dart'; // 🔶 Package import

class VideoThumbnailItem extends StatelessWidget {
  final String videoPath;
  final bool isNetwork;

  const VideoThumbnailItem({
    super.key,
    required this.videoPath,
    required this.isNetwork
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: VideoThumbnail.thumbnailData(
        video: videoPath,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 128, // Small size for performance
        quality: 25,
      ),
      builder: (context, snapshot) {
        // 1. Loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            color: Colors.black12,
            child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }

        // 2. Success
        if (snapshot.hasData && snapshot.data != null) {
          return Stack(
            fit: StackFit.expand,
            children: [
              Image.memory(
                snapshot.data!,
                fit: BoxFit.cover,
              ),
              // Play Icon Overlay
              const Center(
                child: Icon(Icons.play_circle_fill, color: Colors.white70, size: 30),
              ),
            ],
          );
        }

        // 3. Error / Fallback
        return Container(
          color: Colors.black87,
          child: const Center(child: Icon(Icons.videocam_off, color: Colors.white, size: 30)),
        );
      },
    );
  }
}