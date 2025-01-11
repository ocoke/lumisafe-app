import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lumisafe_app/pages/signin.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:lumisafe_app/components/HomeCard.dart';
import 'package:lumisafe_app/types.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lumisafe_app/components/DeviceList.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

// class DeviceList extends StatefulWidget {
//   const DeviceList({super.key});

//   @override
//   State<DeviceList> createState() => _DeviceListState();
// }

// class _DeviceListState extends State<DeviceList> {
//   final FirebaseFirestore db = FirebaseFirestore.instance;
//   final SharedPreferencesAsync asyncPrefs = SharedPreferencesAsync();

//   bool isLoading = true;
//   List<Map<String, dynamic>> deviceList = [];
//   Map<String, List<Map<String, dynamic>>> devicesByLocation = {};

//   @override
//   void initState() {
//     super.initState();
//     fetchDevices();
//   }

//   Future<void> fetchDevices() async {
//     // Fetch data outside the build method
//     final FirebaseAuth auth = FirebaseAuth.instance;
//     final user = auth.currentUser;

//     if (user == null) {
//       setState(() {
//         isLoading = false;
//       });
//       return;
//     }

//     final uid = user.uid;
//     final userRef = db.collection('users').doc(uid);
//     // cache the device list of the user
//     final String? deviceListLocal =
//         await asyncPrefs.getString('deviceListCache-$uid');
//     List<String> deviceIds = [];
//     if (deviceListLocal == null) {
//       // no cache found, fetch the data from the database
//       final userRef = db.collection('users').doc(uid);
//       final userDoc = await userRef.get();

//       if (!userDoc.exists) {
//         setState(() {
//           isLoading = false;
//         });
//         return;
//       }

//       final userData = userDoc.data();

//       if (userData == null || userData['devices'] == null) {
//         setState(() {
//           isLoading = false;
//         });
//         return;
//       }

//       List<String> deviceIds = List<String>.from(userData['devices']);

//       // cache the device list
//       await asyncPrefs.setString('deviceListCache-$uid', jsonEncode(deviceIds));
//     } else {
//       // cache found, use the cached data first
//       deviceIds = List<String>.from(jsonDecode(deviceListLocal));

//       // update the cache
//       final userRef = db.collection('users').doc(uid);
//       final userDoc = await userRef.get();

//       if (!userDoc.exists) {
//         setState(() {
//           isLoading = false;
//         });
//         return;
//       }

//       final userData = userDoc.data();

//       if (userData == null || userData['devices'] == null) {
//         setState(() {
//           isLoading = false;
//         });
//         return;
//       }
//       await asyncPrefs.setString(
//           'deviceListCache-$uid', jsonEncode(userData['devices']));
//     }

//     List<Map<String, dynamic>> devices = [];

//     for (var deviceId in deviceIds) {
//       final String? deviceRefLocal =
//           await asyncPrefs.getString('deviceRefCache-$deviceId');

//       if (deviceRefLocal == null) {
//         final deviceRef = db.collection('devices').doc(deviceId);
//         final deviceDoc = await deviceRef.get();

//         if (deviceDoc.exists) {
//           final deviceData = deviceDoc.data();
//           if (deviceData != null) {
//             devices.add(deviceData);

//             // Convert Timestamp fields to ISO strings before storing
//             final encodableData = Map<String, dynamic>.from(deviceData)
//               ..updateAll((key, value) => value is Timestamp
//                   ? value.toDate().toIso8601String()
//                   : value);

//             await asyncPrefs.setString(
//                 'deviceRefCache-$deviceId', jsonEncode(encodableData));
//           }
//         }
//       } else {
//         var decodedData = jsonDecode(deviceRefLocal);

//         // Convert ISO string dates back to DateTime
//         decodedData = Map<String, dynamic>.from(decodedData)
//           ..updateAll((key, value) {
//             if (value is String && DateTime.tryParse(value) != null) {
//               return DateTime.parse(value);
//             }
//             return value;
//           });

