import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart' hide Path;
import '../../core/theme/app_colors.dart';
import '../../core/utils/geo_utils.dart';
import '../../core/utils/image_processor.dart';
import '../../core/widgets/circle_icon_button.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/proven_stamp.dart';
import '../../core/widgets/tier_badge.dart';
import '../../data/models/enums.dart';
import '../../data/models/place.dart';
import '../../data/models/task_models.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

enum _ProveStage { input, verifying, accepted, rejected }

class ProveScreen extends ConsumerStatefulWidget {
  const ProveScreen({super.key, required this.instanceId});

  final String instanceId;

  @override
  ConsumerState<ProveScreen> createState() => _ProveScreenState();
}

class _ProveScreenState extends ConsumerState<ProveScreen>
    with WidgetsBindingObserver {
  TaskInstance? _instance;
  bool _loading = true;
  String? _loadError;

  _ProveStage _stage = _ProveStage.input;
  SubmitProofResult? _result;
  String? _inlineError;

  // Location state
  Position? _position;
  bool _locLoading = false;
  bool _comboLocationConfirmed = false;

  // Camera / photo state
  CameraController? _cameraController;
  bool _cameraReady = false;
  bool _cameraFailed = false;
  Uint8List? _capturedJpeg;
  String? _uploadedPath;

  // Verifying animation step
  int _verifyStep = 0;
  Timer? _verifyStepTimer;

  // Timer state
  Timer? _focusTimer;
  int _remainingSeconds = 0;
  bool _timerRunning = false;
  DateTime? _hiddenAt;

  // Reflection state
  final _reflectionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadInstance();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _verifyStepTimer?.cancel();
    _focusTimer?.cancel();
    _cameraController?.dispose();
    _reflectionController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_timerRunning) return;
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _hiddenAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed && _hiddenAt != null) {
      final elapsed = DateTime.now().difference(_hiddenAt!).inSeconds;
      _hiddenAt = null;
      if (elapsed > 10 && mounted) {
        final l10n = AppLocalizations.of(context);
        _focusTimer?.cancel();
        setState(() {
          _timerRunning = false;
          _remainingSeconds = (_instance?.template.focusMinutes ?? 25) * 60;
          _inlineError = l10n.timerLeftApp;
        });
      }
    }
  }

  Future<void> _loadInstance() async {
    try {
      final inst = await ref
          .read(proofRepositoryProvider)
          .fetchInstanceById(widget.instanceId);
      if (!mounted) return;
      if (inst == null) {
        setState(() {
          _loading = false;
          _loadError = 'Task not found';
        });
        return;
      }
      setState(() {
        _instance = inst;
        _loading = false;
        _remainingSeconds = (inst.template.focusMinutes ?? 25) * 60;
      });
      final type = inst.template.proofType;
      if (type.needsLocation) {
        _fetchLocation();
      }
      if (type == ProofType.photo || type == ProofType.aiPhoto) {
        _initCamera();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'Failed';
      });
    }
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() => _cameraFailed = true);
        return;
      }
      final rear = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final ctrl = CameraController(
        rear,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await ctrl.initialize();
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      setState(() {
        _cameraController = ctrl;
        _cameraReady = true;
        _cameraFailed = false;
      });
    } catch (_) {
      if (mounted) setState(() => _cameraFailed = true);
    }
  }

  Future<void> _captureFromPreview() async {
    final ctrl = _cameraController;
    if (ctrl == null || !ctrl.value.isInitialized) return;
    final l10n = AppLocalizations.of(context);
    try {
      final file = await ctrl.takePicture();
      final raw = await file.readAsBytes();
      final processed = processProofPhoto(raw);
      if (!mounted) return;
      setState(() {
        _capturedJpeg = processed;
        _uploadedPath = null;
        _inlineError = null;
      });
    } catch (_) {
      if (mounted) setState(() => _inlineError = l10n.errPhotoEncode);
    }
  }

  Future<void> _captureWithFallback() async {
    final l10n = AppLocalizations.of(context);
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
      );
      if (file == null) return;
      final raw = await file.readAsBytes();
      final processed = processProofPhoto(raw);
      if (!mounted) return;
      setState(() {
        _capturedJpeg = processed;
        _uploadedPath = null;
        _inlineError = null;
      });
    } catch (_) {
      if (mounted) setState(() => _inlineError = l10n.errPhotoEncode);
    }
  }

  Future<void> _fetchLocation() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _locLoading = true;
      _inlineError = null;
    });
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        if (mounted) {
          setState(() {
            _locLoading = false;
            _inlineError = l10n.locServiceDisabled;
          });
        }
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) {
          setState(() {
            _locLoading = false;
            _inlineError = l10n.locPermissionDenied;
          });
        }
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      if (!mounted) return;
      setState(() {
        _position = pos;
        _locLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _locLoading = false;
        _inlineError = l10n.locPermissionDenied;
      });
    }
  }

  void _startVerifyTicker() {
    _verifyStepTimer?.cancel();
    _verifyStep = 0;
    _verifyStepTimer = Timer.periodic(const Duration(milliseconds: 900), (t) {
      if (!mounted || _stage != _ProveStage.verifying) {
        t.cancel();
        return;
      }
      setState(() => _verifyStep = (_verifyStep + 1) % 4);
    });
  }

  Future<void> _submit({bool downgradeToSelf = false}) async {
    final inst = _instance;
    if (inst == null) return;
    final l10n = AppLocalizations.of(context);
    final locale = ref.read(localeProvider).languageCode;
    final repo = ref.read(proofRepositoryProvider);
    final type = downgradeToSelf ? ProofType.self : inst.template.proofType;

    setState(() {
      _stage = _ProveStage.verifying;
      _inlineError = null;
    });
    _startVerifyTicker();

    try {
      String? photoPath = _uploadedPath;
      if (!downgradeToSelf && type.needsPhoto) {
        if (_capturedJpeg == null) {
          _verifyStepTimer?.cancel();
          setState(() => _stage = _ProveStage.input);
          return;
        }
        if (photoPath == null) {
          photoPath = await repo.uploadProofPhoto(_capturedJpeg!);
          _uploadedPath = photoPath;
        }
      }

      final res = await repo.submitProof(
        instanceId: inst.id,
        type: type,
        photoPath: downgradeToSelf ? null : photoPath,
        lat: (!downgradeToSelf && type.needsLocation) ? _position?.latitude : null,
        lng: (!downgradeToSelf && type.needsLocation) ? _position?.longitude : null,
        accuracy: (!downgradeToSelf && type.needsLocation) ? _position?.accuracy : null,
        focusMinutes:
            (!downgradeToSelf && type == ProofType.timer) ? inst.template.focusMinutes : null,
        reflection: (!downgradeToSelf && type == ProofType.reflection)
            ? _reflectionController.text.trim()
            : null,
        locale: locale,
      );

      _verifyStepTimer?.cancel();
      if (!mounted) return;

      if (res.accepted) {
        HapticFeedback.heavyImpact();
        ref.invalidate(todayInstancesProvider);
        ref.invalidate(profileProvider);
        ref.invalidate(galleryProvider);
        ref.invalidate(statsProvider);
        ref.invalidate(goalProvenCountsProvider);
        setState(() {
          _result = res;
          _stage = _ProveStage.accepted;
        });
      } else if (res.errorCode == 'rejected') {
        _uploadedPath = null;
        HapticFeedback.mediumImpact();
        setState(() {
          _result = res;
          _stage = _ProveStage.rejected;
        });
      } else {
        if (res.errorCode == 'duplicate_photo') {
          _uploadedPath = null;
          _capturedJpeg = null;
        }
        setState(() {
          _stage = _ProveStage.input;
          _inlineError = _mapError(res, l10n);
        });
      }
    } catch (_) {
      _verifyStepTimer?.cancel();
      if (!mounted) return;
      setState(() {
        _stage = _ProveStage.input;
        _inlineError = l10n.errNetwork;
      });
    }
  }

  String _mapError(SubmitProofResult res, AppLocalizations l10n) {
    return switch (res.errorCode) {
      'duplicate_photo' => l10n.errDuplicatePhoto,
      'not_allowed' => l10n.errNotAllowed,
      'ai_limit_reached' => l10n.errAiLimit,
      'too_far' => l10n.locTooFar(res.distanceM ?? 0, res.radiusM ?? 0),
      'low_accuracy' => l10n.locLowAccuracy(res.accuracyM ?? 0),
      _ => l10n.errNetwork,
    };
  }

  void _startTimer() {
    final inst = _instance;
    if (inst == null) return;
    _focusTimer?.cancel();
    setState(() {
      _timerRunning = true;
      _inlineError = null;
      _remainingSeconds = (inst.template.focusMinutes ?? 25) * 60;
    });
    _focusTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        t.cancel();
        setState(() {
          _remainingSeconds = 0;
          _timerRunning = false;
        });
        _submit();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_loadError != null || _instance == null) {
      return Scaffold(
        appBar: AppBar(
          leading: Padding(
            padding: const EdgeInsets.only(left: 12),
            child: CircleIconButton(
              icon: Icons.arrow_back_rounded,
              onPressed: () => context.pop(),
            ),
          ),
        ),
        body: Center(child: Text(l10n.errNotAllowed)),
      );
    }

    final inst = _instance!;

    return Scaffold(
      appBar: _stage == _ProveStage.accepted
          ? null
          : AppBar(
              leading: Padding(
                padding: const EdgeInsets.only(left: 12),
                child: CircleIconButton(
                  icon: Icons.close_rounded,
                  onPressed: () => context.pop(),
                ),
              ),
              title: Text(inst.template.title, overflow: TextOverflow.ellipsis),
            ),
      body: SafeArea(
        child: switch (_stage) {
          _ProveStage.verifying => _buildVerifying(l10n),
          _ProveStage.accepted => _buildAccepted(l10n),
          _ProveStage.rejected => _buildRejected(l10n),
          _ProveStage.input => _buildInput(inst, l10n),
        },
      ),
    );
  }

  Widget _buildInput(TaskInstance inst, AppLocalizations l10n) {
    final type = inst.template.proofType;
    if (type == ProofType.combo && !_comboLocationConfirmed) {
      return _buildLocationStep(inst, l10n, isComboFirstStep: true);
    }
    return switch (type) {
      ProofType.self => _buildSelfStep(l10n),
      ProofType.photo || ProofType.aiPhoto || ProofType.combo =>
        _buildPhotoStep(inst, l10n),
      ProofType.location => _buildLocationStep(inst, l10n, isComboFirstStep: false),
      ProofType.timer => _buildTimerStep(inst, l10n),
      ProofType.reflection => _buildReflectionStep(inst, l10n),
    };
  }

  Widget _buildSelfStep(AppLocalizations l10n) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.check_circle_outline_rounded, size: 72, color: AppColors.primary),
          const SizedBox(height: 16),
          Text(l10n.selfConfirmTitle, style: tt.headlineMedium, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            l10n.selfConfirmBody,
            style: tt.bodyMedium?.copyWith(color: AppColors.muted),
            textAlign: TextAlign.center,
          ),
          if (_inlineError != null) ...[
            const SizedBox(height: 16),
            Text(_inlineError!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.danger)),
          ],
          const SizedBox(height: 32),
          FilledButton(
            onPressed: _submit,
            child: Text(l10n.selfConfirmButton),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoStep(TaskInstance inst, AppLocalizations l10n) {
    final hasPhoto = _capturedJpeg != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              children: [
                Icon(
                  inst.template.proofType == ProofType.combo
                      ? Icons.workspace_premium_rounded
                      : Icons.auto_awesome_rounded,
                  color: inst.template.proofType == ProofType.combo
                      ? AppColors.gold
                      : AppColors.primary,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.showMe(inst.template.title),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Container(
                color: AppColors.ink,
                child: hasPhoto
                    ? Image.memory(_capturedJpeg!, fit: BoxFit.cover)
                    : _cameraReady && _cameraController != null
                        ? Stack(
                            fit: StackFit.expand,
                            children: [
                              CameraPreview(_cameraController!),
                              const _ScanFrameOverlay(),
                            ],
                          )
                        : Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _cameraFailed
                                        ? Icons.camera_alt_outlined
                                        : Icons.hourglass_empty_rounded,
                                    color: Colors.white70,
                                    size: 48,
                                  ),
                                  const SizedBox(height: 12),
                                  if (_cameraFailed)
                                    Text(
                                      l10n.cameraUnavailable,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(color: Colors.white70),
                                    ),
                                  if (_cameraFailed) ...[
                                    const SizedBox(height: 16),
                                    FilledButton.icon(
                                      onPressed: _captureWithFallback,
                                      icon: const Icon(Icons.photo_camera_rounded),
                                      label: Text(l10n.openCameraFallback),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.noGalleryNote,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          if (_inlineError != null) ...[
            const SizedBox(height: 8),
            Text(
              _inlineError!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.danger, fontSize: 13),
            ),
          ],
          const SizedBox(height: 14),
          if (hasPhoto)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _capturedJpeg = null;
                        _uploadedPath = null;
                        _inlineError = null;
                      });
                      if (!_cameraReady && !_cameraFailed) _initCamera();
                    },
                    child: Text(l10n.retakePhoto),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                    onPressed: _submit,
                    child: Text(l10n.usePhoto),
                  ),
                ),
              ],
            )
          else
            FilledButton.icon(
              onPressed: _cameraReady ? _captureFromPreview : _captureWithFallback,
              icon: const Icon(Icons.camera_rounded),
              label: Text(l10n.capturePhoto),
            ),
        ],
      ),
    );
  }

  Widget _buildLocationStep(
    TaskInstance inst,
    AppLocalizations l10n, {
    required bool isComboFirstStep,
  }) {
    final SavedPlace? place = inst.template.place;
    if (place == null) {
      return Center(child: Text(l10n.placeRequired));
    }

    final placePoint = LatLng(place.lat, place.lng);
    final userPoint = _position == null
        ? null
        : LatLng(_position!.latitude, _position!.longitude);
    final distance = _position == null
        ? null
        : haversineMeters(_position!.latitude, _position!.longitude, place.lat, place.lng)
            .round();
    final accuracy = _position?.accuracy.round();
    final withinRange = distance != null &&
        accuracy != null &&
        accuracy <= 100 &&
        distance <= place.radiusM;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: placePoint,
                  initialZoom: 16,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.proofapp.proof',
                  ),
                  CircleLayer(
                    circles: [
                      CircleMarker(
                        point: placePoint,
                        radius: place.radiusM.toDouble(),
                        useRadiusInMeter: true,
                        color: AppColors.primary.withValues(alpha: 0.18),
                        borderColor: AppColors.primary,
                        borderStrokeWidth: 2,
                      ),
                    ],
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: placePoint,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.location_pin,
                          color: AppColors.primary,
                          size: 40,
                        ),
                      ),
                      if (userPoint != null)
                        Marker(
                          point: userPoint,
                          width: 20,
                          height: 20,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.action,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                          ),
                        ),
                    ],
                  ),
                  Positioned(
                    right: 10,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '© OpenStreetMap contributors',
                        style: TextStyle(fontSize: 10, color: AppColors.ink),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  withinRange ? l10n.locAtPlace(place.name) : place.name,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                const SizedBox(height: 4),
                if (_locLoading)
                  Text(l10n.locChecking, style: const TextStyle(color: AppColors.muted))
                else if (distance != null && accuracy != null) ...[
                  Text(
                    '${l10n.locDistance(distance)} · ${l10n.locRadius(place.radiusM)}',
                    style: TextStyle(
                      color: distance <= place.radiusM ? AppColors.primary : AppColors.action,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    l10n.locAccuracy(accuracy),
                    style: TextStyle(
                      color: accuracy <= 100 ? AppColors.muted : AppColors.danger,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (_inlineError != null) ...[
            const SizedBox(height: 10),
            Text(
              _inlineError!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.danger, fontSize: 13),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: _locLoading ? null : _fetchLocation,
                icon: const Icon(Icons.my_location_rounded, size: 18),
                label: Text(l10n.locRefresh),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: withinRange ? AppColors.primary : AppColors.action,
                  ),
                  onPressed: _locLoading || !withinRange
                      ? null
                      : () {
                          if (isComboFirstStep) {
                            setState(() => _comboLocationConfirmed = true);
                            _initCamera();
                          } else {
                            _submit();
                          }
                        },
                  child: Text(
                    isComboFirstStep ? l10n.nextTakePhoto : l10n.locCheckIn,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimerStep(TaskInstance inst, AppLocalizations l10n) {
    final total = (inst.template.focusMinutes ?? 25) * 60;
    final progress = total == 0 ? 0.0 : 1.0 - (_remainingSeconds / total);
    final mins = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_remainingSeconds % 60).toString().padLeft(2, '0');

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: ProgressRing(
              progress: progress,
              size: 220,
              strokeWidth: 14,
              color: _timerRunning ? AppColors.primary : AppColors.action,
              child: Text(
                '$mins:$secs',
                style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w800,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.timerInstruction,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
          if (_inlineError != null) ...[
            const SizedBox(height: 14),
            Text(
              _inlineError!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 36),
          if (!_timerRunning)
            FilledButton.icon(
              onPressed: _startTimer,
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(l10n.timerStart),
            )
          else
            OutlinedButton(
              onPressed: () {
                _focusTimer?.cancel();
                setState(() {
                  _timerRunning = false;
                  _remainingSeconds = total;
                });
              },
              child: Text(l10n.timerGiveUp),
            ),
        ],
      ),
    );
  }

  Widget _buildReflectionStep(TaskInstance inst, AppLocalizations l10n) {
    final minChars = inst.template.minChars ?? 100;
    final text = _reflectionController.text.trim();
    final charCount = text.runes.length;
    final ready = charCount >= minChars;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: TextField(
              controller: _reflectionController,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l10n.reflectionHint,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.reflectionCount(charCount, minChars),
                style: TextStyle(
                  color: ready ? AppColors.primary : AppColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (ready)
                const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 20),
            ],
          ),
          if (_inlineError != null) ...[
            const SizedBox(height: 8),
            Text(_inlineError!, style: const TextStyle(color: AppColors.danger)),
          ],
          const SizedBox(height: 14),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: ready ? _submit : null,
            child: Text(l10n.submitReflection),
          ),
        ],
      ),
    );
  }

  Widget _buildVerifying(AppLocalizations l10n) {
    final steps = [
      l10n.verifyingStep1,
      l10n.verifyingStep2,
      l10n.verifyingStep3,
      l10n.verifyingStep4,
    ];
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_capturedJpeg != null)
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: SizedBox(
                  width: 240,
                  height: 240,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.memory(_capturedJpeg!, fit: BoxFit.cover),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        child: Container(
                          height: 4,
                          color: AppColors.primary,
                        )
                            .animate(onPlay: (c) => c.repeat(reverse: true))
                            .moveY(begin: 0, end: 236, duration: 1100.ms, curve: Curves.easeInOut),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            const Center(
              child: SizedBox(
                width: 64,
                height: 64,
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                  strokeWidth: 5,
                ),
              ),
            ),
          const SizedBox(height: 28),
          Text(
            l10n.verifyingTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            steps[_verifyStep],
            key: ValueKey(_verifyStep),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
          ).animate().fadeIn(duration: 250.ms),
        ],
      ),
    );
  }

  Widget _buildAccepted(AppLocalizations l10n) {
    final res = _result!;
    final tier = res.tier ?? ProofTier.verified;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_capturedJpeg != null)
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: SizedBox(
                      width: 240,
                      height: 240,
                      child: Image.memory(_capturedJpeg!, fit: BoxFit.cover),
                    ),
                  ),
                  ProvenStamp(tier: tier),
                ],
              ),
            )
          else
            Center(child: ProvenStamp(tier: tier)),
          const SizedBox(height: 24),
          Center(child: TierBadge(tier: tier)),
          const SizedBox(height: 12),
          Text(
            l10n.xpGain(res.xp ?? 0),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
            ),
          ).animate().fadeIn(delay: 180.ms).slideY(begin: 0.25, end: 0),
          if (res.aiReason != null && res.aiReason!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              res.aiReason!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, fontSize: 14),
            ),
          ],
          if (res.profile != null) ...[
            const SizedBox(height: 16),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '🔥 ${l10n.streakDays(res.profile!.currentStreak)}  ·  ${l10n.levelLabel(res.profile!.level)}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
          const SizedBox(height: 36),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.ink),
            onPressed: () => context.pop(),
            child: Text(l10n.continueToGallery),
          ),
        ],
      ),
    );
  }

  Widget _buildRejected(AppLocalizations l10n) {
    final reason = _result?.aiReason ?? l10n.rejectedTitle;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_capturedJpeg != null)
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: SizedBox(
                  width: 200,
                  height: 200,
                  child: Image.memory(_capturedJpeg!, fit: BoxFit.cover),
                ),
              ),
            ),
          const SizedBox(height: 20),
          Text(
            l10n.rejectedTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            reason,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted, fontSize: 15),
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: () {
              setState(() {
                _capturedJpeg = null;
                _uploadedPath = null;
                _stage = _ProveStage.input;
                _inlineError = null;
              });
              if (!_cameraReady && !_cameraFailed) _initCamera();
            },
            child: Text(l10n.tryAgain),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => _submit(downgradeToSelf: true),
            child: Text(l10n.markSelfChecked),
          ),
        ],
      ),
    );
  }
}

class _ScanFrameOverlay extends StatelessWidget {
  const _ScanFrameOverlay();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: CustomPaint(painter: _CornerFramePainter()),
      ),
    );
  }
}

class _CornerFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const len = 28.0;
    final w = size.width;
    final h = size.height;

    canvas.drawPath(Path()..moveTo(0, len)..lineTo(0, 0)..lineTo(len, 0), p);
    canvas.drawPath(Path()..moveTo(w - len, 0)..lineTo(w, 0)..lineTo(w, len), p);
    canvas.drawPath(Path()..moveTo(0, h - len)..lineTo(0, h)..lineTo(len, h), p);
    canvas.drawPath(Path()..moveTo(w - len, h)..lineTo(w, h)..lineTo(w, h - len), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
