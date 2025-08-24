import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AddProductScreen extends StatefulWidget {
  // Add a product property to the widget
  Map? product;
  AddProductScreen({super.key , this.product});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {

  // Create a global key to track the form state
  final _formKey = GlobalKey<FormState>();
  // Create text editing controllers to track the values of the text fields
  final TextEditingController _nameTEController = TextEditingController();
  final TextEditingController _codeTEController = TextEditingController();
  final TextEditingController _priceTEController = TextEditingController();
  final TextEditingController _quantityTEController = TextEditingController();
  final TextEditingController _imgTEController = TextEditingController();
  // Create a boolean variable to track the loading state of the form
  bool _isLoading = false;
  @override
  // Pre-fill controllers if editing an existing product;
  // otherwise keep them empty for new product
  void initState() {
    super.initState();
    if(widget.product != null){
      _nameTEController.text = widget.product!['ProductName'];
      _codeTEController.text = widget.product!['ProductCode'].toString();
      _priceTEController.text = widget.product!['UnitPrice'].toString();
      _quantityTEController.text = widget.product!['Qty'].toString();
      _imgTEController.text = widget.product!['Img'];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.product == null ? 'Add Product' : 'Update Product')),
      // Form UI for creating or updating a product
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              TextFormField(
                controller: _nameTEController,
                keyboardType: TextInputType.text,
                validator: (value) {
                  if (value!.trim().isEmpty) {
                    return 'Please enter product name';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  labelText: 'Product Name',
                  hintText: 'Enter product name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.black, width: 1),
                  ),
                ),
              ),
              SizedBox(height: 10),
              TextFormField(
                keyboardType: TextInputType.text,
                validator: (value) {
                  if (value!.trim().isEmpty) {
                    return 'Please enter product code';
                  }
                  return null;
                },
                controller: _codeTEController,
                decoration: InputDecoration(
                  labelText: 'Code',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.black, width: 1),
                  ),
                ),
              ),
              SizedBox(height: 10),
              TextFormField(
                controller: _imgTEController,
                keyboardType: TextInputType.text,
                validator: (value) {
                  if (value!.trim().isEmpty) {
                    return 'Please enter image url';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  labelText: 'Image URL',
                  hintText: 'Enter image url',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.black, width: 1),
                  ),
                )
              ),
              SizedBox(height: 10),
              TextFormField(
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value!.trim().isEmpty) {
                    return 'Please enter price';
                  }
                  return null;
                },
                controller: _priceTEController,
                decoration: InputDecoration(
                  labelText: 'Price',
                  hintText: 'Enter price',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.black, width: 1),
                  ),
                ),
              ),
              SizedBox(height: 10),
              TextFormField(
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value!.trim().isEmpty) {
                    return 'Please enter quantity';
                  }
                  return null;
                },
                controller: _quantityTEController,
                decoration: InputDecoration(
                  labelText: 'Quantity',
                  hintText: 'Enter quantity',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.black, width: 1),
                  ),
                ),
              ),
              SizedBox(height: 20),
              // Add a button to add or update the product
              ElevatedButton(
                onPressed: () {
                  if(_formKey.currentState!.validate()){
                    _isLoading ? null : _addProduct();
                    Future.delayed(Duration(seconds: 2), () {
                      Navigator.pop(context,true);
                    });
                  }
                },
                child: _isLoading ?
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                ) : Text(widget.product == null ? 'Add Product' : 'Update Product'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // Handles both adding and updating product based on widget.product
  Future<void> _addProduct() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
    });
    // Calculate the total price
    final int _totalPrice = int.parse(_quantityTEController.text.trim()) * int.parse(_priceTEController.text.trim());
    // Create the request body
    final body = jsonEncode({
      "ProductName": _nameTEController.text.trim(),
      "ProductCode": _codeTEController.text.trim(),
      "Img": _imgTEController.text.trim(),
      "Qty": int.parse(_quantityTEController.text.trim()),
      "UnitPrice": int.parse(_priceTEController.text.trim()),
      "TotalPrice": _totalPrice,
    });
    try{
      // Send the request to the server.
      late final http.Response response;
      if(widget.product != null){
        // Update product
        final String id = widget.product!['_id'];
        final url = Uri.parse('http://35.73.30.144:2008/api/v1/UpdateProduct/$id');
        response = await http.post(url, body: body, headers: {
          'Content-Type': 'application/json',
        });
      }else{
        // Add product
        final url = Uri.parse('http://35.73.30.144:2008/api/v1/CreateProduct');
        response = await http.post(url, body: body, headers: {
          'Content-Type': 'application/json',
        });
      }
      // Handle the response
      final responseData = jsonDecode(response.body);
      if(responseData['status'] == 'success'){
        // Show a success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Product added successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 1),
          ),
        );
        //Clear text fields.
        _nameTEController.clear();
        _codeTEController.clear();
        _priceTEController.clear();
        _quantityTEController.clear();
        _imgTEController.clear();
      }else{
        // Show an error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to add product: ${responseData['data']?? 'Unknown error'}'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }catch(e){
      // Show an error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to add product: $e'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    }finally{
      // Set the loading state to false
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Dispose the text editing controllers to avoid memory leaks.
  @override
  void dispose() {
    _nameTEController.dispose();
    _codeTEController.dispose();
    _priceTEController.dispose();
    _quantityTEController.dispose();
    _imgTEController.dispose();
    super.dispose();
  }
}
