import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:weather_app_2/bloc/weather/bloc/weather_bloc.dart';
import 'package:weather_app_2/bloc/weather_by_time/bloc/weather_by_time_bloc.dart';
import 'package:weather_app_2/ui/weather_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<WeatherBloc>(
          create: (context) => WeatherBloc(),
        ),

        BlocProvider<WeatherByTimeBloc>(
          create: (context) => WeatherByTimeBloc(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Weather App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        home: const WeatherScreen(),
      ),
    );
  }
}