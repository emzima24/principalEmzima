import '../data/mock_data.dart';

import 'dart:math';
import '../models/property_model.dart';

class PropertyService {
  static List<Property>? _cache;

  static Future<List<Property>> getProperties() async {
    if (_cache != null) return _cache!;
    // 1) Filtro: activas y disponibles
    final available = mockProperties
        .where((p) =>
            p.isActive &&
            p.status.trim().toLowerCase() == 'available')
        .toList();

    if (available.isEmpty) return [];

    // 2) Trabajamos con una copia para no mutar el mock
    final pool = List<Property>.from(available);

    // 3) Fila 1: más cara a la izquierda, más barata a la derecha
    pool.sort((a, b) => b.price.compareTo(a.price));
    final mostExpensive = pool.removeAt(0);
    final cheapest = pool.removeLast();

    final middlePool = List<Property>.from(pool);
    middlePool.shuffle(Random());
    final middle = middlePool.take(2).toList();
    for (final p in middle) {
      pool.remove(p);
    }

    final result = <Property>[mostExpensive, ...middle, cheapest];

    // 4) Filas siguientes: bloques de 4 al azar, sin repetir
    while (pool.length >= 4) {
      pool.shuffle(Random());
      final row = pool.take(4).toList();
      for (final p in row) {
        pool.remove(p);
      }
      result.addAll(row);
    }

    // Si quedan menos de 4, se descartan (regla: mostrar de 4 en 4)
    _cache = result;
    return result;
  }
}