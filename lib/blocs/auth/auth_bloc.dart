import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/services/auth_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';


class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService = AuthService();

  AuthBloc() : super(AuthInitial()) {
    on<RegisterRequested>(_register);
    on<LoginRequested>(_login);
    on<LogoutRequested>(_logout);
  }
  Future<void> _register(
      RegisterRequested e,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());
    try {
      await _authService.register(e.email, e.password);
      emit(AuthSuccess('user'));
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }


  Future<void> _login(LoginRequested e, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await _authService.login(e.email, e.password);
      final role = await _authService.getUserRole();
      emit(AuthSuccess(role));
    }  catch (e) {
  emit(AuthFailure(
  e is Exception ? e.toString() : 'Login failed',
  ));
  }

}

  Future<void> _logout(
      LogoutRequested e, Emitter<AuthState> emit) async {
    await _authService.logout();
    emit(AuthLoggedOut()); // 🔥 VERY IMPORTANT
  }
}
