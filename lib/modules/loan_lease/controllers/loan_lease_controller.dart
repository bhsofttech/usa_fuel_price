import 'package:get/get.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/controller_sync.dart';
import '../../../data/models/loan_lease_model.dart';
import '../../../data/models/vehicle_model.dart';
import '../../../data/repositories/loan_lease_repository.dart';
import '../../../data/repositories/valuation_resale_repository.dart';
import '../../../data/repositories/vehicle_repository.dart';

class LoanLeaseController extends GetxController {
  final LoanLeaseRepository _repository = LoanLeaseRepository();
  final VehicleRepository _vehicleRepository = VehicleRepository();
  final ValuationResaleRepository _valuationRepo = ValuationResaleRepository();

  final RxList<VehicleLoanModel> loans = <VehicleLoanModel>[].obs;
  final RxList<VehicleLeaseModel> leases = <VehicleLeaseModel>[].obs;
  final RxList<LoanPaymentModel> loanPayments = <LoanPaymentModel>[].obs;
  final RxList<LeasePaymentModel> leasePayments = <LeasePaymentModel>[].obs;
  final RxList<VehicleModel> activeVehicles = <VehicleModel>[].obs;
  final RxList<VehicleModel> allVehicles = <VehicleModel>[].obs;
  final RxMap<String, dynamic> loanBalanceSummary = <String, dynamic>{}.obs;
  final RxBool isLoadingLoans = false.obs;
  final RxBool isLoadingLeases = false.obs;

