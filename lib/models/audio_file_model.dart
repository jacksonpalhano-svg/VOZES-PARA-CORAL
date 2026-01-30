// Modelo de Arquivo de Áudio
// Criador: Jackson Palhano Santos Gomes

class AudioFileModel {
  final String id;
  final String userId;
  final String originalFileName;
  final String? customFileName;
  final int quality;
  final DateTime createdAt;
  final AudioProcessingStatus status;
  final List<VocalTrack> tracks;

  AudioFileModel({
    required this.id,
    required this.userId,
    required this.originalFileName,
    this.customFileName,
    required this.quality,
    required this.createdAt,
    required this.status,
    required this.tracks,
  });

  factory AudioFileModel.fromJson(Map<String, dynamic> json) {
    return AudioFileModel(
      id: json['id'],
      userId: json['userId'],
      originalFileName: json['originalFileName'],
      customFileName: json['customFileName'],
      quality: json['quality'],
      createdAt: DateTime.parse(json['createdAt']),
      status: AudioProcessingStatus.values.firstWhere(
        (e) => e.toString() == json['status'],
      ),
      tracks: (json['tracks'] as List)
          .map((track) => VocalTrack.fromJson(track))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'originalFileName': originalFileName,
      'customFileName': customFileName,
      'quality': quality,
      'createdAt': createdAt.toIso8601String(),
      'status': status.toString(),
      'tracks': tracks.map((track) => track.toJson()).toList(),
    };
  }
}

enum AudioProcessingStatus {
  pending,
  processing,
  completed,
  failed,
}

class VocalTrack {
  final String id;
  final VocalType type;
  final String fileName;
  final String downloadUrl;
  final int fileSizeBytes;

  VocalTrack({
    required this.id,
    required this.type,
    required this.fileName,
    required this.downloadUrl,
    required this.fileSizeBytes,
  });

  factory VocalTrack.fromJson(Map<String, dynamic> json) {
    return VocalTrack(
      id: json['id'],
      type: VocalType.values.firstWhere(
        (e) => e.toString() == json['type'],
      ),
      fileName: json['fileName'],
      downloadUrl: json['downloadUrl'],
      fileSizeBytes: json['fileSizeBytes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.toString(),
      'fileName': fileName,
      'downloadUrl': downloadUrl,
      'fileSizeBytes': fileSizeBytes,
    };
  }
}

enum VocalType {
  soprano,
  contralto,
  tenor,
  mezzo,
}
