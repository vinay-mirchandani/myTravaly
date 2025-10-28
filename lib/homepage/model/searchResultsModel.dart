
class SearchAutoCompleteResponse {
  final bool present;
  final int totalNumberOfResult;
  final AutoCompleteList autoCompleteList;

  SearchAutoCompleteResponse({
    required this.present,
    required this.totalNumberOfResult,
    required this.autoCompleteList,
  });

  factory SearchAutoCompleteResponse.fromJson(Map<String, dynamic> json) {
    return SearchAutoCompleteResponse(
      present: json['present'] ?? false,
      totalNumberOfResult: json['totalNumberOfResult'] ?? 0,
      autoCompleteList: AutoCompleteList.fromJson(
        json['autoCompleteList'] ?? {},
      ),
    );
  }
}

class AutoCompleteList {
  final SearchCategory byPropertyName;
  final SearchCategory byStreet;
  final SearchCategory byCity;
  final SearchCategory byState;
  final SearchCategory byCountry;

  AutoCompleteList({
    required this.byPropertyName,
    required this.byStreet,
    required this.byCity,
    required this.byState,
    required this.byCountry,
  });

  factory AutoCompleteList.fromJson(Map<String, dynamic> json) {
    return AutoCompleteList(
      byPropertyName: SearchCategory.fromJson(json['byPropertyName'] ?? {}),
      byStreet: SearchCategory.fromJson(json['byStreet'] ?? {}),
      byCity: SearchCategory.fromJson(json['byCity'] ?? {}),
      byState: SearchCategory.fromJson(json['byState'] ?? {}),
      byCountry: SearchCategory.fromJson(json['byCountry'] ?? {}),
    );
  }

  List<SearchResult> getAllResults() {
    return [
      ...byPropertyName.listOfResult,
      ...byCity.listOfResult,
      ...byStreet.listOfResult,
      ...byState.listOfResult,
      ...byCountry.listOfResult,
    ];
  }
}

class SearchCategory {
  final bool present;
  final List<SearchResult> listOfResult;
  final int numberOfResult;

  SearchCategory({
    required this.present,
    required this.listOfResult,
    required this.numberOfResult,
  });

  factory SearchCategory.fromJson(Map<String, dynamic> json) {
    return SearchCategory(
      present: json['present'] ?? false,
      listOfResult:
      (json['listOfResult'] as List?)
          ?.map((e) => SearchResult.fromJson(e))
          .toList() ??
          [],
      numberOfResult: json['numberOfResult'] ?? 0,
    );
  }
}

class SearchResult {
  final String valueToDisplay;
  final String? propertyName;
  final SearchAddress address;
  final SearchArray searchArray;

  SearchResult({
    required this.valueToDisplay,
    this.propertyName,
    required this.address,
    required this.searchArray,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      valueToDisplay: json['valueToDisplay'] ?? '',
      propertyName: json['propertyName'],
      address: SearchAddress.fromJson(json['address'] ?? {}),
      searchArray: SearchArray.fromJson(json['searchArray'] ?? {}),
    );
  }
}

class SearchAddress {
  final String? street;
  final String? city;
  final String? state;
  final String? country;

  SearchAddress({this.street, this.city, this.state, this.country});

  factory SearchAddress.fromJson(Map<String, dynamic> json) {
    return SearchAddress(
      street: json['street'],
      city: json['city'],
      state: json['state'],
      country: json['country'],
    );
  }

  String getLocationString() {
    List<String> parts = [];
    if (city != null) parts.add(city!);
    if (state != null) parts.add(state!);
    if (country != null) parts.add(country!);
    return parts.join(', ');
  }
}

class SearchArray {
  final String type;
  final List<String> query;

  SearchArray({required this.type, required this.query});

  factory SearchArray.fromJson(Map<String, dynamic> json) {
    return SearchArray(
      type: json['type'] ?? '',
      query: (json['query'] as List?)?.map((e) => e.toString()).toList() ?? [],
    );
  }
}
