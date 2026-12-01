import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../models/calling_list_model.dart';
import '../services/api_service.dart';

class DashboardProvider extends ChangeNotifier {
  final ApiService _apiService;

  List<CallingListModel> _callingLists = [];
  CallingListModel? _selectedList;
  bool _isLoadingLists = false;
  bool _isLoadingStats = false;
  String? _errorMessage;
  int _currentNavIndex = 0;

  DashboardProvider({required ApiService apiService})
      : _apiService = apiService;

  List<CallingListModel> get callingLists => _callingLists;
  CallingListModel? get selectedList => _selectedList;
  bool get isLoadingLists => _isLoadingLists;
  bool get isLoadingStats => _isLoadingStats;
  String? get errorMessage => _errorMessage;
  int get currentNavIndex => _currentNavIndex;

  void setNavIndex(int index) {
    _currentNavIndex = index;
    notifyListeners();
  }

  Future<void> fetchCallingLists({String? userId}) async {
    _isLoadingLists = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _callingLists = await _apiService.fetchCallingLists(userId: userId);
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Failed to load calling lists.';
    } finally {
      _isLoadingLists = false;
      notifyListeners();
    }
  }

  Future<bool> selectCallingList(String listId) async {
    _isLoadingStats = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? listName;
      for (final item in _callingLists) {
        if (item.id == listId) {
          listName = item.name;
          break;
        }
      }
      _selectedList = await _apiService.fetchCallingListDetails(
        listId,
        listName: listName,
      );
      _isLoadingStats = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _isLoadingStats = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Failed to fetch list analytics.';
      _isLoadingStats = false;
      notifyListeners();
      return false;
    }
  }

  /// Updates a contact's status locally after dialing or scheduling.
  void updateContactStatus(String contactId, CallStatus newStatus) {
    final current = _selectedList;
    if (current == null) return;

    CallStatus? previousStatus;
    final updatedContacts = current.contacts.map((contact) {
      if (contact.id == contactId) {
        previousStatus = contact.status;
        return contact.copyWith(status: newStatus);
      }
      return contact;
    }).toList();

    if (previousStatus == null || previousStatus == newStatus) return;

    int pending = current.pendingCount;
    int done = current.doneCount;
    int schedule = current.scheduleCount;

    if (previousStatus == CallStatus.pending && pending > 0) pending--;
    if (previousStatus == CallStatus.done && done > 0) done--;
    if (previousStatus == CallStatus.scheduled && schedule > 0) schedule--;

    if (newStatus == CallStatus.pending) pending++;
    if (newStatus == CallStatus.done) done++;
    if (newStatus == CallStatus.scheduled) schedule++;

    _selectedList = current.copyWith(
      pendingCount: pending,
      doneCount: done,
      scheduleCount: schedule,
      contacts: updatedContacts,
    );
    notifyListeners();
  }

  CallContactModel? get nextPendingContact {
    final list = _selectedList;
    if (list == null) return null;
    for (final contact in list.contacts) {
      if (contact.status == CallStatus.pending) {
        return contact;
      }
    }
    return list.contacts.isNotEmpty ? list.contacts.first : null;
  }

  void reset() {
    _callingLists = [];
    _selectedList = null;
    _currentNavIndex = 0;
    _errorMessage = null;
    notifyListeners();
  }
}
