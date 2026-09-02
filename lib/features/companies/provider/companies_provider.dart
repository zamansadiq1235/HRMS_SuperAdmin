import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../auth/provider/auth_provider.dart';


class Company {
  final String id;
  final String name;
  final String? industry;
  final String? country;
  final String status;
  final String? planName;
  final String? subscriptionStatus;
  final int employeeCount;
  final String createdAt;

  Company({
    required this.id,
    required this.name,
    this.industry,
    this.country,
    required this.status,
    this.planName,
    this.subscriptionStatus,
    required this.employeeCount,
    required this.createdAt,
  });

  factory Company.fromJson(Map<String, dynamic> json) => Company(
        id: json['id'] as String,
        name: json['name'] as String,
        industry: json['industry'] as String?,
        country: json['country'] as String?,
        status: json['status'] as String,
        planName: json['plan_name'] as String?,
        subscriptionStatus: json['subscription_status'] as String?,
        employeeCount: int.tryParse('${json['employee_count'] ?? 0}') ?? 0,
        createdAt: json['created_at'] as String,
      );
}

class NewCompanyCredentials {
  final String email;
  final String temporaryPassword;
  NewCompanyCredentials({required this.email, required this.temporaryPassword});
}

class CreateCompanyResult {
  final String? errorMessage;
  final NewCompanyCredentials? credentials;
  CreateCompanyResult.error(this.errorMessage) : credentials = null;
  CreateCompanyResult.success(this.credentials) : errorMessage = null;
  bool get isSuccess => credentials != null;
}

class CompaniesState {
  final bool isLoading;
  final String? errorMessage;
  final List<Company> companies;

  const CompaniesState({this.isLoading = false, this.errorMessage, this.companies = const []});

  CompaniesState copyWith({bool? isLoading, String? errorMessage, List<Company>? companies}) {
    return CompaniesState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      companies: companies ?? this.companies,
    );
  }
}

class CompaniesNotifier extends StateNotifier<CompaniesState> {
  CompaniesNotifier(this._ref) : super(const CompaniesState());
  final Ref _ref;

  Future<void> fetchCompanies() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.get('/platform/companies');
      final list = (response.data['companies'] as List)
          .map((j) => Company.fromJson(j as Map<String, dynamic>))
          .toList();
      state = state.copyWith(isLoading: false, companies: list);
    } on DioException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: _extractError(e));
    }
  }

  Future<CreateCompanyResult> createCompany({
    required String name,
    String? industry,
    String? country,
    required String adminEmail,
    required String adminFullName,
  }) async {
    try {
      final dio = _ref.read(apiClientProvider).dio;
      final response = await dio.post('/platform/companies', data: {
        'name': name,
        if (industry != null && industry.isNotEmpty) 'industry': industry,
        if (country != null && country.isNotEmpty) 'country': country,
        'adminEmail': adminEmail,
        'adminFullName': adminFullName,
      });
      await fetchCompanies();
      final creds = response.data['adminCredentials'] as Map<String, dynamic>;
      return CreateCompanyResult.success(
        NewCompanyCredentials(email: creds['email'] as String, temporaryPassword: creds['temporaryPassword'] as String),
      );
    } on DioException catch (e) {
      return CreateCompanyResult.error(_extractError(e));
    }
  }

  Future<void> updateStatus(String companyId, String status) async {
    try {
      final dio = _ref.read(apiClientProvider).dio;
      await dio.patch('/platform/companies/$companyId/status', data: {'status': status});
      await fetchCompanies();
    } on DioException catch (e) {
      state = state.copyWith(errorMessage: _extractError(e));
    }
  }

  String _extractError(DioException e) {
    if (e.response?.data is Map && e.response?.data['error'] != null) {
      return e.response!.data['error'] as String;
    }
    return 'Could not reach the server';
  }
}

final companiesProvider = StateNotifierProvider<CompaniesNotifier, CompaniesState>((ref) {
  return CompaniesNotifier(ref);
});

// Add this class near the top, alongside Company:

class CompanyDetail {
  final String id;
  final String name;
  final String? industry;
  final String? country;
  final String? timezone;
  final String status;
  final String? planName;
  final String? subscriptionStatus;
  final String createdAt;

  CompanyDetail({
    required this.id,
    required this.name,
    this.industry,
    this.country,
    this.timezone,
    required this.status,
    this.planName,
    this.subscriptionStatus,
    required this.createdAt,
  });

  factory CompanyDetail.fromJson(Map<String, dynamic> json) => CompanyDetail(
        id: json['id'] as String,
        name: json['name'] as String,
        industry: json['industry'] as String?,
        country: json['country'] as String?,
        timezone: json['timezone'] as String?,
        status: json['status'] as String,
        planName: json['plan_name'] as String?,
        subscriptionStatus: json['subscription_status'] as String?,
        createdAt: json['created_at'] as String,
      );
}

// Add this method inside CompaniesNotifier:
Future<CompanyDetail?> fetchCompanyDetail(String id, Ref ref) async {
  try {
    final dio = ref.read(apiClientProvider).dio;
    final response = await dio.get('/platform/companies/$id');
    return CompanyDetail.fromJson(response.data['company'] as Map<String, dynamic>);
  } on DioException {
    return null;
  }
}