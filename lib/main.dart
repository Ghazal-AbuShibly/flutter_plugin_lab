import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Plugins Lab',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const PluginHomePage(),
    );
  }
}

class PluginHomePage extends StatefulWidget {
  const PluginHomePage({super.key});

  @override
  State<PluginHomePage> createState() => _PluginHomePageState();
}

class _PluginHomePageState extends State<PluginHomePage> {
  final TextEditingController _controller = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  String _storedValue = '';
  Uint8List? _imageBytes;
  bool _simulateFailure = false;

  // Display feedback to the user
  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // URL Launcher and Challenge 2: Error handling
  Future<void> _launchURL() async {
    final url = Uri.parse('https://flutter.dev');

    try {
      if (_simulateFailure || !await launchUrl(url)) {
        _showMessage('Could not open the website. Please try again.');
      }
    } catch (e) {
      _showMessage('An error occurred while opening the website.');
    }
  }

  // Save data locally
  Future<void> _saveData() async {
    final text = _controller.text.trim();

    if (text.isEmpty) {
      _showMessage('Please enter some text.');
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = await prefs.setString('myData', text);

      _showMessage(saved ? 'Data saved successfully!' : 'Failed to save data.');
    } catch (e) {
      _showMessage('Failed to save data.');
    }
  }

  // Load saved data
  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      setState(() {
        _storedValue = prefs.getString('myData') ?? 'No Data';
      });
    } catch (e) {
      _showMessage('Failed to load data.');
    }
  }

  // Challenge 1: Pick an image from the gallery
  Future<void> _pickImage() async {
    try {
      final image = await _picker.pickImage(source: ImageSource.gallery);

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        _imageBytes = bytes;
      });
    } catch (e) {
      _showMessage('Failed to select an image.');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        title: const Text('Flutter Plugins Lab'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 550),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Explore Plugins',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
                const SizedBox(height: 20),

                // URL Launcher
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.language,
                          size: 40,
                          color: Colors.deepPurple,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'URL Launcher',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 15),
                        FilledButton.icon(
                          onPressed: _launchURL,
                          icon: const Icon(Icons.open_in_new),
                          label: const Text('Open Flutter Website'),
                        ),
                        SwitchListTile(
                          title: const Text('Simulate failure'),
                          value: _simulateFailure,
                          onChanged: (value) {
                            setState(() {
                              _simulateFailure = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // Shared Preferences
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.storage,
                          size: 40,
                          color: Colors.deepPurple,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Shared Preferences',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 15),
                        TextField(
                          controller: _controller,
                          decoration: const InputDecoration(
                            labelText: 'Enter some text',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.edit),
                          ),
                        ),
                        const SizedBox(height: 15),
                        Wrap(
                          spacing: 12,
                          runSpacing: 10,
                          children: [
                            FilledButton.icon(
                              onPressed: _saveData,
                              icon: const Icon(Icons.save),
                              label: const Text('Save Data'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _loadData,
                              icon: const Icon(Icons.download),
                              label: const Text('Load Data'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Text(
                          'Stored Value: $_storedValue',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // Image Picker
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.photo_library,
                          size: 40,
                          color: Colors.deepPurple,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Image Picker',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 15),
                        FilledButton.icon(
                          onPressed: _pickImage,
                          icon: const Icon(Icons.add_photo_alternate),
                          label: const Text('Choose Image'),
                        ),
                        const SizedBox(height: 15),
                        if (_imageBytes != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(
                              _imageBytes!,
                              height: 200,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stack) {
                                return const Text('Invalid image.');
                              },
                            ),
                          )
                        else
                          const Text('No image selected'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
