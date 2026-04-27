import 'package:flutter/material.dart';

class EditAdPage extends StatefulWidget {
  @override
  _EditAdPageState createState() => _EditAdPageState();
}

class _EditAdPageState extends State<EditAdPage> {
  final TextEditingController itemNameController = TextEditingController(text: "Marvel's Spider-Man: Miles Morales");
  final TextEditingController priceController = TextEditingController(text: "\$90");
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController phoneController = TextEditingController(text: "+201012345789");
  final TextEditingController descriptionController = TextEditingController(
      text: "Lorem ipsum dolor sit amet, consectetur adipiscing elit Lorem ipsum dolor sit amet, consectetur adipiscing elit. Lorem ipsum dolor sit amet, consectetur adipiscing elit"
  );

  String selectedCategory = "PS5 - PS4";
  String selectedPlatform = "Choose Platform";
  String selectedLocation = "Choose Location"; // Changed from controller to dropdown value
  bool sendWithShippingCompany = false;
  bool agreeToTerms = false;

  // List of locations for the dropdown
  List<String> locations = [
    "Choose Location",
    "New York, NY",
    "Los Angeles, CA",
    "Chicago, IL",
    "Houston, TX",
    "Phoenix, AZ",
    "Philadelphia, PA",
    "San Antonio, TX",
    "San Diego, CA",
    "Dallas, TX",
    "San Jose, CA",
    "Austin, TX",
    "Jacksonville, FL",
    "Fort Worth, TX",
    "Columbus, OH",
    "Charlotte, NC",
    "San Francisco, CA",
    "Indianapolis, IN",
    "Seattle, WA",
    "Denver, CO",
    "Washington, DC"
  ];

  List<String> gameImages = [
    'assets/images/gm1.png',
    'assets/images/gm2.png',
    'assets/images/gm4.png',
    'assets/images/gm5.png',
    'assets/images/gm6.png',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.grey[50],
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Edit ad',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main Image
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                image: DecorationImage(
                  image: AssetImage('assets/images/spiderman.png'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            // Item Information Section
            Text(
              'Item information',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),

            SizedBox(height: 16),

            // Item Name
            _buildLabel('Item Name'),
            _buildTextField(itemNameController),

            SizedBox(height: 16),

            // Price with note
            _buildLabel('Price'),
            _buildTextField(priceController),
            Padding(
              padding: EdgeInsets.only(left: 4, top: 4),
              child: Text(
                '* Price should include all taxes and fees',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),

            SizedBox(height: 16),

            // Current Location - Changed to Dropdown
            _buildLabel('Current Location'),
            _buildDropdown(selectedLocation, locations, (value) {
              setState(() {
                selectedLocation = value!;
              });
            }),

            SizedBox(height: 24),

            // Shipping Information Section
            Text(
              'shipping information',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),

            SizedBox(height: 16),

            // Only Quantity field (removed weight, length, width, height)
            _buildLabel('Quantity'),
            _buildTextField(quantityController),

            SizedBox(height: 24),

            // Other Details Section
            Text(
              'Other details',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),

            SizedBox(height: 16),

            // Category Dropdown
            _buildLabel('Category'),
            _buildDropdown(selectedCategory, ['PS5 - PS4', 'Xbox', 'Nintendo'], (value) {
              setState(() {
                selectedCategory = value!;
              });
            }),

            SizedBox(height: 16),

            // Platform Dropdown
            _buildLabel('Platform'),
            _buildDropdown(selectedPlatform, ['Choose Platform', 'PlayStation', 'Xbox', 'PC'], (value) {
              setState(() {
                selectedPlatform = value!;
              });
            }),

            SizedBox(height: 16),

            // Phone Number
            _buildLabel('Phone number'),
            _buildTextField(phoneController),

            SizedBox(height: 16),

            // Description
            _buildLabel('Description'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: TextField(
                controller: descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(12),
                  hintStyle: TextStyle(color: Colors.grey[500]),
                ),
              ),
            ),

            // Character count
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  '16/500',
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                  ),
                ),
              ),
            ),

            SizedBox(height: 24),

            // Image Gallery
            Container(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: gameImages.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: EdgeInsets.only(right: 12),
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: AssetImage(gameImages[index]),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Container(
                            padding: EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            SizedBox(height: 16),

            // Upload Photo Button
            Container(
              width: double.infinity,
              height: 60,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!, style: BorderStyle.solid),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.camera_alt_outlined, color: Colors.grey[600]),
                    SizedBox(height: 4),
                    Text(
                      'Upload Photo',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 8),

            Text(
              '⚠️ Only you can add up to 5 photos',
              style: TextStyle(
                color: Colors.red[400],
                fontSize: 12,
              ),
            ),

            SizedBox(height: 24),

            // Delivery Options (removed Hand to hand delivery)
            _buildCheckboxOption(
              'Send with shipping company',
              sendWithShippingCompany,
                  (value) {
                setState(() {
                  sendWithShippingCompany = value!;
                });
              },
            ),

            SizedBox(height: 24),

            // Terms and Conditions
            Row(
              children: [
                Checkbox(
                  value: agreeToTerms,
                  onChanged: (value) {
                    setState(() {
                      agreeToTerms = value!;
                    });
                  },
                  activeColor: Color(0xFFF65F6F),
                ),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      text: 'I agree with ',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      children: [
                        TextSpan(
                          text: 'Terms and Conditions',
                          style: TextStyle(
                            color: Color(0xFFF65F6F),
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 32),

            // Bottom Buttons
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      _showDeleteConfirmDialog();
                    },
                    child: Text(
                      'Delete',
                      style: TextStyle(
                        color: Color(0xFFF65F6F),
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 30),
                Expanded(
                  flex: 1,
                  child: Container(
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: agreeToTerms
                          ? LinearGradient(
                        colors: [Color(0xFFF65F6F), Color(0xFFF78164)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                          : null,
                      color: agreeToTerms ? null : Colors.grey[400],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ElevatedButton(
                      onPressed: agreeToTerms ? () {
                        _saveAd();
                      } : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Save',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _saveAd() {
    if (!agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please accept the Terms and Conditions to save the ad'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Perform save operation
    Navigator.of(context).pushNamed('/myads');

    print('Ad saved successfully');
    print('Selected Location: $selectedLocation');
    // Add your save logic here
  }

  void _showDeleteConfirmDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Delete Ad'),
          content: Text('Are you sure you want to delete this ad? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteAd();
              },
              child: Text('Delete', style: TextStyle(color: Color(0xFFF65F6F))),
            ),
          ],
        );
      },
    );
  }

  void _deleteAd() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Ad deleted successfully!'),
        backgroundColor: Color(0xFFF65F6F),
      ),
    );

    print('Ad deleted');
    // Add your delete logic here
    // Navigator.pop(context); // Navigate back after deletion
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.grey[700],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          hintStyle: TextStyle(color: Colors.grey[500]),
        ),
      ),
    );
  }

  Widget _buildDropdown(String value, List<String> items, Function(String?) onChanged) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        ),
        items: items.map((String item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(item),
          );
        }).toList(),
        onChanged: onChanged,
        icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey[600]),
      ),
    );
  }

  Widget _buildCheckboxOption(String title, bool value, Function(bool?) onChanged) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: value ? Color(0xFFF65F6F).withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: value ? Color(0xFFF65F6F) : Colors.grey[300]!,
        ),
      ),
      child: Row(
        children: [
          Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: Color(0xFFF65F6F),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}