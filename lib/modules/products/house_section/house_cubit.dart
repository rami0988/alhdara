import 'package:flutter_bloc/flutter_bloc.dart';

import 'house_states.dart';

class HouseCubit extends Cubit<HouseStates> {
  HouseCubit() : super(HouseInitialState());

  static HouseCubit get(context) => BlocProvider.of(context);
}
