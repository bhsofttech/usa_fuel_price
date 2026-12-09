import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/controller_sync.dart';
import '../../../data/models/emergency_assistance_model.dart';
import '../../../data/models/insurance_model.dart';
import '../../../data/models/registration_document_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/emergency_assistance_repository.dart';
import '../../../data/repositories/insurance_repository.dart';
import '../../../data/repositories/registration_document_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';

class EmergencyAssistanceController extends GetxController {
  final EmergencyAssistanceRepository _repository = EmergencyAssistanceRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();
  final InsuranceRepository _insuranceRepo = InsuranceRepository();
  final RegistrationDocumentRepository _regDocRepo = RegistrationDocumentRepository();

  final RxList<EmergencyContactModel> contacts = <EmergencyContactModel>[].obs;
  final RxList<RoadsideAssistancePlanModel> plans = <RoadsideAssistancePlanModel>[].obs;
  final RxList<RoadsideAssistanceEventModel> events = <RoadsideAssistanceEventModel>[].obs;
  final RxList<AccidentRecordModel> accidents = <AccidentRecordModel>[].obs;
  final RxList<AccidentExpenseModel> accidentExpenses = <AccidentExpenseModel>[].obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final RxList<VehicleModel> allVehicles = <VehicleModel>[].obs;

  // Quick-access summary for selected vehicle
  final RxList<InsurancePolicyModel> quickInsurance = <InsurancePolicyModel>[].obs;
  final RxList<VehicleRegistrationModel> quickRegistration = <VehicleRegistrationModel>[].obs;

  final RxBool isLoading = false.obs;
  final RxString selectedVehicleFilter = 'all'.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    try {
      isLoading.value = true;
      final vehicles = await _vehicleRepository.getAllVehicles();
      allVehicles.assignAll(vehicles);
      activeVehicles.assignAll(vehicles.where((v) => v.status == 'Active').toList());

      final vId = selectedVehicleFilter.value;
      contacts.assignAll(await _repository.getContacts(vehicleId: vId, searchQuery: searchQuery.value));
      plans.assignAll(await _repository.getPlans(vehicleId: vId, searchQuery: searchQuery.value));
      events.assignAll(await _repository.getEvents(vehicleId: vId));
      accidents.assignAll(await _repository.getAccidents(vehicleId: vId, searchQuery: searchQuery.value));
      quickInsurance.assignAll(await _insuranceRepo.getPolicies(vehicleId: vId, status: 'Active'));
      quickRegistration.assignAll(await _regDocRepo.getRegistrations(vehicleId: vId, status: 'Active'));
    } catch (e) {
      AppFeedback.showError('Failed to load emergency data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  String getVehicleName(String? vehicleId) {
    if (vehicleId == null) return 'All Vehicles';
    final v = allVehicles.firstWhereOrNull((v) => v.id == vehicleId) ??
        activeVehicles.firstWhereOrNull((v) => v.id == vehicleId);
    return v?.name ?? 'Vehicle';
  }

  Future<bool> saveContact(EmergencyContactModel contact, {required bool isEdit}) async {
    try {
      if (isEdit) {
        await _repository.updateContact(contact);
        AppFeedback.showSuccess('Contact updated');
      } else {
        await _repository.insertContact(contact);
        AppFeedback.showSuccess('Contact saved');
      }
      await loadAll();
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save contact: $e');
      return false;
    }
  }

  Future<bool> deleteContact(String id) async {
    try {
      await _repository.deleteContact(id);
      await loadAll();
      AppFeedback.showInfo('Contact deleted', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete contact: $e');
      return false;
    }
  }

  Future<bool> savePlan(RoadsideAssistancePlanModel plan, {bool recordAsExpense = true}) async {
    try {
      await _repository.insertPlan(plan, recordAsExpense: recordAsExpense);
      await loadAll();
      _refreshDependents();
      AppFeedback.showSuccess('Roadside plan saved');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save roadside plan: $e');
      return false;
    }
  }

  Future<bool> deletePlan(String id) async {
    try {
      await _repository.deletePlan(id);
      await loadAll();
      _refreshDependents();
      AppFeedback.showInfo('Roadside plan removed', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete plan: $e');
      return false;
    }
  }

  Future<bool> saveEvent(RoadsideAssistanceEventModel event, {bool recordAsExpense = true}) async {
    try {
      await _repository.insertEvent(event, recordAsExpense: recordAsExpense);
      await loadAll();
      _refreshDependents();
      AppFeedback.showSuccess('Assistance event saved');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save assistance event: $e');
      return false;
    }
  }

  Future<bool> deleteEvent(String id) async {
    try {
      await _repository.deleteEvent(id);
      await loadAll();
      _refreshDependents();
      AppFeedback.showInfo('Assistance event removed', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete event: $e');
      return false;
    }
  }

  Future<bool> saveAccident(AccidentRecordModel record, {required bool isEdit}) async {
    try {
      if (isEdit) {
        await _repository.updateAccident(record);
        AppFeedback.showSuccess('Accident record updated');
      } else {
        await _repository.insertAccident(record);
        AppFeedback.showSuccess('Accident record saved');
      }
      await loadAll();
      _refreshDependents();
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save accident record: $e');
      return false;
    }
  }

  Future<bool> deleteAccident(String id) async {
    try {
      await _repository.deleteAccident(id);
      await loadAll();
      _refreshDependents();
      AppFeedback.showInfo('Accident record removed', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete accident record: $e');
      return false;
    }
  }

  Future<void> loadAccidentExpenses(String accidentId) async {
    try {
      accidentExpenses.assignAll(await _repository.getAccidentExpenses(accidentId));
    } catch (e) {
      AppFeedback.showError('Failed to load accident expenses: $e');
    }
  }

  Future<bool> addAccidentExpense(AccidentExpenseModel exp, {bool recordAsExpense = true}) async {
    try {
      await _repository.insertAccidentExpense(exp, recordAsExpense: recordAsExpense);
      await loadAccidentExpenses(exp.accidentId);
      _refreshDependents();
      AppFeedback.showSuccess('Accident expense added');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save accident expense: $e');
      return false;
    }
  }

  Future<bool> deleteAccidentExpense(String id, String accidentId) async {
    try {
      await _repository.deleteAccidentExpense(id);
      await loadAccidentExpenses(accidentId);
      _refreshDependents();
      AppFeedback.showInfo('Accident expense removed', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete accident expense: $e');
      return false;
    }
  }

  void onVehicleFilterChanged(String val) {
    selectedVehicleFilter.value = val;
    loadAll();
  }

  void onSearchChanged(String val) {
    searchQuery.value = val;
    loadAll();
  }

  void _refreshDependents() {
    ControllerSync.onRecordsChanged();
  }
}
