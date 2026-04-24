import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../utils/constants.dart';
import '../../../utils/helpers/dio_helper2.dart';
import '../product_discover/products_model.dart';
import 'industrial_states.dart';

class IndustrialProductsCubit extends Cubit<IndustrialProductsState> {
  IndustrialProductsCubit() : super(ProductsInitial());

  static IndustrialProductsCubit get(context) => BlocProvider.of(context);

  // تحكم بالعرض والفلترة
  String searchQuery = '';
  int currentPage = 1;
  int currentPageSet = 1;
  int lastPage = 1;
  int lastPageSet = 1;

  bool isFetchingMore = false;
  List<ProductModel> products = [];
  List<ProductModel> baseListProducts = [];

  // Updated fetchPaginatedProducts method signature with brand filter
  Future<void> fetchPaginatedProducts({
    bool isInitial = false,
    String? subcategory,
    String? price,
    String? capacity,
    String? brand, // Added brand filter parameter
  }) async {
    if (isFetchingMore) return;

    if (isInitial) {
      emit(LoadingState());
    } else {
      isFetchingMore = true;
      emit(LoadingMore());
    }

    try {
      // Construct query parameters
      final queryParams = {
        'type': 'product',
        'page': currentPage,
        'category': 'industrial',
        if (subcategory != null) 'subcategory': subcategory,
        if (price != null) 'price': price,
        if (capacity != null) 'capacity': capacity,
        if (brand != null) 'brand': brand, // Added brand parameter
      };

      final response = await DioHelper2.getData(
        url: '/showAllProducts',
        // ?per_page=1',
        query: queryParams,
        token: token,
      );

      final data = response?.data['data'];
      final List<dynamic> items = data['data'];
      lastPage = data['last_page'];

      final newProducts = List<ProductModel>.from(
        items.map((item) => ProductModel.fromJson(item)),
      );

      if (isInitial) {
        products = newProducts;
      } else {
        products.addAll(newProducts);
      }

      emit(ProductsSuccess());
    } catch (e) {
      emit(BrandsError(e.toString()));
      print(e);
    } finally {
      isFetchingMore = false;
    }
  }

  // Update the subcategory change method
  void changeSubCategory(String subCategory) async {
    selectedSubCategory = subCategory;
    currentPage = 1; // Reset to first page

    // Convert Arabic to English for API
    String? apiSubcategory;
    if (subCategory != 'كل المنتجات') {
      apiSubcategory = subCategoryArabicToEnglish[subCategory];
    }

    // Fetch with new filter
    await fetchPaginatedProducts(
      isInitial: true,
      subcategory: apiSubcategory,
      price: _getPriceFilter(),
      capacity: _getCapacityFilter(),
      brand: _getBrandFilter(), // Added brand filter
    );
  }

  // Update the product filter change method
  void changeProductFilter(String option) async {
    selectedProductSortOption = option;
    currentPage = 1; // Reset to first page

    // Fetch with new filter
    await fetchPaginatedProducts(
      isInitial: true,
      subcategory: _getSubcategoryFilter(),
      price: _getPriceFilter(),
      capacity: _getCapacityFilter(),
      brand: _getBrandFilter(), // Added brand filter
    );
  }

  // NEW: Brand filter change method
  void changeBrandFilter(String brand) async {
    selectedBrand = brand;
    currentPage = 1; // Reset to first page

    // Fetch with new filter
    await fetchPaginatedProducts(
      isInitial: true,
      subcategory: _getSubcategoryFilter(),
      price: _getPriceFilter(),
      capacity: _getCapacityFilter(),
      brand: _getBrandFilter(),
    );
  }

  // Helper method to get current subcategory filter for API
  String? _getSubcategoryFilter() {
    if (selectedSubCategory == 'كل المنتجات') {
      return null;
    }
    return subCategoryArabicToEnglish[selectedSubCategory];
  }

