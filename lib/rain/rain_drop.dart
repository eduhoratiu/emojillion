/// Un emoji care cade în ploaie: unde e, cât de mare e, cât de repede cade și se rotește.
library;

// Biblioteca de matematică din Dart; de aici folosim Random și constanta pi.
import 'dart:math';

// Size, dimensiunea suprafeței pe care plouă.
import 'package:flutter/painting.dart';

/// Dimensiunile posibile ale unui emoji în ploaie, în pixeli logici.
///
/// Sunt puține și fixe, ca fiecare dimensiune să fie pregătită pentru desenare o singură dată.
const List<double> dropSizes = [24, 32, 40, 52, 64];

/// Un emoji care cade: poziția centrului, dimensiunea, viteza și rotația lui.
///
/// Câmpurile declarate cu `var` se pot schimba, iar cele cu `final` rămân la fel cât trăiește
/// picătura.
class RainDrop({
  /// Poziția orizontală a centrului, în pixeli logici de la marginea din stânga.
  required var double x,

  /// Poziția verticală a centrului, în pixeli logici de la marginea de sus; negativă deasupra
  /// ecranului.
  required var double y,

  /// Unghiul de rotație, în radiani.
  required var double angle,

  /// Dimensiunea emoji-ului, una din dropSizes.
  required final double size,

  /// Câți pixeli logici coboară într-o secundă.
  required final double speed,

  /// Câți radiani se rotește într-o secundă; negativ înseamnă invers acelor de ceasornic.
  required final double spin,
}) {
  /// Creează o picătură cu valorile date.
  this;

  /// Creează o picătură aleatorie, deasupra suprafeței area, gata să intre în ecran.
  ///
  /// spread spune cât de sus poate începe, ca fracțiune din înălțimea ecranului: 0 o pune chiar
  /// deasupra marginii, 1 o poate pune cu un ecran întreg mai sus, ca picăturile să nu intre
  /// toate deodată.
  factory random(Random random, Size area, {double spread = 0}) {
    final size = dropSizes[random.nextInt(dropSizes.length)];
    return RainDrop(
      x: random.nextDouble() * area.width,
      y: -size - random.nextDouble() * spread * area.height,
      angle: random.nextDouble() * 2 * pi,
      size: size,

      // Viteza ține de înălțimea ecranului: o picătură traversează ecranul în 1,3 până la 4 secunde.
      speed: area.height * (0.25 + random.nextDouble() * 0.5),
      spin: (random.nextDouble() * 2 - 1) * pi,
    );
  }

  /// Mută picătura pentru timpul scurs, în secunde.
  void advance(double seconds) {
    y += speed * seconds;
    angle += spin * seconds;
  }

  /// Spune dacă picătura a ieșit complet pe la marginea de jos a unei suprafețe cu înălțimea dată.
  bool isBelow(double height) => y - size / 2 > height;
}
