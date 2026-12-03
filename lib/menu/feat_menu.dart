import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_application_2/controller/feat_controller.dart';

class FeatMenu extends StatelessWidget {
  FeatMenu({super.key});

  final FeatController controller = Get.put(FeatController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      if (controller.errorMessage.isNotEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  controller.errorMessage.value,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: controller.fetchTeams,
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: controller.teams.length,
        itemBuilder: (context, index) {
          final team = controller.teams[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              contentPadding: const EdgeInsets.all(10),
              leading: SizedBox(
                width: 48,
                height: 48,
                child: team.strBadge.isNotEmpty
                    ? Image.network(
                        team.strBadge,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.sports_soccer, color: Colors.blue),
                      )
                    : const Icon(Icons.sports_soccer, color: Colors.blue),
              ),
              title: Text(
                team.strTeam,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                team.strStadium.isNotEmpty
                    ? team.strStadium
                    : 'Stadion tidak tersedia',
              ),
            ),
          );
        },
      );
    });
  }
}
