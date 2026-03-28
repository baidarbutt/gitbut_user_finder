import 'package:flutter/material.dart';
import 'package:gitbut_user_finder/models/git_hub_users_model.dart';
import 'package:gitbut_user_finder/services/github_services.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GitHub User Finder',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const GithubUserScreen(),
    );
  }
}

class GithubUserScreen extends StatefulWidget {
  const GithubUserScreen({Key? key}) : super(key: key);

  @override
  State<GithubUserScreen> createState() => _GithubUserScreenState();
}

class _GithubUserScreenState extends State<GithubUserScreen> {
  final TextEditingController _usernameController = TextEditingController();
  GithubUser? _user;
  bool _isLoading = false;
  String? _errorMessage;

  // Function to fetch user
  void _fetchUser() async {
    final username = _usernameController.text.trim();

    if (username.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a GitHub username')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _user = null;
    });

    try {
      final user = await GithubService.getUserByUsername(username);
      setState(() {
        _user = user;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  // Function to open GitHub profile
  void _openGithubProfile() async {
    if (_user != null) {
      final url = _user!.profileUrl;
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open GitHub profile')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GitHub User Finder'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Search Box
              TextField(
                controller: _usernameController,
                decoration: InputDecoration(
                  hintText: 'Enter GitHub username (e.g., torvalds)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: _fetchUser,
                  ),
                ),
                onSubmitted: (_) => _fetchUser(),
              ),
              const SizedBox(height: 20),

              // Loading State
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Searching for user...'),
                    ],
                  ),
                ),

              // Error State
              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    border: Border.all(color: Colors.red),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.error, color: Colors.red, size: 40),
                      const SizedBox(height: 8),
                      Text(
                        'Error: $_errorMessage',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ),

              // User Data
              if (_user != null && !_isLoading)
                Column(
                  children: [
                    // Avatar Image
                    CircleAvatar(
                      radius: 60,
                      backgroundImage: NetworkImage(_user!.avatarUrl),
                      onBackgroundImageError: (exception, stackTrace) {
                        print('Error loading image: $exception');
                      },
                    ),
                    const SizedBox(height: 16),

                    // Username
                    Text(
                      _user!.login,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    // Full Name
                    if (_user!.name != null)
                      Text(
                        _user!.name!,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),

                    const SizedBox(height: 12),

                    // Bio
                    if (_user!.bio != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          _user!.bio!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),

                    // Location
                    if (_user!.location != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 16,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _user!.location!,
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 20),

                    // Stats Card
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            // Repositories
                            Column(
                              children: [
                                const Icon(Icons.code, size: 32),
                                const SizedBox(height: 8),
                                Text(
                                  '${_user!.publicRepos}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Text('Repos'),
                              ],
                            ),

                            // Followers
                            Column(
                              children: [
                                const Icon(Icons.people, size: 32),
                                const SizedBox(height: 8),
                                Text(
                                  '${_formatNumber(_user!.followers)}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Text('Followers'),
                              ],
                            ),

                            // Following
                            Column(
                              children: [
                                const Icon(Icons.person_add, size: 32),
                                const SizedBox(height: 8),
                                Text(
                                  '${_user!.following}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Text('Following'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Visit GitHub Button
                    ElevatedButton.icon(
                      onPressed: _openGithubProfile,
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Visit GitHub Profile'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),

              // Empty State
              if (_user == null && !_isLoading && _errorMessage == null)
                Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.person_search,
                        size: 80,
                        color: Colors.grey.shade300,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Search for a GitHub user to see their profile',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper function to format large numbers
  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    } else {
      return '$number';
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }
}
