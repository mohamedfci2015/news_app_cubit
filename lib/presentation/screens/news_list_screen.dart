import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app/cubits/news_list_cubit/news_list_cubit.dart';
import 'package:news_app/data/models/news_model.dart';
import '../widgets/news_card.dart';
import 'news_detail_screen.dart';

class NewsListScreen extends StatefulWidget {
  const NewsListScreen({super.key});

  @override
  State<NewsListScreen> createState() => _NewsListScreenState();
}

class _NewsListScreenState extends State<NewsListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<NewsListCubit>().getNewFromApi(searchedItem: 'Egypt');
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<NewsListCubit, NewsListState>(
      listener: (context, state) {
        if (state is NewsListSuccess) {
          _searchController.clear();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              const Text('Top News'),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Type to search..',
                    hintStyle: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.search),
                      iconSize: 32,
                      onPressed: () {
                        context.read<NewsListCubit>().getNewFromApi(
                          searchedItem: _searchController.text,
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        body: BlocBuilder<NewsListCubit, NewsListState>(
          builder: (context, state) {
            if (state is NewsListInitial) {
              return const Center(
                child: Text(
                  'Welcome to news app, please click "Get news" to see todays news',
                ),
              );
            } else if (state is NewsListLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is NewsListSuccess) {
              final List<NewsModel> newsList = state.newsList;

              if (newsList.isEmpty) {
                return const Center(
                  child: Text(
                    'No news available. Tap "Get News" to fetch articles.',
                  ),
                );
              }

              return ListView.builder(
                itemCount: newsList.length,
                itemBuilder: (context, index) {
                  return NewsCard(
                    news: newsList[index],
                    onTap: () {
                      Navigator.of(context).push(
                        PageRouteBuilder(
                          transitionDuration: const Duration(milliseconds: 400),
                          pageBuilder: (_, __, ___) =>
                              NewsDetailScreen(article: newsList[index]),
                          transitionsBuilder: (_, anim, __, child) =>
                              FadeTransition(opacity: anim, child: child),
                        ),
                      );
                    },
                  );
                },
              );
            } else {
              return const Center(
                child: Text('Error fetching news. Please try again.'),
              );
            }
          },
        ),
      ),
    );
  }
}
