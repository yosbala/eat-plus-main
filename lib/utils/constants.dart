class ApiConstants {
  static const String baseUrl = 'http://20.56.17.211/Eatplus_API/API/';
  // static const String baseUrl = 'http://192.168.1.29/EP_Client_API/api/' ;//local url
  static const String noImageUrl = 'http://20.56.17.211:8080/eatplus-uat/public/images/no_image.jpg';

  static const String getCustomerByMobile = '/GetCustomerByMobile';
  static const String jwtLogin = '/UserLogin/Login';
  static const String getCategories = '/GetAllCategories';
  static const String getTopSellingProducts = '/GetTopSellingProducts';
  static const String getProductByCatID = '/GetProductsByCategory';
  static const String saveAddress = '/PostSaveAddress';
  static const String postSaveOrder ='/PostSaveOrder';
  static const String getOrderByCustomerID = '/GetOrdersByCustomerID';
  static const String getCompanyDetails = '/GetCompanyDetails';

  static const String registerCustomer="/PostCreateNewCustomer";
  static const String sendFCMTokenToServer = "/PostSaveDeviceIDByCustomer";
  static const String searchCategoryEndpoint = "/GetProductsByCategory";
  static const String searchProductEndpoint = "/GetProductByName";

  static const String getAllChefDetails = "/GetAllChefDetails";
  static const String changeChefByChefId = "/PostUpdateChefWithSaleID";
  static const double vatPercent = 1.15;
}
