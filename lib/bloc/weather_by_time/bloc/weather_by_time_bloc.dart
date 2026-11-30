import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';


import 'package:weather_app_2/repository/apis/weather_by_time_api.dart';
import 'package:weather_app_2/repository/models/weather_by_time.dart';

part 'weather_by_time_event.dart';
part 'weather_by_time_state.dart';



class WeatherByTimeBloc
    extends Bloc<WeatherByTimeEvent, WeatherByTimeState> {

  Weather_by_time_Api weather_by_time_Api = Weather_by_time_Api();

  late WeatherByTimeModel weatherByTime;

  WeatherByTimeBloc() : super(WeatherByTimeInitial()) {

    on<FetchWeatherByTimeEvent>((event, emit) async {

      emit(WeatherByTimeLoading());

      try {
        print("1. Calling API");

        weatherByTime = await weather_by_time_Api.getWeather();

        print("2. API parsing completed");

        emit(WeatherByTimeLoaded());

        print("3. Loaded state emitted");

      } catch (e, stackTrace) {

        print("ERROR OCCURRED: $e");
        print("STACK TRACE: $stackTrace");

        emit(WeatherByTimeError());
      }
    });
  }
}
