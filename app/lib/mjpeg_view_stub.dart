import 'package:flutter/material.dart';

class MjpegView extends StatelessWidget {
  final String url;
  final double borderRadius;
  const MjpegView({super.key, required this.url, this.borderRadius = 20});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        color: Colors.black,
        child: Center(
          child: Icon(Icons.videocam_off, color: Colors.red, size: 48),
        ),
      ),
    );
  }
} 