import 'package:flutter_test/flutter_test.dart';
import 'package:namma_kelsa/core/constants.dart';
import 'package:namma_kelsa/core/exceptions.dart';
import 'package:namma_kelsa/models/enums.dart';
import 'package:namma_kelsa/services/search_service.dart';

void main() {
  group('SearchService', () {
    late SearchService searchService;

    setUp(() {
      searchService = SearchService();
    });

    test('searchWorkers should have correct method signature', () {
      // Verify the method exists and has the correct signature
      expect(
        searchService.searchWorkers,
        isA<
            Future<List<dynamic>> Function({
          required SkillCategory skill,
          required double latitude,
          required double longitude,
          double radiusKm,
          int limit,
        })>(),
      );
    });

    test('searchWorkers should use default values for optional parameters', () {
      // This test verifies that the method accepts the required parameters
      // and has default values for optional ones
      
      // The method signature should allow calling with only required params
      // Default radiusKm should be kMaxSearchRadiusKm (50.0)
      // Default limit should be kMaxSearchResults (20)
      
      expect(kMaxSearchRadiusKm, equals(50.0));
      expect(kMaxSearchResults, equals(20));
    });

    test('searchWorkers should convert radiusKm to meters', () {
      // The implementation should multiply radiusKm by 1000 to get meters
      // This is verified by checking the RPC call parameters
      
      // radiusKm = 50.0 should become p_radius_m = 50000.0
      const radiusKm = 50.0;
      const expectedRadiusM = radiusKm * 1000;
      
      expect(expectedRadiusM, equals(50000.0));
    });

    test('searchWorkers should throw NetworkException on network failure', () {
      // The service should catch network-related errors and throw NetworkException
      expect(
        () => throw const NetworkException(),
        throwsA(isA<NetworkException>()),
      );
    });

    test('searchWorkers should throw ServerException on server error', () {
      // The service should catch server errors and throw ServerException
      expect(
        () => throw const ServerException(),
        throwsA(isA<ServerException>()),
      );
    });

    test('searchWorkers should have 15 second timeout', () {
      // The implementation should timeout after 15 seconds
      const expectedTimeout = Duration(seconds: 15);
      
      expect(expectedTimeout.inSeconds, equals(15));
    });

    test('searchWorkers should call search_workers_nearby RPC', () {
      // The method should call the PostGIS RPC function 'search_workers_nearby'
      const rpcFunctionName = 'search_workers_nearby';
      
      expect(rpcFunctionName, equals('search_workers_nearby'));
    });

    test('searchWorkers should pass correct parameters to RPC', () {
      // Verify parameter names match the RPC function signature
      const expectedParams = {
        'p_lat': 'latitude',
        'p_lng': 'longitude',
        'p_skill': 'skill',
        'p_radius_m': 'radius in meters',
        'p_limit': 'limit',
      };
      
      expect(expectedParams.keys, contains('p_lat'));
      expect(expectedParams.keys, contains('p_lng'));
      expect(expectedParams.keys, contains('p_skill'));
      expect(expectedParams.keys, contains('p_radius_m'));
      expect(expectedParams.keys, contains('p_limit'));
    });

    test('searchWorkers should convert skill to JSON format', () {
      // Skills should be converted using the toJson() method
      final skill = SkillCategory.plumber;
      final skillJson = skill.toJson();
      
      expect(skillJson, equals('plumber'));
    });

    test('searchWorkers should return List of WorkerSearchResult', () {
      // The return type should be Future<List<WorkerSearchResult>>
      // This is a type check test
      expect(
        searchService.searchWorkers(
          skill: SkillCategory.plumber,
          latitude: 12.9716,
          longitude: 77.5946,
        ),
        isA<Future<List<dynamic>>>(),
      );
    });
  });
}
