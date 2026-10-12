import 'package:flutter/material.dart';
import '../../extensions/workspace.dart';
import '../../../presentation/widgets/user/shimmer_widget.dart';

Widget getErrorImage() {
  // Return a default error image or handle it based on your app's requirements
  return Padding(
    padding: const EdgeInsets.all(10),
    child: Image.asset(
      onlyAppIcon,
      // colorFilter: ColorFilter.mode(grey4, BlendMode.srcIn),
    ),
  );
}

Widget myNetworkImage(String? image) {
  if (image != null && Uri.tryParse(image) != null) {
    return Image.network(
      image,
      fit: BoxFit.cover,
      loadingBuilder: (BuildContext context, Widget child,
          ImageChunkEvent? loadingProgress) {
        if (loadingProgress == null) {
          return child;
        } else {
          return shimmerContainer();
        }
      },
      errorBuilder: (context, exception, stackTrace) {
        return getErrorImage();
      },
    );
  } else {
    return getErrorImage();
  }
}

Widget myNetworkImageWithFit(String? image, BoxFit boxFit) {
  if (image != null && Uri.tryParse(image) != null) {
    return Image.network(
      image,
      fit: boxFit,
      loadingBuilder: (BuildContext context, Widget child,
          ImageChunkEvent? loadingProgress) {
        if (loadingProgress == null) {
          return child;
        } else {
          return shimmerContainer();
        }
      },
      errorBuilder: (context, exception, stackTrace) {
        return getErrorImage();
      },
    );
  } else {
    return getErrorImage();
  }
}

Widget myNetworkImageFillBox(String? image) {
  if (image != null && Uri.tryParse(image) != null) {
    return Image.network(
      image,
      fit: BoxFit.cover,
      loadingBuilder: (BuildContext context, Widget child,
          ImageChunkEvent? loadingProgress) {
        if (loadingProgress == null) {
          return child;
        } else {
          return Container(
            height: 200,
            width: 230,
            color: const Color.fromARGB(255, 250, 247, 247),
            child: shimmerContainer(),
          );
        }
      },
      errorBuilder: (context, exception, stackTrace) {
        return getErrorImage();
      },
    );
  } else {
    return getErrorImage();
  }
}

Widget myNetworkImageFitWidth(String? image, BoxFit boxFit) {
  if (image != null && Uri.tryParse(image) != null) {
    // Valid URL, proceed with loading
    return Image.network(
      image,
      fit: boxFit,
      loadingBuilder: (BuildContext context, Widget child,
          ImageChunkEvent? loadingProgress) {
        if (loadingProgress == null) {
          return child;
        } else {
          return Container(
            height: 200,
            width: 230,
            color: const Color.fromARGB(255, 250, 247, 247),
            child: shimmerContainer(),
          );
        }
      },
      errorBuilder: (context, exception, stackTrace) {
        return getErrorImage();
      },
    );
  } else {
    return getErrorImage();
  }
}
