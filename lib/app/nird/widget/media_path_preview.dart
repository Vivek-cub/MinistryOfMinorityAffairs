import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:ministry_of_minority_affairs/app/utils/network_constants.dart';

/// Read-only preview for media URLs saved in questionnaire answers.
class MediaPathPreview extends StatefulWidget {
  const MediaPathPreview({super.key, required this.path, this.forceVideo = false});
  final String path;
  final bool forceVideo;

  @override
  State<MediaPathPreview> createState() => _MediaPathPreviewState();
}

class _MediaPathPreviewState extends State<MediaPathPreview> {
  final AudioPlayer _audio = AudioPlayer();
  bool _playing = false;

  String get _url {
    final path = widget.path.trim();
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return Uri.parse(NetworkConstants.baseUrl).resolve(path).toString();
  }

  String get _extension {
    final uri = Uri.tryParse(widget.path.trim());
    final path = (uri?.path ?? widget.path).toLowerCase();
    return path.split('.').last;
  }

  bool get _isAudio => const {'mp3', 'wav', 'm4a', 'aac', 'ogg', 'opus', 'flac'}
      .contains(_extension);
  bool get _isVideo => widget.forceVideo || const {
        'mp4', 'mov', 'm4v', 'webm', '3gp', '3gpp', 'avi', 'mkv', 'mpeg', 'mpg', 'wmv'
      }.contains(_extension);

  @override
  void dispose() {
    _audio.dispose();
    super.dispose();
  }

  Future<void> _showVideo() async {
    final controller = VideoPlayerController.networkUrl(Uri.parse(_url));
    try {
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => Dialog(
          insetPadding: const EdgeInsets.all(20),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.pop(dialogContext),
                  icon: const Icon(Icons.close),
                ),
              ),
              AspectRatio(
                aspectRatio: controller.value.aspectRatio,
                child: VideoPlayer(controller),
              ),
              VideoProgressIndicator(controller, allowScrubbing: true),
              IconButton(
                iconSize: 36,
                onPressed: () => controller.value.isPlaying
                    ? controller.pause()
                    : controller.play(),
                icon: ValueListenableBuilder<VideoPlayerValue>(
                  valueListenable: controller,
                  builder: (_, value, __) => Icon(value.isPlaying ? Icons.pause : Icons.play_arrow),
                ),
              ),
            ]),
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to play this video.')),
        );
      }
    } finally {
      await controller.dispose();
    }
  }

  Future<void> _showImage() => showDialog<void>(
        context: context,
        builder: (dialogContext) => Dialog(
          insetPadding: const EdgeInsets.all(20),
          child: Stack(children: [
            InteractiveViewer(
              child: Image.network(
                _url,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Unable to load image.'),
                ),
              ),
            ),
            Positioned(
              right: 4,
              top: 4,
              child: IconButton.filledTonal(
                tooltip: 'Close',
                onPressed: () => Navigator.pop(dialogContext),
                icon: const Icon(Icons.close),
              ),
            ),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (_isAudio) {
      return OutlinedButton.icon(
        onPressed: () async {
          try {
            if (_playing) {
              await _audio.pause();
            } else {
              await _audio.play(UrlSource(_url));
            }
            if (mounted) setState(() => _playing = !_playing);
          } catch (_) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Unable to play this audio.')),
              );
            }
          }
        },
        icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
        label: Text(_playing ? 'Pause audio' : 'Listen to audio'),
      );
    }

    if (_isVideo) {
      return OutlinedButton.icon(
        onPressed: _showVideo,
        icon: const Icon(Icons.play_circle_outline),
        label: const Text('Play video'),
      );
    }

    return InkWell(
      onTap: _showImage,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          _url,
          width: 180,
          height: 130,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const SizedBox(
            width: 180,
            height: 60,
            child: Center(child: Text('Unable to load media')),
          ),
        ),
      ),
    );
  }
}
