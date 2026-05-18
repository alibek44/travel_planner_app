import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travel_planner_app/features/planning/data/models/weather_model.dart';
import 'package:travel_planner_app/features/planning/presentation/providers/planning_providers.dart';

/// Shows current weather for [city] when an OpenWeatherMap API key is
/// configured. Renders nothing (zero height) when:
///   - the key is the placeholder string
///   - the city is not found
///   - any network/parse error occurs
class WeatherCard extends ConsumerWidget {
  const WeatherCard({super.key, required this.city});

  final String city;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(weatherForCityProvider(city));

    return weatherAsync.when(
      // Only render the Card when we have real data.
      data: (weather) {
        if (weather == null) return const SizedBox.shrink();
        return _WeatherContent(weather: weather);
      },
      // Subtle 2-pt progress bar — takes up almost no space.
      loading: () => const Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 4),
        child: LinearProgressIndicator(minHeight: 2),
      ),
      // Silent failure — weather is a nice-to-have, not critical.
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _WeatherContent extends StatelessWidget {
  const _WeatherContent({required this.weather});

  final WeatherResponse weather;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final condition = weather.weather.firstOrNull;

    return Card(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // ── Weather icon ──────────────────────────────────────────────
            SizedBox(
              width: 52,
              height: 52,
              child: condition != null
                  ? Image.network(
                      'https://openweathermap.org/img/wn/${condition.icon}@2x.png',
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, progress) =>
                          progress == null
                              ? child
                              : Center(
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: cs.primary,
                                    ),
                                  ),
                                ),
                      errorBuilder: (_, _, _) => Icon(
                        Icons.wb_sunny_outlined,
                        size: 36,
                        color: cs.primary,
                      ),
                    )
                  : Icon(Icons.wb_sunny_outlined,
                      size: 36, color: cs.primary),
            ),
            const SizedBox(width: 12),

            // ── City + description ────────────────────────────────────────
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

            // ── Temperature + stats ───────────────────────────────────────
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${weather.main.temp.round()}°C',
                  style: tt.titleMedium?.copyWith(color: cs.primary),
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
        ),
      ),
    );
  }
}
