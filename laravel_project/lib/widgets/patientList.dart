import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:laravel_project/api/patientModel.dart';
import 'package:laravel_project/api/patientServices.dart';
import 'package:laravel_project/widgets/patientCard.dart';
import 'package:laravel_project/widgets/patientForm.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:laravel_project/widgets/shoesDetails.dart';
class PatientListScreen extends StatefulWidget {
  @override
  _PatientListScreenState createState() => _PatientListScreenState();
}

class _PatientListScreenState extends State<PatientListScreen> {

 late List<Patient> _patients = [];
  final Patientservice _patientService = Patientservice();
  bool isLoading = true;
  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }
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

 static const spinkit = SpinKitPumpingHeart(
  color: Color.fromARGB(255, 196, 43, 43),
  size: 50.0,
);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 90,228,167),
      appBar: AppBar(
        title: Text('Patientt List'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () => _navigateToProductForm(),
          ),
        ],
      ),
      body: isLoading?Center(child: spinkit): ListView.builder(
        itemCount: _patients.length,
        itemBuilder: (context, index) {
          final patient = _patients[index];
          return InkWell(
            onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => ShoesDetails(Name: _patients[index].firstName+""+_patients[index].lastName,
                                  gender: _patients[index].sex,
                                  address: _patients[index].address,
                                  groupS: _patients[index].groupS,
                                  id: _patients[index].id,
                                  email: _patients[index].email,
                                  civil: _patients[index].civilization,
                                  phone: _patients[index].phone,
                                  patient: patient,
                                  )));
                        },
            child: Stack(
              children: [
                PatientCard(name: _patients[index].firstName+""+_patients[index].lastName,
                     phone: _patients[index].phone, gender: _patients[index].sex,
                    ),
                      Positioned(
                        right: 40,
                      top: 30,
                        child: IconButton(
                                          icon: Icon(Icons.edit),
                                          onPressed: () => _navigateToProductForm(patient: patient),
                                        ),
                      ),
                    Positioned(
                      right: 15,
                      top: 30,
                      child: IconButton(
                                        icon: Icon(Icons.delete),
                                        onPressed: () => _deleteProduct(patient),
                                      ),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}