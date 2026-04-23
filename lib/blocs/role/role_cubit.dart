import 'package:flutter_bloc/flutter_bloc.dart';

enum ActiveRole { none, patient, provider, caregiver }

class RoleCubit extends Cubit<ActiveRole> {
  RoleCubit() : super(ActiveRole.none);

  void setRole(ActiveRole role) {
    emit(role);
  }

  void clearRole() {
    emit(ActiveRole.none);
  }
}
