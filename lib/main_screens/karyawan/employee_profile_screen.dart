import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../utils/theme/app_theme.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/permission_service.dart';
import '../../data/services/upload_service.dart';
import '../../data/services/location_service.dart';
import '../../restapi.dart';
import '../../config.dart';

class EmployeeProfileScreen extends StatefulWidget {
  const EmployeeProfileScreen({super.key});

  @override
  State<EmployeeProfileScreen> createState() => _EmployeeProfileScreenState();
}

class _EmployeeProfileScreenState extends State<EmployeeProfileScreen> {
  final AuthService _authService = AuthService();
  final PermissionService _permission = PermissionService();
  final UploadService _uploadService = UploadService();
  final DataService _api = DataService();
  final ImagePicker _picker = ImagePicker();
  final LocationService _locationService = LocationService();

  String _name = 'Karyawan';
  String _nip = 'EMP-00001';
  String _email = 'employee@email.com';
  String _phone = '-';
  String _division = '-';
  String _position = '-';
  String _office = '-';
  String? _profileImageUrl;
  String? _employeeId;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = _authService.currentUser;
    if (user == null) return;
    final emp = await _authService.fetchEmployeeByEmail(user.email ?? '');
    if (emp != null) {
      // Fetch location name if locationId exists
      String officeName = '-';
      final locationId = emp['locationId'] ?? emp['location_id'];
      if (locationId != null && locationId.toString().isNotEmpty) {
        try {
          final locations = await _locationService.fetchAllLocations();
          final location = locations
              .where((l) => l.id == locationId.toString())
              .toList();
          if (location.isNotEmpty) {
            officeName = location.first.name;
          }
        } catch (e) {
          debugPrint('Error fetching location: $e');
        }
      }

      setState(() {
        _name = emp['name'] ?? emp['nama'] ?? _name;
        _nip = emp['nip'] ?? emp['id'] ?? _nip;
        _email = (emp['email'] ?? user.email ?? _email).toString();
        _phone = emp['phone'] ?? _phone;
        _division = emp['division'] ?? emp['divisi'] ?? _division;
        _position = emp['position'] ?? emp['jabatan'] ?? _position;
        _office = officeName;
        _profileImageUrl = emp['photo'];
        _employeeId = emp['id']?.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          // Photo Profile Section
          Stack(
            alignment: Alignment.center,
            children: [
              CircleAvatar(
                radius: 55,
                backgroundColor: AppColors.primary.withOpacity(0.1),
                backgroundImage: _profileImageUrl != null
                    ? NetworkImage(_profileImageUrl!)
                    : null,
                child: _profileImageUrl == null
                    ? Text(
                        _name.isNotEmpty ? _name[0].toUpperCase() : 'K',
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      )
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 8,
                child: GestureDetector(
                  onTap: () async {
                    if (_employeeId == null || _employeeId!.isEmpty) {
                      await _loadUser();
                      if (_employeeId == null || _employeeId!.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Employee ID tidak ditemukan'),
                          ),
                        );
                        return;
                      }
                    }

                    // Skip permission check on web
                    if (!kIsWeb) {
                      try {
                        final can = await _permission.requestAllForUpload();
                        if (!can) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Izin diperlukan untuk upload foto',
                              ),
                            ),
                          );
                          return;
                        }
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error permission: $e')),
                        );
                        return;
                      }
                    }

                    await _showPhotoSourceOptions();
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(
                      Icons.camera_alt,
                      size: 22,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(_position, style: TextStyle(color: Colors.grey.shade600)),
          const SizedBox(height: 24),
          _buildInfoRow('NIP / ID', _nip),
          _buildInfoRow('Email', _email),
          _buildInfoRowWithEdit('No. Telepon', _phone, _editPhone),
          _buildInfoRow('Divisi', _division),
          _buildInfoRow('Jabatan', _position),
          _buildInfoRow('Lokasi Kantor', _office),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () async {
              await _authService.signOut();
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (r) => false,
              );
            },
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
          ),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRowWithEdit(
    String label,
    String value,
    VoidCallback onEdit,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
          ),
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onEdit,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(
                      Icons.edit,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showPhotoSourceOptions() async {
    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Pilih Sumber Foto',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: AppColors.primary),
                title: const Text('Kamera'),
                onTap: () {
                  Navigator.pop(context);
                  _uploadPhoto(source: ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library,
                  color: AppColors.primary,
                ),
                title: const Text('Galeri'),
                onTap: () {
                  Navigator.pop(context);
                  _uploadPhoto(source: ImageSource.gallery);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _uploadPhoto({ImageSource source = ImageSource.gallery}) async {
    if (_employeeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Employee ID tidak ditemukan')),
      );
      return;
    }

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      print('=== UPLOAD STARTED ===');
      print('Employee ID: $_employeeId');
      print('Source: $source');
      print('Running on web: $kIsWeb');

      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );

      if (picked == null) {
        print('User cancelled picker');
        Navigator.pop(context);
        return;
      }

      print('File picked: ${picked.path}');
      print('File name: ${picked.name}');

      // Upload using XFile directly (works on web and mobile)
      print('Starting upload using XFile...');
      final uploadResult = await _uploadService.uploadEmployeeXFile(
        _employeeId!,
        picked,
      );
      print('Upload result: $uploadResult');

      // Construct photo URL
      final photoUrl =
          '${baseUrlClockonFileEmployee}$_employeeId/${picked.name}';
      print('Photo URL constructed: $photoUrl');

      // Update employee record with photo URL
      print('Updating database...');
      await _api.updateId(
        'photo',
        photoUrl,
        token,
        project,
        'employee',
        appid,
        _employeeId!,
      );
      print('Database updated');

      // Reload user data
      print('Reloading user data...');
      await _loadUser();
      print('User data reloaded');

      Navigator.pop(context); // Close loading

      print('=== UPLOAD SUCCESS ===');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto profil berhasil diperbarui'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e, stackTrace) {
      print('=== UPLOAD FAILED ===');
      print('ERROR: $e');
      print('STACKTRACE: $stackTrace');
      Navigator.pop(context); // Close loading
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Upload gagal: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  Future<void> _editPhone() async {
    final phoneController = TextEditingController(text: _phone);

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit No. Telepon'),
        content: TextField(
          controller: phoneController,
          decoration: const InputDecoration(labelText: 'No. Telepon'),
          keyboardType: TextInputType.phone,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_employeeId == null || _employeeId!.isEmpty) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Employee ID tidak ditemukan')),
                );
                return;
              }

              await _api.updateId(
                'phone',
                phoneController.text.trim(),
                token,
                project,
                'employee',
                appid,
                _employeeId!,
              );

              setState(() {
                _phone = phoneController.text.trim();
              });

              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('No. Telepon berhasil diperbarui'),
                ),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}
