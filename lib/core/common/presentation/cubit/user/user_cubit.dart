// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:halla/core/common/domain/entities/user.dart';
import 'package:halla/core/common/domain/usecase/add_user_to_local_usecase.dart';
import 'package:halla/core/common/domain/usecase/delete_user_from_local_usecase.dart';
import 'package:halla/core/common/domain/usecase/get_user_from_local_usecase.dart';
import 'package:halla/core/common/domain/usecase/is_user_saved_local_usecase.dart';
import 'package:halla/core/common/domain/usecase/usecase.dart';
import 'package:halla/core/notification/data/notification_messaging.dart';
import 'package:halla/core/notification/repositories/notification_repositories.dart';

part 'user_state.dart';

class UserCubit extends Cubit<UserState> {
  AddUserToLocalUsecase addUserToLocalUsecase;
  GetUserFromLocalUsecase getUserFromLocalUsecase;
  IsUserSavedLocalUsecase isUserSavedLocalUsecase;
  DeleteUserFromLocalUsecase deleteUserFromLocalUsecase;
  NotificationRepository notificationRepository;

  UserCubit(
    this.addUserToLocalUsecase,
    this.getUserFromLocalUsecase,
    this.isUserSavedLocalUsecase,
    this.deleteUserFromLocalUsecase,
    this.notificationRepository,
  ) : super(UserInitial());

  User? user;

  static UserCubit get(BuildContext context) => BlocProvider.of(context);

  void updateUser({
    User? user,
  }) async {
    if (user == null) {
      this.user = null;
      emit(UserInitial());
    } else {
      this.user = user;
      NotificationMessaging.initialize();
      await notificationRepository.updateUserFCMToken(user.id);
      if (!user.isGuest) {
        await addUserToLocal();
      }
      emit(UserLoggedIn(
        user: user,
      ));
    }
  }

  Future<bool> isUserSavedToLocal() async {
    final res = await isUserSavedLocalUsecase(NoParams());
    return res.fold(
      (l) => false,
      (r) => r,
    );
  }

  Future<void> addUserToLocal() async {
    final currentUser = user;
    if (currentUser != null) {
      await addUserToLocalUsecase(
          AddUserToLocalUsecaseParams(user: currentUser));
    }
  }

  Future<void> getUserFromLocal() async {
    final res = await getUserFromLocalUsecase(NoParams());
    return res.fold(
      (l) {
        updateUser(user: null);
      },
      (r) {
        updateUser(user: r);
      },
    );
  }

  Future<void> deleteUserFromLocal() async {
    final currentUser = user;
    if (currentUser != null) {
      await notificationRepository.deleteUserFCMToken(currentUser.id);
    }
    final res = await deleteUserFromLocalUsecase(NoParams());
    res.fold(
      (l) => updateUser(user: null),
      (r) => updateUser(user: null),
    );
  }

  Future<bool> isUserLogIn() async {
    final res = await getUserFromLocalUsecase(NoParams());
    return res.fold(
      (l) {
        return false;
      },
      (r) {
        return true;
      },
    );
  }
}
