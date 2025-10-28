import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:mytravaly/homepage/model/homepageModel.dart';
import 'package:mytravaly/homepage/model/searchResultsModel.dart';
import 'package:mytravaly/network/urlConst.dart';

class ApiManager {
  String? _visitorToken;

  String? get visitorToken => _visitorToken;

  Future<bool> registerDevice() async {
    try {
      Map<String, dynamic> body = {
        "action": "deviceRegister",
        "deviceRegister": {
          "deviceModel": "RMX3521",
          "deviceFingerprint":
              "realme/RMX3521/RE54E2L1:13/RKQ1.211119.001/S.f1bb32-7f7fa_1:user/release-keys",
          "deviceBrand": "realme",
          "deviceId": "RE54E2L1",
          "deviceName": "RMX3521_11_C.10",
          "deviceManufacturer": "realme",
          "deviceProduct": "RMX3521",
          "deviceSerialNumber": "unknown",
        },
      };

      final response = await http.post(
        Uri.parse(UrlConst.baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'authtoken': UrlConst.authToken,
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);

        _visitorToken =
            data["data"]['visitorToken']?.toString() ??
            data["data"]['visitorToken']?.toString();
        return _visitorToken != null;
      }
      return false;
    } catch (e) {
      print("Device registration error: $e");
      return false;
    }
  }

  // Search AutoComplete API
  Future<SearchAutoCompleteResponse?> searchAutoComplete({
    required String inputText,
    List<String> searchType = const [
      "byCity",
      "byState",
      "byCountry",
      "byPropertyName",
    ],
    int limit = 10,
  }) async {
    if (_visitorToken == null) {
      await registerDevice();
    }

    try {
      final body = {
        "action": "searchAutoComplete",
        "searchAutoComplete": {
          "inputText": inputText,
          "searchType": searchType,
          "limit": limit,
        },
      };

      print("Search request---: ${jsonEncode(body)}");

      final response = await http.post(
        Uri.parse(UrlConst.baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'authtoken': UrlConst.authToken,
          'visitortoken': _visitorToken ?? '',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        log("Search response: ${response.body}");

        if (data['status'] == true && data['data'] != null) {
          return SearchAutoCompleteResponse.fromJson(data['data']);
        }
      } else {
        print("Search status ${response.statusCode}: ${response.body}");
      }
      return null;
    } catch (e, st) {
      print('Search autocomplete error: $e');
      print(st);
      return null;
    }
  }

  // Get property list
  Future<List<Hotel>> getPropertyList({
    required String searchType,
    String? city,
    String? state,
    String? country,
    String? propertyName,
    int page = 1,
    int limit = 4,
    String currency = 'INR',
  }) async {
    if (_visitorToken == null) {
      await registerDevice();
    }

    try {
      final searchTypeInfo = <String, dynamic>{};

      if (country != null) searchTypeInfo['country'] = country;
      if (state != null) searchTypeInfo['state'] = state;
      if (city != null) searchTypeInfo['city'] = city;

      final body = {
        'action': 'popularStay',
        'popularStay': {
          'limit': limit > 10 ? 10 : limit,
          'page': page,
          'entityType': "Any",
          'filter': {
            'searchType': searchType,
            'searchTypeInfo': searchTypeInfo,
          },
          'currency': currency,
        },
      };

      print("bodyyy, ${body}");
      final response = await http.post(
        Uri.parse(UrlConst.baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'authtoken': UrlConst.authToken,
          'visitortoken': _visitorToken ?? '',
        },
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print("Property list response: ${response.body}");
        final List<dynamic> properties = data["data"] ?? [];
        return properties
            .map((json) => Hotel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Get property list error: $e');
      return [];
    }
  }

  // Get filtered hotel list (this is the filter API, not search)
  Future<List<Hotel>> getSearchResultListOfHotels({
    required DateTime checkIn,
    required DateTime checkOut,
    required int rooms,
    required int adults,
    int children = 0,
    required String searchType,
    List<String>? searchQuery,
    List<String> accommodation = const ['all'],
    List<String> arrayOfExcludedSearchType = const [],
    String highPrice = '3000000',
    String lowPrice = '0',
    int limit = 20,
    String currency = 'INR',
  }) async {
    if (_visitorToken == null) {
      await registerDevice();
    }

    try {
      final body = {
        "action": "getSearchResultListOfHotels",
        "getSearchResultListOfHotels": {
          "searchCriteria": {
            "checkIn": checkIn.toIso8601String().split('T').first,
            "checkOut": checkOut.toIso8601String().split('T').first,
            "rooms": rooms,
            "adults": adults,
            "children": children,
            "searchType": "hotelIdSearch",
            "searchQuery": searchQuery ?? ["qyhZqzVt"],
            "accommodation": accommodation,
            "arrayOfExcludedSearchType": arrayOfExcludedSearchType,
            "highPrice": highPrice,
            "lowPrice": lowPrice,
            "limit": 5,
            "preloaderList": [],
            "currency": currency,
            "rid": 0,
          },
        },
      };
      final response = await http.post(
        Uri.parse(UrlConst.baseUrl.toString()),
        headers: {
          'Content-Type': 'application/json',
          'authtoken': UrlConst.authToken.toString(),
          'visitortoken': _visitorToken?.toString() ?? '',
        },
        body: jsonEncode(body),
      );
      if (response.statusCode != 200) {
        return [];
      }

      final data = jsonDecode(response.body);

      if (data['status'] != true || data['data'] == null) {
        return [];
      }

      final hotelData = data['data']['arrayOfHotelList'];

      final List<dynamic> hotelList =
          hotelData is List
              ? hotelData
              : hotelData is Map
              ? hotelData.values.toList()
              : [];
      return hotelList
          .map((e) => Hotel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e, st) {
      print(st);
      return [];
    }
  }
}
