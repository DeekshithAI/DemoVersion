import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:final_version/features/settings/services/farmer_service.dart';
import 'package:final_version/features/settings/services/farmer_api_service.dart';
import 'package:final_version/core/theme/app_colors.dart';
import 'package:final_version/core/theme/app_text_styles.dart';
import 'package:final_version/l10n/app_localizations.dart';
import 'package:final_version/shared/widgets/custom_button.dart';

class FarmDetailsScreen extends StatefulWidget {
  const FarmDetailsScreen({super.key});

  @override
  State<FarmDetailsScreen> createState() => _FarmDetailsScreenState();
}

class _FarmDetailsScreenState extends State<FarmDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _landAreaController = TextEditingController();
  final _noCropsController = TextEditingController();
  final _locationController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  String? _selectedCropType;
  DateTime? _expectedYieldDate;

  final List<String> _cropTypeKeys = ['coconut', 'palm', 'banana'];

  @override
  void dispose() {
    _landAreaController.dispose();
    _noCropsController.dispose();
    _locationController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveFarmDetails() async {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text.trim();
      final phone = _phoneController.text.trim();

      // Create or fetch farmer from backend
      try {
        final api = FarmerApiService();
        final res = await api.createFarmer(
          name: name,
          phone: phone.isEmpty ? null : phone,
        );
        final farmerId = res['id'] as int;
        // Persist farmer info locally
        await FarmerService.setFarmerData(
          farmerId: farmerId,
          name: name,
          phone: phone,
        );
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to save farmer: ${e.toString()}')),
          );
        }
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('landArea', _landAreaController.text);
      await prefs.setString('cropType', _selectedCropType ?? '');
      await prefs.setString('noCrops', _noCropsController.text);
      await prefs.setString(
        'expectedYieldDate',
        _expectedYieldDate?.toIso8601String() ?? '',
      );
      await prefs.setString('location', _locationController.text);

      // Also persist name/phone locally for profile display
      await prefs.setString('userName', _nameController.text.trim());
      await prefs.setString('phone', _phoneController.text.trim());

      if (mounted) {
        Navigator.pushNamed(context, '/crop-selection');
      }
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() {
        _expectedYieldDate = date;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.colorBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(l10n.farmDetails, style: AppTextStyles.h3),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Card(
            color: AppColors.colorCard,
            elevation: 6,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.farmIntro, style: AppTextStyles.h3),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Farmer Name',
                        prefixIcon: const Icon(
                          Icons.person,
                          color: AppColors.colorPrimary,
                        ),
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'Phone Number',
                        prefixIcon: const Icon(
                          Icons.phone,
                          color: AppColors.colorPrimary,
                        ),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _landAreaController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.landAreaLabel,
                        prefixIcon: const Icon(
                          Icons.terrain,
                          color: AppColors.colorPrimary,
                        ),
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l10n.landAreaRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCropType,
                      decoration: InputDecoration(
                        labelText: l10n.cropType,
                        prefixIcon: const Icon(
                          Icons.agriculture,
                          color: AppColors.colorPrimary,
                        ),
                        border: const OutlineInputBorder(),
                      ),
                      items: _cropTypeKeys.map((crop) {
                        return DropdownMenuItem(
                          value: crop,
                          child: Text(_getCropLabel(crop, l10n)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedCropType = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l10n.cropTypeRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _noCropsController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.numberOfCropsLabel,
                        prefixIcon: const Icon(
                          Icons.list,
                          color: AppColors.colorPrimary,
                        ),
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l10n.numberOfCropsRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: _pickDate,
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: l10n.expectedYieldDate,
                          prefixIcon: const Icon(
                            Icons.calendar_today,
                            color: AppColors.colorPrimary,
                          ),
                          border: const OutlineInputBorder(),
                        ),
                        child: Text(
                          _expectedYieldDate == null
                              ? l10n.selectDate
                              : '${_expectedYieldDate!.day}/${_expectedYieldDate!.month}/${_expectedYieldDate!.year}',
                          style: _expectedYieldDate == null
                              ? AppTextStyles.bodyLarge.copyWith(
                                  color: AppColors.iconGray,
                                )
                              : AppTextStyles.bodyLarge,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _locationController,
                      decoration: InputDecoration(
                        labelText: l10n.location,
                        prefixIcon: const Icon(
                          Icons.location_on,
                          color: AppColors.colorPrimary,
                        ),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.gps_fixed),
                          onPressed: () {
                            _locationController.text = l10n.currentGpsLocation;
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l10n.locationRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),
                    CustomButton(
                      text: l10n.continueButton,
                      onPressed: _saveFarmDetails,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _getCropLabel(String key, AppLocalizations l10n) {
    switch (key) {
      case 'rice':
        return l10n.cropRice;
      case 'wheat':
        return l10n.cropWheat;
      case 'corn':
        return l10n.cropCorn;
      case 'coconut':
        return l10n.cropCoconut;
      case 'palm':
        return l10n.cropPalm;
      case 'banana':
        return l10n.cropBanana;
      default:
        return key;
    }
  }
}