  // Helper method to get current price filter for API
  String? _getPriceFilter() {
    switch (selectedProductSortOption) {
      case 'السعر(أرخص للأغلى)':
        return 'asc';
      case 'السعر(أغلى للأرخص)':
        return 'desc';
      default:
        return null; // no price filter
    }
  }

  // Helper method to get current capacity filter for API
  String? _getCapacityFilter() {
    switch (selectedProductSortOption) {
      case 'السعة (من الأقل إلى الأعلى)':
        return 'asc';
      case ' السعة (من الأعلى إلى الأقل)':
        return 'desc';
      default:
        return null; // no capacity filter
    }
  }

  // Helper method to get brand ID by name
  int? _getBrandIdByName(String brandName) {
    if (brandName == 'كل العلامات التجارية' || brandName.isEmpty) {
      return null;
    }

    try {
      final selectedBrandObj = brands.firstWhere(
        (brand) => brand.name == brandName,
      );
      return selectedBrandObj.id;
    } catch (e) {
      print('Brand not found: $brandName');
      return null;
    }
  }

  // NEW: Helper method to get current brand filter for API (returns brand ID)
  String? _getBrandFilter() {
    final brandId = _getBrandIdByName(selectedBrand);
    return brandId?.toString();
  }

  void goToPageProduct(int page) {
    if (page > 0 && page <= lastPage && page != currentPage) {
      currentPage = page;
      emit(PageChangedState());
      fetchPaginatedProducts(
        isInitial: true,
        subcategory: _getSubcategoryFilter(),
        price: _getPriceFilter(),
        capacity: _getCapacityFilter(),
        brand: _getBrandFilter(),
      );
    }
  }

  void goToPageSet(int page) {
    if (page > 0 && page <= lastPageSet && page != currentPageSet) {
      currentPageSet = page;
      emit(PageChangedState());
      fetchPaginatedSets(
        isInitial: true,
        price: _getSetPriceFilter(),
        capacity: _getSetCapacityFilter(),
        brand: _getSetBrandFilter(),
        hasPanel: _getPanelInclusionFilter(),
      );
    }
  }

  // new
  Future<void> fetchPaginatedSets({
    bool isInitial = false,
    String? price,
    String? capacity,
    String? brand,
    bool? hasPanel, // Added panel inclusion filter parameter
  }) async {
    if (isFetchingMore) return;

    if (isInitial) {
      emit(LoadingState());
    } else {
      isFetchingMore = true;
      emit(LoadingMore());
    }

    try {
      // Construct query parameters for sets
      final queryParams = {
        'type': 'preBuilt_set',
        'category': 'industrial',
        'page': currentPageSet,
        if (price != null) 'price': price,
        if (capacity != null) 'capacity': capacity,
        if (brand != null) 'brand': brand,
        if (hasPanel != null)
          'has_panel': hasPanel.toString(), // Added panel parameter
      };

      final response = await DioHelper2.getData(
        url: '/showAllProducts',
        query: queryParams,
        token: token,
      );

      final data = response?.data['data'];
      final List<dynamic> items = data['data'];
      lastPageSet = data['last_page'];

      final newSets = List<SetModel>.from(
        items.map((item) => SetModel.fromJson(item)),
      );

      if (isInitial) {
        sets = newSets;
      } else {
        sets.addAll(newSets);
      }

      emit(SetsSuccess());
    } catch (e) {
      emit(SetsError(e.toString()));
    } finally {
      isFetchingMore = false;
    }
  }

  List<SetModel> sets = [];
  List<SetModel> baseListSets = [];

  //switch sets/products
  bool showtext1 = true; // default view is Products

  void toggleView(bool istext1) async {
    showtext1 = istext1;

    if (istext1 && products.isEmpty) {
      await fetchPaginatedProducts(
        isInitial: true,
        subcategory: _getSubcategoryFilter(),
        price: _getPriceFilter(),
        capacity: _getCapacityFilter(),
        brand: _getBrandFilter(),
      );
    } else if (!istext1 && sets.isEmpty) {
      await fetchPaginatedSets(
        brand: _getSetBrandFilter(), // Added brand filter
        //new
        hasPanel: _getPanelInclusionFilter(),
      );
    }

    emit(ViewToggledState());
  }

