import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile/core/localization/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/models/school_life_overview.dart';
import 'package:mobile/services/api_client.dart';
import 'package:mobile/services/app_permission_service.dart';
import 'package:mobile/services/school_life_api_service.dart';
import 'package:mobile/widgets/app_text_field.dart';
import 'package:mobile/widgets/common/app_state_view.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class AttendanceScanScreen extends StatefulWidget {
  const AttendanceScanScreen({
    super.key,
    required this.token,
    this.title,
    this.subtitle,
    this.initialRecords = const <SchoolLifeScanRecord>[],
  });

  final String token;
  final String? title;
  final String? subtitle;
  final List<SchoolLifeScanRecord> initialRecords;

  @override
  State<AttendanceScanScreen> createState() => _AttendanceScanScreenState();
}

class _AttendanceScanScreenState extends State<AttendanceScanScreen> with WidgetsBindingObserver {
  final SchoolLifeApiService _schoolLifeApiService =
      SchoolLifeApiService(apiClient: ApiClient());
  final TextEditingController _codeController = TextEditingController();
  final MobileScannerController _scannerController = MobileScannerController(
    autoStart: false,
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const <BarcodeFormat>[BarcodeFormat.qrCode],
  );

  static const Duration _scanCooldown = Duration(seconds: 3);

