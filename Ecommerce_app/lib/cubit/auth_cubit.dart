import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final FirebaseAuth auth = FirebaseAuth.instance;

  AuthCubit() : super(AuthInitial());

  Future<void> loginUser(String email, String password) async {
    emit(AuthLoading());
    try {} catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }
}
