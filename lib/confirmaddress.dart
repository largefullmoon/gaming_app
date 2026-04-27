import 'package:flutter/material.dart';
import 'package:gaming_app/RouteClass.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Confirm Address',
      home: ConfirmAddressPage(),
      onGenerateRoute: RouteClass.generateRoute,
    );
  }
}

class ConfirmAddressPage extends StatefulWidget {
  @override
  _ConfirmAddressPageState createState() => _ConfirmAddressPageState();
}

class _ConfirmAddressPageState extends State<ConfirmAddressPage> {
  // Controllers for the form
  TextEditingController nameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController regionController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController buildingController = TextEditingController();
  TextEditingController streetController = TextEditingController();

  // List to store addresses
  List<Map<String, String>> addresses = [
    {
      'name': 'Darlene Robertson',
      'phone': '(808) 555-0111',
      'region': 'Riyadh',
      'city': 'Saudi arabia',
      'building': '13',
      'street': 'King Abdulaziz Branch Road, Al Mursalat',
    }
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
          'Confirm address',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    // Delete first address card when cancel is pressed
                    if (addresses.isNotEmpty) {
                      setState(() {
                        addresses.removeAt(0);
                      });
                    }
                  },
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),

            // Display existing address cards
            ...addresses.asMap().entries.map((entry) {
              int index = entry.key;
              Map<String, String> address = entry.value;

              return Column(
                children: [
                  _buildAddressCard(
                    icon: index == 0 ? Icons.home_outlined : Icons.location_on_outlined,
                    iconColor: Color(0xFFF65F6F),
                    label: index == 0 ? 'Home' : 'Address ${index + 1}',
                    name: address['name']!,
                    phone: address['phone']!,
                    region: address['region']!,
                    city: address['city']!,
                    building: address['building']!,
                    street: address['street']!,
                    isSelected: true,
                    onEdit: () {
                      print('Edit address at index $index');
                    },
                  ),
                  SizedBox(height: 20),
                ],
              );
            }).toList(),

            // Address Form Card
            _buildAddressFormCard(),

            SizedBox(height: 20),

            // Add New Address Button
            _buildAddNewAddressButton(),

            SizedBox(height: 30),

            // Confirm Button
            _buildConfirmButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String name,
    required String phone,
    required String region,
    required String city,
    required String building,
    required String street,
    required bool isSelected,
    required VoidCallback onEdit,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with icon, label and edit button
            Row(
              children: [
                Icon(
                  icon,
                  color: iconColor,
                  size: 20,
                ),
                SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: iconColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Spacer(),
                TextButton(
                  onPressed: onEdit,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.edit_outlined,
                        color: Colors.blue,
                        size: 16,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Edit',
                        style: TextStyle(
                          color: Colors.blue,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),

            // Address details
            _buildAddressField('Name :', name),
            _buildAddressField('Phone Number :', phone),
            _buildAddressField('Region', region),
            _buildAddressField('City', city),
            _buildAddressField('Bulding Number', building),
            _buildAddressField('Street', street, isLast: true),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressField(String label, String value, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              color: Colors.black87,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressFormCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with location icon
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  color: Color(0xFFF65F6F),
                  size: 20,
                ),
              ],
            ),
            SizedBox(height: 16),

            // Form fields
            _buildFormField('Name :', nameController),
            _buildFormField('Phone Number :', phoneController),
            _buildFormField('Region', regionController),
            _buildFormField('City', cityController),
            _buildFormField('Bulding Number', buildingController),
            _buildFormField('Street', streetController, isLast: true),
          ],
        ),
      ),
    );
  }

  Widget _buildFormField(String label, TextEditingController controller, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8),
          Container(
            height: 45,
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                hintStyle: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 14,
                ),
              ),
              style: TextStyle(
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddNewAddressButton() {
    return Center(
      child: TextButton(
        onPressed: () {
          // Validate form fields
          if (nameController.text.isNotEmpty &&
              phoneController.text.isNotEmpty &&
              regionController.text.isNotEmpty &&
              cityController.text.isNotEmpty &&
              buildingController.text.isNotEmpty &&
              streetController.text.isNotEmpty) {

            // Add new address to the list
            setState(() {
              addresses.add({
                'name': nameController.text,
                'phone': phoneController.text,
                'region': regionController.text,
                'city': cityController.text,
                'building': buildingController.text,
                'street': streetController.text,
              });
            });

            // Clear form fields
            nameController.clear();
            phoneController.clear();
            regionController.clear();
            cityController.clear();
            buildingController.clear();
            streetController.clear();

            // Show success message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Address added successfully!'),
                backgroundColor: Color(0xFFF65F6F),
                duration: Duration(seconds: 2),
              ),
            );
          } else {
            // Show validation error
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Please fill in all fields'),
                backgroundColor: Colors.red,
                duration: Duration(seconds: 2),
              ),
            );
          }
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add,
              color: Color(0xFFF65F6F),
              size: 20,
            ),
            SizedBox(width: 8),
            Text(
              'Add New Address',
              style: TextStyle(
                color: Color(0xFFF65F6F),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfirmButton() {
    return Container(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: () {
          print('Confirm pressed');
          Navigator.of(context).pushNamed('/shipping');
          // Handle confirm logic
          // Navigate to next page if needed
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFFF65F6F),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: Text(
          'Confirm',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    regionController.dispose();
    cityController.dispose();
    buildingController.dispose();
    streetController.dispose();
    super.dispose();
  }
}