  bool _isSubmitting = false;
  bool _isScannerActive = false;
  bool _hasCameraPermission = true;
  bool _isCameraPermanentlyDenied = false;
  String? _errorMessage;
  String? _cameraMessage;
  String? _lastScannedValue;
  DateTime? _lastScanAt;
  AttendanceScanResult? _latestResult;
  late List<SchoolLifeScanRecord> _recentRecords;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _recentRecords = List<SchoolLifeScanRecord>.from(widget.initialRecords);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startScanner();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _codeController.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) {
      return;
    }

    if (state == AppLifecycleState.resumed) {
      if (!_isSubmitting) {
        _startScanner();
      }
    } else if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      _stopScanner();
    }
  }

  Future<void> _startScanner() async {
    final cameraStatus = await AppPermissionService.cameraStatus();
    if (!AppPermissionService.isGranted(cameraStatus)) {
      if (!mounted) {
        return;
      }
      final l10n = AppLocalizations.of(context);
      setState(() {
        _isScannerActive = false;
        _hasCameraPermission = false;
        _isCameraPermanentlyDenied = AppPermissionService.isPermanentlyDenied(cameraStatus);
        _cameraMessage = AppPermissionService.isPermanentlyDenied(cameraStatus)
            ? l10n.permissionCameraSubtitle
            : l10n.scanCameraPermissionDenied;
      });
      return;
    }

    try {
      await _scannerController.start();
      if (!mounted) {
        return;
      }
      setState(() {
        _isScannerActive = true;
        _hasCameraPermission = true;
        _isCameraPermanentlyDenied = false;
        _cameraMessage = null;
      });
    } on MobileScannerException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isScannerActive = false;
        _hasCameraPermission = error.errorCode != MobileScannerErrorCode.permissionDenied;
        _isCameraPermanentlyDenied =
            error.errorCode == MobileScannerErrorCode.permissionDenied;
        _cameraMessage = _cameraMessageFor(error.errorCode);
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      final l10n = AppLocalizations.of(context);
      setState(() {
        _isScannerActive = false;
        _cameraMessage = l10n.scanCameraUnavailable;
      });
    }
  }

  Future<void> _requestCameraAccess() async {
    final status = await AppPermissionService.requestCamera();
    if (!mounted) {
      return;
    }

    if (AppPermissionService.isGranted(status)) {
      await _startScanner();
      return;
    }

    final l10n = AppLocalizations.of(context);
    setState(() {
      _hasCameraPermission = false;
      _isCameraPermanentlyDenied = AppPermissionService.isPermanentlyDenied(status);
      _cameraMessage = AppPermissionService.isPermanentlyDenied(status)
          ? l10n.permissionCameraSubtitle
          : l10n.scanCameraPermissionDenied;
    });
  }

  Future<void> _stopScanner() async {
    try {
      await _scannerController.stop();
    } catch (_) {
      // Ignore scanner stop failures during lifecycle changes.
    } finally {
      if (mounted) {
        setState(() {
          _isScannerActive = false;
        });
      }
    }
  }

  Future<void> _handleBarcode(BarcodeCapture capture) async {
    if (_isSubmitting) {
      return;
    }

    final String code = capture.barcodes
        .map((Barcode barcode) => barcode.rawValue?.trim() ?? '')
        .firstWhere(
          (String value) => value.isNotEmpty,
          orElse: () => '',
        );

    if (code.isEmpty) {
      return;
    }

    final DateTime now = DateTime.now();
    if (_lastScannedValue == code &&
        _lastScanAt != null &&
        now.difference(_lastScanAt!) < _scanCooldown) {
      return;
    }

    _lastScannedValue = code;
    _lastScanAt = now;
    _codeController.text = code;

    await _submit(codeOverride: code, fromCamera: true);
  }

  Future<void> _submit({
    String? codeOverride,
    bool fromCamera = false,
  }) async {
    final l10n = AppLocalizations.of(context);
    final String code = (codeOverride ?? _codeController.text).trim();

    if (code.isEmpty) {
      setState(() {
        _errorMessage = l10n.scanCodeHint;
      });
      return;
    }

    if (fromCamera) {
      await _stopScanner();
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final AttendanceScanResult result = await _schoolLifeApiService.submitScan(
        token: widget.token,
        code: code,
      );
      if (!mounted) {
        return;
      }

      setState(() {
        _latestResult = result;
        _codeController.clear();
        final SchoolLifeScanRecord? record = result.record;
        if (record != null) {
          _recentRecords = <SchoolLifeScanRecord>[
            record,
            ..._recentRecords.where((SchoolLifeScanRecord item) => item.id != record.id),
          ].take(12).toList();
        }
      });
      if (result.record != null) {
        HapticFeedback.lightImpact();
      }
    } on ApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.message;
      });
    } finally {
      final bool shouldRestartScanner = mounted && _hasCameraPermission;
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }

      if (shouldRestartScanner) {
        await _startScanner();
      }
    }
  }

  String _cameraMessageFor(MobileScannerErrorCode code) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    switch (code) {
      case MobileScannerErrorCode.permissionDenied:
        return l10n.scanCameraPermissionDenied;
      case MobileScannerErrorCode.unsupported:
        return l10n.scanCameraUnavailable;
      default:
        return l10n.scanCameraUnavailable;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? l10n.scanAttendance),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    widget.title ?? l10n.scanAttendance,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    widget.subtitle ?? l10n.scanAttendanceSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _CameraScannerCard(
                    controller: _scannerController,
                    isSubmitting: _isSubmitting,
                    isScannerActive: _isScannerActive,
                    hasCameraPermission: _hasCameraPermission,
                    isCameraPermanentlyDenied: _isCameraPermanentlyDenied,
                    cameraMessage: _cameraMessage,
                    onDetect: _handleBarcode,
                    onRetry: _requestCameraAccess,
                    onOpenSettings: AppPermissionService.openSettings,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    controller: _codeController,
                    label: l10n.scanCodeLabel,
                    hintText: l10n.scanCodeHint,
                    prefixIcon: Icons.qr_code_scanner_rounded,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    enabled: !_isSubmitting,
                  ),
                  if (_errorMessage != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      _errorMessage!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.error,
                          ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _isSubmitting ? null : _submit,
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Icon(Icons.qr_code_rounded),
                      label: Text(l10n.scanSubmit),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: _latestResult == null
                  ? AppStateView(
                      icon: Icons.checklist_rtl_rounded,
                      title: l10n.scanLatestResult,
                      message: l10n.scanReadyMessage,
                    )
                  : _ScanResultCard(result: _latestResult!),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.recentScans, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.recentScansSubtitle,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (_recentRecords.isEmpty)
            AppStateView(
              icon: Icons.history_toggle_off_rounded,
              title: l10n.recentScans,
              message: l10n.recentScansSubtitle,
            )
          else
            ..._recentRecords.map(
              (SchoolLifeScanRecord record) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _ScanRecordTile(record: record),
              ),
            ),
        ],
      ),
    );
  }
}

class _CameraScannerCard extends StatelessWidget {
  const _CameraScannerCard({
    required this.controller,
    required this.isSubmitting,
    required this.isScannerActive,
    required this.hasCameraPermission,
    required this.isCameraPermanentlyDenied,
    required this.cameraMessage,
    required this.onDetect,
    required this.onRetry,
    required this.onOpenSettings,
  });

