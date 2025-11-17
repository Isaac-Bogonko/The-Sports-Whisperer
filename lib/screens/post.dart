// lib/models/post.dart
class Post {
  final String id;
  final String content;
  final String userId;
  final DateTime timestamp;

  Post({
    required this.id,
    required this.content,
    required this.userId,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'content': content,
      'userId': userId,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory Post.fromMap(String id, Map<String, dynamic> map) {
    return Post(
      id: id,
      content: map['content'] ?? '',
      userId: map['userId'] ?? '',
      timestamp: DateTime.parse(map['timestamp'] ?? DateTime.now().toIso8601String()),
    );
  }
}
