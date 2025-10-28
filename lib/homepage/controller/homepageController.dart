import 'package:mytravaly/homepage/model/homepageModel.dart';
import 'package:mytravaly/homepage/model/searchResultsModel.dart';
import 'package:mytravaly/network/apiManager.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../../common/commonWidget.dart';

class HomePageController {
  final ApiManager apiService;
  final VoidCallback onUpdate;

  HomePageController({
    required this.apiService,
    required this.onUpdate,
  }) {
    _init();
  }

  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();
  final ScrollController scrollController = ScrollController();
  final Debouncer debouncer = Debouncer(milliseconds: 500);

  List<Hotel> hotelsList = [];
  List<SearchResult> searchResults = [];
  List<Hotel> filteredHotels = [];

  // State flags
  bool isLoading = false;
  bool isSearchActive = false;
  bool showSearchResults = false;
  bool isLoadingHotels = false;
  bool isLoadingMore = false;
  bool hasMoreData = true;
  int currentPage = 1;

  DateTime checkInDate = DateTime.now().add(const Duration(days: 1));
  DateTime checkOutDate = DateTime.now().add(const Duration(days: 2));
  int rooms = 1;
  int adults = 2;
  int children = 0;
  String? lastSearchType;
  List<String>? lastSearchQuery;

  void _init() {
    loadHotels();
    searchFocusNode.addListener(_onFocusChange);
    scrollController.addListener(_onScroll);
  }

  void _onFocusChange() {
    if (!searchFocusNode.hasFocus && searchResults.isEmpty) {
      showSearchResults = false;
      onUpdate();
    }
  }

  void _onScroll() {
    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 200) {
      if (!isLoadingMore && hasMoreData && !isSearchActive) {
        loadMoreHotels();
      }
    }
  }

  Future<void> loadHotels() async {
    isLoading = true;
    currentPage = 1;
    hasMoreData = true;
    onUpdate();

    try {
      final hotels = await apiService.getPropertyList(
        searchType: 'byRandom',
        page: currentPage,
        limit: 4,
      );

      hotelsList = hotels;
      hasMoreData = hotels.length >= 4;
    } catch (e) {
      print('Error loading hotels: $e');
    } finally {
      isLoading = false;
      onUpdate();
    }
  }

  Future<void> loadMoreHotels() async {
    if (isLoadingMore || !hasMoreData) return;

    isLoadingMore = true;
    currentPage++;
    onUpdate();

    try {
      final hotels = await apiService.getPropertyList(
        searchType: 'byRandom',
        page: currentPage,
        limit: 4,
      );

      if (hotels.isEmpty || hotels.length < 4) {
        hasMoreData = false;
      }
      hotelsList.addAll(hotels);
    } catch (e) {
      currentPage--;
      print('Error loading more hotels: $e');
    } finally {
      isLoadingMore = false;
      onUpdate();
    }
  }

  Future<void> onSearchChanged(String query) async {
    if (query.length < 2) {
      searchResults = [];
      showSearchResults = false;
      onUpdate();
      return;
    }

    showSearchResults = true;
    onUpdate();
    debouncer.run(() async {
      try {
        final response = await apiService.searchAutoComplete(
          inputText: query,
          searchType: [
            "byPropertyName",
            "byCity",
            "byState",
            "byCountry",
          ],
          limit: 10,
        );

        if (response != null) {
          searchResults = response.autoCompleteList.getAllResults();
        } else {
          searchResults = [];
        }
        onUpdate();
      } catch (e) {
        searchResults = [];
        onUpdate();
        print('Search error: $e');
      }
    });
  }

  Future<void> onSearchResultSelected(SearchResult result) async {
    isLoadingHotels = true;
    showSearchResults = false;
    searchResults = [];
    onUpdate();

    searchController.text = result.valueToDisplay;
    searchFocusNode.unfocus();

    lastSearchType = result.searchArray.type;
    lastSearchQuery = result.searchArray.query;

    try {
      final hotels = await apiService.getSearchResultListOfHotels(
        checkIn: checkInDate,
        checkOut: checkOutDate,
        rooms: rooms,
        adults: adults,
        children: children,
        searchType: result.searchArray.type,
        searchQuery: result.searchArray.query,
        accommodation: ['all'],
        limit: 20,
      );

      filteredHotels = hotels;
      isSearchActive = true;
    } catch (e) {
      filteredHotels = [];
      print('Filter error: $e');
    } finally {
      isLoadingHotels = false;
      onUpdate();
    }
  }

  Future<Map<String, dynamic>?> updateSearchFilters({
    required DateTime checkIn,
    required DateTime checkOut,
    required int rooms,
    required int adults,
    required int children,
    List<Hotel>? hotels,
  }) async {
    checkInDate = checkIn;
    checkOutDate = checkOut;
    this.rooms = rooms;
    this.adults = adults;
    this.children = children;

    if (hotels != null) {
      filteredHotels = hotels;
    }

    onUpdate();
    return {
      'checkIn': checkInDate,
      'checkOut': checkOutDate,
      'rooms': this.rooms,
      'adults': this.adults,
      'children': this.children,
      if (hotels != null) 'hotels': filteredHotels,
    };
  }

  void clearSearch() {
    searchController.clear();
    isSearchActive = false;
    searchResults = [];
    filteredHotels = [];
    showSearchResults = false;
    searchFocusNode.unfocus();
    onUpdate();
  }

  void dispose() {
    searchController.dispose();
    searchFocusNode.dispose();
    scrollController.dispose();
    debouncer.dispose();
  }
}