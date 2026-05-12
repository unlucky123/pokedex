import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const PokedexApp());
}

class PokedexApp extends StatelessWidget {
  const PokedexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pokedex',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE53935),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
        useMaterial3: true,
      ),
      home: const PokemonListScreen(),
    );
  }
}

class PokemonListScreen extends StatefulWidget {
  const PokemonListScreen({super.key});

  @override
  State<PokemonListScreen> createState() => _PokemonListScreenState();
}

class _PokemonListScreenState extends State<PokemonListScreen> {
  late final Future<List<PokemonEntry>> _pokemonFuture;
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _pokemonFuture = PokeApi.fetchPokemonList();
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pokedex'), centerTitle: false),
      body: FutureBuilder<List<PokemonEntry>>(
        future: _pokemonFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return ErrorState(
              message: 'Could not load Pokemon. Check your connection.',
              details: snapshot.error.toString(),
            );
          }

          final pokemon = snapshot.data ?? [];
          final filteredPokemon = pokemon.where((entry) {
            return entry.name.contains(_query) || entry.id.toString() == _query;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: SearchBar(
                  controller: _searchController,
                  leading: const Icon(Icons.search),
                  hintText: 'Search by name or number',
                  trailing: [
                    if (_query.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: _searchController.clear,
                      ),
                  ],
                ),
              ),
              Expanded(
                child: filteredPokemon.isEmpty
                    ? const Center(child: Text('No Pokemon found'))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                        itemCount: filteredPokemon.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final entry = filteredPokemon[index];
                          return PokemonListTile(
                            pokemon: entry,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => PokemonDetailScreen(
                                    pokemonName: entry.name,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class PokemonListTile extends StatelessWidget {
  const PokemonListTile({
    required this.pokemon,
    required this.onTap,
    super.key,
  });

  final PokemonEntry pokemon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Image.network(
                pokemon.imageUrl,
                height: 64,
                width: 64,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.catching_pokemon),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pokemon.displayName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pokemon.formattedId,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class PokemonDetailScreen extends StatelessWidget {
  const PokemonDetailScreen({required this.pokemonName, super.key});

  final String pokemonName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(capitalize(pokemonName))),
      body: FutureBuilder<PokemonDetail>(
        future: PokeApi.fetchPokemonDetail(pokemonName),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return ErrorState(
              message: 'Could not load details.',
              details: snapshot.error.toString(),
            );
          }

          final pokemon = snapshot.requireData;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: Image.network(
                  pokemon.imageUrl,
                  height: 190,
                  width: 190,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.catching_pokemon, size: 120),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  pokemon.formattedId,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: pokemon.types.map((type) {
                  return Chip(
                    label: Text(capitalize(type)),
                    backgroundColor: typeColor(type),
                    labelStyle: const TextStyle(color: Colors.white),
                    side: BorderSide.none,
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: MetricCard(
                      label: 'Height',
                      value: '${pokemon.height / 10} m',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: MetricCard(
                      label: 'Weight',
                      value: '${pokemon.weight / 10} kg',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text('Base stats', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              ...pokemon.stats.map((stat) => StatBar(stat: stat)),
            ],
          );
        },
      ),
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Text(value, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}

class StatBar extends StatelessWidget {
  const StatBar({required this.stat, super.key});

  final PokemonStat stat;

  @override
  Widget build(BuildContext context) {
    final progress = (stat.value.clamp(0, 150) / 150).toDouble();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(capitalize(stat.name.replaceAll('-', ' ')))),
              Text(
                stat.value.toString(),
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            borderRadius: BorderRadius.circular(999),
          ),
        ],
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({required this.message, required this.details, super.key});

  final String message;
  final String details;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 44,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              details,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class PokeApi {
  static const _baseUrl = 'https://pokeapi.co/api/v2';

  static Future<List<PokemonEntry>> fetchPokemonList() async {
    final uri = Uri.parse('$_baseUrl/pokemon?limit=151&offset=0');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final results = body['results'] as List<dynamic>;
    return results
        .map((item) => PokemonEntry.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<PokemonDetail> fetchPokemonDetail(String name) async {
    final uri = Uri.parse('$_baseUrl/pokemon/$name');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }

    return PokemonDetail.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }
}

class PokemonEntry {
  const PokemonEntry({required this.name, required this.url});

  factory PokemonEntry.fromJson(Map<String, dynamic> json) {
    return PokemonEntry(
      name: json['name'] as String,
      url: json['url'] as String,
    );
  }

  final String name;
  final String url;

  int get id =>
      int.tryParse(
        Uri.parse(url).pathSegments.where((s) => s.isNotEmpty).last,
      ) ??
      0;

  String get imageUrl =>
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$id.png';

  String get displayName => capitalize(name);

  String get formattedId => '#${id.toString().padLeft(3, '0')}';
}

class PokemonDetail {
  const PokemonDetail({
    required this.id,
    required this.name,
    required this.height,
    required this.weight,
    required this.types,
    required this.stats,
    required this.imageUrl,
  });

  factory PokemonDetail.fromJson(Map<String, dynamic> json) {
    final sprites = json['sprites'] as Map<String, dynamic>;
    return PokemonDetail(
      id: json['id'] as int,
      name: json['name'] as String,
      height: json['height'] as int,
      weight: json['weight'] as int,
      types: (json['types'] as List<dynamic>)
          .map(
            (item) =>
                ((item as Map<String, dynamic>)['type']
                        as Map<String, dynamic>)['name']
                    as String,
          )
          .toList(),
      stats: (json['stats'] as List<dynamic>)
          .map((item) => PokemonStat.fromJson(item as Map<String, dynamic>))
          .toList(),
      imageUrl:
          (sprites['front_default'] as String?) ??
          'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/${json['id']}.png',
    );
  }

  final int id;
  final String name;
  final int height;
  final int weight;
  final List<String> types;
  final List<PokemonStat> stats;
  final String imageUrl;

  String get formattedId => '#${id.toString().padLeft(3, '0')}';
}

class PokemonStat {
  const PokemonStat({required this.name, required this.value});

  factory PokemonStat.fromJson(Map<String, dynamic> json) {
    return PokemonStat(
      name: (json['stat'] as Map<String, dynamic>)['name'] as String,
      value: json['base_stat'] as int,
    );
  }

  final String name;
  final int value;
}

String capitalize(String value) {
  if (value.isEmpty) return value;
  return value[0].toUpperCase() + value.substring(1);
}

Color typeColor(String type) {
  return switch (type) {
    'grass' => const Color(0xFF3FA34D),
    'fire' => const Color(0xFFE4572E),
    'water' => const Color(0xFF2F80ED),
    'electric' => const Color(0xFFF2C94C),
    'psychic' => const Color(0xFFBB4D8F),
    'ice' => const Color(0xFF56CCF2),
    'dragon' => const Color(0xFF5B5FC7),
    'dark' => const Color(0xFF3D3D3D),
    'fairy' => const Color(0xFFE66BA0),
    'fighting' => const Color(0xFFC0392B),
    'poison' => const Color(0xFF8E44AD),
    'ground' => const Color(0xFFB7791F),
    'flying' => const Color(0xFF6C8AE4),
    'bug' => const Color(0xFF7CB342),
    'rock' => const Color(0xFF8D6E63),
    'ghost' => const Color(0xFF6A4C93),
    'steel' => const Color(0xFF607D8B),
    _ => const Color(0xFF6B7280),
  };
}
