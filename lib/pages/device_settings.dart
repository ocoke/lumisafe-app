import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lumisafe_app/types.dart';

class DeviceSettingsScreen extends StatefulWidget {
  const DeviceSettingsScreen({super.key});

  @override
  State<DeviceSettingsScreen> createState() => _DeviceSettingsScreenState();
}

class _DeviceSettingsScreenState extends State<DeviceSettingsScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  late String _deviceId;
  late String _deviceName;

  bool _poseUseRoi = false;
  double _poseRoiConf = 30;
  RangeValues _poseDepthRange = const RangeValues(300, 3000);
  bool _poseNoRotate = true;
  double _fallThreshold = 0.7;
  double _fallHeatmapThresh = 0.3;

  static const double _depthMin = 0;
  static const double _depthMax = 4000;
  static const List<double> _fallThresholdOptions = [
    0.5,
    0.65,
    0.75,
    0.9,
    0.95
  ];
  static const List<String> _fallThresholdWordOptions = [
    "High",
    "Medium-High",
    "Medium",
    "Medium-Low",
    "Low"
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initStateFromArgs();
    });
  }

  Future<void> _initStateFromArgs() async {
    final args =
        ModalRoute.of(context)!.settings.arguments as DeviceSettingsArguments;
    _deviceId = args.deviceId;
    _deviceName = args.deviceName;
    await _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final snapshot = await _db.collection('devices').doc(_deviceId).get();
      final data = snapshot.data();
      final settings =
          (data?['settings'] as Map<String, dynamic>?) ?? <String, dynamic>{};

      setState(() {
        _poseUseRoi = (settings['POSE_USE_ROI'] ?? false) == true;
        _poseRoiConf = (settings['POSE_ROI_CONF'] ?? 30).toDouble();
        final depthMin = (settings['POSE_ROI_DEPTH_MIN'] ?? 300).toDouble();
        final depthMax = (settings['POSE_ROI_DEPTH_MAX'] ?? 3000).toDouble();
        _poseDepthRange = RangeValues(
          depthMin.clamp(_depthMin, _depthMax),
          depthMax.clamp(_depthMin, _depthMax),
        );
        _poseNoRotate = (settings['POSE_NO_ROTATE'] ?? true) == true;
        _fallThreshold =
            ((settings['FALL_THRESHOLD'] ?? 0.7) as num).toDouble();
        _fallHeatmapThresh =
            ((settings['FALL_MODEL_HEATMAP_THRESH'] ?? 0.3) as num).toDouble();
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Unable to load device settings. Pull to retry.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveSettings() async {
    setState(() {
      _isSaving = true;
    });

    try {
      final payload = {
        'settings': {
          'POSE_USE_ROI': _poseUseRoi,
          'POSE_ROI_CONF': _poseRoiConf.round(),
          'POSE_ROI_DEPTH_MIN': _poseDepthRange.start.round(),
          'POSE_ROI_DEPTH_MAX': _poseDepthRange.end.round(),
          'POSE_NO_ROTATE': _poseNoRotate,
          'FALL_THRESHOLD': _fallThreshold,
          'FALL_MODEL_HEATMAP_THRESH': double.parse(
              _fallHeatmapThresh.toStringAsFixed(2)), // keep precision sane
        }
      };

      await _db
          .collection('devices')
          .doc(_deviceId)
          .set(payload, SetOptions(merge: true));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Settings saved'),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to save settings right now. Please try again.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Device Settings · $_deviceName'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadSettings,
          child: _isLoading
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 200),
                    Center(child: CircularProgressIndicator()),
                  ],
                )
              : ListView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  children: [
                    if (_errorMessage != null) ...[
                      _ErrorBanner(message: _errorMessage!),
                      const SizedBox(height: 16),
                    ],
                    _buildBoolTile(
                      title: 'Use Region of Interest',
                      subtitle:
                          'Limits pose detection to a configured zone for better accuracy.',
                      value: _poseUseRoi,
                      onChanged: (value) => setState(() => _poseUseRoi = value),
                    ),
                    const SizedBox(height: 16),
                    _buildSliderTile(
                      title: 'ROI Pose Confidence',
                      subtitle: 'Minimum confidence before pose is considered.',
                      value: _poseRoiConf,
                      min: 0,
                      max: 100,
                      divisions: 20,
                      displayValue: '${_poseRoiConf.round()}%',
                      onChanged: (value) =>
                          setState(() => _poseRoiConf = value),
                    ),
                    const SizedBox(height: 16),
                    _buildRangeTile(),
                    const SizedBox(height: 16),
                    _buildBoolTile(
                      title: 'Rotate Device',
                      subtitle:
                          'Allow the device to be rotated for an upside-down installation.',
                      value: !_poseNoRotate,
                      onChanged: (value) =>
                          setState(() => _poseNoRotate = !value),
                    ),
                    const SizedBox(height: 16),
                    _buildFallThresholdChoices(),
                    const SizedBox(height: 16),
                    _buildSliderTile(
                      title: 'Pose Confidence Threshold',
                      subtitle:
                          'Controls the minimum confidence score for pose model required to trigger a fall.',
                      value: _fallHeatmapThresh,
                      min: 0.1,
                      max: 0.9,
                      divisions: 16,
                      displayValue:
                          _fallHeatmapThresh.toStringAsFixed(2).toString(),
                      onChanged: (value) =>
                          setState(() => _fallHeatmapThresh = value),
                    ),
                    const SizedBox(height: 32),
                    FilledButton.icon(
                      onPressed: _isSaving ? null : _saveSettings,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save),
                      label: const Text('Save changes'),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildBoolTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Card(
      elevation: 0,
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(subtitle),
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildSliderTile({
    required String title,
    required String subtitle,
    required double value,
    required double min,
    required double max,
    int? divisions,
    required String displayValue,
    required ValueChanged<double> onChanged,
  }) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: 220,
                  child: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(displayValue,
                    style: const TextStyle(fontWeight: FontWeight.w500)),
              ],
            ),
            const SizedBox(height: 4),
            Text(subtitle),
            Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              label: displayValue,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRangeTile() {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Depth Window',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${_poseDepthRange.start.round()}mm – ${_poseDepthRange.end.round()}mm',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
                'Defines the near/far boundaries for pose tracking of the region of interest.'),
            RangeSlider(
              min: _depthMin,
              max: _depthMax,
              divisions: 40,
              labels: RangeLabels(
                '${_poseDepthRange.start.round()}',
                '${_poseDepthRange.end.round()}',
              ),
              values: _poseDepthRange,
              onChanged: (values) {
                setState(() {
                  if (values.end - values.start < 200) {
                    final mid = (values.start + values.end) / 2;
                    _poseDepthRange = RangeValues(mid - 100, mid + 100);
                  } else {
                    _poseDepthRange = values;
                  }
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallThresholdChoices() {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Fall Detection Sensitivity',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tune how sensitive the machine-learning model is for fall detection. If you notice too many false alarms, consider lowering the sensitivity.',
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children:
                  List<Widget>.generate(_fallThresholdOptions.length, (index) {
                final value = _fallThresholdOptions[index];
                final isSelected = _fallThreshold == value;
                return ChoiceChip(
                  label: Text(_fallThresholdWordOptions[index]),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() {
                      _fallThreshold = value;
                    });
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: scheme.errorContainer,
      ),
      child: Text(
        message,
        style: TextStyle(
          color: scheme.onErrorContainer,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
