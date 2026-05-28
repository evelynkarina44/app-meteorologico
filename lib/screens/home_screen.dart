import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../providers/clima_provider.dart';
import '../services/firebase_service.dart';
import '../services/location_service.dart';
import '../widgets/clima_card.dart';
import '../widgets/clima_chart.dart';
import '../widgets/clima_map.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();
  final FirebaseService _firebaseService = FirebaseService();
  final LocationService _locationService = LocationService();

  final List<String> _favoriteCities = [
    'São Paulo',
    'Rio de Janeiro',
    'Curitiba',
    'Salvador',
    'Brasília',
  ];

  int _temperatureUnit = 0;
  double? _latitude;
  double? _longitude;
  bool _locationLoading = false;
  bool _expandHistory = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _temperatureLabel =>
      _temperatureUnit == 0 ? '°C' : '°F';

  IconData _getWeatherIcon(String description) {
    final desc = description.toLowerCase();
    
    if (desc.contains('céu limpo') || desc.contains('clear')) {
      return Icons.sunny;
    } else if (desc.contains('nuvem') || desc.contains('cloud')) {
      if (desc.contains('algumas') || desc.contains('few')) {
        return Icons.wb_cloudy;
      }
      return Icons.cloud;
    } else if (desc.contains('chuva') || desc.contains('rain')) {
      return Icons.grain;
    } else if (desc.contains('neve') || desc.contains('snow')) {
      return Icons.ac_unit;
    } else if (desc.contains('trovão') || desc.contains('thunder')) {
      return Icons.flash_on;
    } else if (desc.contains('neblina') || desc.contains('mist')) {
      return Icons.cloud_queue;
    }
    
    return Icons.cloud;
  }

  Color _getWeatherIconColor(String description) {
    final desc = description.toLowerCase();
    
    if (desc.contains('céu limpo') || desc.contains('clear')) {
      return Colors.amber;
    } else if (desc.contains('nuvem') || desc.contains('cloud')) {
      return Colors.grey[600] ?? Colors.grey;
    } else if (desc.contains('chuva') || desc.contains('rain')) {
      return Colors.blue;
    } else if (desc.contains('neve') || desc.contains('snow')) {
      return Colors.cyan;
    } else if (desc.contains('trovão') || desc.contains('thunder')) {
      return Colors.deepOrange;
    } else if (desc.contains('neblina') || desc.contains('mist')) {
      return Colors.blueGrey;
    }
    
    return Colors.grey;
  }

  double _convertTemperature(double celsius) {
    if (_temperatureUnit == 0) {
      return celsius;
    }
    return (celsius * 9 / 5) + 32;
  }

  String _formatTemperature(double celsius) {
    return _convertTemperature(celsius).toStringAsFixed(1);
  }

  Future<void> _fetchWeather(
    WeatherProvider provider,
    String city, {
    bool updateMap = true,
  }) async {
    final String query = city.trim();

    if (query.isEmpty) {
      _showMessage('Digite uma cidade para buscar.');
      return;
    }

    await provider.getWeather(query);

    if (provider.weather == null) {
      _showMessage('Não foi possível obter o clima.');
      return;
    }

    await _firebaseService.saveWeather(provider.weather!);

    if (!updateMap) {
      return;
    }

    // Usar coordenadas que vêm da API
    if (provider.weather!.latitude != null && provider.weather!.longitude != null) {
      if (!mounted) {
        return;
      }

      setState(() {
        _latitude = provider.weather!.latitude;
        _longitude = provider.weather!.longitude;
      });
      debugPrint('✅ Mapa atualizado com coordenadas da API');
    } else {
      debugPrint('⚠️ Coordenadas não disponíveis na API');
    }
  }

  Future<void> _fetchWeatherFromLocation(
      WeatherProvider provider) async {
    setState(() {
      _locationLoading = true;
    });

    try {
      final position =
          await _locationService.getCurrentPosition();

      if (!mounted) {
        return;
      }

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });

      await provider.getWeatherByCoordinates(
        position.latitude,
        position.longitude,
      );

      if (!mounted) {
        return;
      }

      if (provider.weather == null) {
        _showMessage('Não foi possível obter o clima.');
        return;
      }

      await _firebaseService
          .saveWeather(provider.weather!);

      _controller.text = provider.weather!.city;
    } on LocationServiceException catch (e) {
      _showMessage(e.message);
    } finally {
      if (mounted) {
        setState(() {
          _locationLoading = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('app meteorologico'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool isWide = constraints.maxWidth >= 980;

            final leftPanel = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSearchSection(provider),
                const SizedBox(height: 20),
                _buildCurrentWeatherSection(provider),
                const SizedBox(height: 20),
                _buildDetailsSection(provider),
              ],
            );

            final rightPanel = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHistoryPanel(),
              ],
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: leftPanel),
                        const SizedBox(width: 24),
                        Expanded(flex: 2, child: rightPanel),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        leftPanel,
                        const SizedBox(height: 24),
                        rightPanel,
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSearchSection(WeatherProvider provider) {
    final bool isBusy = provider.loading || _locationLoading;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Buscar cidade'),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) => _fetchWeather(provider, value),
              decoration: InputDecoration(
                labelText: 'Digite uma cidade',
                prefixIcon: const Icon(Icons.search),
                hintText: 'Ex: São Paulo, Rio de Janeiro',
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: isBusy
                      ? null
                      : () => _fetchWeather(provider, _controller.text),
                  icon: const Icon(Icons.cloud),
                  label: const Text('Buscar clima'),
                ),
                OutlinedButton.icon(
                  onPressed: _locationLoading
                      ? null
                      : () => _fetchWeatherFromLocation(provider),
                  icon: _locationLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location),
                  label: const Text('Usar localização'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('Cidades favoritas'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _favoriteCities
                  .map(
                    (city) => ActionChip(
                      label: Text(
                        city,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      onPressed:
                          isBusy ? null : () => _fetchWeather(provider, city),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('Unidade de temperatura'),
            const SizedBox(height: 12),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Celsius')),
                ButtonSegment(value: 1, label: Text('Fahrenheit')),
              ],
              selected: {_temperatureUnit},
              onSelectionChanged: (value) {
                setState(() {
                  _temperatureUnit = value.first;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentWeatherSection(WeatherProvider provider) {
    if (provider.loading) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: const [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Buscando clima...'),
            ],
          ),
        ),
      );
    }

    if (provider.weather == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Busque uma cidade para ver o clima atual.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }

    final weather = provider.weather!;
    final double displayTemperature =
        _convertTemperature(weather.temperature);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Clima agora'),
        const SizedBox(height: 16),
        WeatherCard(
          weather: weather,
          displayTemperature: displayTemperature,
          temperatureUnitLabel: _temperatureLabel,
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            onPressed: () {
              Share.share(
                'Clima em ${weather.city}: '
                '${displayTemperature.toStringAsFixed(1)}$_temperatureLabel',
              );
            },
            icon: const Icon(Icons.share),
            label: const Text('Compartilhar'),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailsSection(WeatherProvider provider) {
    if (provider.weather == null) {
      return const SizedBox.shrink();
    }

    final weather = provider.weather!;
    final double displayTemperature =
        _convertTemperature(weather.temperature);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Detalhes'),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Variação de temperatura e umidade',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                WeatherChart(
                  temperature: displayTemperature,
                  humidity: weather.humidity.toDouble(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mapa',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                if (_latitude != null && _longitude != null)
                  WeatherMap(
                    latitude: _latitude!,
                    longitude: _longitude!,
                  )
                else
                  SizedBox(
                    height: 260,
                    child: Center(
                      child: Text(
                        'Ative a localização ou busque uma cidade para ver o mapa.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExtrasSection() {
    return const SizedBox.shrink();
  }

  Widget _buildHistoryPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Histórico climático'),
        const SizedBox(height: 16),
        StreamBuilder<QuerySnapshot>(
          stream: _firebaseService.getHistory(),
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (!snapshot.hasData ||
                snapshot.data!.docs.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: Text(
                      'Nenhum dado encontrado.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                ),
              );
            }

            final docs = snapshot.data!.docs;
            final itemsToShow = _expandHistory ? docs.length : (docs.length > 12 ? 12 : docs.length);

            return Column(
              children: [
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: itemsToShow,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final data =
                        docs[index].data() as Map<String, dynamic>;
                    final double temperature =
                        (data['temperature'] ?? 0).toDouble();
                    final int humidity = data['humidity'] ?? 0;
                    final String description =
                        data['description'] ?? '';
                    final String city = data['city'] ?? 'Cidade';

                    return Card(
                      elevation: 1,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        leading: Icon(
                          _getWeatherIcon(description),
                          color: _getWeatherIconColor(description),
                        ),
                        title: Text(
                          city,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          'Temp: ${_formatTemperature(temperature)}$_temperatureLabel\n'
                          'Umidade: $humidity%',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        trailing: Text(
                          description,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                ),
                if (docs.length > 12)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: FilledButton(
                      onPressed: () {
                        setState(() {
                          _expandHistory = !_expandHistory;
                        });
                      },
                      child: Text(
                        _expandHistory ? 'Ver menos' : 'Ver mais (${docs.length - 12} registros)',
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            letterSpacing: 0.5,
          ),
    );
  }
}
