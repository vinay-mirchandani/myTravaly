import 'package:flutter/material.dart';
import 'package:mytravaly/appDetails.dart';
import 'package:mytravaly/common/commonColor.dart';
import 'package:mytravaly/common/commonWidget.dart';

import '../../network/apiManager.dart';

class SearchFiltersDialog extends StatefulWidget {
  final DateTime checkIn;
  final DateTime checkOut;
  final int rooms;
  final int adults;
  final int children;
  final ApiManager apiService;
  final String? lastSearchType;
  final List<String>? lastSearchQuery;

  const SearchFiltersDialog({
    required this.checkIn,
    required this.checkOut,
    required this.rooms,
    required this.adults,
    required this.children,
    required this.apiService,
    this.lastSearchType,
    this.lastSearchQuery,
  });

  @override
  State<SearchFiltersDialog> createState() => SearchFiltersDialogState();
}

class SearchFiltersDialogState extends State<SearchFiltersDialog> {
  late DateTime _checkIn;
  late DateTime _checkOut;
  late int _rooms;
  late int _adults;
  late int _children;
  bool _isApplying = false;

  @override
  void initState() {
    super.initState();
    _checkIn = widget.checkIn;
    _checkOut = widget.checkOut;
    _rooms = widget.rooms;
    _adults = widget.adults;
    _children = widget.children;
  }

  Future<void> _selectDate(bool isCheckIn) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isCheckIn ? _checkIn : _checkOut,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        if (isCheckIn) {
          _checkIn = picked;
          if (_checkOut.isBefore(_checkIn.add(const Duration(days: 1)))) {
            _checkOut = _checkIn.add(const Duration(days: 1));
          }
        } else {
          _checkOut = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: CommonColor.whiteColor,
      title: TextWidget(text: 'Search Filters',fontSize: 16,fontFamily: AppDetails.interBold,),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: TextWidget(text:'Check-in',fontSize: 14,fontFamily: AppDetails.interSemiBold,),
              subtitle: TextWidget(
                text: '${_checkIn.day}/${_checkIn.month}/${_checkIn.year}',
               fontWeight: FontWeight.bold,
                fontSize: 12,
                fontFamily: AppDetails.interRegular,
              ),
              onTap: () => _selectDate(true),
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title:  TextWidget(text: 'Check-out',fontSize: 14,fontFamily: AppDetails.interSemiBold,),
              subtitle: TextWidget(text:
                '${_checkOut.day}/${_checkOut.month}/${_checkOut.year}',
                fontWeight: FontWeight.bold,
                fontSize: 12,
                fontFamily: AppDetails.interRegular,              ),
              onTap: () => _selectDate(false),
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.hotel),
              title:  TextWidget(text: 'Rooms',fontSize: 14,fontFamily: AppDetails.interSemiBold),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed:
                        _rooms > 1 ? () => setState(() => _rooms--) : null,
                  ),
                  TextWidget(
                  text  :_rooms.toString(),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    fontFamily: AppDetails.interRegular,
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed:
                        _rooms < 10 ? () => setState(() => _rooms++) : null,
                  ),
                ],
              ),
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.person, color: Color(0xffda7c73)),
              title:  TextWidget(text: 'Adults',fontSize: 14,fontFamily: AppDetails.interSemiBold),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed:
                        _adults > 1 ? () => setState(() => _adults--) : null,
                  ),
                  TextWidget(
                  text:  _adults.toString(),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    fontFamily: AppDetails.interRegular,
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed:
                        _adults < 20 ? () => setState(() => _adults++) : null,
                  ),
                ],
              ),
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.child_care),
              title:  TextWidget(text: 'Children',fontSize: 14,fontFamily: AppDetails.interSemiBold),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed:
                        _children > 0
                            ? () => setState(() => _children--)
                            : null,
                  ),
                  TextWidget(
                  text:   _children.toString(),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    fontFamily: AppDetails.interRegular,
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed:
                        _children < 10
                            ? () => setState(() => _children++)
                            : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child:  TextWidget(text: 'Cancel',fontSize: 14,fontFamily: AppDetails.interSemiBold,color: Colors.black,),
        ),
        ElevatedButton(
          style: ButtonStyle(backgroundColor: MaterialStateProperty.all<Color>(CommonColor.primaryColor)),
          onPressed:
              _isApplying
                  ? null
                  : () async {
                    if (widget.lastSearchType != null &&
                        widget.lastSearchQuery != null &&
                        widget.lastSearchQuery!.isNotEmpty) {
                      print("Applying filters with search context");
                      setState(() {
                        _isApplying = true;
                      });

                      try {
                        final hotels = await widget.apiService
                            .getSearchResultListOfHotels(
                              checkIn: _checkIn,
                              checkOut: _checkOut,
                              rooms: _rooms,
                              adults: _adults,
                              children: _children,
                              searchType: widget.lastSearchType!,
                              searchQuery: widget.lastSearchQuery!,
                              accommodation: ['all'],
                              limit: 20,
                            );

                        if (mounted) {
                          Navigator.pop(context, {
                            'checkIn': _checkIn,
                            'checkOut': _checkOut,
                            'rooms': _rooms,
                            'adults': _adults,
                            'children': _children,
                            'hotels': hotels, // Return the fetched hotels
                          });
                        }
                      } catch (e) {
                        setState(() {
                          _isApplying = false;
                        });

                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error applying filters: $e'),
                            ),
                          );
                        }
                      }
                    } else {
                      // No search context - just return filter values (homepage will reload)
                      print("Applying filters without search context");
                      Navigator.pop(context, {
                        'checkIn': _checkIn,
                        'checkOut': _checkOut,
                        'rooms': _rooms,
                        'adults': _adults,
                        'children': _children,
                      });
                    }
                  },
          child:
              _isApplying
                  ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(CommonColor.whiteColor),
                    ),
                  )
                  :  TextWidget(text: 'Apply',fontSize: 14,fontFamily: AppDetails.interSemiBold,color: CommonColor.whiteColor,),
        ),
      ],
    );
  }
}
