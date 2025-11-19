import 'dart:convert';
import '../models/appointment.dart';
import '../models/service.dart';
import '../services/local_storage.dart';

class AppointmentController {
  static const String _appointmentsKey = 'appointments';

  Future<void> createAppointment(Appointment appointment) async {
    final appointmentsJson = LocalStorage.getString(_appointmentsKey);
    List<dynamic> appointmentsList = appointmentsJson != null
        ? jsonDecode(appointmentsJson)
        : [];
    appointmentsList.add(appointment.toMap());
    await LocalStorage.saveString(_appointmentsKey, jsonEncode(appointmentsList));
  }

  Future<void> updateAppointmentStatus(
      String appointmentId, AppointmentStatus status) async {
    final appointmentsJson = LocalStorage.getString(_appointmentsKey);
    if (appointmentsJson == null) return;

    List<dynamic> appointmentsList = jsonDecode(appointmentsJson);
    final index = appointmentsList.indexWhere((a) => a['id'] == appointmentId);
    if (index != -1) {
      appointmentsList[index]['status'] = status.name;
      await LocalStorage.saveString(_appointmentsKey, jsonEncode(appointmentsList));
    }
  }

  List<Appointment> getAppointmentsByUser(String userId) {
    final appointmentsJson = LocalStorage.getString(_appointmentsKey);
    if (appointmentsJson == null) return [];

    List<dynamic> appointmentsList = jsonDecode(appointmentsJson);
    return appointmentsList
        .where((a) => a['userId'] == userId)
        .map((a) => Appointment.fromMap(a))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  List<Service> getAvailableServices() {
    return [
      Service(
        id: '1',
        type: ServiceType.bath,
        name: 'Banho',
        description: 'Banho completo para seu pet',
        price: 50.0,
      ),
      Service(
        id: '2',
        type: ServiceType.grooming,
        name: 'Tosa',
        description: 'Tosa completa para seu pet',
        price: 80.0,
      ),
      Service(
        id: '3',
        type: ServiceType.veterinary,
        name: 'Consulta Veterinária',
        description: 'Consulta com veterinário',
        price: 150.0,
      ),
    ];
  }

  List<String> getAvailableTimes() {
    return [
      '08:00',
      '09:00',
      '10:00',
      '11:00',
      '14:00',
      '15:00',
      '16:00',
      '17:00',
    ];
  }
}
