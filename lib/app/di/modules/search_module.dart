import 'package:get_it/get_it.dart';

import '../../../features/search/presentation/bloc/search/search_bloc.dart';

void registerSearchModule(GetIt sl) {
  sl.registerFactory(() => SearchBloc(searchAyats: sl()));
}
