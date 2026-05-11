import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travel_planner_app/features/planning/presentation/providers/planning_providers.dart';

class WeatherCard extends ConsumerWidget {
  const WeatherCard({super.key, required this.city});

  final String city;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(weatherForCityProvider(city));
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: weatherAsync.when(
          data: (weather) {
            if (weather == null) return const SizedBox.shrink();
            final condition = weather.weather.firstOrNull;
            return Row(
              children: [
                if (condition != null)
                  Image.network(
                    'https://openweathermap.org/img/wn/${condition.icon}@2x.png',
                    width: 52,
                    height: 52,
                    errorBuilder: (context, error, stack) => Icon(
                      Icons.wb_sunny_outlined,
                      size: 40,
                      color: cs.primary,
                    ),
                  )
                else
                  Icon(Icons.wb_sunny_outlined,
                      size: 40, color: cs.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        weather.name,
                        style: tt.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        condition?.description ?? '',
                        style: tt.bodySmall
                            ?.copyWith(color: cs.onSurfaceVariant),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${weather.main.temp.round()}°C',
                      style: tt.titleMedium
                          ?.copyWith(color: cs.primary),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.water_drop_outlined,
                            size: 12, color: cs.onSurfaceVariant),
                        const SizedBox(width: 2),
                        Text(
                          '${weather.main.humidity}%',
                          style: tt.labelSmall
                              ?.copyWith(color: cs.onSurfaceVariant),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.air_outlined,
                            size: 12, color: cs.onSurfaceVariant),
                        const SizedBox(width: 2),
                        Text(
                          '${weather.wind.speed.round()} m/s',
                          style: tt.labelSmall
                              ?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            );
          },
          loading: () => Row(
            children: [
              const SizedBox(
                width: 20,
                height: 20,
                child:
                    CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              Text('Loading weather…', style: tt.bodySmall),
            ],
          ),
          error: (error, _) => Row(
            children: [
              Icon(Icons.cloud_off_outlined,
                  color: cs.onSurfaceVariant),
              const SizedBox(width: 8),
              Text(
                'Weather unavailable',
                style: tt.bodySmall
                    ?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
