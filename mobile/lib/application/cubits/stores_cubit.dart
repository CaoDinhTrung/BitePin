import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/store_entity.dart';

class StoresCubit extends Cubit<List<Store>> {
  StoresCubit()
    : super(const [
        Store(
          id: '1',
          name: 'Bếp Nhà Mình',
          category: StoreCategory.food,
          address: '128 Tân Sơn Nhì, Tân Phú, TP.HCM',
          latitude: 10.7984,
          longitude: 106.6270,
          status: StoreAvailability.open,
          image:
              'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=500&q=80',
          isOwned: true,
        ),
        Store(
          id: '2',
          name: 'Mây Spa & Wellness',
          category: StoreCategory.spa,
          address: '45 Nguyễn Sơn, Tân Phú, TP.HCM',
          latitude: 10.7918,
          longitude: 106.6315,
          status: StoreAvailability.open,
          image:
              'https://images.unsplash.com/photo-1540555700478-4be289fbecef?w=500&q=80',
          isOwned: true,
        ),
        Store(
          id: '3',
          name: 'Tiệm Cà Phê Góc Phố',
          category: StoreCategory.drink,
          address: '36 Lũy Bán Bích, Tân Phú, TP.HCM',
          latitude: 10.7958,
          longitude: 106.6351,
          status: StoreAvailability.temporary,
          image:
              'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=500&q=80',
        ),
        Store(
          id: '4',
          name: 'The Local Barber',
          category: StoreCategory.barber,
          address: '89 Âu Cơ, Tân Phú, TP.HCM',
          latitude: 10.8016,
          longitude: 106.6332,
          status: StoreAvailability.open,
          image:
              'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?w=500&q=80',
        ),
        Store(
          id: '5',
          name: 'Nắng Nail Studio',
          category: StoreCategory.nail,
          address: '22 Thoại Ngọc Hầu, Tân Phú, TP.HCM',
          latitude: 10.7888,
          longitude: 106.6254,
          status: StoreAvailability.holiday,
          image:
              'https://images.unsplash.com/photo-1604654894610-df63bc536371?w=500&q=80',
        ),
        Store(
          id: '6',
          name: 'Phở Phố',
          category: StoreCategory.food,
          address: '76 Lê Trọng Tấn, Tân Phú, TP.HCM',
          latitude: 10.8031,
          longitude: 106.6216,
          status: StoreAvailability.open,
          image:
              'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=500&q=80',
        ),
      ]);
  void update(Store store) => emit([
    for (final item in state)
      if (item.id == store.id) store else item,
  ]);
  bool add(Store store) {
    if (state.where((item) => item.isOwned).length >= 3) return false;
    emit([...state, store]);
    return true;
  }
}
