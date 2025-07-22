/*
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../custom_widgets/custom_delete_dialog.dart';
import '../models/property_model.dart';
import '../services/firestore_api.dart';

class DeleteListingsScreen extends StatefulWidget {
  final List<PropertyModel> properties;
  final String userId;
  final bool isCurrentUser;
  final Future<void> Function() onRefresh;

  const DeleteListingsScreen({
    super.key,
    required this.properties,
    required this.userId,
    required this.isCurrentUser,
    required this.onRefresh,
  });

  @override
  State<DeleteListingsScreen> createState() => _DeleteListingsScreenState();
}

class _DeleteListingsScreenState extends State<DeleteListingsScreen> {
  String _activeSort = "";
  bool _isSizeAscending = true;
  bool _isDateAscending = true;

  void _sortBySize() {
    setState(() {
      _activeSort = "Size";
      widget.properties.sort((a, b) {
        double sizeA = _extractAndConvertSize(a.size);
        double sizeB = _extractAndConvertSize(b.size);
        return _isSizeAscending
            ? sizeA.compareTo(sizeB)
            : sizeB.compareTo(sizeA);
      });
      _isSizeAscending = !_isSizeAscending;
    });
  }


  void _sortByDate() {
    setState(() {
      _activeSort = "Date";
      widget.properties.sort((a, b) {
        DateTime dateA = (a.timestamp is Timestamp)
            ? (a.timestamp as Timestamp).toDate()
            : DateTime.tryParse(a.timestamp.toString()) ?? DateTime(1970);
        DateTime dateB = (b.timestamp is Timestamp)
            ? (b.timestamp as Timestamp).toDate()
            : DateTime.tryParse(b.timestamp.toString()) ?? DateTime(1970);
        return _isDateAscending
            ? dateA.compareTo(dateB)
            : dateB.compareTo(dateA);
      });
      _isDateAscending = !_isDateAscending; // Toggle karega
    });
  }
  double _extractAndConvertSize(String? size) {
    if (size == null) return 0;

    size = size.toLowerCase();
    String numericPart = size.replaceAll(RegExp(r'[^0-9.]'), '');
    double number = double.tryParse(numericPart) ?? 0;

    if (size.contains("acre")) {
      return number * 43560; // 1 acre = 43,560 sq.ft
    } else if (size.contains("sq yard") || size.contains("sq. yard") || size.contains("sqyard")) {
      return number * 9; // 1 sq.yard = 9 sq.ft
    } else if (size.contains("sq feet") || size.contains("sq. feet") || size.contains("sqft")) {
      return number; // already in sq.ft
    } else {
      return number; // fallback
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context, true),
                    child:
                    Icon(Icons.arrow_back, color: Colors.white, size: 28.r),
                  ),
                  Row(
                    children: [
                      _buildSortButton(
                        'Size',
                        _activeSort == "Size",
                        _sortBySize,
                        isAscending:
                        _activeSort == "Size" ? _isSizeAscending : null,
                      ),
                      SizedBox(width: 15.w),
                      _buildSortButton(
                        'Uploaded date',
                        _activeSort == "Date",
                        _sortByDate,
                        isAscending:
                        _activeSort == "Date" ? _isDateAscending : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 10.h),
            Expanded(
                child: widget.properties.isNotEmpty
                    ? ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: widget.properties.length,
                  itemBuilder: (context, index) {
                    final property = widget.properties[index];
                    return ListingCardWidget(
                      property: property,
                      onDelete: () async {
                        final result = await showDialog(
                          context: context,
                          builder: (context) => const CustomDeleteDialog(
                              content: "listing"),
                        );
                        if (result == true) {
                          try {
                            EasyLoading.show(status: "Please wait...");
                            await FirestoreApi.deleteProperty(
                                property.docId ?? '');
                            await widget.onRefresh(); // refresh data
                            EasyLoading.dismiss();
                            setState(() {
                              widget.properties.removeAt(index);
                            });
                          } catch (e) {
                            EasyLoading.dismiss();
                            EasyLoading.showToast(e.toString());
                          }
                        }
                      },
                    );
                  },
                )
                    : Center(
                  child: Text(
                    "No listings available",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontFamily: 'Poppins',
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildSortButton(String label, bool isActive, VoidCallback onTap,
      {bool? isAscending}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          // Custom icon hamesha same rahega
          Image.asset(
            'assets/Group4.png',
            height: 45.h,
            width: 45.w,
          ),
          SizedBox(height: 5.h),
          Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.blueAccent : Colors.white,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

}

class ListingCardWidget extends StatelessWidget {
  final PropertyModel property;
  final VoidCallback onDelete;

  const ListingCardWidget({
    super.key,
    required this.property,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double imageWidth = screenWidth * 0.30;
    double imageHeight = screenWidth * 0.40;

    String formattedDate = '';
    if (property.timestamp is Timestamp) {
      DateTime dateTime = property.timestamp!.toDate();
      formattedDate = DateFormat('MMM dd, yyyy').format(dateTime);
    } else if (property.timestamp is String) {
      formattedDate = property.timestamp.toString();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black26, blurRadius: 6, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                ),
                child: Image.network(
                  property.image1 ?? "",
                  width: imageWidth,
                  height: imageHeight,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: imageWidth,
                    height: imageHeight,
                    color: Colors.grey.shade300,
                    child: Icon(Icons.image, size: 50.r, color: Colors.grey),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(12.0.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildRichText(
                                "Category", property.propertyCategory ?? ""),
                            GestureDetector(
                              onTap: onDelete,
                              child: Image.asset('assets/del.png',
                                  width: 25.w, height: 25.h),
                            ),
                          ]),
                      _buildRichText("Type", property.listingType ?? ""),
                      _buildRichText("Price", property.price.toString()),
                      _buildRichText("Size", property.size ?? ""),
                      _buildRichText("Location", property.location ?? "",
                          isLink: true),
                      _buildRichText(
                          "Possession", property.possessionStatus ?? "-"),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Container(
            height: 55.h,
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: const BoxDecoration(
              color: Color(0xFF0F375B),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(' $formattedDate',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.r,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400)),
                Text('Size: ${property.size}',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.r,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w400)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRichText(String label, String value,
      {bool isLink = false, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: GestureDetector(
        onTap: isLink ? onTap : null,
        child: RichText(
          text: TextSpan(
            text: "$label: ",
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black87,
              fontFamily: 'Poppins',
              fontSize: 12.r,
              letterSpacing: 0.15,
            ),
            children: [
              TextSpan(
                text: value,
                style: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontFamily: 'Poppins',
                  letterSpacing: 0.15,
                  color: isLink ? Colors.blue : Colors.black87,
                  decoration:
                  isLink ? TextDecoration.underline : TextDecoration.none,
                ),
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
*/