  final MobileScannerController controller;
  final bool isSubmitting;
  final bool isScannerActive;
  final bool hasCameraPermission;
  final bool isCameraPermanentlyDenied;
  final String? cameraMessage;
  final void Function(BarcodeCapture capture) onDetect;
  final Future<void> Function() onRetry;
  final Future<bool> Function() onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.scanCameraTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.scanCameraInstruction,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                if (hasCameraPermission)
                  MobileScanner(
                    controller: controller,
                    onDetect: onDetect,
                    errorBuilder: (BuildContext context, MobileScannerException error) {
                      return _ScannerFallbackState(
                        message: cameraMessage ?? _messageForError(context, error.errorCode),
                        actionLabel: l10n.permissionContinue,
                        helpText: l10n.cameraReadyHelp,
                        onAction: onRetry,
                      );
                    },
                  )
                else
                  _ScannerFallbackState(
                    message: cameraMessage ?? l10n.scanCameraPermissionDenied,
                    actionLabel: isCameraPermanentlyDenied
                        ? l10n.permissionOpenSettings
                        : l10n.permissionContinue,
                    helpText: l10n.cameraReadyHelp,
                    onAction: isCameraPermanentlyDenied
                        ? () async {
                            await onOpenSettings();
                          }
                        : onRetry,
                  ),
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          Colors.black.withValues(alpha: 0.32),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.28),
                        ],
                      ),
                    ),
                  ),
                ),
                IgnorePointer(
                  child: CustomPaint(
                    painter: _ScannerFramePainter(
                      borderColor: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                Positioned(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  bottom: AppSpacing.md,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      isSubmitting
                          ? l10n.scanSubmitting
                          : (isScannerActive ? l10n.scanCameraReady : l10n.scanCameraPaused),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white,
                          ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _messageForError(BuildContext context, MobileScannerErrorCode code) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    switch (code) {
      case MobileScannerErrorCode.permissionDenied:
        return l10n.scanCameraPermissionDenied;
      case MobileScannerErrorCode.unsupported:
        return l10n.scanCameraUnavailable;
      default:
        return l10n.scanCameraUnavailable;
    }
  }
}

class _ScannerFallbackState extends StatelessWidget {
  const _ScannerFallbackState({
    required this.message,
    required this.actionLabel,
    required this.helpText,
    required this.onAction,
  });

  final String message;
  final String actionLabel;
  final String helpText;
  final Future<void> Function() onAction;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.videocam_off_rounded, size: 32, color: AppColors.error),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                helpText,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton(
                onPressed: onAction,
                child: Text(actionLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScanResultCard extends StatelessWidget {
  const _ScanResultCard({required this.result});

  final AttendanceScanResult result;

  @override
  Widget build(BuildContext context) {
    final bool success = result.record != null;
    final Color color = success ? AppColors.success : AppColors.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                success ? Icons.check_circle_outline_rounded : Icons.error_outline_rounded,
                color: color,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                AppLocalizations.of(context).backendText(result.message),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
        if (result.record != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          _ScanRecordTile(record: result.record!, dense: true),
        ],
      ],
    );
  }
}

class _ScanRecordTile extends StatelessWidget {
  const _ScanRecordTile({
    required this.record,
    this.dense = false,
  });

  final SchoolLifeScanRecord record;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Color highlight = record.status.toLowerCase() == 'late'
        ? AppColors.accent
        : AppColors.success;

    return Container(
      padding: EdgeInsets.all(dense ? AppSpacing.sm : AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: highlight.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.badge_outlined, color: highlight),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(record.studentName, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  <String>[record.classroomName, record.statusLabel]
                      .where((String value) => value.isNotEmpty)
                      .map(l10n.backendText)
                      .join(' • '),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (record.date.isNotEmpty || record.checkInAt.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 6),
                  Text(
                    <String>[
                      if (record.date.isNotEmpty) record.date,
                      if (record.checkInAt.isNotEmpty) '${l10n.checkInShort} ${record.checkInAt}',
                      if (record.checkOutAt.isNotEmpty) '${l10n.checkOutShort} ${record.checkOutAt}',
                    ].join(' | '),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerFramePainter extends CustomPainter {
  const _ScannerFramePainter({required this.borderColor});

  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect outer = Offset.zero & size;
    final Rect cutout = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.width * 0.68,
      height: size.height * 0.68,
    );
    final RRect cutoutRRect = RRect.fromRectAndRadius(cutout, const Radius.circular(28));

    final Path overlay = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(outer)
      ..addRRect(cutoutRRect);

    canvas.drawPath(
      overlay,
      Paint()..color = Colors.black.withValues(alpha: 0.18),
    );

    final Paint framePaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawRRect(cutoutRRect, framePaint);
  }

  @override
  bool shouldRepaint(covariant _ScannerFramePainter oldDelegate) {
    return oldDelegate.borderColor != borderColor;
  }
}
