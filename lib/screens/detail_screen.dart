import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/resto_model.dart';
import '../services/database_helper.dart';

class DetailScreen extends StatefulWidget {
  final Restaurant restaurant;
  DetailScreen({required this.restaurant});

  @override
  _DetailScreenState createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool isFavorite = false;
  Restaurant? fullData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkFavorite();
    _fetchDetail();
  }

  // Fetch Data Detail dari API
  Future<void> _fetchDetail() async {
    try {
      final response = await http.get(Uri.parse('https://restaurant-api.dicoding.dev/detail/${widget.restaurant.id}'));
      if (response.statusCode == 200) {
        final jsonResult = json.decode(response.body);

        setState(() {
          fullData = Restaurant.fromJson(jsonResult['restaurant']);
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching detail: $e");
      setState(() => isLoading = false);
    }
  }

  _checkFavorite() async {
    bool fav = await DatabaseHelper.instance.isFavorite(widget.restaurant.id);
    setState(() => isFavorite = fav);
  }

  _toggleFavorite() async {
    if (isFavorite) {
      await DatabaseHelper.instance.removeFavorite(widget.restaurant.id);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Dihapus dari Favorit"), backgroundColor: Colors.red));
    } else {
      await DatabaseHelper.instance.addFavorite(widget.restaurant);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Ditambahkan ke Favorit"), backgroundColor: Colors.green));
    }
    _checkFavorite();
  }

  @override
  Widget build(BuildContext context) {
    //cekin data
    final displayData = fullData ?? widget.restaurant;

    return Scaffold(
      appBar: AppBar(title: Text(displayData.name), backgroundColor: Colors.orange),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              "https://restaurant-api.dicoding.dev/images/medium/${displayData.pictureId}",
              width: double.infinity, height: 200, fit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(displayData.name, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
                      IconButton(
                        icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.red),
                        onPressed: _toggleFavorite,
                      )
                    ],
                  ),
                  SizedBox(height: 8),
                  Row(children: [Icon(Icons.location_on, size: 16, color: Colors.grey), SizedBox(width: 4), Text("${displayData.city}, ${displayData.address ?? ''}")]), // Alamat mungkin null dulu
                  SizedBox(height: 4),
                  Row(children: [Icon(Icons.star, size: 16, color: Colors.amber), SizedBox(width: 4), Text("${displayData.rating}")]),
                  
                  SizedBox(height: 16),
                  Text("Deskripsi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text(displayData.description, textAlign: TextAlign.justify),
                  
                  SizedBox(height: 16),
                  
                  //List makanan
                  if (isLoading) 
                    Center(child: CircularProgressIndicator())
                  else if (fullData != null) ...[
                    Text("Menu Makanan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Wrap(
                      spacing: 8.0,
                      children: fullData!.menus!.foods.map((food) {
                        return Chip(label: Text(food.name), backgroundColor: Colors.orange[100]);
                      }).toList(),
                    ),
                    
                    //List minuman
                    SizedBox(height: 16),
                    Text("Menu Minuman", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Wrap(
                      spacing: 8.0,
                      children: fullData!.menus!.drinks.map((drink) {
                        return Chip(label: Text(drink.name), backgroundColor: Colors.blue[100]);
                      }).toList(),
                    ),

                    SizedBox(height: 16),

                    //review (masuk lewat fulldata)
                    Divider(),
                    Text("Customer Reviews", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    ListView.builder(
                      shrinkWrap: true, //karena ada di singlechildscroll sebelumnya
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: fullData!.customerReviews!.length,
                      itemBuilder: (context, index) {
                        final review = fullData!.customerReviews![index];
                        return Card(
                          margin: EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            leading: Icon(Icons.person),
                            title: Text(review.name),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(review.review),
                                Text(review.date, style: TextStyle(fontSize: 10, color: Colors.grey)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}