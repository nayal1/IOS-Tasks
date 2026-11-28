
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// One diary entry
class DiaryEntry {
  final String imagePath;
  final String caption;
  final double latitude;
  final double longitude;
  final double accuracy;
  final double altitude;
  final DateTime timestamp;

  const DiaryEntry({
    required this.imagePath,
    required this.caption,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.altitude,
    required this.timestamp,
  });

  // Convert object into a Map for JSON
  Map<String, dynamic> toJson() {
    return {
      'imagePath': imagePath,
      'caption': caption,
      'latitude': latitude,
      'longitude': longitude,
      'accuracy': accuracy,
      'altitude': altitude,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  // Convert JSON data back into an object
  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    return DiaryEntry(
      imagePath: json['imagePath'],
      caption: json['caption'],
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      accuracy: (json['accuracy'] as num).toDouble(),
      altitude: (json['altitude'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PhotoDiaryApp());
}

class PhotoDiaryApp extends StatelessWidget {
  const PhotoDiaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Narxoz Photo Journal',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F0E8),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8D735A),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF5F0E8),
          elevation: 0,
          centerTitle: true,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      home: const PhotoDiaryScreen(),
    );
  }
}

class PhotoDiaryScreen extends StatefulWidget {
  const PhotoDiaryScreen({super.key});

  @override
  State<PhotoDiaryScreen> createState() => _PhotoDiaryScreenState();
}

class _PhotoDiaryScreenState extends State<PhotoDiaryScreen> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _captionController =
      TextEditingController();

  File? _selectedImage;

  Position? _position;

  DateTime? _photoTimestamp;

  bool _isLoadingLocation = false;
  bool _isSaving = false;

  List<DiaryEntry> _entries = [];

  static const String _storageKey = 'photo_diary_entries';

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  // Load saved diary entries
  Future<void> _loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString(_storageKey);

    if (savedData == null) return;

    try {
      final List<dynamic> decodedData = jsonDecode(savedData);

      final loadedEntries = decodedData.map((item) {
        return DiaryEntry.fromJson(
          Map<String, dynamic>.from(item),
        );
      }).toList();

      if (!mounted) return;

      setState(() {
        _entries = loadedEntries;
      });
    } catch (e) {
      debugPrint('Error loading diary: $e');
    }
  }

  // Save diary entries locally as JSON
  Future<void> _saveEntries() async {
    final prefs = await SharedPreferences.getInstance();

    final encodedData = jsonEncode(
      _entries.map((entry) => entry.toJson()).toList(),
    );

    await prefs.setString(_storageKey, encodedData);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Check camera permission
  Future<bool> _checkCameraPermission() async {
    PermissionStatus status = await Permission.camera.status;

    if (status.isDenied) {
      status = await Permission.camera.request();
    }

    if (status.isGranted) return true;

    if (status.isPermanentlyDenied || status.isRestricted) {
      _showMessage(
        'Camera access is blocked. Please check app settings.',
      );

      await openAppSettings();
      return false;
    }

    _showMessage('Camera permission was denied.');
    return false;
  }

  // Open camera or gallery
  Future<void> _pickImage(ImageSource source) async {
    if (source == ImageSource.camera) {
      final hasPermission = await _checkCameraPermission();

      if (!hasPermission) return;
    }

    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1080,
      );

      if (pickedFile == null) return;

      // Copy image into permanent app storage
      final directory = await getApplicationDocumentsDirectory();

      final fileName =
          'photo_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final savedFile = await File(pickedFile.path).copy(
        '${directory.path}/$fileName',
      );

      if (!mounted) return;

      setState(() {
        _selectedImage = savedFile;
        _photoTimestamp = DateTime.now();
        _position = null;
      });

