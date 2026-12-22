import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/entities/user_entity.dart';

/// Holds the user currently displayed on the manager user-details page, so
/// edits made from the dialog are reflected without local page state.
class ManagerUserDetailsCubit extends Cubit<UserEntity> {
  ManagerUserDetailsCubit({required UserEntity targetUser}) : super(targetUser);

  void updateUser(UserEntity updated) => emit(updated);
}
