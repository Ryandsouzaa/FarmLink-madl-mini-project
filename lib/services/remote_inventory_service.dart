import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/farmer_listing.dart';
import 'inventory_service.dart';

class RemoteInventoryService implements InventoryService {
  RemoteInventoryService({required this.baseUrl, http.Client? httpClient})
    : _httpClient = httpClient ?? http.Client();

  final String baseUrl;
  final http.Client _httpClient;

  @override
  Future<List<FarmerListing>> fetchListings() async {
    final Map<String, dynamic> payload = await _getJson('/farmer/listings');
    final List<dynamic> items = _extractListingArray(payload);

    return items
        .map((dynamic item) => _listingFromMap(_asMap(item)))
        .toList(growable: false);
  }

  @override
  Future<List<FarmerListing>> fetchGlobalMarketListings() async {
    final Map<String, dynamic> payload = await _getJson('/market/listings/global');
    final List<dynamic> items = _extractListingArray(payload);

    return items
        .map((dynamic item) => _listingFromMap(_asMap(item)))
        .toList(growable: false);
  }

  @override
  Future<FarmerListing> createListing(FarmerListing listing) async {
    final Map<String, dynamic> payload = await _postJson(
      '/farmer/listings',
      _listingToRequestMap(listing, includeId: false),
    );

    return _listingFromMap(_extractListingData(payload));
  }

  @override
  Future<FarmerListing> updateListing(FarmerListing listing) async {
    final Map<String, dynamic> payload = await _putJson(
      '/farmer/listings/${listing.id}',
      _listingToRequestMap(listing),
    );

    return _listingFromMap(_extractListingData(payload));
  }

  @override
  Future<FarmerListing> setAvailability({
    required String id,
    required bool isAvailable,
  }) async {
    final Map<String, dynamic> payload = await _patchJson(
      '/farmer/listings/$id/availability',
      <String, dynamic>{'isAvailable': isAvailable},
    );

    return _listingFromMap(_extractListingData(payload));
  }

  @override
  Future<void> deleteListing(String id) async {
    await _delete('/farmer/listings/$id');
  }

  Future<Map<String, dynamic>> _getJson(String path) {
    return _send(method: 'GET', path: path);
  }

  Future<Map<String, dynamic>> _postJson(
    String path,
    Map<String, dynamic> body,
  ) {
    return _send(method: 'POST', path: path, body: body);
  }

  Future<Map<String, dynamic>> _putJson(
    String path,
    Map<String, dynamic> body,
  ) {
    return _send(method: 'PUT', path: path, body: body);
  }

  Future<Map<String, dynamic>> _patchJson(
    String path,
    Map<String, dynamic> body,
  ) {
    return _send(method: 'PATCH', path: path, body: body);
  }

  Future<void> _delete(String path) async {
    await _send(method: 'DELETE', path: path);
  }

  Future<Map<String, dynamic>> _send({
    required String method,
    required String path,
    Map<String, dynamic>? body,
  }) async {
    final Uri uri = _buildUri(path);
    late http.Response response;

    try {
      switch (method) {
        case 'GET':
          response = await _httpClient.get(uri, headers: _headers);
          break;
        case 'POST':
          response = await _httpClient.post(
            uri,
            headers: _headers,
            body: jsonEncode(body ?? <String, dynamic>{}),
          );
          break;
        case 'PUT':
          response = await _httpClient.put(
            uri,
            headers: _headers,
            body: jsonEncode(body ?? <String, dynamic>{}),
          );
          break;
        case 'PATCH':
          response = await _httpClient.patch(
            uri,
            headers: _headers,
            body: jsonEncode(body ?? <String, dynamic>{}),
          );
          break;
        case 'DELETE':
          response = await _httpClient.delete(uri, headers: _headers);
          break;
        default:
          throw StateError('Unsupported HTTP method: $method');
      }
    } catch (_) {
      throw StateError(
        'Unable to reach the server. Check your internet connection.',
      );
    }

    final Map<String, dynamic> payload = _decodePayload(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(
        _errorMessageFrom(payload) ??
            'Request failed with status ${response.statusCode}.',
      );
    }

    return payload;
  }

