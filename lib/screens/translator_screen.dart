import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:camera/camera.dart';
import '../providers/app_state.dart';
import '../models/types.dart';

class TranslatorScreen extends StatefulWidget {
  const TranslatorScreen({super.key});

  @override
  State<TranslatorScreen> createState() => _TranslatorScreenState();
}

class _TranslatorScreenState extends State<TranslatorScreen> {
  bool _showHistory = false;
  bool _isDetecting = false;
  String _currentTranslation = '';

  void _handleSignDetection(String detectedSign) {
    if (_isDetecting) {
      setState(() {
        _currentTranslation = detectedSign;
      });
    }
  }

  void _handleConfirmTranslation() {
    if (_currentTranslation.isNotEmpty) {
      final newMessage = Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: 'sign',
        content: '[Sign language gesture]',
        translation: _currentTranslation,
        timestamp: DateTime.now(),
        mode: TranslationMode.deafToHearing,
        language: context.read<AppState>().selectedLanguage,
      );

      unawaited(context.read<AppState>().addMessage(newMessage));
      setState(() {
        _currentTranslation = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return Column(
      children: [
        // Header
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF2563EB),
                Color(0xFF9333EA),
              ], // blue-600 to purple-600
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Translator',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${appState.selectedLanguage.name.toUpperCase()} • Sign to Text',
                    style: TextStyle(
                      color: Colors.blue.shade100,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    _showHistory = !_showHistory;
                  });
                },
                icon: Icon(
                  _showHistory ? LucideIcons.x : LucideIcons.messageSquare,
                  color: Colors.white,
                ),
                style: IconButton.styleFrom(hoverColor: Colors.white24),
              ),
            ],
          ),
        ),

        // Main Content
        Expanded(
          child: _showHistory
              ? _ConversationHistory(
                  messages: appState.messages,
                  isLoading: appState.historyLoading,
                  error: appState.historyError,
                  onRetry: appState.refreshTranslationHistory,
                )
              : _TranslatorContent(
                  isDetecting: _isDetecting,
                  currentTranslation: _currentTranslation,
                  onSignDetection: _handleSignDetection,
                  onConfirm: _handleConfirmTranslation,
                ),
        ),

        // Control Button
        if (!_showHistory)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Color(0xFFF1F5F9)), // slate-100
              ),
            ),
            child: SizedBox(
              height: 48,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isDetecting = !_isDetecting;
                  });
                },
                style:
                    ElevatedButton.styleFrom(
                      backgroundColor: _isDetecting ? Colors.red.shade50 : null,
                      foregroundColor: _isDetecting
                          ? Colors.red.shade600
                          : Colors.white,
                      elevation: _isDetecting ? 0 : 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: _isDetecting
                            ? BorderSide(color: Colors.red.shade200)
                            : BorderSide.none,
                      ),
                      padding: EdgeInsets.zero,
                    ).copyWith(
                      backgroundColor: _isDetecting
                          ? null
                          : WidgetStateProperty.all(Colors.transparent),
                    ),
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: _isDetecting
                        ? null
                        : const LinearGradient(
                            colors: [Color(0xFF2563EB), Color(0xFF9333EA)],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (_isDetecting) ...[
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: Colors.red.shade600,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const Text(
                            'Stop Detection',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ] else ...[
                          const Icon(
                            LucideIcons.refreshCw,
                            size: 20,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Start Sign Detection',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _TranslatorContent extends StatelessWidget {
  final bool isDetecting;
  final String currentTranslation;
  final Function(String) onSignDetection;
  final VoidCallback onConfirm;

  const _TranslatorContent({
    required this.isDetecting,
    required this.currentTranslation,
    required this.onSignDetection,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8FAFC), // slate-50
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _CameraView(
                    isDetecting: isDetecting,
                    onSignDetection: onSignDetection,
                  ),
                  const SizedBox(height: 16),
                  _TranslationDisplay(
                    translation: currentTranslation,
                    onConfirm: onConfirm,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tap the translation box to add to history',
                    style: TextStyle(
                      color: Color(0xFF94A3B8), // slate-400
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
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

class _CameraView extends StatefulWidget {
  final bool isDetecting;
  final Function(String) onSignDetection;

  const _CameraView({required this.isDetecting, required this.onSignDetection});

  @override
  State<_CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<_CameraView> with WidgetsBindingObserver {
  Timer? _timer;
  final List<String> _mockSigns = [
    'Hello',
    'Thank you',
    'Please',
    'Help',
    'Yes',
    'No',
  ];
  final _random = Random();

  List<CameraDescription> _cameras = [];
  CameraController? _controller;
  bool _isCameraInitialized = false;
  String? _cameraError;
  int _selectedCameraIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCameras();
    _checkDetection();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _controller;

    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      cameraController.dispose();
      if (mounted) {
        setState(() {
          _isCameraInitialized = false;
        });
      }
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera(cameraController.description);
    }
  }

  Future<void> _initCameras() async {
    try {
      final cameras = await availableCameras();
      if (mounted) {
        setState(() {
          _cameras = cameras;
        });
        if (cameras.isNotEmpty) {
          int frontCameraIndex = cameras.indexWhere(
            (c) => c.lensDirection == CameraLensDirection.front,
          );
          _selectedCameraIndex = frontCameraIndex != -1 ? frontCameraIndex : 0;
          await _initializeCamera(cameras[_selectedCameraIndex]);
        } else {
          setState(() {
            _cameraError = 'No physical cameras detected on this device.';
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _cameraError = 'Failed to load cameras: $e';
        });
      }
    }
  }

  Future<void> _initializeCamera(CameraDescription cameraDescription) async {
    final oldController = _controller;
    if (oldController != null) {
      _controller = null;
      await oldController.dispose();
    }

    final controller = CameraController(
      cameraDescription,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    _controller = controller;

    try {
      await controller.initialize();
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
          _cameraError = null;
        });
      }
    } on CameraException catch (e) {
      if (mounted) {
        setState(() {
          _isCameraInitialized = false;
          _cameraError =
              e.description ?? 'Camera initialization failed: ${e.code}';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCameraInitialized = false;
          _cameraError = 'Error: $e';
        });
      }
    }
  }

  Future<void> _rotateCamera() async {
    if (_cameras.length < 2) return;

    setState(() {
      _isCameraInitialized = false;
      _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    });

    await _initializeCamera(_cameras[_selectedCameraIndex]);
  }

  @override
  void didUpdateWidget(_CameraView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isDetecting != widget.isDetecting) {
      _checkDetection();
    }
  }

  void _checkDetection() {
    _timer?.cancel();
    if (widget.isDetecting) {
      _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
        widget.onSignDetection(_mockSigns[_random.nextInt(_mockSigns.length)]);
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Widget _buildCameraPreview() {
    if (_cameraError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.videocam_off_outlined,
                size: 48,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 12),
              Text(
                _cameraError!,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _initCameras,
                icon: const Icon(LucideIcons.refreshCw, size: 14),
                label: const Text('Retry Camera Detection'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final controller = _controller;
    if (controller == null || !_isCameraInitialized) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
            ),
            SizedBox(height: 16),
            Text(
              'Initializing Camera...',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return CameraPreview(controller);
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A), // slate-900
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 1. Camera Preview or Error/Loading Widget
              _buildCameraPreview(),

              // 2. Corner markers Overlay (Only if camera is successfully running)
              if (_isCameraInitialized)
                IgnorePointer(
                  child: Center(
                    child: Container(
                      width: 192,
                      height: 192,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.white24,
                          width: 1,
                          style: BorderStyle.solid,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            top: -2,
                            left: -2,
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: const BoxDecoration(
                                border: Border(
                                  top: BorderSide(color: Colors.blue, width: 2),
                                  left: BorderSide(
                                    color: Colors.blue,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: -2,
                            right: -2,
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: const BoxDecoration(
                                border: Border(
                                  top: BorderSide(color: Colors.blue, width: 2),
                                  right: BorderSide(
                                    color: Colors.blue,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: -2,
                            left: -2,
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: Colors.blue,
                                    width: 2,
                                  ),
                                  left: BorderSide(
                                    color: Colors.blue,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: -2,
                            right: -2,
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: Colors.blue,
                                    width: 2,
                                  ),
                                  right: BorderSide(
                                    color: Colors.blue,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // 3. Live Badge Overlay
              if (widget.isDetecting)
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.shade600,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'LIVE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // 4. Rotate Camera Button Overlay
              if (_isCameraInitialized && _cameras.length > 1)
                Positioned(
                  bottom: 16,
                  right: 16,
                  child: Material(
                    type: MaterialType.transparency,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white24),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.flip_camera_ios_outlined,
                          color: Colors.white,
                          size: 24,
                        ),
                        tooltip: 'Rotate Camera',
                        onPressed: _rotateCamera,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TranslationDisplay extends StatelessWidget {
  final String translation;
  final VoidCallback onConfirm;

  const _TranslationDisplay({
    required this.translation,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onConfirm,
      child: Container(
        constraints: const BoxConstraints(minHeight: 120),
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFE2E8F0), // slate-200
            width: 2,
            style: BorderStyle.solid,
          ),
        ),
        child: Center(
          child: translation.isNotEmpty
              ? Text(
                  translation,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B), // slate-800
                  ),
                  textAlign: TextAlign.center,
                )
              : const Text(
                  'Translation will appear here...',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF94A3B8), // slate-400
                  ),
                  textAlign: TextAlign.center,
                ),
        ),
      ),
    );
  }
}

class _ConversationHistory extends StatelessWidget {
  final List<Message> messages;
  final bool isLoading;
  final String? error;
  final Future<void> Function() onRetry;

  const _ConversationHistory({
    required this.messages,
    required this.isLoading,
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8FAFC),
      child: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(error!),
                  const SizedBox(height: 8),
                  TextButton(onPressed: onRetry, child: const Text('Retry')),
                ],
              ),
            )
          : messages.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    LucideIcons.messageSquare,
                    size: 48,
                    color: Colors.black12,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'No conversation history yet',
                    style: TextStyle(color: Colors.black38),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                final isSign = msg.type == 'sign';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    mainAxisAlignment: isSign
                        ? MainAxisAlignment.end
                        : MainAxisAlignment.start,
                    children: [
                      Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.8,
                        ),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSign ? Colors.blue.shade600 : Colors.white,
                          borderRadius: BorderRadius.circular(16).copyWith(
                            bottomRight: isSign
                                ? Radius.zero
                                : const Radius.circular(16),
                            bottomLeft: isSign
                                ? const Radius.circular(16)
                                : Radius.zero,
                          ),
                          border: isSign
                              ? null
                              : Border.all(color: Colors.grey.shade200),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (isSign)
                              const Padding(
                                padding: EdgeInsets.only(bottom: 4),
                                child: Text(
                                  'Sign Detected',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            Text(
                              msg.translation,
                              style: TextStyle(
                                fontSize: 16,
                                color: isSign ? Colors.white : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${msg.timestamp.hour.toString().padLeft(2, '0')}:${msg.timestamp.minute.toString().padLeft(2, '0')}',
                              style: TextStyle(
                                fontSize: 10,
                                color: isSign
                                    ? Colors.blue.shade200
                                    : Colors.grey.shade400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
