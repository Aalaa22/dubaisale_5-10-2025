// lib/presentation/providers/other_services_ad_provider.dart

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:advertising_app/data/repository/other_services_repository.dart';
import 'package:advertising_app/data/web_services/api_service.dart';
import 'package:advertising_app/data/model/other_service_ad_model.dart';

class OtherServicesAdProvider extends ChangeNotifier {
  final OtherServicesRepository _repository;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  OtherServicesAdProvider() : _repository = OtherServicesRepository(ApiService());
  
  List<String> _serviceNames = [];
  List<String> get serviceNames => _serviceNames;

  List<OtherServiceAdModel> _ads = [];
  List<OtherServiceAdModel> _allFetchedAds = []; // Store all fetched ads for local filtering
  bool _isLoading = false;
  String? _error;
  int _totalAds = 0;

  // Local price filters
  String? _priceFrom;
  String? _priceTo;

  List<OtherServiceAdModel> get ads => _ads;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get totalAds => _totalAds;

  Future<void> fetchAds({Map<String, dynamic>? filters}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Public data - no token required for browsing other service ads
      final response = await _repository.getOtherServiceAds(query: filters);
      _allFetchedAds = response.ads; // Store all fetched ads
      _totalAds = response.total;

      // Apply local price filtering
      _performLocalPriceFilter();

      if (_allFetchedAds.isNotEmpty) {
        _serviceNames = _allFetchedAds.map((ad) => ad.serviceName).where((name) => name != null).cast<String>().toSet().toList();
      } else {
        _serviceNames = [];
      }
      
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _performLocalPriceFilter() {
    List<OtherServiceAdModel> filteredList = List.from(_allFetchedAds);

    // Filter by price
    final fromPrice = double.tryParse(_priceFrom?.replaceAll(',', '') ?? '');
    final toPrice = double.tryParse(_priceTo?.replaceAll(',', '') ?? '');
    
    if (fromPrice != null) {
      filteredList.retainWhere((ad) {
        final adPrice = double.tryParse(ad.price.replaceAll(',', '').replaceAll('AED', '').trim());
        return adPrice != null && adPrice >= fromPrice;
      });
    }
    
    if (toPrice != null) {
      filteredList.retainWhere((ad) {
        final adPrice = double.tryParse(ad.price.replaceAll(',', '').replaceAll('AED', '').trim());
        return adPrice != null && adPrice <= toPrice;
      });
    }

    _ads = filteredList;
    _totalAds = filteredList.length; // Update total ads count based on filtered results
  }

  void setPriceFilters(String? priceFrom, String? priceTo) {
    _priceFrom = priceFrom;
    _priceTo = priceTo;
    _performLocalPriceFilter();
    notifyListeners();
  }

  void clearPriceFilters() {
    _priceFrom = null;
    _priceTo = null;
    _performLocalPriceFilter();
    notifyListeners();
  }

  // +++ أضيفي متغيرات جديدة لـ Offers Box +++
  List<OtherServiceAdModel> _offerAds = [];
  List<OtherServiceAdModel> _allFetchedOfferAds = []; // Store all fetched offer ads
  bool _isLoadingOffers = false;
  String? _offersError;

  // Local price filters for offers
  String? _offerPriceFrom;
  String? _offerPriceTo;

  List<OtherServiceAdModel> get offerAds => _offerAds;
  bool get isLoadingOffers => _isLoadingOffers;
  String? get offersError => _offersError;

  // +++ أضيفي هذه الدالة الجديدة بالكامل +++
  Future<void> fetchOfferAds({Map<String, dynamic>? filters}) async {
    _isLoadingOffers = true;
    _offersError = null;
    notifyListeners();

    try {
      // Public data - no token required for browsing other service offer ads
      _allFetchedOfferAds = await _repository.getOffersBoxAds(query: filters);
      
      // Apply local price filtering for offers
      _performLocalOfferPriceFilter();
      
    } catch (e) {
      _offersError = e.toString();
    } finally {
      _isLoadingOffers = false;
      notifyListeners();
    }
  }

  void _performLocalOfferPriceFilter() {
    List<OtherServiceAdModel> filteredList = List.from(_allFetchedOfferAds);

    // Filter by price
    final fromPrice = double.tryParse(_offerPriceFrom?.replaceAll(',', '') ?? '');
    final toPrice = double.tryParse(_offerPriceTo?.replaceAll(',', '') ?? '');
    
    if (fromPrice != null) {
      filteredList.retainWhere((ad) {
        final adPrice = double.tryParse(ad.price.replaceAll(',', '').replaceAll('AED', '').trim());
        return adPrice != null && adPrice >= fromPrice;
      });
    }
    
    if (toPrice != null) {
      filteredList.retainWhere((ad) {
        final adPrice = double.tryParse(ad.price.replaceAll(',', '').replaceAll('AED', '').trim());
        return adPrice != null && adPrice <= toPrice;
      });
    }

    _offerAds = filteredList;
  }

  void setOfferPriceFilters(String? priceFrom, String? priceTo) {
    _offerPriceFrom = priceFrom;
    _offerPriceTo = priceTo;
    _performLocalOfferPriceFilter();
    notifyListeners();
  }

  // Sort by nearest functionality
  bool _sortByNearest = false;
  bool _offerSortByNearest = false;

  void setSortByNearest(bool sortByNearest) {
    _sortByNearest = sortByNearest;
    _performLocalPriceFilter(); // Re-apply filters with new sorting
    notifyListeners();
  }

  void setOfferSortByNearest(bool sortByNearest) {
    _offerSortByNearest = sortByNearest;
    _performLocalOfferPriceFilter(); // Re-apply filters with new sorting
    notifyListeners();
  }

  void clearOfferPriceFilters() {
    _offerPriceFrom = null;
    _offerPriceTo = null;
    _performLocalOfferPriceFilter();
    notifyListeners();
  }
}