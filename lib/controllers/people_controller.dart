import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import '../models/person_model.dart';

class PeopleController extends GetxController {
  final RxList<Person> people = <Person>[].obs;
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final RxInt count = 0.obs;
  final Rx<String?> nextUrl = Rx<String?>(null);
  final Rx<String?> previousUrl = Rx<String?>(null);
  final Rx<String> currentUrl = Rx<String>(
    'https://swapi.dev/api/people/?page=1',
  );

  @override
  void onInit() {
    super.onInit();
    fetchPeople('https://swapi.dev/api/people/?page=1');
  }

  Future<void> fetchPeople(String url) async {
    try {
      isLoading.value = true;
      error.value = '';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final peopleResponse = PeopleResponse.fromJson(jsonData);

        people.value = peopleResponse.results;
        count.value = peopleResponse.count;
        nextUrl.value = peopleResponse.next;
        previousUrl.value = peopleResponse.previous;
        currentUrl.value = url;
      } else {
        error.value = 'Failed to load people: ${response.statusCode}';
      }
    } catch (e) {
      error.value = 'Error: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshCurrentPage() async {
    await fetchPeople(currentUrl.value);
  }

  void fetchNextPage() {
    final url = nextUrl.value;
    if (url != null && url.isNotEmpty) {
      fetchPeople(url);
    }
  }

  void fetchPreviousPage() {
    final url = previousUrl.value;
    if (url != null && url.isNotEmpty) {
      fetchPeople(url);
    }
  }
}
