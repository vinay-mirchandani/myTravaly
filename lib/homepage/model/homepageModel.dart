
class Hotel {
  final String propertyName;
  final int propertyStar;
  final PropertyImage propertyImage;
  final String propertyCode;
  final String propertyType;
  final PropertyPoliciesAndAmmenities propertyPoliciesAndAmmenities;
  final PriceInfo markedPrice;
  final PriceInfo staticPrice;
  final GoogleReview googleReview;
  final String propertyUrl;
  final PropertyAddress propertyAddress;

  Hotel({
    required this.propertyName,
    required this.propertyStar,
    required this.propertyImage,
    required this.propertyCode,
    required this.propertyType,
    required this.propertyPoliciesAndAmmenities,
    required this.markedPrice,
    required this.staticPrice,
    required this.googleReview,
    required this.propertyUrl,
    required this.propertyAddress,
  });

  factory Hotel.fromJson(Map<String, dynamic> json) {
    return Hotel(
      propertyName: json['propertyName'] ?? '',
      propertyStar: json['propertyStar'] ?? 0,
      propertyImage: PropertyImage.fromDynamic(json['propertyImage']),
      propertyCode: json['propertyCode'] ?? '',
      propertyType: json['propertyType'] ?? '',
      propertyPoliciesAndAmmenities:
      PropertyPoliciesAndAmmenities.fromJson(json['propertyPoliciesAndAmmenities'] ?? {}),
      markedPrice: PriceInfo.fromJson(json['markedPrice'] ?? {}),
      staticPrice: PriceInfo.fromJson(json['staticPrice'] ?? {}),
      googleReview: GoogleReview.fromJson(json['googleReview'] ?? {}),
      propertyUrl: json['propertyUrl'] ?? '',
      propertyAddress: PropertyAddress.fromJson(json['propertyAddress'] ?? {}),
    );
  }
}




class PropertyPoliciesAndAmmenities {
  final bool present;
  final PolicyData data;

  PropertyPoliciesAndAmmenities({required this.present, required this.data});

  factory PropertyPoliciesAndAmmenities.fromJson(Map<String, dynamic> json) {
    return PropertyPoliciesAndAmmenities(
      present: json['present'] ?? false,
      data: PolicyData.fromJson(json['data'] ?? {}),
    );
  }
}

class PolicyData {
  final bool freeWifi;
  final bool freeCancellation;
  final bool coupleFriendly;
  final bool petsAllowed;

  PolicyData({
    required this.freeWifi,
    required this.freeCancellation,
    required this.coupleFriendly,
    required this.petsAllowed,
  });

  factory PolicyData.fromJson(Map<String, dynamic> json) {
    return PolicyData(
      freeWifi: json['freeWifi'] ?? false,
      freeCancellation: json['freeCancellation'] ?? false,
      coupleFriendly: json['coupleFriendly'] ?? false,
      petsAllowed: json['petsAllowed'] ?? false,
    );
  }
}

class PriceInfo {
  final double amount;
  final String displayAmount;

  PriceInfo({required this.amount, required this.displayAmount});

  factory PriceInfo.fromJson(Map<String, dynamic> json) {
    return PriceInfo(
      amount: (json['amount'] ?? 0).toDouble(),
      displayAmount: json['displayAmount'] ?? '',
    );
  }
}

class GoogleReview {
  final bool reviewPresent;
  final ReviewData data;

  GoogleReview({required this.reviewPresent, required this.data});

  factory GoogleReview.fromJson(Map<String, dynamic> json) {
    return GoogleReview(
      reviewPresent: json['reviewPresent'] ?? false,
      data: ReviewData.fromJson(json['data'] ?? {}),
    );
  }
}

class ReviewData {
  final double overallRating;
  final int totalUserRating;

  ReviewData({required this.overallRating, required this.totalUserRating});

  factory ReviewData.fromJson(Map<String, dynamic> json) {
    return ReviewData(
      overallRating: (json['overallRating'] ?? 0).toDouble(),
      totalUserRating: json['totalUserRating'] ?? 0,
    );
  }
}

class PropertyAddress {
  final String street;
  final String city;
  final String state;
  final String country;
  final String zipcode;

  PropertyAddress({
    required this.street,
    required this.city,
    required this.state,
    required this.country,
    required this.zipcode,
  });

  factory PropertyAddress.fromJson(Map<String, dynamic> json) {
    return PropertyAddress(
      street: json['street'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      country: json['country'] ?? '',
      zipcode: json['zipcode'] ?? '',
    );
  }
}
class PropertyImage {
  final String fullUrl;
  final String location;
  final String imageName;

  PropertyImage({
    required this.fullUrl,
    required this.location,
    required this.imageName,
  });

  PropertyImage copyWith({
    String? fullUrl,
    String? location,
    String? imageName,
  }) =>
      PropertyImage(
        fullUrl: fullUrl ?? this.fullUrl,
        location: location ?? this.location,
        imageName: imageName ?? this.imageName,
      );

  /// Handles both string and map formats
  factory PropertyImage.fromDynamic(dynamic data) {
    if (data is String) {
      // Case: normal API returns a single string URL
      return PropertyImage(
        fullUrl: data,
        location: '',
        imageName: '',
      );
    } else if (data is Map<String, dynamic>) {
      // Case: search API returns an object
      return PropertyImage(
        fullUrl: data['fullUrl'] ?? '',
        location: data['location'] ?? '',
        imageName: data['imageName'] ?? '',
      );
    } else {
      // Fallback for null or unexpected data
      return PropertyImage(fullUrl: '', location: '', imageName: '');
    }
  }

  Map<String, dynamic> toJson() => {
    "fullUrl": fullUrl,
    "location": location,
    "imageName": imageName,
  };
}
