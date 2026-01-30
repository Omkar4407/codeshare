import 'package:flutter/material.dart';

class CameraControls extends StatelessWidget {
  final bool flashOn;
  final VoidCallback onFlash;
  final VoidCallback onCapture;
  final VoidCallback onSwitch;
  final VoidCallback onGallery;

  const CameraControls({
    super.key,
    required this.flashOn,
    required this.onFlash,
    required this.onCapture,
    required this.onSwitch,
    required this.onGallery,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        /// FLASH ICON
        Positioned(
          top: 50,
          right: 20,
          child: GestureDetector(
            onTap: onFlash,
            child: Icon(
              flashOn ? Icons.flash_on : Icons.flash_off,
              color: flashOn ? Colors.yellow : Colors.white,
              size: 28,
            ),
          ),
        ),

        /// BOTTOM CONTROLS
        Positioned(
          bottom: 40,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              /// SWITCH CAMERA
              IconButton(
                onPressed: onSwitch,
                icon: const Icon(Icons.cameraswitch),
                color: Colors.white,
                iconSize: 32,
              ),

              /// CAPTURE
              GestureDetector(
                onTap: onCapture,
                child: Container(
                  width: 75,
                  height: 75,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 5),
                  ),
                ),
              ),

              /// GALLERY
              IconButton(
                onPressed: onGallery,
                icon: const Icon(Icons.photo_library),
                color: Colors.white,
                iconSize: 30,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
