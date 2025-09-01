class Urls {
  static const String baseUrl = 'http://35.73.30.144:2008/api/v1';

  static const String getProductsUrl = '$baseUrl/ReadProduct';

  static String deleteProductsUrl(String id) => '$baseUrl/DeleteProduct/$id';
}
