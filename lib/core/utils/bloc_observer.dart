import 'package:flutter_bloc/flutter_bloc.dart';

class MyBlocObserver extends BlocObserver {
  @override
  void onCreate(BlocBase bloc) {
    super.onCreate(bloc);
    print('${_spacer}onCreate -- ${bloc.runtimeType}');
  }

  @override
  void onEvent(Bloc bloc, Object? event) {
    super.onEvent(bloc, event);
    print('${_spacer}onEvent -- ${bloc.runtimeType}, $event');
  }

  @override
  void onChange(BlocBase bloc, Change change) {
    try {
      super.onChange(bloc, change);
      print('${_spacer}onChange -- ${bloc.runtimeType}, $change');
    } catch (e, s) {
      print('${_spacer}ERROR IN onChange -- ${bloc.runtimeType}: $e');
      print(s);
    }
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    try {
      super.onError(bloc, error, stackTrace);
      print('${_spacer}onError -- ${bloc.runtimeType}, $error');
      print(stackTrace);
    } catch (e, s) {
      print('${_spacer}ERROR IN onError -- ${bloc.runtimeType}: $e');
      print(s);
    }
  }

  @override
  void onClose(BlocBase bloc) {
    super.onClose(bloc);
    print('${_spacer}onClose -- ${bloc.runtimeType}');
  }

  final String _spacer = '===========> ';
}