  Map<String, String> get _headers => const <String, String>{
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Uri _buildUri(String path) {
    final String normalizedBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final String normalizedPath = path.startsWith('/') ? path : '/$path';

    return Uri.parse('$normalizedBase$normalizedPath');
  }

  Map<String, dynamic> _decodePayload(String rawBody) {
    if (rawBody.trim().isEmpty) {
      return <String, dynamic>{};
    }

    try {
      final dynamic decoded = jsonDecode(rawBody);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return <String, dynamic>{'data': decoded};
    } catch (_) {
      return <String, dynamic>{'raw': rawBody};
    }
  }

  List<dynamic> _extractListingArray(Map<String, dynamic> payload) {
    final dynamic listings = payload['listings'];
    if (listings is List) {
      return listings;
    }

    final dynamic data = payload['data'];
    if (data is List) {
      return data;
    }

    if (data is Map<String, dynamic>) {
      final dynamic nested = data['listings'];
      if (nested is List) {
        return nested;
      }
    }

    return <dynamic>[];
  }

  Map<String, dynamic> _extractListingData(Map<String, dynamic> payload) {
    final dynamic listing = payload['listing'];
    if (listing is Map<String, dynamic>) {
      return listing;
    }

    final dynamic data = payload['data'];
    if (data is Map<String, dynamic>) {
      final dynamic nested = data['listing'];
      if (nested is Map<String, dynamic>) {
        return nested;
      }

      if (data.containsKey('id') || data.containsKey('cropName')) {
        return data;
      }
    }

    if (payload.containsKey('id') || payload.containsKey('cropName')) {
      return payload;
    }

    throw StateError('Unexpected listing payload from server.');
  }

  Map<String, dynamic> _listingToRequestMap(
    FarmerListing listing, {
    bool includeId = true,
  }) {
    return <String, dynamic>{
      if (includeId) 'id': listing.id,
      'cropName': listing.cropName,
      'category': listing.category.name,
      'description': listing.description,
      'location': listing.location,
      'quantityKg': listing.quantityKg,
      'pricePerKg': listing.pricePerKg,
      'imageUrl': listing.imageUrl,
      'isAvailable': listing.isAvailable,
    };
  }

  FarmerListing _listingFromMap(Map<String, dynamic> map) {
    final String id =
        _asString(map['id']) ??
        _asString(map['listingId']) ??
        DateTime.now().microsecondsSinceEpoch.toString();

    final String cropName =
        _asString(map['cropName']) ?? _asString(map['name']) ?? 'Unnamed crop';

    final int quantityKg =
        _asInt(map['quantityKg']) ?? _asInt(map['quantity']) ?? 0;
    final double pricePerKg =
        _asDouble(map['pricePerKg']) ?? _asDouble(map['price']) ?? 0;

    return FarmerListing(
      id: id,
      cropName: cropName,
      category: _categoryFrom(map['category']),
      description: _asString(map['description']) ?? 'No description provided.',
      location: _asString(map['location']) ?? 'Unknown',
      quantityKg: quantityKg,
      pricePerKg: pricePerKg,
      imageUrl: _asString(map['imageUrl']) ?? _asString(map['image']) ?? '',
      isAvailable: _asBool(map['isAvailable']) ?? true,
    );
  }

  FarmerListingCategory _categoryFrom(dynamic value) {
    final String normalized = _asString(value)?.toLowerCase() ?? '';
    if (normalized.contains('fruit')) {
      return FarmerListingCategory.fruits;
    }
    if (normalized.contains('vegetable')) {
      return FarmerListingCategory.vegetables;
    }
    if (normalized.contains('grain') || normalized.contains('rice')) {
      return FarmerListingCategory.grains;
    }
    return FarmerListingCategory.other;
  }

  String? _errorMessageFrom(Map<String, dynamic> payload) {
    final String? message = _asString(payload['message']);
    if (message != null) {
      return message;
    }

    final String? error = _asString(payload['error']);
    if (error != null) {
      return error;
    }

    final dynamic errors = payload['errors'];
    if (errors is List && errors.isNotEmpty) {
      final String? first = _asString(errors.first);
      if (first != null) {
        return first;
      }
    }

    return null;
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.cast<String, dynamic>();
    }
    throw StateError('Unexpected listing item format.');
  }

  String? _asString(dynamic value) {
    if (value == null) {
      return null;
    }

    final String normalized = value.toString().trim();
    return normalized.isEmpty ? null : normalized;
  }

  int? _asInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is double) {
      return value.round();
    }
    if (value is String) {
      return double.tryParse(value.trim())?.round();
    }
    return null;
  }

  double? _asDouble(dynamic value) {
    if (value is double) {
      return value;
    }
    if (value is int) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value.trim());
    }
    return null;
  }

  bool? _asBool(dynamic value) {
    if (value is bool) {
      return value;
    }

    if (value is String) {
      final String normalized = value.trim().toLowerCase();
      if (normalized == 'true' || normalized == '1') {
        return true;
      }
      if (normalized == 'false' || normalized == '0') {
        return false;
      }
    }

    if (value is int) {
      if (value == 1) {
        return true;
      }
      if (value == 0) {
        return false;
      }
    }

    return null;
  }
}
