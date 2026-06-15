import 'package:flutter/foundation.dart';
import '../../../core/services/api_service.dart';

class MeetupsApiService {
  Future<List<Map<String, dynamic>>> fetchMeetups() async {
    try {
      final res = await ApiService().get('/meetups');
      if (res is Map && res.containsKey('data')) {
        final List list = res['data'] ?? [];
        return list.map((e) => Map<String, dynamic>.from(e)).toList();
      } else if (res is List) {
        return res.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } catch (e) {
      debugPrint("Error fetching meetups: $e");
      return [];
    }
  }

  Future<void> createMeetup(Map<String, dynamic> data) async {
    await ApiService().post('/meetups', body: data);
  }

  Future<void> joinMeetup(int id) async {
    await ApiService().patch('/meetups/$id/join');
  }

  Future<void> deleteMeetup(int id) async {
    await ApiService().delete('/meetups/$id');
  }

  Future<void> updateMeetup(int id, Map<String, dynamic> data) async {
    await ApiService().patch('/meetups/$id', body: data);
  }

  Future<List<Map<String, dynamic>>> fetchAttendees(int id) async {
    try {
      final res = await ApiService().get('/meetups/$id/attendees');
      if (res is Map && res.containsKey('data')) {
        final List list = res['data'] ?? [];
        return list.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } catch (e) {
      debugPrint("Error fetching meetup attendees: $e");
      return [];
    }
  }
}
