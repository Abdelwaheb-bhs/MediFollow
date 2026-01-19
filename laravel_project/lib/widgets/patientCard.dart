import 'package:flutter/material.dart';
import '../helper/helperFunctions.dart';
class PatientCard extends StatelessWidget {
  final String name;
  final String phone;
  final String gender;
 

  const PatientCard({
    Key? key,
    required this.name,
    required this.phone,
    required this.gender,
    
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 4,
      margin: EdgeInsets.all(8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Padding(
          padding: const EdgeInsets.only(left: 10, right: 15),
          child: Row(
            children: [
              Container(
                width: 100,
                child: CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.teal,
                      child: Text(
                       "${name[0]}", // First letter of patient's name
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
                          Text("${name}"?? "Description not available",
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                              )),
                              Text(
                              "$gender",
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
                              Text("$phone",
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
    );
  }
}
