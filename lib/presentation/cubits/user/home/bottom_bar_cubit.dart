import 'package:bloc/bloc.dart';

import '../../../../core/services/data_store.dart';


class BottomBarChangeState  {
  final int index;
  BottomBarChangeState(this.index);

}

class BottomBarCubit extends Cubit<BottomBarChangeState>{
  BottomBarCubit():super(BottomBarChangeState(0));
  void changeTabIndex(int index){
    emit(BottomBarChangeState(index));
  }
}


class IsHostModeCubit extends Cubit<bool> {
  IsHostModeCubit() : super(box.get('isHostMode') ?? false);

  void updateHostMode(bool isHostMode) {
    emit(isHostMode);
  }
}

//. for myBooking
class BookingTapBarChangeState  {
  final int index;
  BookingTapBarChangeState(this.index);

}

class BookingTapCubit extends Cubit<BookingTapBarChangeState>{
  BookingTapCubit():super(BookingTapBarChangeState(0));
  void changeTabIndex(int index){
    emit(BookingTapBarChangeState(index));
  }
}