      // Automatically fetch GPS after selecting a photo
      await _fetchLocation();
    } catch (e) {
      _showMessage('Could not select the image: $e');
    }
  }

  // Show camera/gallery selection
  void _showImageSourceOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Pick from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Get current GPS location
  Future<void> _fetchLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      // Check whether GPS is enabled
      bool serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        if (mounted) {
          await showDialog(
            context: context,
            builder: (dialogContext) {
              return AlertDialog(
                title: const Text('Location is disabled'),
                content: const Text(
                  'Please enable GPS in your device settings.',
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () async {
                      Navigator.pop(dialogContext);
                      await Geolocator.openLocationSettings();
                    },
                    child: const Text('Open Settings'),
                  ),
                ],
              );
            },
          );
        }

        return;
      }

      // Check location permission
      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        _showMessage('Location permission was denied.');
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        _showMessage(
          'Location access is blocked. Please enable it in settings.',
        );

        await Geolocator.openAppSettings();
        return;
      }

      // Get current position
      final Position currentPosition =
          await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      setState(() {
        _position = currentPosition;
      });
    } catch (e) {
      _showMessage('Could not get GPS location: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
        });
      }
    }
  }

  // Save current photo and its metadata
  Future<void> _saveEntry() async {
    if (_selectedImage == null) {
      _showMessage('Please select or take a photo first.');
      return;
    }

    if (_position == null) {
      _showMessage('Please fetch your GPS location first.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final entry = DiaryEntry(
        imagePath: _selectedImage!.path,
        caption: _captionController.text.trim().isEmpty
            ? 'Untitled Moment'
            : _captionController.text.trim(),
        latitude: _position!.latitude,
        longitude: _position!.longitude,
        accuracy: _position!.accuracy,
        altitude: _position!.altitude,
        timestamp: _photoTimestamp ?? DateTime.now(),
      );

      setState(() {
        _entries.insert(0, entry);
      });

      await _saveEntries();

      if (!mounted) return;

      setState(() {
        _selectedImage = null;
        _position = null;
        _photoTimestamp = null;
        _captionController.clear();
      });

      _showMessage('Entry saved to your diary!');
    } catch (e) {
      _showMessage('Could not save entry: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  String _formatDate(DateTime date) {
    final localDate = date.toLocal();

    String twoDigits(int value) =>
        value.toString().padLeft(2, '0');

    return '${localDate.year}-${twoDigits(localDate.month)}-'
        '${twoDigits(localDate.day)} '
        '${twoDigits(localDate.hour)}:'
        '${twoDigits(localDate.minute)}:'
        '${twoDigits(localDate.second)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '📸 Narxoz Photo Journal',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF5D4938),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Photo preview
              Container(
                height: 220,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8DED0),
                  borderRadius: BorderRadius.circular(18),
                ),
                clipBehavior: Clip.antiAlias,
                child: _selectedImage == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.camera_alt_outlined,
                            size: 65,
                            color: Color(0xFF9A826B),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Your photo will appear here',
                            style: TextStyle(
                              color: Color(0xFF806B56),
                            ),
                          ),
                        ],
                      )
                    : Image.file(
                        _selectedImage!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
              ),

              const SizedBox(height: 18),

              // GPS information
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '📍 Location Information',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      if (_isLoadingLocation)
                        const Center(
                          child: CircularProgressIndicator(),
                        )
                      else if (_position != null) ...[
                        Text(
                          'Latitude: ${_position!.latitude.toStringAsFixed(6)}',
                        ),
                        Text(
                          'Longitude: ${_position!.longitude.toStringAsFixed(6)}',
                        ),
                        Text(
                          'Accuracy: ± ${_position!.accuracy.toStringAsFixed(1)} m',
                        ),
                        Text(
                          'Altitude: ${_position!.altitude.toStringAsFixed(1)} m',
                        ),
                      ] else
                        const Text(
                          'GPS location has not been fetched yet.',
                          style: TextStyle(color: Colors.grey),
                        ),

                      const SizedBox(height: 8),

                      Text(
                        'Timestamp: ${_formatDate(_photoTimestamp ?? DateTime.now())}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Camera and gallery buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _pickImage(ImageSource.camera);
                      },
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Take Photo'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _pickImage(ImageSource.gallery);
                      },
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Gallery'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // GPS button
              OutlinedButton.icon(
                onPressed: _isLoadingLocation
                    ? null
                    : _fetchLocation,
                icon: const Icon(Icons.location_on),
                label: const Text('Fetch Current GPS Location'),
              ),

              const SizedBox(height: 18),

              // Caption field
              const Text(
                '📝 Caption',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              TextField(
                controller: _captionController,
                decoration: InputDecoration(
                  hintText: 'Describe this moment...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Save button
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _saveEntry,
                icon: const Icon(Icons.save),
                label: Text(
                  _isSaving ? 'Saving...' : 'SAVE ENTRY TO DIARY',
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: const Color(0xFF8D735A),
                  foregroundColor: Colors.white,
                ),
              ),

              const SizedBox(height: 28),

              // Diary feed
              Text(
                '📜 Diary Entries (${_entries.length})',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF5D4938),
                ),
              ),

              const SizedBox(height: 10),

              if (_entries.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'No diary entries yet. Capture your first moment!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _entries.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final entry = _entries[index];

                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(10),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(
                            File(entry.imagePath),
                            width: 75,
                            height: 75,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const SizedBox(
                                width: 75,
                                height: 75,
                                child: Icon(Icons.broken_image),
                              );
                            },
                          ),
                        ),
                        title: Text(
                          entry.caption,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${entry.latitude.toStringAsFixed(4)}° N, '
                              '${entry.longitude.toStringAsFixed(4)}° E',
                            ),
                            Text(
                              _formatDate(entry.timestamp),
                              style: const TextStyle(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
