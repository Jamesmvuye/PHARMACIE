// Plateformes sans dart:ffi (web) : pas d'impression directe.
import 'package:pharmagest/features/sales/data/impression.dart';

const bool bluetoothDisponible = false;
const bool windowsDisponible = false;

TransportImprimante? transportBluetooth() => null;
TransportImprimante? transportWindows() => null;
