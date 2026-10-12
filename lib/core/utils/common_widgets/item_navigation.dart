import 'package:flutter/material.dart';
import '../../../presentation/screens/user/Item_detail/item_detail_screen.dart';

commonRouteForItemsDetails(
    BuildContext context,
    id,
    itemInfo,
    itemName,
    itemRating,
    address,
    city,
    region,
    latitude,
    longitude,
    isWishList,
    price,
    itemImage,
    distance) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => ItemDetailScreen(
        id: id,
        itemInfo: itemInfo,
        itemName: itemName,
        itemRating: itemRating,
        address: address,
        city: city,
        region: region,
        latitude: latitude,
        longitude: longitude,
        isWishlist: isWishList,
        price: price,
        itemImage: itemImage,
        distance: distance,
      ),
    ),
  );
}
