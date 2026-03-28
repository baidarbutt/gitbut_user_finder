class GithubUser {
  final String login; // Username: "torvalds"
  final String? name; // Full name: "Linus Torvalds"
  final String avatarUrl; // Profile picture URL
  final String? bio; // Bio/description
  final String? location; // Location: "Portland, OR"
  final int publicRepos; // Number of public repositories
  final int followers; // Number of followers
  final int following; // Number of people following
  final String profileUrl; // GitHub profile URL

  GithubUser({
    required this.login,
    this.name,
    required this.avatarUrl,
    this.bio,
    this.location,
    required this.publicRepos,
    required this.followers,
    required this.following,
    required this.profileUrl,
  });

  // Convert JSON to GithubUser object
  factory GithubUser.fromJson(Map<String, dynamic> json) {
    return GithubUser(
      login: json['login'] ?? 'Unknown',
      name: json['name'],
      avatarUrl: json['avatar_url'] ?? '',
      bio: json['bio'],
      location: json['location'],
      publicRepos: json['public_repos'] ?? 0,
      followers: json['followers'] ?? 0,
      following: json['following'] ?? 0,
      profileUrl: json['html_url'] ?? '',
    );
  }
}
