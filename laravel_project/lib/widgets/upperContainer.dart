import 'package:flutter/material.dart';
import '../helper/helperFunctions.dart';
import 'dart:math' as math;

// ignore: must_be_immutable
class UpperContainer extends StatelessWidget {
  List<String> myImages = [
    "assets/images/upper_two.png",
    "assets/images/upper_one.png",
    "assets/images/upper_three.png"
  ];
  int giveIndex;
  UpperContainer({Key? key, required this.giveIndex}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      
      children: [
        Container(
          margin: const EdgeInsets.all(20),
        
           height: 250,
           width: 300,
          decoration: BoxDecoration(
            border: Border.all(color: const Color.fromARGB(237, 25, 109, 100), width: 3),
            borderRadius: BorderRadius.circular(30),
            color: Color.fromRGBO(214, 66, 93, 1),
            
          ),
          child: Row(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(25, 8, 0, 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20,),
                    Text(
                      "Dr Foulen\n foulani",
                      style: HelperFunctions().weight500size15(
                        giveSize: 20,
                        giveWeight: FontWeight.w900,
                      ),
                    ),
                    ElevatedButton(
                      
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        minimumSize: Size(150, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () {},
                      child: Text(
                        "Check me",
                        style: TextStyle(color: Colors.black,)
                      ),
                    ),
                  ],
                ),
              ),
              
            ],
          ),
        ),
        Positioned(
          right: -15,
          bottom: 2,
          child: Container(
                      height: 200,
                      width: 200,
                      child: Image.asset("assets/file.png")),
        ),
      ],
    );
  }
}