//         devices.add(decodedData);
//       }

//       Map<String, List<Map<String, dynamic>>> groupedDevices = {};

//       for (var device in devices) {
//         String location = device['location'] ?? 'Default';
//         if (!groupedDevices.containsKey(location)) {
//           groupedDevices[location] = [];
//         }
//         groupedDevices[location]!.add(device);
//       }

//       setState(() {
//         devicesByLocation = groupedDevices;
//         isLoading = false;
//       });
//     }

//     // Update the state after data fetching is complete
//     setState(() {
//       deviceList = devices;
//       isLoading = false;
//     });

//     print(deviceList); // Logs the fetched devices
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (isLoading) {
//       // Show a loading indicator while fetching data
//       return const Center(
//           child: Padding(
//               padding: EdgeInsets.only(top: 8),
//               child: LinearProgressIndicator()));
//     }

//     if (deviceList.isEmpty) {
//       // Show a message if no devices are found
//       return const Center(
//         child: Padding(
//           padding: EdgeInsets.only(top: 24),
//           child: Text('No devices found'),
//         ),
//       );
//     }

//     List<Widget> locationSections = [];

//     devicesByLocation.forEach((location, devices) {
//       locationSections.add(
//         Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Padding(
//               padding: const EdgeInsets.only(top: 18, bottom: 12),
//               child: Text(
//                 location,
//                 style: const TextStyle(
//                   fontSize: 24,
//                   letterSpacing: -1.2,
//                   height: 1.1,
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//             ),
//             GridView.builder(
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 2,
//                 childAspectRatio: 1.25 / 1,
//                 crossAxisSpacing: 8, // Add some spacing between grid items
//                 mainAxisSpacing: 8,
//               ),
//               scrollDirection: Axis.vertical,
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               itemCount: devices.length,
//               itemBuilder: (context, index) {
//                 final device = devices[index];
//                 return HomeCard(
//                   icon: Icons.device_hub,
//                   title: device['name'] ?? 'Unnamed Device',
//                   subTitle: device['activated'] == true ? 'Active' : 'Inactive',
//                   onPressed: () {},
//                 );
//               },
//             ),
//           ],
//         ),
//       );
//     });

//     // Return all sections in a single column
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: locationSections,
//     );
//   }
// }

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    // get the user's display name
    // if user is not signed in, display the introduction
    // if user is signed in, display the dashboard

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            body: SafeArea(
              child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Title(
                        color: Colors.black,
                        child: const Padding(
                          padding: EdgeInsets.only(top: 32),
                          child: Text(
                            'Lumisafe',
                            style: TextStyle(
                                fontSize: 45,
                                letterSpacing: -2,
                                height: 1.2,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                      // a card
                      Padding(
                        padding: const EdgeInsets.only(top: 24.0),
                        child: Card(
                          elevation: 0,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const ListTile(
                                title: Text('Welcome to Lumisafe!',
                                    style: TextStyle(
                                      letterSpacing: -0.5,
                                    )),
                                subtitle: Padding(
                                    padding: EdgeInsets.only(top: 4),
                                    child: Text(
                                        'Sign in to view your devices and activities.',
                                        style: TextStyle(
                                          letterSpacing: -0.3,
                                        ))),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: <Widget>[
                                  const SizedBox(width: 8),
                                  TextButton(
                                    onPressed: () {
                                      showModalBottomSheet<void>(
                                        // isScrollControlled: true,
                                        useSafeArea: true,
                                        context: context,
                                        isScrollControlled: true,
                                        builder: (BuildContext context) {
                                          return Wrap(
                                            children: [
                                              Container(
                                                height: 600,
                                                width: double.infinity,
                                                decoration: BoxDecoration(
                                                  color: Theme.of(context)
                                                      .canvasColor,
                                                  borderRadius:
                                                      const BorderRadius.only(
                                                    topLeft:
                                                        Radius.circular(16),
                                                    topRight:
                                                        Radius.circular(16),
                                                  ),
                                                ),

                                                // full height
                                                // height:
                                                child: const Padding(
                                                  padding: EdgeInsets.only(
                                                      top: 12,
                                                      left: 4,
                                                      right: 4,
                                                      bottom: 16),
                                                  child: LumiSigninScreen(),
                                                ),
                                              )
                                            ],
                                          );
                                        },
                                      );
                                    },
                                    child: const Text('Sign in',
                                        style: TextStyle(
                                          letterSpacing: 0,
                                        )),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )),
            ),
          );
        } else {
          return Scaffold(
            body: SafeArea(
              child: Padding(
                  padding:
                      const EdgeInsets.only(top: 24.0, left: 16, right: 16),
                  child: ListView(
                    // crossAxisAlignment: CrossAxisAlignment.start,
                    // mainAxisAlignment: MainAxisAlignment.start,
                    scrollDirection: Axis.vertical,
                    shrinkWrap: true,
                    children: <Widget>[
                      Title(
                        color: Colors.black,
                        child: const Padding(
                          padding: EdgeInsets.only(top: 32),
                          child: Text(
                            'Lumisafe',
                            style: TextStyle(
                                fontSize: 45,
                                letterSpacing: -2,
                                height: 1.2,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                      const DeviceList(viewType: DeviceListViewType.grid),
                      const SizedBox(height: 32),
                      // Column(
                      //   crossAxisAlignment: CrossAxisAlignment.start,
                      //   mainAxisAlignment: MainAxisAlignment.start,
                      //   children: [
                      //     Title(
                      //       color: Colors.black,
                      //       child: Padding(
                      //         padding: const EdgeInsets.only(top: 18),
                      //         child: Text(
                      //           'Bedroom',
                      //           style: const TextStyle(
                      //               fontSize: 24,
                      //               letterSpacing: -1.2,
                      //               height: 1.1,
                      //               fontWeight: FontWeight.w700),
                      //         ),
                      //       ),
                      //     ),
                      //     GridView.count(
                      //       crossAxisCount: 2,
                      //       scrollDirection: Axis.vertical,
                      //       shrinkWrap: true,
                      //       physics: const NeverScrollableScrollPhysics(),
                      //       childAspectRatio: 1.3 / 1,
                      //       children: [
                      //         HomeCard(
                      //             icon: Icons.device_hub,
                      //             title: "Your device",
                      //             subTitle: "Default",
                      //             onPressed: () {}),
                      //         HomeCard(
                      //             icon: Icons.device_hub,
                      //             title: "Your device",
                      //             subTitle: "Default",
                      //             onPressed: () {}),
                      //       ],
                      //     ),
                      //   ],
                      // ),
                      // Column(
                      //   crossAxisAlignment: CrossAxisAlignment.start,
                      //   mainAxisAlignment: MainAxisAlignment.start,
                      //   children: [
                      //     Title(
                      //       color: Colors.black,
                      //       child: Padding(
                      //         padding: const EdgeInsets.only(top: 12),
                      //         child: Text(
                      //           'Bedroom',
                      //           style: const TextStyle(
                      //               fontSize: 24,
                      //               letterSpacing: -1.2,
                      //               height: 1.1,
                      //               fontWeight: FontWeight.w700),
                      //         ),
                      //       ),
                      //     ),
                      //     SingleChildScrollView(
                      //       scrollDirection: Axis.horizontal,
                      //       child: Row(
                      //         children: [
                      //           HomeCard(
                      //               icon: Icons.device_hub,
                      //               title: "Your device",
                      //               subTitle: "Default",
                      //               onPressed: () {}),
                      //           HomeCard(
                      //               icon: Icons.device_hub,
                      //               title: "Your device",
                      //               subTitle: "Default",
                      //               onPressed: () {}),
                      //         ],
                      //       ),
                      //     )
                      //   ],
                      // )
                    ],
                  )),
            ),
          );
        }
      },
    );
  }
}
