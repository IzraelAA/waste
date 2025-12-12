import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/person_detail_controller.dart';

class PeopleDetail extends StatelessWidget {
  final String id;

  const PeopleDetail({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final PersonDetailController controller = Get.put(
      PersonDetailController(),
      tag: id.hashCode.toString(),
    );

    // Initialize and fetch person data if not already loaded
    if (controller.person.value == null && !controller.isLoading.value) {
      controller.initialize(id);
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Person Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.error.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    controller.error.value,
                    style: TextStyle(color: Colors.red[700]),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => controller.fetchPerson(id),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final person = controller.person.value;
        if (person == null) {
          return const Center(child: Text('No person data available'));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name Header
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: Text(
                      person.name,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(
                              context,
                            ).colorScheme.onPrimaryContainer,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Basic Information Section
              _buildSectionHeader('Basic Information'),
              _buildInfoCard(context, [
                _buildInfoRow('Height', person.height, 'cm'),
                _buildInfoRow('Mass', person.mass, 'kg'),
                _buildInfoRow('Gender', person.gender),
                _buildInfoRow('Birth Year', person.birthYear),
              ]),
              const SizedBox(height: 16),

              // Physical Appearance Section
              _buildSectionHeader('Physical Appearance'),
              _buildInfoCard(context, [
                _buildInfoRow('Hair Color', person.hairColor),
                _buildInfoRow('Skin Color', person.skinColor),
                _buildInfoRow('Eye Color', person.eyeColor),
              ]),
              const SizedBox(height: 16),

              // Additional Information Section
              _buildSectionHeader('Additional Information'),
              _buildInfoCard(context, [
                _buildInfoRow('Homeworld', _extractIdFromUrl(person.homeworld)),
                _buildInfoRow('Films', '${person.films.length}'),
                _buildInfoRow(
                  'Species',
                  person.species.isEmpty ? '0' : '${person.species.length}',
                ),
                _buildInfoRow(
                  'Vehicles',
                  person.vehicles.isEmpty ? '0' : '${person.vehicles.length}',
                ),
                _buildInfoRow(
                  'Starships',
                  person.starships.isEmpty ? '0' : '${person.starships.length}',
                ),
              ]),
              const SizedBox(height: 16),

              // Metadata Section
              _buildSectionHeader('Metadata'),
              _buildInfoCard(context, [
                _buildInfoRow('Created', _formatDate(person.created)),
                _buildInfoRow('Edited', _formatDate(person.edited)),
              ]),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, [String? unit]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              unit != null ? '$value $unit' : value,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  String _extractIdFromUrl(String url) {
    if (url.isEmpty) return 'Unknown';
    final uri = Uri.parse(url);
    final segments = uri.pathSegments;
    if (segments.isNotEmpty) {
      return segments.last;
    }
    return url;
  }

  String _formatDate(String dateString) {
    if (dateString.isEmpty) return 'Unknown';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }
}
