import 'package:flutter/material.dart';
import '../api/patientServices.dart';
import '../api/patientModel.dart';

class PatientFormScreen extends StatefulWidget {
  final Patient? patient;

  PatientFormScreen({this.patient});
  @override
  _PatientFormScreenState createState() => _PatientFormScreenState();
}

class _PatientFormScreenState extends State<PatientFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Form field values
  String _firstName = '';
  String _lastName = '';
  String _sex = '';
  String _groups = '';
  String _address = '';
  String _civilization = '';
  String _email = '';
  String _phone = '';
  final Patientservice _patientService = Patientservice();
  void initState() {
    super.initState();
    // Initialize form fields with existing product data if editing
    if (widget.patient != null) {
      _firstName = widget.patient!.firstName;
      _lastName = widget.patient!.lastName;
      _sex = widget.patient!.sex;
      _groups = widget.patient!.groupS;
      _address = widget.patient!.address;
      _civilization = widget.patient!.civilization;
      _email = widget.patient!.email;
      _phone = widget.patient!.phone;
  
    } else {
      _firstName = "";
      _lastName = "";
      _sex = "";
      _groups = "";
      _address = "";
      _civilization = "";
      _email = "";
      _phone = "";
    }
  }
  
  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      try {
        final patientToSubmit = Patient(
          id: widget.patient?.id,
          firstName: _firstName,
          lastName: _lastName,
          sex: _sex,
          groupS: _groups,
          address: _address,
          civilization: _civilization,
          email: _email,
          phone: _phone,
        );

        if (widget.patient == null) {
          // Create new patient
          await _patientService.createProduct(patientToSubmit);
        } else {
          // Update existing product
          await _patientService.updateProduct(patientToSubmit);
        }

        // Return to previous screen and trigger refresh
        Navigator.pop(context, true);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save patien: $e')),
        );
      }
    }
  }

  @override
 Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.patient == null ? 'Add Patient' : 'Edit Patient'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                 _buildTextField('First Name', onSaved: (value) => _firstName = value!),
                  _buildTextField('Last Name', onSaved: (value) => _lastName = value!),
                  _buildTextField('Sex', onSaved: (value) => _sex = value!),
                  _buildTextField('Groups', onSaved: (value) => _groups = value!),
                  _buildTextField('Address', onSaved: (value) => _address = value!),
                  
            
                  _buildTextField('Civilization', onSaved: (value) => _civilization = value!),
                  _buildTextField('Email', onSaved: (value) => _email = value!, keyboardType: TextInputType.emailAddress),
                  _buildTextField('Phone', onSaved: (value) => _phone = value!, keyboardType: TextInputType.phone),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _submitForm,
                  child: Text('Save Patient'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildTextField(String label,
      {required void Function(String?) onSaved, TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        decoration: InputDecoration(labelText: label),
        keyboardType: keyboardType,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter $label';
          }
          return null;
        },
        onSaved: onSaved,
      ),
    );
  }

}

