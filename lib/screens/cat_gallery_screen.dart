import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cat_gallery_cubit.dart';
import 'main_screen.dart';
import '../requests/cat_api.dart';

class CatGalleryScreen extends StatelessWidget {
  const CatGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => CatGalleryCubit(CatApi())..load(),
    child: const _CatGalleryView(),
  );
}

class _CatGalleryView extends StatelessWidget {
  const _CatGalleryView();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('10 фотографий котов'),
      actions: [
        IconButton(
          tooltip: 'Калькулятор ИМТ',
          icon: const Icon(Icons.calculate_outlined),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MainScreen()),
          ),
        ),
      ],
    ),
    body: BlocBuilder<CatGalleryCubit, CatGalleryState>(
      builder: (context, state) {
        if (state is CatGalleryLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is CatGalleryError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.wifi_off, size: 48),
                  const SizedBox(height: 12),
                  Text(state.message, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: context.read<CatGalleryCubit>().load,
                    child: const Text('Повторить'),
                  ),
                ],
              ),
            ),
          );
        }
        final photos = (state as CatGalleryLoaded).photos;
        return RefreshIndicator(
          onRefresh: context.read<CatGalleryCubit>().load,
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: photos.length,
            itemBuilder: (context, index) {
              final photo = photos[index];
              return Card(
                clipBehavior: Clip.antiAlias,
                margin: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AspectRatio(
                      aspectRatio: 4 / 3,
                      child: Image.network(
                        photo.url,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Center(
                          child: Icon(Icons.broken_image_outlined, size: 48),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        'Фото ${index + 1} из ${photos.length} • ${photo.width} × ${photo.height} пикселей',
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    ),
  );
}
