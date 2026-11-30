part of 'weather_by_time_bloc.dart';

@immutable
sealed class WeatherByTimeState {}

final class WeatherByTimeInitial extends WeatherByTimeState {}
final class WeatherByTimeLoading extends WeatherByTimeState {}
final class WeatherByTimeLoaded extends WeatherByTimeState {}
final class WeatherByTimeError extends WeatherByTimeState {}


