// Générer le mock avec: dart run build_runner build
import 'package:dio/dio.dart';
import 'package:mockito/annotations.dart';

@GenerateMocks([Dio])
void main() {}
