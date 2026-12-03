import 'package:flutter_application_2/model/team_model.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class FeatController extends GetxController {
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;
  final RxList<Team> teams = <Team>[].obs;

  final String apiUrl =
      'https://www.thesportsdb.com/api/v1/json/123/search_all_teams.php?l=English%20Premier%20League';

  @override
  void onInit() {
    super.onInit();
    fetchTeams();
  }

  Future<void> fetchTeams() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await http
          .get(Uri.parse(apiUrl))
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        // Parsing data JSON menggunakan model dari team_model.dart
        final premierLeagueModel = premierLeagueModelFromJson(response.body);
        teams.assignAll(premierLeagueModel.teams);
      } else {
        errorMessage.value =
            'Gagal memuat data (Status code: ${response.statusCode})';
      }
    } catch (e) {
      errorMessage.value = 'Gagal memuat data klub: $e';
    } finally {
      isLoading.value = false;
    }
  }
}
