/// Écran de démarrage animé : joue `loading.mp4` en boucle via media_kit
/// exactement tant que l'application charge son contenu initial ([isReady]),
/// puis disparaît en fondu dès que tout est prêt (ni plus, ni moins).
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:path_provider/path_provider.dart';

class SplashScreen extends StatefulWidget {
  /// Passe à `true` dès que le chargement initial de l'app est terminé.
  final bool isReady;

  /// Appelé une fois le fondu de sortie terminé pour démonter le splash.
  final VoidCallback onDone;

  const SplashScreen({
    super.key,
    required this.isReady,
    required this.onDone,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final Player _player = Player();
  late final VideoController _controller = VideoController(_player);
  Timer? _fallbackTimer;
  bool _fadingOut = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    // Plafond de sécurité : ne jamais rester bloqué si un provider ne répond pas.
    _fallbackTimer = Timer(const Duration(seconds: 12), _beginFadeOut);
    if (widget.isReady) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
    } else {
      _start();
    }
  }

  @override
  void didUpdateWidget(covariant SplashScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isReady && !_fadingOut) {
      _beginFadeOut();
    }
  }

  Future<void> _start() async {
    try {
      // media_kit lit un fichier local : on extrait l'asset sur disque.
      final path = await _extractLoadingVideo();
      if (!mounted || _fadingOut || _done) return;
      // Boucle fluide tant que le chargement continue.
      await _player.setPlaylistMode(PlaylistMode.single);
      await _player.open(Media(path));
    } catch (_) {
      // En cas d'échec vidéo, on laisse le fond noir jusqu'à isReady.
    }
  }

  /// Extrait `assets/branding/loading.mp4` vers un fichier temporaire (réécrit
  /// seulement si absent ou taille différente).
  Future<String> _extractLoadingVideo() async {
    final bytes = await rootBundle.load('assets/branding/loading.mp4');
    final dir = await getTemporaryDirectory();
    final dest = File('${dir.path}${Platform.pathSeparator}terebi_loading.mp4');
    final data = bytes.buffer.asUint8List();
    if (!dest.existsSync() || await dest.length() != data.length) {
      await dest.writeAsBytes(data, flush: true);
    }
    return dest.path;
  }

  void _beginFadeOut() {
    if (_fadingOut || _done) return;
    _fallbackTimer?.cancel();
    if (!mounted) {
      _finish();
      return;
    }
    setState(() => _fadingOut = true);
  }

  void _finish() {
    if (_done) return;
    _done = true;
    _fallbackTimer?.cancel();
    widget.onDone();
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _fadingOut ? 0.0 : 1.0,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      onEnd: () {
        if (_fadingOut) _finish();
      },
      child: IgnorePointer(
        ignoring: _fadingOut,
        child: Scaffold(
          backgroundColor: Colors.black,
          body: Center(
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Video(controller: _controller, controls: NoVideoControls),
            ),
          ),
        ),
      ),
    );
  }
}
