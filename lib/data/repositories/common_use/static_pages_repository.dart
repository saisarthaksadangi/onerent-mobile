

import '../../../core/services/config.dart';

import '../../../core/services/http_service.dart';

class StaticPagesRepository{
  Future<Map<String, dynamic>> getStaticPages({String ? data, })async{
    try{
      var response;
      if(data == "About Us"){
        response = await httpGet(Config.staticPage, {"id": "2"});
      }else if(data=="Get Help"){
        response = await httpGet(Config.staticPage, {"id": "4"});
      }else if(data == "Give Us Feedback"){
        response = await httpGet(Config.staticPage, {"id": "5"});
      }else if(data == "Terms of Service for Vehicle Owner"){
        response = await httpGet(Config.staticPage, {"id": "11"});
      }else if(data == "Условия обслуживания для владельцев транспортных средств"){
        response = await httpGet(Config.staticPage, {"id": "14"});
      }else if(data == "ข้อกำหนดในการให้บริการสำหรับเจ้าของรถ"){
        response = await httpGet(Config.staticPage, {"id": "15"});
      }else if (data == "Terms and Condition" ||
          data == "Terms of Service for Users & Privacy Policy") {
        response = await httpGet(Config.staticPage, {"id": "1"});
      } else if (data == "Условиями и положениями" ||
          data ==
              "Условия обслуживания для пользователей и политика конфиденциальности") {
        response = await httpGet(Config.staticPage, {"id": "19"});
      } else if (data == "เงื่อนไขและข้อตกลง" ||
          data ==
              "ข้อกำหนดในการให้บริการสำหรับผู้ใช้และนโยบายความเป็นส่วนตัว") {
        response = await httpGet(Config.staticPage, {"id": "13"});
      } else if (data == "شروط الخدمة للمستخدمين وسياسة الخصوصية") {
        response = await httpGet(Config.staticPage, {"id": "20"});
      } else if (data == "شروط الخدمة لمالك المركبة") {
        response = await httpGet(Config.staticPage, {"id": "21"});
      }  else if (data == "Terms & Conditions for Item Delivery") {
        response = await httpGet(Config.staticPage, {"id": "32"});
      }

      return response;
    }catch(e){
      rethrow;
    }
  }
}