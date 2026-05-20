/// Profile photo picker widget.
///
/// Shows the worker's current profile photo (or a placeholder avatar).
/// Tapping the widget opens the image picker; the selected image is uploaded
/// via [StorageService] and the URL is passed back via [onPhotoUploaded].
///
/// Requirements: 2.5–2.8
library profile_photo_picker;

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/demo_mode.dart';
import '../../../core/exceptions.dart';
import '../../../services/storage_service.dart';

class ProfilePhotoPicker extends ConsumerStatefulWidget {
  const ProfilePhotoPicker({
    required this.userId,
    required this.currentPhotoUrl,
    required this.onPhotoUploaded,
    super.key,
  });

  final String userId;
  final String? currentPhotoUrl;
  final ValueChanged<String> onPhotoUploaded;

  @override
  ConsumerState<ProfilePhotoPicker> createState() => _ProfilePhotoPickerState();
}

class _ProfilePhotoPickerState extends ConsumerState<ProfilePhotoPicker> {
  bool _uploading = false;
  String? _localImagePath; // used in demo mode to show picked image

  Future<void> _pickAndUpload() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (picked == null) return;

    setState(() => _uploading = true);
    try {
      if (kDemoMode) {
        // In demo mode, just show the local image without uploading
        await Future.delayed(const Duration(milliseconds: 600));
        setState(() => _localImagePath = picked.path);
        widget.onPhotoUploaded('demo-photo-url');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Photo selected (demo mode — not uploaded)'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }

      final url = await StorageService().uploadProfilePhoto(
        userId: widget.userId,
        imageFile: File(picked.path),
      );
      widget.onPhotoUploaded(url);
    } on StorageException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    ImageProvider? imageProvider;
    if (_localImagePath != null) {
      imageProvider = FileImage(File(_localImagePath!));
    } else if (widget.currentPhotoUrl != null &&
        !widget.currentPhotoUrl!.startsWith('demo-')) {
      imageProvider = NetworkImage(widget.currentPhotoUrl!);
    }

    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              GestureDetector(
                onTap: _uploading ? null : _pickAndUpload,
                child: CircleAvatar(
                  radius: 52,
                  backgroundColor: cs.primaryContainer,
                  backgroundImage: imageProvider,
                  child: imageProvider == null
                      ? Icon(
                          Icons.person_rounded,
                          size: 52,
                          color: cs.onPrimaryContainer,
                        )
                      : null,
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: cs.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: cs.surface, width: 2),
                  ),
                  padding: const EdgeInsets.all(6),
                  child: _uploading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.camera_alt_rounded,
                          size: 16, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Tap to change photo',
            style: theme.textTheme.bodySmall?.copyWith(color: cs.outline),
          ),
        ],
      ),
    );
  }
}
