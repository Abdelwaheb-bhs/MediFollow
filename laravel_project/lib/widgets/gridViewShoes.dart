import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:laravel_project/api/patientModel.dart';
import 'package:laravel_project/api/patientServices.dart';
import 'package:laravel_project/widgets/patientForm.dart';
import '../helper/helperFunctions.dart';
import 'shoesDetails.dart';


class GridViewShoes extends StatefulWidget {
  int currenIndexOfCategory;
  GridViewShoes({Key? key, required this.currenIndexOfCategory})
      : super(key: key);

  @override
  _GridViewShoesState createState() => _GridViewShoesState();
}

class _GridViewShoesState extends State<GridViewShoes> {
  late List<Patient> _patients = [];
  final Patientservice _patientService = Patientservice();

  Future<void> _fetchProducts() async {
    try {
      final patients = await _patientService.fetchpatients();
      setState(() {
        _patients = patients;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load products: $e')),
      );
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

  Future<void> _deleteProduct(Patient patien) async {
    try {
      await _patientService.deleteProduct(patien.id!);
      _fetchProducts();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete product: $e')),
      );
    }
  }

 

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          IconButton(
              icon: Icon(Icons.add),
              onPressed: () => _navigateToProductForm(),
            ),
            Container(child: ListView.builder(
              
              itemCount: _patients.length,
            itemBuilder: (context, index) {
                        final item = _patients[index];
                        return Card(child: Text("${item.firstName}"),);}
              
              ),),
          _patients.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: ListView.builder(
                      
                      itemCount: _patients.length,
                      itemBuilder: (context, index) {
                        final item = _patients[index];
                        return Card(
                          key: ValueKey(item.id?? "Description not available"),
                          elevation: 5,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => ShoesDetails(
                                          Name: _patients[index].firstName +""+ _patients[index].lastName?? "Description not available",
                                         )));
                            },
                            child: Expanded(
                              child: Container(
                                height: 100,
                                width: 600,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: Colors.white,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 10, right: 15),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 100,
                                        child: CircleAvatar(
                                              radius: 30,
                                              backgroundColor: const Color.fromARGB(255, 255, 255, 255),
                                              child: Text(
                                                _patients[index].firstName[0], // First letter of patient's name
                                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold,fontSize: 30),
                                              ),
                                            ),
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          
                                          Container(
                                            child: Padding(
                                              padding: EdgeInsets.only(left: 8.0),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  
                                                  HelperFunctions()
                                                      .boxHeight15(giveHeight: 5),
                                                  Text("${_patients[index].firstName} ${_patients[index].lastName}"?? "Description not available",
                                                      style: TextStyle(
                                                        fontWeight: FontWeight.w900,
                                                        fontSize: 18,
                                                      )),
                                                      Text(
                                                      _patients[index].sex,
                                                      style: TextStyle(
                                                        color: HelperFunctions().myGreen,
                                                        fontWeight: FontWeight.w600,
                                                      )),
                                                  HelperFunctions()
                                                      .boxHeight15(giveHeight: 3),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.spaceBetween,
                                                    children: [
                                                       Icon(Icons.phone),
                                                      Text("${_patients[index].phone}",
                                                          style: TextStyle(
                                                            fontWeight: FontWeight.w900,
                                                            fontSize: 17,
                                                          )),
                                                         
                                                     
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                )
              : Center(
                  child:  Text("Nothing fetched, Check ${_patients}")),
        ],
      ),
    );
  }
}