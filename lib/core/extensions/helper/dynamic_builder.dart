import 'package:flutter/foundation.dart' show kIsWeb;


 bool isMobilePhone() {
    if (!kIsWeb) {
      return true;
    }else {
      return false;
    }
  }

 bool isWeb() {
    return kIsWeb;
  }


int baseWiirthForWeb= 1200;
double headerheight= 280;
bool isScreenInRange(dynamic screenWidth) {
    return screenWidth > 1200 && screenWidth < 1500;
  }
