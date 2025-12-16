import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../settings/services/farmer_service.dart';
import 'package:geolocator/geolocator.dart';
import '../providers/drone_survey_provider.dart';
import '../widgets/drone_button.dart';

class StartSurveyScreen extends StatefulWidget {
  const StartSurveyScreen({Key? key}) : super(key: key);

  @override
  State<StartSurveyScreen> createState() => _StartSurveyScreenState();
}

class _StartSurveyScreenState extends State<StartSurveyScreen> {
  final _farmerIdController = TextEditingController();
  final _locationController = TextEditingController();
  String _localSurveyRef = '';

  @override
  void initState() {
    super.initState();
    // Prefill farmer id if saved
    FarmerService.getFarmerId()
        .then((id) {
          if (id != null && mounted) {
            _farmerIdController.text = id.toString();
          }
        })
        .catchError((_) {});
  }

  Future<void> _getLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Location permission denied')),
            );
          }
          return;
        }
      }

      final position = await Geolocator.getCurrentPosition();
      setState(() {
        _locationController.text =
            '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to get location: $e')));
      }
    }
  }

  Future<void> _startSurvey() async {
    final provider = context.read<DroneSurveyProvider>();

    // Resolve farmer id from input or stored preferences
    int? farmerId;
    final input = _farmerIdController.text.trim();
    if (input.isNotEmpty) {
      farmerId = int.tryParse(input);
    }
    if (farmerId == null) {
      // Try to load saved farmer id
      try {
        final id = await FarmerService.getFarmerId();
        farmerId = id;
      } catch (_) {
        farmerId = null;
      }
    }

    if (farmerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid Farmer ID')),
      );
      return;
    }

    try {
      // Set current farmer in provider (loads farmer details)
      await provider.setFarmer(farmerId);

      // Generate a local survey reference for user visibility
      _localSurveyRef = 'S-${DateTime.now().millisecondsSinceEpoch}';

      // store local ref in provider for downstream screens
      provider.setLocalSurveyRef(_localSurveyRef);

      // Start survey on backend
      await provider.startSurvey(
        farmerId,
        landLocation: _locationController.text.isNotEmpty
            ? _locationController.text
            : null,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Survey started (${_localSurveyRef}) - ID: ${provider.currentSurvey?.id ?? 'N/A'}',
            ),
          ),
        );
        Navigator.pushReplacementNamed(context, '/drone-upload-topview');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  void dispose() {
    _farmerIdController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Start New Survey'),
        backgroundColor: const Color(0xFF2E7D32),
      ),
      body: Consumer<DroneSurveyProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _farmerIdController,
                  decoration: const InputDecoration(
                    labelText: 'Farmer ID *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.badge),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _locationController,
                  decoration: InputDecoration(
                    labelText: 'Farm Location',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.location_on),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.my_location),
                      onPressed: _getLocation,
                      tooltip: 'Get current location',
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                DroneButton(
                  text: 'Start Survey',
                  onPressed: provider.isLoading ? null : _startSurvey,
                  isLoading: provider.isLoading,
                  icon: Icons.play_arrow,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
