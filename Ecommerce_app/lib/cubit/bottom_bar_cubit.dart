import 'package:bloc/bloc.dart';

part 'bottom_bar_state.dart';

class BottomBarCubit extends Cubit<BottomBarState> {
  BottomBarCubit() : super(BottomSuccess(isShow: true));

  toggle(bool value) {
    emit(BottomSuccess(isShow: value));
  }
}
