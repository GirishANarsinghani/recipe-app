import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:recipe/core/di/injection_container.dart';
import 'package:recipe/core/theme/theme_cubit.dart';
import 'package:recipe/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:recipe/features/auth/presentation/pages/login_page.dart';
import 'package:recipe/features/recipes/presentation/bloc/favorites_cubit.dart';
import 'package:recipe/features/recipes/presentation/bloc/recipe_list_bloc.dart';
import 'package:recipe/features/recipes/presentation/bloc/recipe_sort_option.dart';
import 'package:recipe/features/recipes/presentation/pages/recipe_detail_page.dart';
import 'package:recipe/features/recipes/presentation/widgets/recipe_card.dart';
import 'package:recipe/features/recipes/presentation/widgets/recipe_card_skeleton.dart';

class RecipeListPage extends StatelessWidget {
  const RecipeListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RecipeListBloc>()..add(const RecipeListStarted()),
      child: const _RecipeListView(),
    );
  }
}

class _RecipeListView extends StatefulWidget {
  const _RecipeListView();

  @override
  State<_RecipeListView> createState() => _RecipeListViewState();
}

class _RecipeListViewState extends State<_RecipeListView> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  bool _showFavoritesOnly = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      context.read<RecipeListBloc>().add(const RecipeLoadMoreRequested());
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Logout')),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<AuthBloc>().add(const AuthLogoutRequested());
    }
  }

  IconData _themeIcon(ThemeMode mode) => switch (mode) {
        ThemeMode.system => Icons.brightness_auto,
        ThemeMode.light => Icons.light_mode,
        ThemeMode.dark => Icons.dark_mode,
      };

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginPage()),
            (route) => false,
          );
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Recipes'),
          actions: [
            IconButton(
              icon: Icon(_showFavoritesOnly ? Icons.favorite : Icons.favorite_border),
              tooltip: 'Favorites only',
              color: _showFavoritesOnly ? Colors.redAccent : null,
              onPressed: () => setState(() => _showFavoritesOnly = !_showFavoritesOnly),
            ),
            BlocBuilder<ThemeCubit, ThemeMode>(
              builder: (context, mode) => IconButton(
                icon: Icon(_themeIcon(mode)),
                tooltip: 'Toggle theme',
                onPressed: () => context.read<ThemeCubit>().cycleTheme(),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
              onPressed: () => _confirmLogout(context),
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            context.read<RecipeListBloc>().add(const RecipeListRefreshed());
            await context.read<RecipeListBloc>().stream.firstWhere(
                  (s) => s is! RecipeListLoaded || !s.isRefreshing,
                );
          },
          child: BlocBuilder<RecipeListBloc, RecipeListState>(
            builder: (context, state) {
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: switch (state) {
                  RecipeListLoading() => const RecipeListSkeletonGrid(),
                  RecipeListError(:final message) => _ErrorView(
                      key: const ValueKey('error'),
                      message: message,
                      onRetry: () =>
                          context.read<RecipeListBloc>().add(const RecipeListStarted()),
                    ),
                  RecipeListLoaded() => _LoadedView(
                      key: const ValueKey('loaded'),
                      state: state,
                      searchController: _searchController,
                      scrollController: _scrollController,
                      showFavoritesOnly: _showFavoritesOnly,
                    ),
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LoadedView extends StatelessWidget {
  final RecipeListLoaded state;
  final TextEditingController searchController;
  final ScrollController scrollController;
  final bool showFavoritesOnly;

  const _LoadedView({
    super.key,
    required this.state,
    required this.searchController,
    required this.scrollController,
    required this.showFavoritesOnly,
  });

  @override
  Widget build(BuildContext context) {
    final favoriteIds = context.watch<FavoritesCubit>().state;
    final recipes = showFavoritesOnly
        ? state.filteredRecipes.where((r) => favoriteIds.contains(r.id)).toList()
        : state.displayedRecipes;
    final hasMore = !showFavoritesOnly && state.hasMore;

    return Column(
      children: [
        if (state.isFromCache)
          Container(
            width: double.infinity,
            color: Colors.amber.shade100,
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            child: Row(
              children: [
                Icon(Icons.cloud_off, size: 16, color: Colors.amber.shade900),
                const SizedBox(width: 6),
                Text(
                  state.isRefreshing ? 'Loading cached recipes...' : 'Offline - showing cached recipes',
                  style: TextStyle(fontSize: 12, color: Colors.amber.shade900),
                ),
              ],
            ),
          )
        else if (state.isRefreshing)
          const LinearProgressIndicator(minHeight: 2),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          child: TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: 'Search recipes...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: searchController.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        searchController.clear();
                        context.read<RecipeListBloc>().add(const RecipeSearchChanged(''));
                      },
                    ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              isDense: true,
            ),
            onChanged: (value) => context.read<RecipeListBloc>().add(RecipeSearchChanged(value)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(
                        label: 'All',
                        selected: state.cuisineFilter == null,
                        onSelected: () =>
                            context.read<RecipeListBloc>().add(const RecipeCuisineFilterChanged(null)),
                      ),
                      ...state.availableCuisines.map(
                        (cuisine) => Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: _FilterChip(
                            label: cuisine,
                            selected: state.cuisineFilter == cuisine,
                            onSelected: () => context
                                .read<RecipeListBloc>()
                                .add(RecipeCuisineFilterChanged(cuisine)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<RecipeSortOption>(
                icon: const Icon(Icons.sort),
                tooltip: 'Sort',
                initialValue: state.sortOption,
                onSelected: (option) =>
                    context.read<RecipeListBloc>().add(RecipeSortChanged(option)),
                itemBuilder: (context) => RecipeSortOption.values
                    .map((option) => PopupMenuItem(value: option, child: Text(option.label)))
                    .toList(),
              ),
            ],
          ),
        ),
        Expanded(
          child: recipes.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 120),
                    Icon(
                      showFavoritesOnly ? Icons.favorite_border : Icons.search_off,
                      size: 64,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        showFavoritesOnly ? 'No favorites yet' : 'No recipes found',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                  ],
                )
              : GridView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.all(12),
                  physics: const AlwaysScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: recipes.length + (hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= recipes.length) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      );
                    }
                    final recipe = recipes[index];
                    return RecipeCard(
                      recipe: recipe,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => RecipeDetailPage(recipeId: recipe.id)),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _FilterChip({required this.label, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 100),
        const Icon(Icons.wifi_off_rounded, size: 64, color: Colors.grey),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(message, textAlign: TextAlign.center),
        ),
        const SizedBox(height: 16),
        Center(
          child: OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
        ),
      ],
    );
  }
}