  //change category (battery/panel/inverter/ups)

  // filtering for products
  List<String> categories = [
    'كل المنتجات',
    'ألواح الطاقة المنزلية',
    'عاكسات منزلية',
    'بطاريات منزلية',
    'يو بي إس منزلي',
  ];

  final Map<String, String> subCategoryArabicToEnglish = {
    'كل المنتجات': 'All Products',
    'ألواح الطاقة المنزلية': 'panel',
    'عاكسات منزلية': 'inverter',
    'بطاريات منزلية': 'battery',
    // 'يو بي إس منزلي': 'ups',
  };

  String selectedSubCategory = 'كل المنتجات';
  String selectedProductSortOption = 'بلا فلتر';
  String selectedBrand =
      'كل العلامات التجارية'; // NEW: Brand selection variable

  List<String> productfilterOptions = [
    'بلا فلتر',
    'السعر(أرخص للأغلى)',
    'السعر(أغلى للأرخص)',
    'السعة (من الأقل إلى الأعلى)',
    ' السعة (من الأعلى إلى الأقل)',
  ];

  //حل مهبود
  void setProducts(List<ProductModel> data) {
    products = data;
    baseListProducts = List.from(data); // save clean original list
    emit(ProductsSuccess());
  }

  List<ProductModel> get filteredList {
    List<ProductModel> list = [
      ...baseListProducts,
    ]; // Always start fresh from original

    // Step 1: Filter by subcategory
    if (selectedSubCategory != 'كل المنتجات') {
      final englishSubCategory =
          subCategoryArabicToEnglish[selectedSubCategory];
      list =
          list
              .where(
                (p) =>
                    p.subcategory.name.trim().toLowerCase() ==
                    englishSubCategory?.trim().toLowerCase(),
              )
              .toList();
    }

    // Step 2: Filter by brand (for local filtering if needed)
    if (selectedBrand != 'كل العلامات التجارية' && selectedBrand.isNotEmpty) {
      list =
          list
              .where(
                (p) =>
                    p.brand.name.trim().toLowerCase() ==
                    selectedBrand.trim().toLowerCase(),
              )
              .toList();
    }

    // Step 3: Filter by search query if needed (optional)
    if (searchQuery.isNotEmpty) {
      list =
          list
              .where(
                (p) => p.name.toLowerCase().contains(searchQuery.toLowerCase()),
              )
              .toList();
    }

    // Step 4: Apply sorting
    switch (selectedProductSortOption) {
      case 'السعر(أرخص للأغلى)':
        list.sort((a, b) => a.salePrice.compareTo(b.salePrice));
        break;
      case 'السعر(أغلى للأرخص)':
        list.sort((a, b) => b.salePrice.compareTo(a.salePrice));
        break;
      case 'السعة (من الأقل إلى الأعلى)':
        list.sort((a, b) => a.capacity.compareTo(b.capacity));
        break;
      case ' السعة (من الأعلى إلى الأقل)':
        list.sort((a, b) => b.capacity.compareTo(a.capacity));
        break;
      case 'بلا فلتر':
        // ✅ No sorting — just keep as-is from baseListProducts
        break;
    }

    return list;
  }

  String selectedSetFilter = 'الكل';
  String selectedSetBrand =
      'كل العلامات التجارية'; // NEW: Brand selection for sets

  //drop down items
  final List<String> setFilterOptions = <String>[
    'الكل',
    'شاملة للألواح',
    'غير شاملة للألواح',
    'السعر (من الأقل إلى الأعلى)',
    'السعر (من الأعلى إلى الأقل)',
    'السعة (من الأقل إلى الأعلى)',
    'السعة (من الأعلى إلى الأقل)',
  ];

