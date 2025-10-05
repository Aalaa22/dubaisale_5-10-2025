// lib/data/repository/other_services_repository.dart
import 'dart:io';
import 'package:advertising_app/data/model/car_service_filter_models.dart'; // Reusing EmirateModel
import 'package:advertising_app/data/model/other_service_ad_model.dart';
import 'package:advertising_app/data/web_services/api_service.dart';

class OtherServicesRepository {
  final ApiService _apiService;
  OtherServicesRepository(this._apiService);



    // دالة لجلب قائمة إعلانات الخدمات الأخرى
  Future<OtherServiceAdResponse> getOtherServiceAds({String? token, Map<String, dynamic>? query}) async {
    final response = await _apiService.get('/api/other-services', query: query);
    
    if (response is Map<String, dynamic>) {
      return OtherServiceAdResponse.fromJson(response);
    }
    
    throw Exception('API response format is not as expected for OtherServiceAdResponse.');
  }


  Future<OtherServiceAdModel> getOtherServiceDetails({required int adId, String? token}) async {
    final response = await _apiService.get('/api/other-services/$adId');
    if (response is Map<String, dynamic>) {
      return OtherServiceAdModel.fromJson(response['data'] ?? response);
    }
    throw Exception('Failed to parse other service details');
  }

  // Function to fetch section types
  Future<List<String>> getSectionTypes() async {
    // Public data - no token required for browsing section types
    final response = await _apiService.get('/api/other_service_options');

    // الـ API يرجع قائمة من الكائنات، ونحن نريد 'options' من أول كائن
    if (response is List && response.isNotEmpty) {
      final sectionTypeObject = response.first;
      if (sectionTypeObject is Map && 
          sectionTypeObject['field_name'] == 'section_type' &&
          sectionTypeObject.containsKey('options') &&
          sectionTypeObject['options'] is List) {
        return List<String>.from(sectionTypeObject['options'].map((item) => item.toString()));
      }
    } 
    // Fallback in case the API structure changes
    else if (response is Map<String, dynamic>) {
       if (response.containsKey('data') && response['data'] is List) {
         final dataList = response['data'] as List;
         if(dataList.isNotEmpty){
            final sectionTypeObject = dataList.first;
             if (sectionTypeObject is Map && sectionTypeObject.containsKey('options') && sectionTypeObject['options'] is List) {
               return List<String>.from(sectionTypeObject['options'].map((item) => item.toString()));
             }
         }
       }
    }
    throw Exception('Failed to parse section types from API response. Unexpected format.');
  }
  
  // Re-used function to fetch emirates
  Future<List<EmirateModel>> getEmirates({String? token}) async {
    final response = await _apiService.get('/api/locations/emirates');
    if (response is Map<String, dynamic> && response.containsKey('emirates')) {
      return (response['emirates'] as List).map((json) => EmirateModel.fromJson(json)).toList();
    }
    throw Exception('Failed to parse emirates from API response.');
  }
  
  // Function to create a new "Other Service" ad
  Future<void> createOtherServiceAd({
    required String token,
    required Map<String, dynamic> adData
  }) async {
    await _apiService.postFormData(
      '/api/other-services',
      data: {
        'title': adData['title'],
        'description': adData['description'],
        'emirate': adData['emirate'],
        'district': adData['district'],
        'area': adData['area'],
        'price': adData['price'],
        'service_name': adData['service_name'],
        'section_type': adData['section_type'],
        'advertiser_name': adData['advertiser_name'],
        'phone_number': adData['phone_number'],
        'whatsapp_number': adData['whatsapp_number'],
        'address': adData['address'],
        'plan_type': adData['planType'],
        'plan_days': adData['planDays'],
        'plan_expires_at': adData['planExpiresAt'],
      },
      mainImage: adData['mainImage'] as File?, // It has only one image
      token: token,
    );
  }


  Future<List<OtherServiceAdModel>> getOffersBoxAds({String? token, Map<String, dynamic>? query}) async {
    final response = await _apiService.get('/api/other-services/offers-box/ads', query: query);
    
    List<dynamic> adListJson = [];
    if (response is List) {
      adListJson = response;
    } else if (response is Map<String, dynamic> && response.containsKey('data') && response['data'] is List) {
      adListJson = response['data'];
    } else {
      throw Exception('API response format for offers box is not as expected.');
    }
    
    return adListJson.map((json) => OtherServiceAdModel.fromJson(json)).toList();
  }


}