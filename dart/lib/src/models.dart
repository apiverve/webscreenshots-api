/// Response models for the Website Screenshot API.

/// API Response wrapper.
class WebscreenshotsResponse {
  final String status;
  final dynamic error;
  final WebscreenshotsData? data;

  /// Set only when the current plan locks one or more fields; null otherwise.
  final PremiumInfo? premium;

  WebscreenshotsResponse({
    required this.status,
    this.error,
    this.data,
    this.premium,
  });

  factory WebscreenshotsResponse.fromJson(Map<String, dynamic> json) => WebscreenshotsResponse(
    status: json['status'] as String? ?? '',
    error: json['error'],
    data: json['data'] != null ? WebscreenshotsData.fromJson(json['data']) : null,
    premium: json['premium'] != null ? PremiumInfo.fromJson(json['premium']) : null,
  );

  Map<String, dynamic> toJson() => {
    'status': status,
    if (error != null) 'error': error,
    if (data != null) 'data': data,
    if (premium != null) 'premium': premium!.toJson(),
  };
}

/// Describes fields the current plan does not unlock. Locked fields arrive as null
/// in [data], and [lockedFields] names them (nested ones use dot paths).
class PremiumInfo {
  final String? message;
  final String? upgradeUrl;
  final List<String>? lockedFields;

  PremiumInfo({this.message, this.upgradeUrl, this.lockedFields});

  factory PremiumInfo.fromJson(Map<String, dynamic> json) => PremiumInfo(
    message: json['message'] as String?,
    upgradeUrl: json['upgrade_url'] as String?,
    lockedFields: (json['locked_fields'] as List?)?.map((e) => e.toString()).toList(),
  );

  Map<String, dynamic> toJson() => {
    if (message != null) 'message': message,
    if (upgradeUrl != null) 'upgrade_url': upgradeUrl,
    if (lockedFields != null) 'locked_fields': lockedFields,
  };
}

/// Response data for the Website Screenshot API.

class WebscreenshotsData {
  num? width;
  num? height;
  num? scaleFactor;
  String? imageName;
  num? expires;
  String? url;
  String? downloadURL;

  WebscreenshotsData({
    this.width,
    this.height,
    this.scaleFactor,
    this.imageName,
    this.expires,
    this.url,
    this.downloadURL,
  });

  factory WebscreenshotsData.fromJson(Map<String, dynamic> json) => WebscreenshotsData(
      width: json['width'],
      height: json['height'],
      scaleFactor: json['scaleFactor'],
      imageName: json['imageName'],
      expires: json['expires'],
      url: json['url'],
      downloadURL: json['downloadURL'],
    );
}

class WebscreenshotsRequest {
  String url;
  String? type;
  num? width;
  num? height;
  bool? fullpage;

  WebscreenshotsRequest({
    required this.url,
    this.type,
    this.width,
    this.height,
    this.fullpage,
  });

  Map<String, dynamic> toJson() => {
      'url': url,
      if (type != null) 'type': type,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (fullpage != null) 'fullpage': fullpage,
    };
}
