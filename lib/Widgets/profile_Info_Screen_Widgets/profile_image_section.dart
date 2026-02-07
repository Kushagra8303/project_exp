import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../shared_prefrence/SharedPrefrenceMethods.dart';

class ProfileImageSection extends StatefulWidget {
  final String title;
  final File? imageFile;

  const ProfileImageSection({
    super.key,
    required this.title,
    this.imageFile,
  });

  @override
  State<ProfileImageSection> createState() => _ProfileImageSectionState();
}

class _ProfileImageSectionState extends State<ProfileImageSection> {
  SharedPreferenceMethods _prefs = SharedPreferenceMethods();
  Uint8List? _image;

  String name = "";

  @override
  void initState() {
    super.initState();
    _loadUserName();
    _loadUserImage();
  }

  Future<void> _loadUserName() async {
    final _userName = await SharedPreferenceMethods().getUserName();
    setState(() {
      name = _userName ?? "";
    });
  }

  Future<void> _loadUserImage() async {
    String? base64Img = await _prefs.getUserImageFilename();

    if (base64Img != null && base64Img.isNotEmpty) {
      try {
        Uint8List bytes = base64Decode(base64Img);

        setState(() {
          _image = bytes;
        });
      } catch (e) {
        print("Image decode error: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 2.0),
      child: Column(
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isDarkMode ? const Color(0xFFD44D5C) : Colors.white,
                width: 3,
              ),
            ),
            child: ClipOval(
              child: widget.imageFile != null
                  ? Image.file(
                widget.imageFile!,
                fit: BoxFit.cover,
                width: 90,
                height: 90,
              )
                  : (_image != null
                  ? Image.memory(
                _image!,
                fit: BoxFit.cover,
                width: 90,
                height: 90,
              )
                  : Container(
                color: Colors.grey[300],
                child: const Icon(
                  Icons.person,
                  size: 60,
                  color: Colors.grey,
                ),
              )),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            name.isEmpty ? "user name" : name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}





























// import 'dart:io';
// import 'dart:convert'; // <-- ADD THIS (for base64)
// import 'dart:typed_data'; // <-- use this instead of _internal/vm lib
// import 'package:flutter/material.dart';
// import '../../shared_prefrence/SharedPrefrenceMethods.dart';
//
// class ProfileImageSection extends StatefulWidget {
//   final String title;
//   final File? imageFile;
//
//   const ProfileImageSection({
//     super.key,
//     required this.title,
//     this.imageFile,
//   });
//
//   @override
//   State<ProfileImageSection> createState() => _ProfileImageSectionState();
// }
//
// class _ProfileImageSectionState extends State<ProfileImageSection> {
//   SharedPreferenceMethods _prefs = SharedPreferenceMethods();
//   Uint8List? _image;
//
//   String name = "";
//
//   @override
//   void initState() {
//     super.initState();
//     _loadUserName();
//     _loadUserImage(); // <-- load image here
//   }
//
//   Future<void> _loadUserName() async {
//     final _userName = await SharedPreferenceMethods().getUserName();
//     setState(() {
//       name = _userName ?? "";
//       print("Loaded user name: $name");
//     });
//   }
//
//   Future<void> _loadUserImage() async {
//     Uint8List? img = await _prefs.saveUserImage(imageBytes);
//     setState(() {
//       _image = img;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 2.0),
//       child: Column(
//         children: [
//           Container(
//             width: 90,
//             height: 90,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               border: Border.all(
//                 color: isDarkMode ? const Color(0xFFD44D5C) : Colors.white,
//                 width: 3,
//               ),
//             ),
//             child: ClipOval(
//               child: widget.imageFile != null
//                   ? Image.file(
//                 widget.imageFile!,
//                 fit: BoxFit.cover,
//                 width: 90,
//                 height: 90,
//               )
//                   : (_image != null
//                   ? Image.memory(
//                 _image!,
//                 fit: BoxFit.cover,
//                 width: 90,
//                 height: 90,
//               )
//                   : Container(
//                 color: Colors.grey[300],
//                 child: const Icon(
//                   Icons.person,
//                   size: 60,
//                   color: Colors.grey,
//                 ),
//               )),
//             ),
//           ),
//           const SizedBox(height: 5),
//           Text(
//             name.isEmpty ? "user name" : name,
//             style: const TextStyle(
//               color: Colors.white,
//               fontSize: 16,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }














// import 'dart:io';
// import 'dart:nativewrappers/_internal/vm/lib/typed_data_patch.dart';
// import 'package:flutter/material.dart';
//
// import '../../shared_prefrence/SharedPrefrenceMethods.dart';
//
// class ProfileImageSection extends StatefulWidget {
//   final String title;
//   final File? imageFile;   // yeh add kiya
//
//   const ProfileImageSection({
//     super.key,
//     required this.title,
//     this.imageFile,
//   });
//
//   @override
//   State<ProfileImageSection> createState() => _ProfileImageSectionState();
// }
//
// class _ProfileImageSectionState extends State<ProfileImageSection> {
// SharedPreferenceMethods _prefs=new SharedPreferenceMethods();
// Uint8List? _image;
//
// void loadUserImage() async {
//   Uint8List? img = await _prefs.getUserImage();
//   setState(() {
//     _image = img;
//   });
// }
//
//
//
//   String name="";
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     _loadUserName();
//
//     loadUserImage();
//   }
//
//   Future <void> _loadUserName() async{
//     final  _userName= await SharedPreferenceMethods().getUserName();
//
//     setState(() {
//       name= _userName!;
//       print("qqqqqqqqqqqqqqqqqqqqq"+name);
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 2.0),
//       child: Column(
//         children: [
//           // Profile image container
//           Container(
//             width: 90,
//             height: 90,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               border: Border.all(
//                 color: isDarkMode ? const Color(0xFFD44D5C) : Colors.white,
//                 width: 3,
//               ),
//             ),
//             child: ClipOval(
//               child: widget.imageFile == null
//                   ? Container(
//                 color: Colors.grey[300],
//                 child: const Icon(
//                   Icons.person,
//                   size: 60,
//                   color: Colors.grey,
//                 ),
//               )
//                   :loadUserImage()
//               // Image.file(
//               //   widget.imageFile!,
//               //   fit: BoxFit.cover,
//               //   width: 90,
//               //   height: 90,
//               // ),
//             ),
//           ),
//           const SizedBox(height: 5),
//           Text(
//             name==""?"user name":name,
//             style: const TextStyle(
//               color: Colors.white,
//               fontSize: 16,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }














// import 'package:flutter/material.dart';
//
// class ProfileImageSection extends StatelessWidget {
//   final String title;
//   const ProfileImageSection({super.key,required this.title});
//
//   @override
//   Widget build(BuildContext context) {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 2.0),
//       child: Column(
//         children: [
//           // Profile image
//           Container(
//             width: 90,
//             height: 90,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               border: Border.all(
//                 color:isDarkMode ? Color(0xFFD44D5C) : Colors.white,
//                 width: 3,
//               ),
//             ),
//             child: ClipOval(
//               child: Container(
//                 color: Colors.grey[300],
//                 child: const Icon(
//                   Icons.person,
//                   size: 60,
//                   color: Colors.grey,
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(height: 5),
//           // Username
//            Text(
//             title,
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 16,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
