import 'package:flutter/material.dart';
import 'package:laravel_project/pages/appointmentPage.dart';
import 'package:laravel_project/widgets/patientList.dart';
import '../widgets/customBottomAppbar.dart';
import '../widgets/customFloatingActionButton.dart';
import '../widgets/upperContainer.dart';
import '../widgets/drawer.dart';
import '../helper/helperFunctions.dart';

import 'package:flutter_image_slideshow/flutter_image_slideshow.dart';
// import '../widgets/grid_view_shoes.dart';

class Home extends StatefulWidget {
  const Home({Key? key}) : super(key: key);

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Color myOrange = Color.fromRGBO(242, 102, 62, 1);
  Color myBrown = Color.fromARGB(255, 240, 239, 239);
  int _currentIndex = 0;

  // get FloatingActionButton => myCustomFloatingActionButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 90,228,167),
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.black),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(top: 10.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.all(10),
                child: Text("Welcome \nto E-Cabinet App", style: HelperFunctions().weight500size15(
                              giveWeight: FontWeight.w900,
                              giveSize: 30,
                              giveColor: Colors.black)),
              ),
              Center(
                child: ImageSlideshow(
                    indicatorColor: const Color.fromARGB(169, 52, 47, 47),
                        
                    // indicatorBackgroundColor: Colors.white,
                    height: 200,
                    width: 350,
                    autoPlayInterval: 4000,
                    indicatorBackgroundColor: Colors.transparent,
                    // indicatorRadius: 4,
                        
                    isLoop: true,
                    children: [
                      Container(
                          // flex: 1,
                          
                          child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: 3,
                        itemBuilder: (context, int index) {
                          // index++;
                          return UpperContainer(giveIndex: _currentIndex);
                        },
                        separatorBuilder: (context, index) {
                          return const Divider(
                            thickness: 20,
                          );
                        },
                      )),
                    ]),
              ),
             
               Container(
                width: MediaQuery.of(context).size.width,
               
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(50),
                      topRight: Radius.circular(50)),
                  color: Colors.white,
                ),
                padding: EdgeInsets.all(20),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Wrap(
                    spacing: 25.0,
                    runSpacing: 10.0,
                    runAlignment: WrapAlignment.end,
                    children: [
                      Card(
                        elevation: 5,
                        child: InkWell(
                           onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => BookingPage()));
                        },
                          child: Container(
                            height: 200,
                              width: 140,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: Colors.white,
                                ),
                                child: Column(
                                  children: [
                                    Image.asset("assets/pic2.png"),
                                    Text("Appointment ")
                                  ],
                                ),
                          ),
                        ),
                      ),
                      Card(
                        elevation: 5,
                        child: InkWell(
                           onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => PatientListScreen()));
                        },
                          child: Container(
                            height: 200,
                              width: 140,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: Colors.white,
                                ),
                                child: Column(
                                  children: [
                                    Image.asset("assets/4437.jpg"),
                                    Text("Patients ")
                                  ],
                                ),
                          ),
                        ),
                      ),
                      Card(
                        elevation: 5,
                        child: InkWell(
                            onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => PatientListScreen()));
                        },
                          child: Container(
                            height: 200,
                              width: 140,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: Colors.white,
                                ),
                                child: Column(
                                  children: [
                                    Image.asset("assets/pic2.png"),
                                    Text("Appointment ")
                                  ],
                                ),
                          ),
                        ),
                      )
                      
                                
                      
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: myCustomFloatingActionButton,
      floatingActionButtonLocation: FloatingActionButtonLocation.startDocked,
      bottomNavigationBar: myCustomBottomAppBar,
      drawer: MyDrawer(),
    );
  }
}

