
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:weather_app_2/bloc/weather/bloc/weather_bloc.dart';
import 'package:weather_app_2/bloc/weather_by_time/bloc/weather_by_time_bloc.dart';
import 'package:weather_app_2/repository/models/weather_by_time.dart';
import 'package:weather_app_2/repository/models/weather_model.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {

  @override
  void initState() {
    super.initState();

    // Fetch current weather
    context.read<WeatherBloc>().add(
      FetchWeatherEvent(),
    );

    // Fetch hourly weather
    context.read<WeatherByTimeBloc>().add(
      FetchWeatherByTimeEvent(),
    );
  }

  // Format time
  String formatTime(String? dateTime) {
    if (dateTime == null || dateTime.isEmpty) {
      return '';
    }

    try {
      final date = DateTime.parse(dateTime);
      return DateFormat('HH:mm').format(date);
    } catch (e) {
      return '';
    }
  }

  // Get today's forecast
  List<ForecastEntry> getTodayForecast(
    List<ForecastEntry>? forecastList,
  ) {
    if (forecastList == null || forecastList.isEmpty) {
      return [];
    }

    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    return forecastList.where((item) {
      if (item.dtTxt == null || item.dtTxt!.isEmpty) {
        return false;
      }

      try {
        final forecastDate = DateFormat('yyyy-MM-dd').format(
          DateTime.parse(item.dtTxt!),
        );

        return forecastDate == today;
      } catch (e) {
        return false;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<WeatherBloc, WeatherState>(
        builder: (context, state) {

          if (state is WeatherLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is WeatherError) {
            return const Center(
              child: Text(
                'Something went wrong!',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 18,
                ),
              ),
            );
          }

          if (state is WeatherLoaded) {

            final WeatherModal response =
                context.read<WeatherBloc>().weatherModal;

            final weatherName =
                response.weather?.isNotEmpty == true
                    ? response.weather!.first.main ?? 'Unknown'
                    : 'Unknown';

            final temperature =
                response.main?.temp?.toStringAsFixed(0) ?? '--';

            return Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xff3976BD),
                    Color(0xff83B9DF),
                    Color(0xff2865A7),
                    Color(0xff123B78),
                  ],
                ),
              ),

              child: SafeArea(
                child: SingleChildScrollView(
                  child: Column(
                    children: [

                      // Location Header
                      Padding(
                        padding: const EdgeInsets.all(25),
                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [

                            Expanded(
                              child: Text(
                                response.name ?? 'Unknown',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 35,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            const Row(
                              children: [
                                Icon(
                                  Icons.tune,
                                  color: Colors.white,
                                  size: 32,
                                ),
                                SizedBox(width: 25),
                                Icon(
                                  Icons.more_vert,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                     SizedBox(height: 30),

                      // Weather Icon
                       Icon(
                        Icons.thunderstorm,
                        color: Color(0xfffff5d5),
                        size: 75,
                      ),

                       SizedBox(height: 55),

                      // Weather Information
                      Text(
                        weatherName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Current temperature',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        '$temperature°',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 115,
                          fontWeight: FontWeight.w300,
                        ),
                      ),

                      // Hourly Forecast
                      SizedBox(
                        height: 285,
                        child: BlocBuilder<
                            WeatherByTimeBloc,
                            WeatherByTimeState>(
                          builder: (context, hourlyState) {

                            if (hourlyState is WeatherByTimeLoading) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }

                            if (hourlyState is WeatherByTimeError) {
                              return const Center(
                                child: Text(
                                  'Unable to load hourly forecast',
                                  style: TextStyle(
                                    color: Colors.white,
                                  ),
                                ),
                              );
                            }

                            if (hourlyState is WeatherByTimeLoaded) {

                              final hourlyResponse = context
                                  .read<WeatherByTimeBloc>()
                                  .weatherByTime;

                              final data = hourlyResponse.list ?? [];

                              final todayForecast =
                                  getTodayForecast(data);

                              if (todayForecast.isEmpty) {
                                return const Center(
                                  child: Text(
                                    'No hourly forecast available',
                                    style: TextStyle(
                                      color: Colors.white,
                                    ),
                                  ),
                                );
                              }

                              return ListView.builder(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                itemCount: todayForecast.length,

                                itemBuilder: (context, index) {

                                  final item = todayForecast[index];

                                  final weather = item.weather;

                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 25,
                                    ),

                                    child: _hourlyItem(
                                      formatTime(item.dtTxt),

                                      weather?.isNotEmpty == true
                                          ? weather!.first.description ?? ''
                                          : '',

                                      false,

                                      weatherIcon:
                                          weather?.isNotEmpty == true
                                              ? weather!.first.icon ?? ''
                                              : '',
                                    ),
                                  );
                                },
                              );
                            }

                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 25),

                      const Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.white54,
                        size: 35,
                      ),

                      const SizedBox(height: 20),

                      // Daily Forecast
                      Container(
                        margin: const EdgeInsets.all(20),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(25),
                        ),

                        child: const Column(
                          children: [

                            DailyItem(
                              date: '11/29',
                              day: 'Yesterday',
                              icon: Icons.cloud,
                              min: '24',
                              max: '33',
                            ),

                            DailyItem(
                              date: '11/30',
                              day: 'Today',
                              icon: Icons.air,
                              min: '24',
                              max: '33',
                            ),

                            DailyItem(
                              date: '12/01',
                              day: 'Tomorrow',
                              icon: Icons.wb_cloudy,
                              min: '25',
                              max: '32',
                            ),

                            DailyItem(
                              date: '12/02',
                              day: 'Wednesday',
                              icon: Icons.wb_sunny,
                              min: '24',
                              max: '31',
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            );
          }

          return const Center(
            child: CircularProgressIndicator(),
          );
        },
      ),
    );
  }

  // Hourly Forecast Widget
  static Widget _hourlyItem(
    String time,
    String type,
    bool selected, {
    required String weatherIcon,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [

        Image.network(
          'https://openweathermap.org/img/wn/$weatherIcon@2x.png',
          width: 50,
          height: 50,

          errorBuilder: (context, error, stackTrace) {
            return const Icon(
              Icons.cloud,
              color: Colors.white,
              size: 35,
            );
          },
        ),

        Text(
          type,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: selected
                ? FontWeight.w600
                : FontWeight.normal,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          time,
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: selected
                ? FontWeight.w600
                : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}

// Daily Forecast Widget
class DailyItem extends StatelessWidget {

  final String date;
  final String day;
  final IconData icon;
  final String min;
  final String max;
  final bool faded;

  const DailyItem({
    super.key,
    required this.date,
    required this.day,
    required this.icon,
    required this.min,
    required this.max,
    this.faded = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),

      child: Row(
        children: [

          Text(
            date,
            style: TextStyle(
              color: faded ? Colors.white38 : Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              day,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: faded ? Colors.white38 : Colors.white70,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          Icon(
            icon,
            color: Colors.white,
            size: 27,
          ),

          const SizedBox(width: 20),

          Text(
            min,
            style: TextStyle(
              color: faded ? Colors.white38 : Colors.white60,
              fontSize: 17,
            ),
          ),

          const SizedBox(width: 15),

          Text(
            max,
            style: TextStyle(
              color: faded ? Colors.white38 : Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
