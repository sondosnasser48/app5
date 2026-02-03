import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/product_service.dart';
import 'models/product_api.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}

// Local product models (for cart and favorites)
class Product {
  final String id;
  final String name;
  final double price;
  final String image;
  final String size;
  bool isFavorite;
  int cartQuantity;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    required this.size,
    this.isFavorite = false,
    this.cartQuantity = 0,
  });

  // Convert from ProductApi to Product
  factory Product.fromApi(ProductApi apiProduct) {
    return Product(
      id: apiProduct.id.toString(),
      name: apiProduct.title,
      price: apiProduct.price,
      image: apiProduct.thumbnail,
      size: 'XL', // Default value
    );
  }
}

// Home Screen - Main screen
class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Service to handle API calls
  final ProductService _productService = ProductService();

  // Products list
  List<Product> products = [];

  // Loading state
  bool isLoading = true;

  // Error message
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadProductsFromApi(); // Fetch products from API
  }

  // Fetch products from API
  Future<void> loadProductsFromApi() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      // Call API
      List<ProductApi> apiProducts = await _productService.getAllProducts();

      // Convert products
      List<Product> loadedProducts = apiProducts
          .map((apiProduct) => Product.fromApi(apiProduct))
          .toList();

      // Load locally saved data
      await loadLocalData(loadedProducts);

      setState(() {
        products = loadedProducts;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  // Load locally saved data (favorites and cart)
  Future<void> loadLocalData(List<Product> productsList) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    for (int i = 0; i < productsList.length; i++) {
      String productId = productsList[i].id;

      // Load favorite status
      bool? isFav = prefs.getBool('product_${productId}_favorite');
      if (isFav != null) {
        productsList[i].isFavorite = isFav;
      }

      // Load cart quantity
      int? quantity = prefs.getInt('product_${productId}_cart');
      if (quantity != null) {
        productsList[i].cartQuantity = quantity;
      }
    }
  }

  // Save data locally
  Future<void> saveData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    for (int i = 0; i < products.length; i++) {
      String productId = products[i].id;
      await prefs.setBool('product_${productId}_favorite', products[i].isFavorite);
      await prefs.setInt('product_${productId}_cart', products[i].cartQuantity);
    }
  }

  // Toggle favorite status
  void toggleFavorite(int index) {
    setState(() {
      products[index].isFavorite = !products[index].isFavorite;
    });
    saveData();
  }

  // Add to cart
  void addToCart(int index) {
    setState(() {
      if (products[index].cartQuantity == 0) {
        products[index].cartQuantity = 1;
      }
    });
    saveData();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added to cart!'),
        duration: Duration(seconds: 1),
        backgroundColor: Color(0xFFFF6B6B),
      ),
    );
  }

  // Get cart items count
  int getCartItemsCount() {
    int count = 0;
    for (var product in products) {
      if (product.cartQuantity > 0) {
        count++;
      }
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header section
            Padding(
              padding: EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello,',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Brie Larson',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  // Cart icon
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CartScreen(
                            products: products,
                            onUpdate: () {
                              setState(() {});
                              saveData();
                            },
                          ),
                        ),
                      );
                    },
                    child: Stack(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Color(0xFFFFD93D),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.shopping_cart, color: Colors.white),
                        ),
                        if (getCartItemsCount() > 0)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: Container(
                              padding: EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              constraints: BoxConstraints(
                                minWidth: 18,
                                minHeight: 18,
                              ),
                              child: Center(
                                child: Text(
                                  '${getCartItemsCount()}',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Loading, error, or products grid
            Expanded(
              child: isLoading
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: Color(0xFFFF6B6B),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Loading products...',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              )
                  : errorMessage != null
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 80,
                      color: Colors.red[300],
                    ),
                    SizedBox(height: 16),
                    Text(
                      'An error occurred!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 8),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 40),
                      child: Text(
                        errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                    SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: loadProductsFromApi,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFFF6B6B),
                        padding: EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 12,
                        ),
                      ),
                      child: Text(
                        'Retry',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              )
                  : Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: GridView.builder(
                  gridDelegate:
                  SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    return ProductCard(
                      product: products[index],
                      onFavoriteToggle: () => toggleFavorite(index),
                      onAddToCart: () => addToCart(index),
                    );
                  },
                ),
              ),
            ),

            // Banner section
            Container(
              margin: EdgeInsets.all(20),
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Color(0xFFE8E8E8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Winter',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        Text(
                          'Collections',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Start finding your best\nwinter accessories',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Color(0xFFFFD93D),
                    ),
                    child: Icon(
                      Icons.shopping_bag,
                      size: 50,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Product card widget
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onAddToCart;

  ProductCard({
    required this.product,
    required this.onFavoriteToggle,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onAddToCart,
      child: Container(
        decoration: BoxDecoration(
          color: product.isFavorite
              ? Color(0xFFFFE5E5)
              : Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        product.image,
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(Icons.error, size: 50, color: Colors.grey);
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: onFavoriteToggle,
                      child: Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          product.isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: product.isFavorite
                              ? Color(0xFFFF6B6B)
                              : Colors.grey,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4),
                  Text(
                    '£${product.price.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Cart screen
class CartScreen extends StatefulWidget {
  final List<Product> products;
  final VoidCallback onUpdate;

  CartScreen({required this.products, required this.onUpdate});

  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  // Get cart products
  List<Product> getCartProducts() {
    return widget.products.where((p) => p.cartQuantity > 0).toList();
  }

  // Calculate subtotal
  double getSubTotal() {
    double total = 0;
    for (var product in widget.products) {
      if (product.cartQuantity > 0) {
        total += product.price * product.cartQuantity;
      }
    }
    return total;
  }

  // Get shipping cost
  double getShipping() {
    return getCartProducts().isEmpty ? 0 : 12.50;
  }

  // Calculate bag total
  double getBagTotal() {
    return getSubTotal() + getShipping();
  }

  // Increase quantity
  void increaseQuantity(Product product) {
    setState(() {
      product.cartQuantity++;
    });
    widget.onUpdate();
  }

  // Decrease quantity
  void decreaseQuantity(Product product) {
    setState(() {
      if (product.cartQuantity > 1) {
        product.cartQuantity--;
      }
    });
    widget.onUpdate();
  }

  // Remove from cart
  void removeFromCart(Product product) {
    setState(() {
      product.cartQuantity = 0;
    });
    widget.onUpdate();
  }

  @override
  Widget build(BuildContext context) {
    List<Product> cartProducts = getCartProducts();

    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text(
              'My Cart',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${cartProducts.length} Items',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: cartProducts.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined,
                size: 100, color: Colors.grey[300]),
            SizedBox(height: 20),
            Text(
              'Your cart is empty',
              style: TextStyle(
                fontSize: 20,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      )
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: cartProducts.length,
              itemBuilder: (context, index) {
                return CartItemCard(
                  product: cartProducts[index],
                  onIncrease: () => increaseQuantity(cartProducts[index]),
                  onDecrease: () => decreaseQuantity(cartProducts[index]),
                  onRemove: () => removeFromCart(cartProducts[index]),
                );
              },
            ),
          ),
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Sub total :',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600])),
                    Text('£ ${getSubTotal().toStringAsFixed(2)}',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFFF6B6B))),
                  ],
                ),
                SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Shipping :',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600])),
                    Text('£ ${getShipping().toStringAsFixed(2)}',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFFF6B6B))),
                  ],
                ),
                SizedBox(height: 16),
                Divider(),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Bag Total :',
                        style: TextStyle(fontSize: 18, color: Colors.grey[700])),
                    Text('£ ${getBagTotal().toStringAsFixed(2)}',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFFFF6B6B))),
                  ],
                ),
                SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Proceeding to checkout...'),
                          backgroundColor: Color(0xFFFF6B6B),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFFF6B6B),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text('Checkout',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Cart item card widget
class CartItemCard extends StatelessWidget {
  final Product product;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onRemove;

  CartItemCard({
    required this.product,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    double oldPrice = product.price * 1.5;

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                product.image,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(Icons.error, color: Colors.grey);
                },
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      product.size,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Text('£${product.price.toStringAsFixed(0)}',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                    SizedBox(width: 8),
                    Text('£${oldPrice.toStringAsFixed(0)}',
                        style: TextStyle(fontSize: 14, color: Colors.grey, decoration: TextDecoration.lineThrough)),
                  ],
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    GestureDetector(
                      onTap: onDecrease,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.remove, size: 16),
                      ),
                    ),
                    SizedBox(width: 16),
                    Text('${product.cartQuantity}',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    SizedBox(width: 16),
                    GestureDetector(
                      onTap: onIncrease,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.add, size: 16),
                      ),
                    ),
                    Spacer(),
                    GestureDetector(
                      onTap: onRemove,
                      child: Icon(Icons.delete_outline, color: Color(0xFFFF6B6B), size: 24),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}