  //select function
  void changeSetFilter(String filter) {
    selectedSetFilter = filter;
    currentPageSet = 1; // Reset to first page

    // Fetch with new filter
    fetchPaginatedSets(
      isInitial: true,
      price: _getSetPriceFilter(),
      capacity: _getSetCapacityFilter(),
      brand: _getSetBrandFilter(), // Added brand filter
      //new
      hasPanel: _getPanelInclusionFilter(), // Added panel filter
    );
  }

  // NEW: Brand filter change method for sets
  void changeSetBrandFilter(String brand) async {
    selectedSetBrand = brand;
    currentPageSet = 1; // Reset to first page

    // Fetch with new filter
    await fetchPaginatedSets(
      isInitial: true,
      price: _getSetPriceFilter(),
      capacity: _getSetCapacityFilter(),
      brand: _getSetBrandFilter(),
      //new
      hasPanel: _getPanelInclusionFilter(),
    );
  }

  // new
  bool? _getPanelInclusionFilter() {
    switch (selectedSetFilter) {
      case 'شاملة للألواح':
        return true;
      case 'غير شاملة للألواح':
        return false;
      default:
        return null; // no panel filter (show all)
    }
  }

  // Helper method to get current price filter for Sets API
  String? _getSetPriceFilter() {
    switch (selectedSetFilter) {
      case 'السعر (من الأقل إلى الأعلى)':
        return 'asc';
      case 'السعر (من الأعلى إلى الأقل)':
        return 'desc';
      default:
        return null; // no price filter
    }
  }

  // Helper method to get current capacity filter for Sets API
  String? _getSetCapacityFilter() {
    switch (selectedSetFilter) {
      case 'السعة (من الأقل إلى الأعلى)':
        return 'asc';
      case 'السعة (من الأعلى إلى الأقل)':
        return 'desc';
      default:
        return null; // no capacity filter
    }
  }

  // NEW: Helper method to get current brand filter for Sets API
  String? _getSetBrandFilter() {
    final brandId = _getBrandIdByName(selectedSetBrand);
    return brandId?.toString();
  }

  //change function
  List<SetModel> get filteredSets {
    List<SetModel> baseList = sets;

    // Apply non-brand filters first
    switch (selectedSetFilter) {
      case 'الكل':
        baseList = baseListSets;
        break;
      case 'شاملة للألواح':
        baseList = baseList.where((s) => s.panelNum! > 0).toList();
        break;
      case 'غير شاملة للألواح':
        baseList = baseList.where((s) => s.panelNum == 0).toList();
        break;
      case 'السعر (من الأقل إلى الأعلى)':
        baseList.sort((a, b) => a.salePrice.compareTo(b.salePrice));
        break;
      case 'السعر (من الأعلى إلى الأقل)':
        baseList.sort((a, b) => b.salePrice.compareTo(a.salePrice));
        break;
      case 'السعة (من الأقل إلى الأعلى)':
        baseList.sort((a, b) => a.capacity.compareTo(b.capacity));
        break;
      case 'السعة (من الأعلى إلى الأقل)':
        baseList.sort((a, b) => b.capacity.compareTo(a.capacity));
        break;
    }

    // Apply brand filter (for local filtering if needed)
    if (selectedSetBrand != 'كل العلامات التجارية' &&
        selectedSetBrand.isNotEmpty) {
      baseList =
          baseList
              .where(
                (s) =>
                    s.brand.name.trim().toLowerCase() ==
                    selectedSetBrand.trim().toLowerCase(),
              )
              .toList();
    }

    return baseList;
  }

  List<Brand> brands = [];
  List<String> brandNames = [];

  Future<void> fetchBrands() async {
    emit(BrandsLoading());

    try {
      final response = await DioHelper2.getData(
        url: '/showAllBrands',
        token: token,
      );

      final outerData = response?.data['data'];
      print(response?.data);

      brands = outerData.map<Brand>((item) => Brand.fromJson(item)).toList();
      brandNames = [
        "كل العلامات التجارية",
        ...brands.map((brand) => brand.name),
      ];
      if (!isClosed) emit(BrandsSuccess());
    } catch (e) {
      if (!isClosed) emit(BrandsError(e.toString()));
      print(e);
    }
  }
}
