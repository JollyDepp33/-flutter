import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/cat_photo.dart';
import '../requests/cat_api.dart';

sealed class CatGalleryState {}

class CatGalleryLoading extends CatGalleryState {}

class CatGalleryLoaded extends CatGalleryState {
  CatGalleryLoaded(this.photos);
  final List<CatPhoto> photos;
}

class CatGalleryError extends CatGalleryState {
  CatGalleryError(this.message);
  final String message;
}

class CatGalleryCubit extends Cubit<CatGalleryState> {
  CatGalleryCubit(this._api) : super(CatGalleryLoading());
  final CatApi _api;

  Future<void> load() async {
    emit(CatGalleryLoading());
    try {
      final photos = await _api.loadPhotos();
      if (!isClosed) emit(CatGalleryLoaded(photos));
    } catch (error) {
      if (!isClosed) {
        emit(
          CatGalleryError(
            'Не удалось загрузить фото. Проверьте подключение и повторите попытку.\n$error',
          ),
        );
      }
    }
  }

  @override
  Future<void> close() {
    _api.close();
    return super.close();
  }
}
