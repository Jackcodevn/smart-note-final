import '../../data/models/attachment.dart';

class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _otp = RegExp(r'^\d{6,10}$');

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Enter your email';
    if (!_email.hasMatch(v)) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Enter a password';
    if (v.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? required(String? value, String field) =>
      (value ?? '').trim().isEmpty ? 'Enter $field' : null;

  static String? displayName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Enter a display name';
    if (v.length > 50) return 'Display name must be 50 characters or fewer';
    return null;
  }

  static String? Function(String?) confirm(String Function() original) =>
      (value) => (value ?? '') != original() ? 'Passwords do not match' : null;

  static String? notePassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Enter a note password';
    if (v.length < 4) return 'Note password must be at least 4 characters';
    return null;
  }

  static String? otp(String? value) {
    final v = value?.trim() ?? '';
    if (!_otp.hasMatch(v)) return 'Enter the code from the email';
    return null;
  }
}

/// File type / size rules for attachments and avatars.
class AttachmentRules {
  static const imageExtensions = ['jpg', 'jpeg', 'png', 'gif', 'webp'];
  static const videoExtensions = ['mp4', 'mov', 'webm', 'm4v'];
  static const fileExtensions = [
    'pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt', 'csv', 'md', 'zip'
  ];
  static const avatarExtensions = ['jpg', 'jpeg', 'png', 'webp'];

  static const maxImageBytes = 10 * 1024 * 1024;
  static const maxVideoBytes = 20 * 1024 * 1024;
  static const maxFileBytes = 20 * 1024 * 1024;
  static const maxAvatarBytes = 2 * 1024 * 1024;

  static String extensionOf(String name) {
    final i = name.lastIndexOf('.');
    return i < 0 ? '' : name.substring(i + 1).toLowerCase();
  }

  static AttachmentKind? kindOf(String name) {
    final ext = extensionOf(name);
    if (imageExtensions.contains(ext)) return AttachmentKind.image;
    if (videoExtensions.contains(ext)) return AttachmentKind.video;
    if (fileExtensions.contains(ext)) return AttachmentKind.file;
    return null;
  }

  static int maxBytesFor(AttachmentKind kind) => switch (kind) {
        AttachmentKind.image => maxImageBytes,
        AttachmentKind.video => maxVideoBytes,
        AttachmentKind.file => maxFileBytes,
      };

  /// Returns an error message, or null when the file is acceptable.
  static String? validate(String name, int sizeBytes) {
    final kind = kindOf(name);
    if (kind == null) {
      return '"$name" has an unsupported file type.';
    }
    if (sizeBytes <= 0) return '"$name" is empty.';
    final max = maxBytesFor(kind);
    if (sizeBytes > max) {
      return '"$name" is larger than ${formatBytes(max)}.';
    }
    return null;
  }

  static String? validateAvatar(String name, int sizeBytes) {
    if (!avatarExtensions.contains(extensionOf(name))) {
      return 'Avatar must be a JPG, PNG or WebP image.';
    }
    if (sizeBytes <= 0) return 'The selected image is empty.';
    if (sizeBytes > maxAvatarBytes) return 'Avatar must be 2 MB or smaller.';
    return null;
  }

  static String mimeTypeOf(String name) {
    switch (extensionOf(name)) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      case 'mp4':
      case 'm4v':
        return 'video/mp4';
      case 'mov':
        return 'video/quicktime';
      case 'webm':
        return 'video/webm';
      case 'pdf':
        return 'application/pdf';
      case 'txt':
        return 'text/plain';
      case 'md':
        return 'text/markdown';
      case 'csv':
        return 'text/csv';
      case 'zip':
        return 'application/zip';
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'xls':
        return 'application/vnd.ms-excel';
      case 'xlsx':
        return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      case 'ppt':
        return 'application/vnd.ms-powerpoint';
      case 'pptx':
        return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
      default:
        return 'application/octet-stream';
    }
  }

  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(bytes % (1024 * 1024) == 0 ? 0 : 1)} MB';
  }
}
