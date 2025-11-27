import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:responsi_praktikum/screens/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/resto_model.dart';
import 'detail_screen.dart';
import 'favorite_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String username = "";
  List<Restaurant> _restaurants = [];
  bool _isLoading = true;

  final TextEditingController _searchController = TextEditingController();

  final List<String> categories = ["Semua", "Italia", "Modern", "Sunda", "Jawa", "Bali"];
  String selectedCategory = "Semua";

  int _currentPage = 0;
  final List<String> daftarGambarMakanan = [
    'https://media.istockphoto.com/id/1446311606/id/foto/ayam-penyet-dengan-nasi-yang-disajikan-dalam-hidangan-yang-diisolasi-di-atas-meja-tampilan.jpg?s=2048x2048&w=is&k=20&c=mlp-RE05BEC023FV15iCGbRL6P2UzTBBGaz-hy7HRvw=',
    'https://media.istockphoto.com/id/1497742498/id/foto/bali.jpg?s=2048x2048&w=is&k=20&c=ktV9tUv3uFQGntyU4PcvWr2i7OYh8-uvhQdJmuwHr3E=',
    'https://media.istockphoto.com/id/2141065064/id/foto/nasi-campur-bali-populer-bali-makan-dari-beras-dengan-varietas.jpg?s=2048x2048&w=is&k=20&c=LgURf0s9J-gOUSoaw6g_5jf2IWuBF7Is-bmQTb9XH2U=',
  ];

  @override
  void initState() {
    super.initState();
    _loadUsername();
    _fetchRestaurants();
  }

  _loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      username = prefs.getString('username') ?? "User";
    });
  }

  //ngambil search & list juga dari sini
  Future<void> _fetchRestaurants({String? query}) async {
    setState(() => _isLoading = true);
    String url = query == null || query == "Semua"
        ? 'https://restaurant-api.dicoding.dev/list'
        : 'https://restaurant-api.dicoding.dev/search?q=$query';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List items = data['restaurants'];
        setState(() {
          _restaurants = items.map((e) => Restaurant.fromJson(e)).toList();
        });
      }
    } catch (e) {
      print(e);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {

    const double contentPadding = 16.0;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Halo, $username!", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text("Mau makan apa hari ini?", style: TextStyle(fontSize: 14)),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.favorite_border_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => FavoriteScreen())),
          ),
          IconButton(
            icon: Icon(Icons.logout_outlined),
            onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => LoginScreen()), (Route<dynamic> route) => false,)
          ),
        ],
        backgroundColor: Colors.orange,
      ),
      body: Column(
        children: [

          //Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) {
                _fetchRestaurants(query: value);
              },
              decoration: InputDecoration(
                hintText: 'Cari restoran...',
                prefixIcon: Icon(Icons.search_rounded, color: Colors.orange),
                //kondisi pas keisi dan tidak
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          _searchController.clear();
                          _fetchRestaurants(); 
                          setState(() {});
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.grey[200],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              ),
              onChanged: (text) {
                setState(() {});
              },
            ),
          ),

          // Filter Buttons 
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: categories.map((category) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: selectedCategory == category,
                    onSelected: (bool selected) {
                      if (selected) {
                        setState(() => selectedCategory = category);
                        _fetchRestaurants(query: category == "Semua" ? null : category);
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),
            SizedBox(height: 10,),
            // Carousel Gambar
            SizedBox(
              height: 180,
              child: PageView.builder(
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: daftarGambarMakanan.length,
                itemBuilder: (BuildContext context, int index) {
                  final String imageUrl = daftarGambarMakanan[index];
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: contentPadding / 2,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(
                              color: Colors.blueAccent,
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),

            // Dot Indicator
            Padding(
              padding: const EdgeInsets.only(top: 10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: daftarGambarMakanan.asMap().entries.map((entry) {
                  return Container(
                    width: 8.0,
                    height: 8.0,
                    margin: const EdgeInsets.symmetric(horizontal: 4.0),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentPage == entry.key
                          ? Colors.blueAccent
                          : Colors.grey,
                    ),
                  );
                }).toList(),
              ),
            ),

          SizedBox(height: 10,),

          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : ListView.builder( 
                    itemCount: _restaurants.length,
                    itemBuilder: (context, index) {
                      final restaurant = _restaurants[index];
                      return Card(
                        margin: EdgeInsets.all(8),
                        child: ListTile(
                          leading: Image.network(
                            "https://restaurant-api.dicoding.dev/images/small/${restaurant.pictureId}",
                            width: 80, fit: BoxFit.cover,
                          ),
                          title: Text(restaurant.name, style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(restaurant.city),
                              Row(children: [Icon(Icons.star, size: 15, color: Colors.amber), Text(restaurant.rating.toString())])
                            ],
                          ),
                          onTap: () { 
                            Navigator.push(context, MaterialPageRoute(builder: (context) => DetailScreen(restaurant: restaurant)));
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}