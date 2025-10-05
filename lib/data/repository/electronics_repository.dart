// lib/data/repository/electronics_repository.dart

import 'dart:io';
import 'package:advertising_app/data/model/car_service_filter_models.dart';
import 'package:advertising_app/data/model/electronics_ad_model.dart';
import 'package:advertising_app/data/model/best_electronics_advertiser_model.dart';
import 'package:advertising_app/data/web_services/api_service.dart';

class ElectronicsRepository {
  final ApiService _apiService;
  ElectronicsRepository(this._apiService);

  // دالة لجلب أنواع الأقسام
  Future<List<String>> getSectionTypes({String? token}) async {
    final response = await _apiService.get('/api/electronic_ad_options');

    // الـ API يرجع قائمة من الكائنات، ونحن نريد 'options' من أول كائن
    if (response is List && response.isNotEmpty) {
      // افترض أن الكائن الأول هو الذي يحتوي على 'section_type'
      final sectionTypeObject = response.first;
      if (sectionTypeObject is Map && 
          sectionTypeObject['field_name'] == 'section_type' &&
          sectionTypeObject.containsKey('options') &&
          sectionTypeObject['options'] is List) {
            
        // تحويل قائمة الـ options إلى List<String>
        return List<String>.from(sectionTypeObject['options'].map((item) => item.toString()));
      }
    } 
    // fallback في حال تغير شكل الـ API
    else if (response is Map<String, dynamic>) {
       if (response.containsKey('data') && response['data'] is List) {
         // نفس المنطق لكن داخل مفتاح 'data'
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
  
  // دالة لجلب الإمارات (معاد استخدامها)
  Future<List<EmirateModel>> getEmirates({String? token}) async {
    final response = await _apiService.get('/api/locations/emirates', token: token);
    if (response is Map<String, dynamic> && response.containsKey('emirates')) {
      return (response['emirates'] as List).map((json) => EmirateModel.fromJson(json)).toList();
    }
    throw Exception('Failed to parse emirates from API response.');
  }

  // دالة لإنشاء إعلان إلكترونيات جديد
 Future<void> createElectronicsAd({required String token, required Map<String, dynamic> adData}) async {
     final Map<String, dynamic> textData = {
        'title': adData['title'],
        'description': adData['description'],
        'emirate': adData['emirate'],
        'district': adData['district'],
        'area': adData['area'],
        'price': adData['price'],
        'product_name': adData['product_name'],
        'section_type': adData['section_type'],
        'advertiser_name': adData['advertiser_name'],
        'phone_number': adData['phone_number'],
        'whatsapp_number': adData['whatsapp_number'],
        'address': adData['address'],
        'plan_type': adData['planType'],
        'plan_days': adData['planDays'],
        'plan_expires_at': adData['planExpiresAt'],
     };

     await _apiService.postFormData(
       '/api/electronics',
       data: textData,
       mainImage: adData['mainImage'] as File,
       thumbnailImages: adData['thumbnailImages'] as List<File>,
       token: token,
     );
  }

Future<ElectronicAdResponse> getElectronicAds({String? token, Map<String, dynamic>? query}) async {
    // 1. استدعاء الـ API
    final response = await _apiService.get('/api/electronics', token: token, query: query);
    
    // 2. التحقق من شكل الاستجابة
    if (response is Map<String, dynamic>) {
      // 3. تحويل الـ JSON إلى الكائنات التي أنشأناها
      return ElectronicAdResponse.fromJson(response);
    }
    
    // 4. إظهار خطأ إذا كانت الاستجابة غير متوقعة
    throw Exception('API response format is not as expected for ElectronicAdResponse.');
  }


Future<ElectronicAdModel> getElectronicAdDetails({required int adId, String? token}) async {
    final response = await _apiService.get('/api/electronics/$adId', token: token);
    if (response is Map<String, dynamic>) {
      // API قد يغلف البيانات في 'data'
      return ElectronicAdModel.fromJson(response['data'] ?? response);
    }
    throw Exception('Failed to parse electronic ad details.');
  }

   Future<List<ElectronicAdModel>> getOffersBoxAds({String? token, Map<String, dynamic>? query}) async {
    final response = await _apiService.get('/api/electronics/offers-box/ads', token: token, query: query);
    
    // Offers Box API typically returns a direct list or a list within a 'data' key.
    List<dynamic> adListJson = [];
    if (response is List) {
      adListJson = response;
    } else if (response is Map<String, dynamic> && response.containsKey('data') && response['data'] is List) {
      adListJson = response['data'];
    } else {
      throw Exception('API response format for offers box is not as expected.');
    }
    
    return adListJson.map((json) => ElectronicAdModel.fromJson(json)).toList();
  }

  // دالة لجلب أفضل المعلنين للإلكترونيات
  Future<List<BestElectronicsAdvertiser>> getBestAdvertisers({String? token}) async {
    final response = await _apiService.get('/api/best-advertisers/electronics', token: token);
    
    if (response is List) {
      return response.map((advertiserJson) => BestElectronicsAdvertiser.fromJson(advertiserJson)).toList();
    } else if (response is Map<String, dynamic> && response.containsKey('data') && response['data'] is List) {
      return (response['data'] as List).map((advertiserJson) => BestElectronicsAdvertiser.fromJson(advertiserJson)).toList();
    }
    
    throw Exception('Failed to parse Best Electronics Advertisers from API response.');
  }
}