  final RxString selectedVehicleFilter = 'all'.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    await loadVehicles();
    await Future.wait([loadLoans(), loadLeases()]);
  }

  Future<void> loadVehicles() async {
    try {
      final list = await _vehicleRepository.getAllVehicles();
      allVehicles.assignAll(list);
      activeVehicles.assignAll(list.where((v) => v.status == 'Active').toList());
    } catch (_) {}
  }

  Future<void> loadLoans() async {
    try {
      isLoadingLoans.value = true;
      final list = await _repository.getLoans(
        vehicleId: selectedVehicleFilter.value,
        searchQuery: searchQuery.value,
      );
      loans.assignAll(list);
    } catch (e) {
      AppFeedback.showError('Failed to load loans: $e');
    } finally {
      isLoadingLoans.value = false;
    }
  }

  Future<void> loadLeases() async {
    try {
      isLoadingLeases.value = true;
      final list = await _repository.getLeases(
        vehicleId: selectedVehicleFilter.value,
        searchQuery: searchQuery.value,
      );
      leases.assignAll(list);
    } catch (e) {
      AppFeedback.showError('Failed to load leases: $e');
    } finally {
      isLoadingLeases.value = false;
    }
  }

  Future<void> loadLoanDetails(VehicleLoanModel loan) async {
    try {
      final payments = await _repository.getLoanPayments(loanId: loan.id);
      loanPayments.assignAll(payments);
      final summary = await _repository.getLoanBalanceSummary(loan);
      final valuations = await _valuationRepo.getValuations(vehicleId: loan.vehicleId);
      if (valuations.isNotEmpty) {
        final latestVal = valuations.first.estimatedMarketValue;
        final remaining = (summary['manualRemaining'] as num?)?.toDouble() ??
            (summary['estimatedRemaining'] as num?)?.toDouble() ??
            0.0;
        summary['latestMarketValue'] = latestVal;
        summary['latestValuationSource'] = valuations.first.valuationSource;
        summary['estimatedEquity'] = latestVal - remaining;
      }
      loanBalanceSummary.assignAll(summary);
    } catch (e) {
      AppFeedback.showError('Failed to load loan details: $e');
    }
  }

  Future<void> loadLeaseDetails(String leaseId) async {
    try {
      final payments = await _repository.getLeasePayments(leaseId: leaseId);
      leasePayments.assignAll(payments);
    } catch (e) {
      AppFeedback.showError('Failed to load lease details: $e');
    }
  }

  String getVehicleName(String vehicleId) {
    final v = allVehicles.firstWhereOrNull((v) => v.id == vehicleId) ??
        activeVehicles.firstWhereOrNull((v) => v.id == vehicleId);
    return v?.name ?? 'Vehicle';
  }

  Future<bool> saveLoan(VehicleLoanModel loan, {required bool isEdit, bool enableReminder = true}) async {
    try {
      if (isEdit) {
        await _repository.updateLoan(loan, enableReminder: enableReminder);
        AppFeedback.showSuccess('Loan updated');
      } else {
        await _repository.insertLoan(loan, enableReminder: enableReminder);
        AppFeedback.showSuccess('Loan saved');
      }
      await loadLoans();
      _refreshDependents();
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save loan: $e');
      return false;
    }
  }

  Future<bool> deleteLoan(String id) async {
    try {
      await _repository.deleteLoan(id);
      await loadLoans();
      _refreshDependents();
      AppFeedback.showInfo('Loan removed', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete loan: $e');
      return false;
    }
  }

  Future<bool> addLoanPayment(LoanPaymentModel payment, VehicleLoanModel loan, {bool recordAsExpense = true}) async {
    try {
      await _repository.insertLoanPayment(payment, lenderName: loan.lenderName, recordAsExpense: recordAsExpense);
      await loadLoanDetails(loan);
      _refreshDependents();
      AppFeedback.showSuccess('Loan payment recorded');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to record loan payment: $e');
      return false;
    }
  }

  Future<bool> deleteLoanPayment(String paymentId, VehicleLoanModel loan) async {
    try {
      await _repository.deleteLoanPayment(paymentId);
      await loadLoanDetails(loan);
      _refreshDependents();
      AppFeedback.showInfo('Payment removed', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete loan payment: $e');
      return false;
    }
  }

  Future<bool> saveLease(VehicleLeaseModel lease, {required bool isEdit, bool enableReminder = true}) async {
    try {
      if (isEdit) {
        await _repository.updateLease(lease, enableReminder: enableReminder);
        AppFeedback.showSuccess('Lease updated');
      } else {
        await _repository.insertLease(lease, enableReminder: enableReminder);
        AppFeedback.showSuccess('Lease saved');
      }
      await loadLeases();
      _refreshDependents();
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to save lease: $e');
      return false;
    }
  }

  Future<bool> deleteLease(String id) async {
    try {
      await _repository.deleteLease(id);
      await loadLeases();
      _refreshDependents();
      AppFeedback.showInfo('Lease removed', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete lease: $e');
      return false;
    }
  }

  Future<bool> addLeasePayment(LeasePaymentModel payment, String providerName, {bool recordAsExpense = true}) async {
    try {
      await _repository.insertLeasePayment(payment, providerName: providerName, recordAsExpense: recordAsExpense);
      await loadLeaseDetails(payment.leaseId);
      _refreshDependents();
      AppFeedback.showSuccess('Lease payment recorded');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to record lease payment: $e');
      return false;
    }
  }

  Future<bool> deleteLeasePayment(String paymentId, String leaseId) async {
    try {
      await _repository.deleteLeasePayment(paymentId);
      await loadLeaseDetails(leaseId);
      _refreshDependents();
      AppFeedback.showInfo('Payment removed', title: 'Deleted');
      return true;
    } catch (e) {
      AppFeedback.showError('Failed to delete lease payment: $e');
      return false;
    }
  }

  void clearFilters() {
    searchQuery.value = '';
    selectedVehicleFilter.value = 'all';
    loadLoans();
    loadLeases();
  }

  void onVehicleFilterChanged(String val) {
    selectedVehicleFilter.value = val;
    loadLoans();
    loadLeases();
  }

  void onSearchChanged(String val) {
    searchQuery.value = val;
    loadLoans();
    loadLeases();
  }

  void _refreshDependents() {
    ControllerSync.onRecordsChanged();
  }
}
