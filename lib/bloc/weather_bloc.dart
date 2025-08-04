// weather_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:weather/bloc/weather_event.dart';
import 'package:weather/bloc/weather_state.dart';
import 'package:weather/models/weather_models.dart';

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  WeatherBloc() : super(WeatherInitial()) {
    on<FetchWeather>(_onFetchWeather);
  }

  Future<void> _onFetchWeather(
    FetchWeather event,
    Emitter<WeatherState> emit,
  ) async {
    emit(WeatherLoading());

    const apiKey = '7dc2c2a14b9c226ccf38a55499aae46b';
    const baseUrl = 'https://api.openweathermap.org/data/2.5/weather';

    try {
      final response = await Dio().get(
        baseUrl,
        queryParameters: {'q': event.city, 'appid': apiKey, 'units': 'metric'},
      );

      if (response.statusCode == 200) {
        final weather = WeatherModel.fromJson(response.data);
        emit(WeatherLoaded(weather));
      } else if (response.statusCode == 404) {
        emit(WeatherError("City not found"));
      } else {
        emit(WeatherError("Failed to fetch weather"));
      }
    } catch (e) {
      emit(WeatherError("Something went wrong: $e"));
    }
  }
}
