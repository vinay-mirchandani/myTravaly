import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:mytravaly/appDetails.dart';
import 'package:mytravaly/common/commonColor.dart';
import 'package:mytravaly/common/commonWidget.dart';
import 'package:mytravaly/homepage/controller/homepageController.dart';
import 'package:mytravaly/homepage/model/homepageModel.dart';
import 'package:mytravaly/homepage/model/searchResultsModel.dart';
import 'package:mytravaly/homepage/view/searchFilterDialog.dart';
import 'package:mytravaly/network/apiManager.dart';

import 'hotelCard.dart';

class HomePage extends StatefulWidget {
  final String userName;
  final String userEmail;
  final ApiManager apiService;

  const HomePage({
    Key? key,
    required this.userName,
    required this.userEmail,
    required this.apiService,
  }) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late HomePageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = HomePageController(
      apiService: widget.apiService,
      onUpdate: () => setState(() {}),
    );
  }

  Future<void> _showSearchFiltersDialog() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder:
          (context) => SearchFiltersDialog(
            apiService: widget.apiService,
            checkIn: _controller.checkInDate,
            checkOut: _controller.checkOutDate,
            rooms: _controller.rooms,
            adults: _controller.adults,
            children: _controller.children,
            lastSearchType: _controller.lastSearchType,
            lastSearchQuery: _controller.lastSearchQuery,
          ),
    );

    if (result != null) {
      setState(() {
        _controller.checkInDate = result['checkIn'];
        _controller.checkOutDate = result['checkOut'];
        _controller.rooms = result['rooms'];
        _controller.adults = result['adults'];
        _controller.children = result['children'];

        if (result.containsKey('hotels')) {
          _controller.filteredHotels = result['hotels'];
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.searchController.dispose();
    _controller.searchFocusNode.dispose();
    _controller.debouncer.dispose();
    _controller.scrollController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(),
      body: Stack(
        children: [
          Column(
            children: [
              searchAndDialogWidget(),
              // Hotels ListBuilder
              buildHotelListWidget(),
            ],
          ),

          if (_controller.showSearchResults)
            Positioned(
              top: 80,
              left: 14,
              right: 14,
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.5,
                  ),
                  decoration: BoxDecoration(
                    color: CommonColor.whiteColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child:
                      _controller.searchResults.isEmpty
                          ? Container(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const CircularProgressIndicator(
                                  color: CommonColor.primaryColor,
                                  strokeWidth: 2,
                                ),
                                const SizedBox(height: 12),
                                TextWidget(
                                  text: 'Searching...',
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                  fontFamily: AppDetails.interMedium,
                                ),
                              ],
                            ),
                          )
                          : ListView.separated(
                            shrinkWrap: true,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: _controller.searchResults.length,
                            separatorBuilder:
                                (context, index) =>
                                    Divider(height: 1, color: Colors.grey[200]),
                            itemBuilder: (context, index) {
                              final result = _controller.searchResults[index];
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: CommonColor.primaryColor
                                      .withOpacity(0.1),
                                  child: Icon(
                                    _getIconForSearchType(
                                      result.searchArray.type,
                                    ),
                                    color: CommonColor.primaryColor,
                                    size: 20,
                                  ),
                                ),
                                title: Text(
                                  result.valueToDisplay,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                subtitle:
                                    result.address
                                            .getLocationString()
                                            .isNotEmpty
                                        ? Text(
                                          result.address.getLocationString(),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                        )
                                        : null,
                                trailing: Icon(
                                  Icons.arrow_forward_ios,
                                  size: 14,
                                  color: Colors.grey[400],
                                ),
                                onTap:
                                    () => _controller.onSearchResultSelected(
                                      result,
                                    ),
                              );
                            },
                          ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget buildHotelListWidget() {
    return Expanded(
      child:
          _controller.isLoading
              ? const Center(
                child: CircularProgressIndicator(
                  color: CommonColor.primaryColor,
                ),
              )
              : _controller.isLoadingHotels
              ? const Center(
                child: CircularProgressIndicator(
                  color: CommonColor.primaryColor,
                ),
              )
              : _controller.isSearchActive &&
                  _controller.filteredHotels.isNotEmpty
              ? Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 0,
                    ),
                    color: Colors.grey[100],
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextWidget(
                          text:
                              '${_controller.filteredHotels.length} hotels found',
                          fontFamily: AppDetails.interSemiBold,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        TextButton.icon(
                          onPressed: () => _controller.clearSearch,
                          label: TextWidget(
                            text: 'Clear',
                            fontFamily: AppDetails.interSemiBold,
                            fontSize: 12,
                            color: CommonColor.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _controller.filteredHotels.length,
                      itemBuilder: (context, index) {
                        final hotel = _controller.filteredHotels[index];
                        return HotelCard(hotel: hotel);
                      },
                    ),
                  ),
                ],
              )
              : _controller.isSearchActive && _controller.filteredHotels.isEmpty
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 10),
                    TextWidget(
                      text: 'No hotels found',
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontFamily: AppDetails.interBold,
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => _controller.clearSearch,
                      child: const Text('Clear Search'),
                    ),
                  ],
                ),
              )
              : _controller.hotelsList.isEmpty
              ? const Center(child: Text('No hotels available'))
              : ListView.builder(
                controller: _controller.scrollController,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                itemCount:
                    _controller.hotelsList.length +
                    (_controller.isLoadingMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _controller.hotelsList.length) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: SpinKitThreeInOut(
                          size: 30,
                          color: CommonColor.primaryColor,
                        ),
                      ),
                    );
                  }
                  final hotel = _controller.hotelsList[index];
                  return HotelCard(hotel: hotel);
                },
              ),
    );
  }

  Widget searchAndDialogWidget() {
    return Container(
      padding: const EdgeInsets.all(14),
      color: CommonColor.whiteColor,
      child: Column(
        children: [
          buildTextFormField(),
          const SizedBox(height: 12),
          (_controller.isSearchActive && !_controller.isLoadingHotels)
              ? Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 6,
                            spreadRadius: 1,
                            offset: const Offset(0, 3),
                          ),
                        ],
                        color: CommonColor.whiteColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: 16,
                                color: CommonColor.primaryColor,
                              ),
                              const SizedBox(width: 8),
                              TextWidget(
                                text:
                                    '${_controller.checkInDate.day}/${_controller.checkInDate.month} - ${_controller.checkOutDate.day}/${_controller.checkOutDate.month}',
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                fontFamily: AppDetails.interSemiBold,
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              const Icon(
                                Icons.people,
                                size: 16,
                                color: CommonColor.primaryColor,
                              ),
                              const SizedBox(width: 4),
                              TextWidget(
                                text:
                                    '${_controller.rooms} Room, ${_controller.adults} Adults',
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                fontFamily: AppDetails.interMedium,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.tune),
                    onPressed: _showSearchFiltersDialog,
                    style: IconButton.styleFrom(
                      backgroundColor: CommonColor.primaryColor,
                      foregroundColor: CommonColor.whiteColor,
                    ),
                  ),
                ],
              )
              : const SizedBox(),
        ],
      ),
    );
  }

  IconData _getIconForSearchType(String type) {
    switch (type) {
      case 'hotelIdSearch':
        return Icons.hotel;
      case 'citySearch':
        return Icons.location_city;
      case 'stateSearch':
        return Icons.map;
      case 'countrySearch':
        return Icons.public;
      case 'streetSearch':
        return Icons.location_on;
      default:
        return Icons.search;
    }
  }

  AppBar buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: CommonColor.whiteColor,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xffda7c73), Color(0xFFff6f61)],
          ),
        ),
      ),
      title: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: CommonColor.whiteColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Image.asset('assets/images/myTravaly.png', height: 20),
          ),
          SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextWidget(
                text: 'My Travaly',
                color: CommonColor.whiteColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: AppDetails.interBold,
              ),
              TextWidget(
                text: 'Find Your Perfect Stay',
                color: CommonColor.whiteColor.withOpacity(0.9),
                fontSize: 9,
                fontWeight: FontWeight.w400,
                fontFamily: AppDetails.interMedium,
              ),
            ],
          ),
        ],
      ),
      actions: [
        Container(
          margin: EdgeInsets.only(right: 2),
          child: IconButton(
            icon: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: CommonColor.whiteColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: CommonColor.whiteColor.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Icon(
                Icons.notifications_outlined,
                color: CommonColor.whiteColor,
                size: 18,
              ),
            ),
            onPressed: () {},
          ),
        ),
        Container(
          margin: EdgeInsets.only(right: 10),
          child: IconButton(
            icon: CircleAvatar(
              radius: 18,
              backgroundColor: CommonColor.whiteColor,
              child: Text(
                widget.userName
                    .split(' ')
                    .map((n) => n[0])
                    .take(2)
                    .join()
                    .toUpperCase(),
                style: TextStyle(
                  color: Color(0xffda7c73),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            onPressed: _showUserProfile,
          ),
        ),
      ],
    );
  }

  void _showUserProfile() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [CommonColor.whiteColor, Colors.blue.shade50],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      icon: Icon(Icons.close, color: Colors.grey[600]),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(),
                    ),
                  ),
                  SizedBox(height: 8),

                  // Profile Avatar
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xffda7c73), Color(0xFFff6f61)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.3),
                          blurRadius: 20,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.transparent,
                      child: Text(
                        widget.userName
                            .split(' ')
                            .map((n) => n[0])
                            .take(2)
                            .join()
                            .toUpperCase(),
                        style: TextStyle(
                          color: CommonColor.whiteColor,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),

                  Text(
                    widget.userName,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8),

                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Color(0xFFff6f61),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.email_outlined,
                          size: 16,
                          color: CommonColor.whiteColor,
                        ),
                        SizedBox(width: 8),
                        Flexible(
                          child: TextWidget(
                            text: widget.userEmail,

                            fontSize: 14,
                            color: CommonColor.whiteColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24),

                  Divider(color: Colors.grey[300]),
                  SizedBox(height: 16),

                  // Profile Options
                  _buildProfileOption(
                    icon: Icons.person_outline,
                    title: 'Edit Profile',
                    onTap: () {
                      Navigator.pop(context);
                      // Navigate to edit profile
                    },
                  ),
                  SizedBox(height: 12),
                  _buildProfileOption(
                    icon: Icons.bookmark_outline,
                    title: 'My Bookings',
                    onTap: () {
                      Navigator.pop(context);
                      // Navigate to bookings
                    },
                  ),
                  SizedBox(height: 12),
                  _buildProfileOption(
                    icon: Icons.favorite_outline,
                    title: 'Favorites',
                    onTap: () {
                      Navigator.pop(context);
                      // Navigate to favorites
                    },
                  ),
                  SizedBox(height: 12),
                  _buildProfileOption(
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    onTap: () {
                      Navigator.pop(context);
                    },
                  ),
                  SizedBox(height: 20),

                  Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          CommonColor.primaryColor,
                          CommonColor.primaryColor,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.withOpacity(0.3),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout, color: CommonColor.whiteColor),
                          SizedBox(width: 8),
                          Text(
                            'Logout',
                            style: TextStyle(
                              color: CommonColor.whiteColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildProfileOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: CommonColor.whiteColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: Color(0xFFff6f61), size: 20),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[800],
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  Widget buildTextFormField() {
    return TextFormField(
      controller: _controller.searchController,
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        isDense: true,
        constraints: BoxConstraints(maxHeight: 40),
        contentPadding: const EdgeInsets.symmetric(vertical: 0),
        hintText: 'Search your perfect stay...',
        hintStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
        prefixIcon: Icon(
          Icons.search_rounded,
          color: Colors.grey[600],
          size: 20,
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 40,
          minHeight: 40,
        ),
        suffixIcon:
            _controller.searchController.text.isNotEmpty
                ? IconButton(
                  icon: Icon(
                    Icons.cancel_rounded,
                    color: Colors.grey[400],
                    size: 18,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    _controller.searchController.clear();
                    setState(() {
                      _controller.isSearchActive = false;
                      _controller.searchResults = [];
                    });
                  },
                )
                : null,
        suffixIconConstraints: const BoxConstraints(
          minWidth: 40,
          minHeight: 40,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade400, width: 1.5),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      onChanged: _controller.onSearchChanged,
    );
  }
}
