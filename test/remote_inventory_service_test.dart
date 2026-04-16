import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mad_mini_project/models/farmer_listing.dart';
import 'package:mad_mini_project/services/remote_inventory_service.dart';

void main() {
  group('RemoteInventoryService', () {
    test('fetchListings parses list from data.listings payload', () async {
      final MockClient mockClient = MockClient((http.Request request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/farmer/listings');

        return http.Response(
          jsonEncode(<String, dynamic>{
            'data': <String, dynamic>{
              'listings': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 'listing-1',
                  'cropName': 'Organic Carrots',
                  'category': 'vegetables',
                  'description': 'Fresh carrots',
                  'location': 'Kandy',
                  'quantityKg': 120,
                  'pricePerKg': 250,
                  'imageUrl': 'https://example.com/carrot.jpg',
                  'isAvailable': true,
                },
              ],
            },
          }),
          200,
          headers: <String, String>{'content-type': 'application/json'},
        );
      });

      final RemoteInventoryService service = RemoteInventoryService(
        baseUrl: 'https://api.example.com',
        httpClient: mockClient,
      );

      final List<FarmerListing> listings = await service.fetchListings();

      expect(listings.length, 1);
      expect(listings.first.id, 'listing-1');
      expect(listings.first.cropName, 'Organic Carrots');
      expect(listings.first.category, FarmerListingCategory.vegetables);
      expect(listings.first.isAvailable, isTrue);
    });

    test('createListing posts normalized payload and maps response', () async {
      final MockClient mockClient = MockClient((http.Request request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/farmer/listings');

        final Map<String, dynamic> body =
            jsonDecode(request.body) as Map<String, dynamic>;
        expect(body.containsKey('id'), isFalse);
        expect(body['cropName'], 'Tomatoes');
        expect(body['category'], 'vegetables');
        expect(body['isAvailable'], isTrue);

        return http.Response(
          jsonEncode(<String, dynamic>{
            'listing': <String, dynamic>{
              'id': 'listing-99',
              'cropName': 'Tomatoes',
              'category': 'vegetables',
              'description': 'Fresh batch',
              'location': 'Nuwara Eliya',
              'quantityKg': 80,
              'pricePerKg': 310,
              'imageUrl': 'https://example.com/tomato.jpg',
              'isAvailable': true,
            },
          }),
          201,
          headers: <String, String>{'content-type': 'application/json'},
        );
      });

      final RemoteInventoryService service = RemoteInventoryService(
        baseUrl: 'https://api.example.com',
        httpClient: mockClient,
      );

      final FarmerListing created = await service.createListing(
        const FarmerListing(
          id: 'temporary-id',
          cropName: 'Tomatoes',
          category: FarmerListingCategory.vegetables,
          description: 'Fresh batch',
          location: 'Nuwara Eliya',
          quantityKg: 80,
          pricePerKg: 310,
          imageUrl: 'https://example.com/tomato.jpg',
          isAvailable: true,
        ),
      );

      expect(created.id, 'listing-99');
      expect(created.cropName, 'Tomatoes');
      expect(created.pricePerKg, 310);
    });

    test('setAvailability sends PATCH and maps returned listing', () async {
      final MockClient mockClient = MockClient((http.Request request) async {
        expect(request.method, 'PATCH');
        expect(request.url.path, '/farmer/listings/listing-7/availability');

        final Map<String, dynamic> body =
            jsonDecode(request.body) as Map<String, dynamic>;
        expect(body, <String, dynamic>{'isAvailable': false});

        return http.Response(
          jsonEncode(<String, dynamic>{
            'data': <String, dynamic>{
              'listing': <String, dynamic>{
                'id': 'listing-7',
                'cropName': 'Banana',
                'category': 'fruits',
                'description': 'Sweet bananas',
                'location': 'Matale',
                'quantityKg': 40,
                'pricePerKg': 220,
                'imageUrl': 'https://example.com/banana.jpg',
                'isAvailable': false,
              },
            },
          }),
          200,
          headers: <String, String>{'content-type': 'application/json'},
        );
      });

      final RemoteInventoryService service = RemoteInventoryService(
        baseUrl: 'https://api.example.com',
        httpClient: mockClient,
      );

      final FarmerListing updated = await service.setAvailability(
        id: 'listing-7',
        isAvailable: false,
      );

      expect(updated.id, 'listing-7');
      expect(updated.category, FarmerListingCategory.fruits);
      expect(updated.isAvailable, isFalse);
    });

    test('non-2xx response maps backend error to StateError', () async {
      final MockClient mockClient = MockClient((http.Request request) async {
        return http.Response(
          jsonEncode(<String, dynamic>{'message': 'Forbidden listing action'}),
          403,
          headers: <String, String>{'content-type': 'application/json'},
        );
      });

      final RemoteInventoryService service = RemoteInventoryService(
        baseUrl: 'https://api.example.com',
        httpClient: mockClient,
      );

      expect(
        () => service.fetchListings(),
        throwsA(
          predicate(
            (Object error) =>
                error is StateError &&
                error.message.toString().contains('Forbidden listing action'),
          ),
        ),
      );
    });
  });
}
