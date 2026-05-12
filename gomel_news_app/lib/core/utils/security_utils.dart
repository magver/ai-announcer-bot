/// Security utilities for the application
import 'dart:convert';
import 'package:crypto/crypto.dart';

/// Security helper class providing various security utilities
class SecurityUtils {
  /// Sanitize HTML content to prevent XSS attacks
  static String sanitizeHtml(String html) {
    // Remove script tags and their content
    final scriptRegex = RegExp(r'<script\b[^>]*>(.*?)</script>', caseSensitive: false, multiLine: true);
    String sanitized = html.replaceAll(scriptRegex, '');
    
    // Remove javascript: URLs
    final jsUrlRegex = RegExp(r'javascript:', caseSensitive: false);
    sanitized = sanitized.replaceAll(jsUrlRegex, '');
    
    // Remove on* event handlers
    final eventHandlerRegex = RegExp(r'\s+on\w+\s*=\s*["\'][^"\']*["\']', caseSensitive: false);
    sanitized = sanitized.replaceAll(eventHandlerRegex, '');
    
    // Remove iframe tags
    final iframeRegex = RegExp(r'<iframe\b[^>]*>(.*?)</iframe>', caseSensitive: false, multiLine: true);
    sanitized = sanitized.replaceAll(iframeRegex, '');
    
    return sanitized;
  }

  /// Validate URL to ensure it's safe
  static bool isValidUrl(String url) {
    if (url.isEmpty) return false;
    
    try {
      final uri = Uri.parse(url);
      
      // Only allow http and https schemes
      if (uri.scheme != 'http' && uri.scheme != 'https') {
        return false;
      }
      
      // Check for valid host
      if (uri.host.isEmpty) {
        return false;
      }
      
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Generate a hash for content deduplication
  static String generateHash(String content) {
    final bytes = utf8.encode(content);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Check if content contains potentially dangerous patterns
  static bool isContentSafe(String content) {
    // Check for common XSS patterns
    final dangerousPatterns = [
      r'<script',
      r'javascript:',
      r'onerror\s*=',
      r'onclick\s*=',
      r'onload\s*=',
      r'onmouseover\s*=',
      r'<iframe',
      r'<object',
      r'<embed',
    ];
    
    for (final pattern in dangerousPatterns) {
      if (RegExp(pattern, caseSensitive: false).hasMatch(content)) {
        return false;
      }
    }
    
    return true;
  }

  /// Securely compare two strings (timing-safe)
  static bool secureCompare(String a, String b) {
    if (a.length != b.length) {
      return false;
    }
    
    int result = 0;
    for (int i = 0; i < a.length; i++) {
      result |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    
    return result == 0;
  }

  /// Obfuscate sensitive data for logging
  static String obfuscate(String data, {int visibleChars = 4}) {
    if (data.length <= visibleChars * 2) {
      return '*' * data.length;
    }
    
    final visible = data.substring(0, visibleChars);
    final masked = '*' * (data.length - visibleChars * 2);
    final end = data.substring(data.length - visibleChars);
    
    return '$visible$masked$end';
  }
}
