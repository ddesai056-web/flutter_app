class ResumeModel {
  final int resumeId;
  final String fileName;
  final String fileType;
  final int fileSizeBytes;
  final double? atsScore;
  final bool isPrimary;
  final String uploadedAt;
  final String? previewUrl;
  final String? downloadUrl;

  ResumeModel({
    required this.resumeId,
    required this.fileName,
    required this.fileType,
    required this.fileSizeBytes,
    this.atsScore,
    required this.isPrimary,
    required this.uploadedAt,
    this.previewUrl,
    this.downloadUrl,
  });

  String get formattedSize {
    if (fileSizeBytes < 1024) return '$fileSizeBytes B';
    if (fileSizeBytes < 1024 * 1024) return '${(fileSizeBytes / 1024).toStringAsFixed(1)} KB';
    return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  factory ResumeModel.fromJson(Map<String, dynamic> json) {
    return ResumeModel(
      resumeId: json['resume_id'] ?? 0,
      fileName: json['file_name'] ?? 'Resume',
      fileType: json['file_type'] ?? 'pdf',
      fileSizeBytes: json['file_size_bytes'] ?? 0,
      atsScore: json['ats_score'] is num ? (json['ats_score'] as num).toDouble() : null,
      isPrimary: json['is_primary'] ?? false,
      uploadedAt: json['uploaded_at'] ?? '',
      previewUrl: json['preview_url'],
      downloadUrl: json['download_url'],
    );
  }
}
