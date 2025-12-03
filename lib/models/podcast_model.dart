class Podcast {
  final String id;
  final String title;
  final String publisher;
  final double rating;
  final int ratingCount;
  final String coverArtUrl;
  final String description;

  Podcast({
    required this.id,
    required this.title,
    required this.publisher,
    required this.rating,
    required this.ratingCount,
    required this.coverArtUrl,
    required this.description,
  });

  factory Podcast.fromJson(Map<String, dynamic> json) {
    return Podcast(
      id: json['id'],
      title: json['title'],
      publisher: json['publisher'],
      rating: (json['rating'] as num).toDouble(),
      ratingCount: json['ratingCount'],
      coverArtUrl: json['coverArtUrl'],
      description: json['description'],
    );
  }
}

class Episode {
  final String id;
  final String title;
  final String description;
  final String date;
  final String duration;
  final String thumbnailUrl;
  final String audioUrl;

  Episode({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.duration,
    required this.thumbnailUrl,
    required this.audioUrl,
  });

  factory Episode.fromJson(Map<String, dynamic> json) {
    return Episode(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      date: json['date'],
      duration: json['duration'] ?? '',
      thumbnailUrl: json['thumbnailUrl'],
      audioUrl: json['audioUrl'] ?? '',
    );
  }
}

class CurrentlyPlaying {
  final String title;
  final String artist;
  final String coverArtUrl;

  CurrentlyPlaying({
    required this.title,
    required this.artist,
    required this.coverArtUrl,
  });

  factory CurrentlyPlaying.fromJson(Map<String, dynamic> json) {
    return CurrentlyPlaying(
      title: json['title'],
      artist: json['artist'],
      coverArtUrl: json['coverArtUrl'],
    );
  }
}

class PodcastData {
  final Podcast podcast;
  final List<Episode> episodes;
  final CurrentlyPlaying currentlyPlaying;

  PodcastData({
    required this.podcast,
    required this.episodes,
    required this.currentlyPlaying,
  });

  factory PodcastData.fromJson(Map<String, dynamic> json) {
    return PodcastData(
      podcast: Podcast.fromJson(json['podcast']),
      episodes: (json['episodes'] as List)
          .map((e) => Episode.fromJson(e))
          .toList(),
      currentlyPlaying: CurrentlyPlaying.fromJson(json['currentlyPlaying']),
    );
  }
}
