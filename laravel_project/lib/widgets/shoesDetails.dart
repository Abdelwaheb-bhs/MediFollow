import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:laravel_project/widgets/patientForm.dart';
import '../helper/helperFunctions.dart';
import '../widgets/customBottomAppbar.dart';
import '../widgets/customFloatingActionButton.dart';
import 'package:laravel_project/api/patientModel.dart';
import 'package:laravel_project/api/patientServices.dart';

class ShoesDetails extends StatefulWidget {
  final Name,id,gender,address,groupS,phone,civil,email,patient;
  ShoesDetails({Key? key, this.Name, this.id,this.address,this.gender,this.groupS,this.phone,this.civil,this.email,this.patient}) : super(key: key);

  @override
  _ShoesDetailsState createState() => _ShoesDetailsState();
}

class _ShoesDetailsState extends State<ShoesDetails> {
  
  int _currentIndexColor = 0;
  int index = 0;
  List _myColorOptions = [];
  List _myColorImages = [];

  @override
  void initState() {
    super.initState();
    readColorsData();
    _fetchProducts();

  }
  late List<Patient> _patients = [];
  final Patientservice _patientService = Patientservice();
  bool isLoading = true;
  Future<void> _fetchProducts() async {
    try {
      final patients = await _patientService.fetchpatients();
      setState(() {
        _patients = patients;
        isLoading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load products: $e')),
      );
      setState(() {
        isLoading = false;
      });
    }
  }

  void _navigateToProductForm({Patient? patient}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PatientFormScreen(patient: patient),
      ),
    );

    if (result != null) {
      _fetchProducts();
    }
  }
  Future<void> readColorsData() async {
    final String response =
        await rootBundle.loadString("assets/files/myshoes_colors.json");
    final data = jsonDecode(response);

    final String responseColorImages =
        await rootBundle.loadString("assets/files/color_options.json");
    final dataColorImages = jsonDecode(responseColorImages);

    setState(() {
      _myColorOptions = data["colors"];
      _myColorImages = dataColorImages["colorImages"];
      _currentIndexColor == 1 ? index = 5 : index = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 45, 168, 127),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Colors.black,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Column(
         mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
              flex: 3,
              child:Card(
                elevation: 8, // Adds shadow
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  width: 400,
                  height: 200,
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                     gradient: LinearGradient(
                      colors: [const Color.fromARGB(255, 241, 189, 189), const Color.fromARGB(255, 194, 51, 51)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Photo Placeholder
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 255, 255, 255),
                          borderRadius: BorderRadius.circular(8),
                          
                        ),
                        child: Icon(Icons.person,size: 40,),
                      ),
                      SizedBox(width: 16),
                      // Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              widget.Name,
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'ID : ${widget.id}',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'Gender : ${widget.gender}',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                              ),
                            ),
                             Text(
                              'Address : ${widget.address}',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(height: 12),
                            SizedBox(height: 8),
                            Text(
                              'Blood Group : ${widget.groupS}',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(height: 12),
                            
                          ],
                        ),
                      ),
                      // Logo or QR Code Placeholder
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 255, 255, 255),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.qr_code_2,
                          size: 32,
                          color: const Color.fromARGB(255, 10, 98, 57),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              ),
          Expanded(
            flex: 5,
            child: SingleChildScrollView(
              child: Container(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(50),
                      topRight: Radius.circular(50)),
                  color: Color.fromARGB(231, 255, 254, 254),
                ),
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HelperFunctions().boxHeight15(giveHeight: 10),
              
                    // Text("${widget.shoeName}"),
                    Row(
                      children: [
                        Text("About Patient",
                            style: HelperFunctions().weight500size15(
                                giveWeight: FontWeight.w900,
                                giveSize: 30,
                                giveColor: Colors.black)),
                                 IconButton(
                  icon: Icon(Icons.edit),
                  onPressed: () => _navigateToProductForm(patient: widget.patient),
                ),
                      ],
                    ),
                    HelperFunctions().boxHeight15(),
                    Text('Name :${widget.Name}'),
Text('Address :${widget.address}'),
Text('Gender :${widget.gender}'),
Text('Blood group :${widget.groupS}'),
Text('Civilization :${widget.civil}'),
                    Text('Email :${widget.email}'),
                    Text('Phone :${widget.phone}')
            
                    
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: myCustomFloatingActionButton,
      floatingActionButtonLocation: FloatingActionButtonLocation.startDocked,
      bottomNavigationBar: myCustomBottomAppBar,
    );
  }
}