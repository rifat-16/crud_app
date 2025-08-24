import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'add_product_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}


class _HomeScreenState extends State<HomeScreen> {
  @override
  // Initialize the state of the widget
  void initState() {
    super.initState();
    _loadProducts();
  }

  // Create a list to store the products
  List _products = [];

  // Load products from the server
  Future<void> _loadProducts() async{
    final url = Uri.parse('http://35.73.30.144:2008/api/v1/ReadProduct');
    final response = await http.get(url);
    if(response.statusCode == 200){
      final data = jsonDecode(response.body);
      setState(() {
        _products = data['data'];
      });
    }

  }

  // Delete product from the server
  Future<void> _deleteProduct(String id) async{
    final url = Uri.parse('http://35.73.30.144:2008/api/v1/DeleteProduct/$id');
    final response = await http.get(url);
    if(response.statusCode == 200){
      final data = jsonDecode(response.body);
      if(data['status'] == 'success'&& data['data']['deletedCount'] == 1){
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Product deleted successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 1),
          ),
        );
        _loadProducts();
      }else{
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete product: ${data['data']?? 'Unknown error'}'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }else{
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete product: ${response.statusCode}'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // Build the widget
  // If there are no products, show a message
  // If there are products, show a list of products
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Home'),
      ),
      body: _products.isEmpty
          ? Center(child: Text('No products found'))
      : ListView.separated(
        itemBuilder: (context,index){
        return ListTile(
          leading: CircleAvatar(
            child: Text('$index'),
          ),
          title: Text('${_products[index]['ProductName']}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Code: ${_products[index]['ProductCode']}'),
              Text('Price: \$${_products[index]['UnitPrice']}'),
              Text('Quantity: ${_products[index]['Qty']}'),
              Text('Total Price: \$${_products[index]['TotalPrice']}'),
            ],
          ),
          trailing: PopupMenuButton(
            onSelected: (value) async {
              if(value == 1){
                //update
                final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => AddProductScreen(product: _products[index],)));
                if(result == true){
                  _loadProducts();
                }
              }else if(value == 2){
                //delete
                _deleteProduct(_products[index]['_id'],
                );
              }
            },
            itemBuilder: (context){
              return [
                PopupMenuItem(
                  value: 1,
                  child: Text('Update'),
                ),
                PopupMenuItem(
                  value: 2,
                  child: Text('Delete'),
                ),
              ];
            },
          ),
        );
      },
        separatorBuilder: (context,index){
          return Divider(
            color: Colors.grey,
            thickness: 1,
          );
      },
        itemCount: _products.length,),
      // Add a floating action button to add a new product
      floatingActionButton: FloatingActionButton(
        onPressed: () async{
          final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => AddProductScreen()));
          if(result == true){
            _loadProducts();
          }
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
