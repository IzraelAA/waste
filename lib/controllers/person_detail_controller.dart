import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import '../models/person_model.dart';

class PersonDetailController extends GetxController {
  final Rx<Person?> person = Rx<Person?>(null);
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  Future<void> fetchPerson(String url) async {
    try {
      isLoading.value = true;
      error.value = '';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        person.value = Person.fromJson(jsonData);
      } else {
        error.value = 'Failed to load person: ${response.statusCode}';
      }
    } catch (e) {
      error.value = 'Error: $e';
    } finally {
      isLoading.value = false;
    }
  }

  void initialize(String url) {
    fetchPerson(url);
  }
}
