import 'package:flutter/material.dart';
import 'package:mytravaly/appDetails.dart';
import 'package:mytravaly/common/commonColor.dart';
import 'package:mytravaly/common/commonWidget.dart';
import 'package:mytravaly/homepage/model/homepageModel.dart';

class HotelCard extends StatelessWidget {
  final Hotel hotel;

  const HotelCard({Key? key, required this.hotel}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: CommonColor.whiteColor,
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey[200]!, width: 1),
      ),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: Image.network(
                      hotel.propertyImage.fullUrl.isNotEmpty
                          ? hotel.propertyImage.fullUrl
                          : 'https://via.placeholder.com/400x200?text=No+Image',
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 180,
                          color: Colors.grey[100],
                          child: Icon(
                            Icons.hotel_rounded,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                // Discount badge (if applicable)
                if (hotel.markedPrice.amount != hotel.staticPrice.amount)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF5252),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        '${(((hotel.markedPrice.amount - hotel.staticPrice.amount) / hotel.markedPrice.amount) * 100).toInt()}% OFF',
                        style: const TextStyle(
                          color: CommonColor.whiteColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextWidget(
                          text: hotel.propertyName,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          fontFamily: AppDetails.interBold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber[50],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: Colors.amber,
                            ),
                            const SizedBox(width: 2),
                            TextWidget(
                              text: '${hotel.propertyStar}',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.amber,
                              fontFamily: AppDetails.interLight,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Location
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,

                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              size: 16,
                              color: Colors.grey[500],
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: TextWidget(
                                text:
                                    '${hotel.propertyAddress.city}, ${hotel.propertyAddress.state}',
                                fontSize: 12,
                                fontFamily: AppDetails.interMedium,
                                color: Colors.grey[600],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Rating
                      if (hotel.googleReview.reviewPresent) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    CommonColor.primaryColor,
                                    CommonColor.primaryColor,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextWidget(
                                    text:
                                        hotel.googleReview.data.overallRating
                                            .toString(),
                                    color: CommonColor.whiteColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    fontFamily: AppDetails.interRegular,
                                  ),
                                  const SizedBox(width: 3),
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 13,
                                    color: CommonColor.whiteColor,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),

                  // Amenities
                  if (hotel.propertyPoliciesAndAmmenities.present) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (hotel.propertyPoliciesAndAmmenities.data.freeWifi)
                          _buildAmenityChip(Icons.wifi_rounded, 'Free WiFi'),
                        if (hotel
                            .propertyPoliciesAndAmmenities
                            .data
                            .freeCancellation)
                          _buildAmenityChip(
                            Icons.event_available_rounded,
                            'Free Cancellation',
                          ),
                        if (hotel
                            .propertyPoliciesAndAmmenities
                            .data
                            .coupleFriendly)
                          _buildAmenityChip(
                            Icons.favorite_rounded,
                            'Couple Friendly',
                          ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 14),
                  const Divider(height: 1),
                  const SizedBox(height: 14),

                  // Price and Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                TextWidget(
                                  text:
                                      hotel.staticPrice.displayAmount.isEmpty
                                          ? hotel.markedPrice.displayAmount
                                          : hotel.staticPrice.displayAmount,
                                  fontFamily: AppDetails.interBold,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: CommonColor.primaryColor,
                                ),

                                if (hotel.markedPrice.amount !=
                                    hotel.staticPrice.amount) ...[
                                  const SizedBox(width: 8),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 3),
                                    child: TextWidget(
                                      text: hotel.markedPrice.displayAmount,
                                      fontSize: 13,
                                      color: Colors.grey[500],
                                      decoration: TextDecoration.lineThrough,
                                      fontFamily: AppDetails.interLight,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            TextWidget(
                              text: 'per night',
                              fontSize: 12,
                              color: Colors.grey[600],
                              fontFamily: AppDetails.interLight,
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          _showBookingConfirmation(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CommonColor.primaryColor,
                          foregroundColor: CommonColor.whiteColor,
                          elevation: 0,
                          visualDensity: VisualDensity(vertical: -2),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: TextWidget(
                          text: 'Book Now',
                          fontFamily: AppDetails.interBold,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmenityChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),

      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: CommonColor.primaryColor),
          const SizedBox(width: 2),
          TextWidget(
            text: label,
            fontSize: 11,
            color: Colors.black,
            fontWeight: FontWeight.w500,
            fontFamily: AppDetails.interMedium,
          ),
        ],
      ),
    );
  }

  void _showBookingConfirmation(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: CommonColor.whiteColor,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder(
                  duration: const Duration(milliseconds: 600),
                  tween: Tween<double>(begin: 0, end: 1),
                  builder: (context, double value, child) {
                    return Transform.scale(
                      scale: value,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.green.shade50,
                        ),
                        child: Icon(
                          Icons.check_circle,
                          size: 70,
                          color: Colors.green.shade600,
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                TextWidget(
                  text: 'Booking Confirmed!',
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                  fontFamily: AppDetails.interBold,
                ),

                const SizedBox(height: 12),

                // Hotel Name
                TextWidget(
                  text: hotel.propertyName,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: CommonColor.primaryColor,
                  fontFamily: AppDetails.interSemiBold,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 8),

                TextWidget(
                  text:
                      'Your booking has been confirmed successfully. A confirmation email has been sent to your registered email address.',
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontFamily: AppDetails.interRegular,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                ),

                const SizedBox(height: 24),

                // Booking Details Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    children: [
                      _buildDetailRow(
                        Icons.calendar_today,
                        'Check-in',
                        'Tomorrow',
                      ),
                      const SizedBox(height: 12),
                      _buildDetailRow(Icons.event, 'Check-out', 'Day after'),
                      const SizedBox(height: 12),
                      _buildDetailRow(
                        Icons.payments,
                        'Total Amount',
                        hotel.staticPrice.displayAmount.isNotEmpty
                            ? hotel.staticPrice.displayAmount
                            : hotel.markedPrice.displayAmount,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(color: CommonColor.primaryColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: TextWidget(
                          text: 'View Details',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: CommonColor.primaryColor,
                          fontFamily: AppDetails.interSemiBold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CommonColor.primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: TextWidget(
                          text: 'Done',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: CommonColor.whiteColor,
                          fontFamily: AppDetails.interSemiBold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: CommonColor.primaryColor),
        const SizedBox(width: 12),
        Expanded(
          child: TextWidget(
            text: label,
            fontSize: 13,
            color: Colors.grey[600],
            fontFamily: AppDetails.interMedium,
          ),
        ),
        TextWidget(
          text: value,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.grey[800],
          fontFamily: AppDetails.interSemiBold,
        ),
      ],
    );
  }
}
