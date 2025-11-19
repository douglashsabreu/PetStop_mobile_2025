import 'dart:convert';
import '../models/pet.dart';
import '../services/local_storage.dart';

class PetController {
  static const String _petsKey = 'pets';

  Future<void> createPet(Pet pet) async {
    final petsJson = LocalStorage.getString(_petsKey);
    List<dynamic> petsList = petsJson != null ? jsonDecode(petsJson) : [];
    petsList.add(pet.toMap());
    await LocalStorage.saveString(_petsKey, jsonEncode(petsList));
  }

  Future<void> updatePet(Pet pet) async {
    final petsJson = LocalStorage.getString(_petsKey);
    if (petsJson == null) return;

    List<dynamic> petsList = jsonDecode(petsJson);
    final index = petsList.indexWhere((p) => p['id'] == pet.id);
    if (index != -1) {
      petsList[index] = pet.toMap();
      await LocalStorage.saveString(_petsKey, jsonEncode(petsList));
    }
  }

  Future<void> deletePet(String petId) async {
    final petsJson = LocalStorage.getString(_petsKey);
    if (petsJson == null) return;

    List<dynamic> petsList = jsonDecode(petsJson);
    petsList.removeWhere((p) => p['id'] == petId);
    await LocalStorage.saveString(_petsKey, jsonEncode(petsList));
  }

  List<Pet> getPetsByUser(String userId) {
    final petsJson = LocalStorage.getString(_petsKey);
    if (petsJson == null) return [];

    List<dynamic> petsList = jsonDecode(petsJson);
    return petsList
        .where((p) => p['userId'] == userId)
        .map((p) => Pet.fromMap(p))
        .toList();
  }

  Pet? getPetById(String petId) {
    final petsJson = LocalStorage.getString(_petsKey);
    if (petsJson == null) return null;

    List<dynamic> petsList = jsonDecode(petsJson);
    try {
      final petMap = petsList.firstWhere((p) => p['id'] == petId);
      return Pet.fromMap(petMap);
    } catch (e) {
      return null;
    }
  }
}
