import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';

/// Validation rule for a parameter.
class ValidationRule {
  final String type;
  final bool required;
  final num? min;
  final num? max;
  final int? minLength;
  final int? maxLength;
  final String? format;
  final List<String>? enumValues;

  const ValidationRule({
    required this.type,
    required this.required,
    this.min,
    this.max,
    this.minLength,
    this.maxLength,
    this.format,
    this.enumValues,
  });
}

/// Exception thrown when parameter validation fails.
class WebscreenshotsValidationException implements Exception {
  final List<String> errors;

  WebscreenshotsValidationException(this.errors);

  @override
  String toString() => 'WebscreenshotsValidationException: ${errors.join("; ")}';
}

/// Format validation patterns.
final _formatPatterns = {
  'email': RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$'),
  'url': RegExp(r'^https?://.+'),
  'ip': RegExp(r'^(?:(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$|^([0-9a-fA-F]{1,4}:){7}[0-9a-fA-F]{1,4}$'),
  'date': RegExp(r'^\d{4}-\d{2}-\d{2}$'),
  'hexColor': RegExp(r'^#?([0-9a-fA-F]{3}|[0-9a-fA-F]{6})$'),
};

/// Website Screenshot API client.
///
/// For more information, visit: https://apiverve.com/marketplace/webscreenshots?utm_source=dart&utm_medium=referral&utm_content=readme
///
/// Parameters:
/// * [url] (required) - The URL of the web page to capture the screenshot (a full URL or a bare domain such as example.com; https:// is assumed when no scheme is given)
/// * [type] - The image format for the screenshot
/// * [width] - The width of the screenshot in pixels (e.g., 1920). Must be between 100 and 3840 [min: 100, max: 3840]
/// * [height] - The height of the screenshot in pixels (e.g., 1080).  Must be between 100 and 3840 [min: 100, max: 3840]
/// * [fullpage] - Whether to capture the full page screenshot (true or false)
/// * [selector] - CSS selector of a single element to capture instead of the viewport (e.g., #pricing). The first match is captured; a selector that matches nothing returns 400 [maxLength: 200]
/// * [delay] - Milliseconds to wait after the page loads before capturing, for animations or late content. Between 0 and 5000 [min: 0, max: 5000]
/// * [waituntil] - When navigation counts as finished before capture: domcontentloaded (default, fastest), load (all resources), or networkidle (network quiet). A page that never settles is captured as parsed
/// * [quality] - Compression quality from 1 to 100. Applies only when type is jpeg or webp [min: 1, max: 100]
class WebscreenshotsClient {
  final String apiKey;
  final String baseUrl;
  final http.Client _httpClient;

  /// Validation rules for parameters.
  static final Map<String, ValidationRule> _validationRules = <String, ValidationRule>{
    'url': ValidationRule(type: 'string', required: true),
    'type': ValidationRule(type: 'string', required: false),
    'width': ValidationRule(type: 'number', required: false, min: 100, max: 3840),
    'height': ValidationRule(type: 'number', required: false, min: 100, max: 3840),
    'fullpage': ValidationRule(type: 'boolean', required: false),
    'selector': ValidationRule(type: 'string', required: false, maxLength: 200),
    'delay': ValidationRule(type: 'number', required: false, min: 0, max: 5000),
    'waituntil': ValidationRule(type: 'string', required: false),
    'quality': ValidationRule(type: 'number', required: false, min: 1, max: 100),
  };

  WebscreenshotsClient(this.apiKey, {
    this.baseUrl = 'https://api.apiverve.com/v1/webscreenshots',
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  /// Validates parameters against defined rules.
  /// Throws [WebscreenshotsValidationException] if validation fails.
  void _validateParams(Map<String, dynamic> params) {
    final errors = <String>[];

    for (final entry in _validationRules.entries) {
      final paramName = entry.key;
      final rule = entry.value;
      final value = params[paramName];

      // Check required
      if (rule.required && (value == null || (value is String && value.isEmpty))) {
        errors.add('Required parameter [$paramName] is missing');
        continue;
      }

      if (value == null) continue;

      // Type-specific validation
      if (rule.type == 'integer' || rule.type == 'number') {
        final numValue = value is num ? value : num.tryParse(value.toString());
        if (numValue == null) {
          errors.add('Parameter [$paramName] must be a valid ${rule.type}');
          continue;
        }
        if (rule.min != null && numValue < rule.min!) {
          errors.add('Parameter [$paramName] must be at least ${rule.min}');
        }
        if (rule.max != null && numValue > rule.max!) {
          errors.add('Parameter [$paramName] must be at most ${rule.max}');
        }
      } else if (rule.type == 'string' && value is String) {
        if (rule.minLength != null && value.length < rule.minLength!) {
          errors.add('Parameter [$paramName] must be at least ${rule.minLength} characters');
        }
        if (rule.maxLength != null && value.length > rule.maxLength!) {
          errors.add('Parameter [$paramName] must be at most ${rule.maxLength} characters');
        }
        if (rule.format != null && _formatPatterns.containsKey(rule.format)) {
          if (!_formatPatterns[rule.format]!.hasMatch(value)) {
            errors.add('Parameter [$paramName] must be a valid ${rule.format}');
          }
        }
      }

      // Enum validation
      if (rule.enumValues != null && rule.enumValues!.isNotEmpty) {
        if (!rule.enumValues!.contains(value.toString())) {
          errors.add('Parameter [$paramName] must be one of: ${rule.enumValues!.join(", ")}');
        }
      }
    }

    if (errors.isNotEmpty) {
      throw WebscreenshotsValidationException(errors);
    }
  }

  /// Execute a request to the Website Screenshot API.
  ///
  /// Parameters are validated before sending the request.
  Future<WebscreenshotsResponse> execute(Map<String, dynamic> params) async {
    // Validate parameters
    _validateParams(params);
    if (apiKey.isEmpty) {
      throw WebscreenshotsException('API key is required. Get your API key at: https://apiverve.com');
    }

    try {
      final response = await _httpClient.post(
        Uri.parse(baseUrl),
        headers: {
          'x-api-key': apiKey,
          'Content-Type': 'application/json',
        },
        body: jsonEncode(params),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return WebscreenshotsResponse.fromJson(json);
      } else if (response.statusCode == 401) {
        throw WebscreenshotsException('Invalid API key');
      } else if (response.statusCode == 404) {
        throw WebscreenshotsException('Resource not found');
      } else {
        throw WebscreenshotsException('API error: ${response.statusCode}');
      }
    } catch (e) {
      if (e is WebscreenshotsException) rethrow;
      throw WebscreenshotsException('Request failed: $e');
    }
  }


  /// Close the HTTP client.
  void close() {
    _httpClient.close();
  }
}

/// Exception thrown by the Website Screenshot API client.
class WebscreenshotsException implements Exception {
  final String message;

  WebscreenshotsException(this.message);

  @override
  String toString() => 'WebscreenshotsException: $message';
}
