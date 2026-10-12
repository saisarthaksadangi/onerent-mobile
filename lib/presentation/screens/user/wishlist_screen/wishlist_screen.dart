import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import '../../../../core/extensions/workspace.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../domain/entities/items_model.dart';
import '../../../cubits/user/wishlist/add_to_wishlist_cubit.dart';
import '../../../widgets/user/check_internet_connection.dart';
import '../../../widgets/user/data_not_found.dart';
import '../../../widgets/user/project_bar.dart';
import '../../../widgets/user/shimmer_widget.dart';
 
class WishListScreen extends StatefulWidget{
  const WishListScreen({super.key});
  @override
  State<WishListScreen> createState() => _WishListScreenState();
}

class _WishListScreenState extends State<WishListScreen> {

  List<dynamic> wishListData = [];
  ItemModel? itemModel;
  bool noData = false;
  @override
  void initState() {
    super.initState();
     if (token.isEmpty) {
      return  ;
    }
   WidgetsBinding.instance.addPostFrameCallback((_) {
     context.read<AddToWishlistCubit>().getWishlistItems();
    });
  }


  stateSetter(fn) => setState(() {});


  @override
  Widget build(BuildContext context) {
    return CustomConnectionNotifier(
      child: Scaffold(
        backgroundColor: notifires.getbgcolor,
        appBar: CustomAppBars(title: "Wishlist".translate(context),titleColor: whiteColor,backgroundColor: getColorBasedOnActiveModuleId(),),
        body:   showerrorWhenloginwithOtherDevice.toString()=="The selected token is invalid."? Center(
          child: showTokenExpirePlease(context),
        ):
         token.isEmpty
            ? Center(
          child: notLoginWidget(context),
        )
           :BlocBuilder<AddToWishlistCubit, AddToWishlistState>(
             builder: (context, state) {
               if(state is WishlistLoadingState){
                   return verticalShimmerWidgetBookable();
               }else if(state is WishListSuccess){
                 itemModel=state.itemModel;
                 wishListData = state.itemModel.data!.items!;
               }else if(state is AddToWishlistFailureState){
                 noData = true;
                 showerrorWhenloginwithOtherDevice=state.error;
               }else if(state is RemoveToListSuccess){
                 itemModel?.data!.items!.removeWhere((e)=>e.id.toString()==state.itemId);
               }
               return Padding(
                 padding: const EdgeInsets.all(15),
                 child: wishListData.isEmpty
                     ? Center(
                   child: buildNoDataWidget(context, "Please add".translate(context)),
                 ):
                  itemVerticalView(wishListData, false, true,
                  stateSetter,false)
               );
             }
           ),
      ),
    );
  }

}