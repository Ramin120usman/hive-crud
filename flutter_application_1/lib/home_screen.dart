import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  final Box box = Hive.box("students");

  final TextEditingController name = TextEditingController();
  final TextEditingController age = TextEditingController();
  final TextEditingController num = TextEditingController();
  final TextEditingController add =TextEditingController();

  int? editingIndex;

  String loginUsername = "";
  String displayName = "";

  @override
  void initState() {
    super.initState();
    getUsername();
  }

  void getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    String? storedName = prefs.getString("username");

    setState(() {
      loginUsername = storedName ?? "";
    });
  }

  void addData() {
    if (!_validateFields()) return;

    setState(() {
      displayName = name.text.trim();
    });

    box.add({
      "name": name.text.trim(),
      "age": age.text.trim(),
      "num": num.text.trim(),
      "add": add.text.trim(),
    });

    _clearFields();
  }

  void updateData() {
    if (editingIndex == null) return;
    if (!_validateFields()) return;

    setState(() {
      displayName = name.text.trim();
    });

    box.putAt(editingIndex!, {
      "name": name.text.trim(),
      "age": age.text.trim(),
      "num": num.text.trim(),
      "add": add.text.trim(),
      
    });

    editingIndex = null;
    _clearFields();
  }

  void delete(int index) {
    box.deleteAt(index);
    setState(() {});
  }

  void edit(int index) {
    final data = box.getAt(index) as Map;

    name.text = data["name"] ?? "";
    age.text = data["age"] ?? "";
    num.text = data["num"] ?? "";
    add.text=data["add"]??"";
   

    editingIndex = index;
  }

  bool _validateFields() {

    if (name.text.trim().isEmpty ||
        age.text.trim().isEmpty ||
        num.text.trim().isEmpty ||
        add.text.trim().isEmpty) {
        

      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text("All fields are required")),
      );
      return false;
    }

    int? ageValue = int.tryParse(age.text);

    if (ageValue == null || ageValue <= 0 || ageValue > 120) {
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text("Age must be between 1 and 120")),
      );
      return false;
    }

    if (num.text.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content:Text("invalid mobile number")),
      );
      return false;
    }

    return true;
  }

  void _clearFields() {
    name.clear();
    age.clear();
    num.clear();
    add.clear();
  }

  void logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("username");

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) =>  LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.amber.shade50,
      appBar: AppBar(
        backgroundColor: Colors.amber.shade50,
        title: Text(
          loginUsername,
          style:  TextStyle(color: Colors.brown),
        ),
        iconTheme:  IconThemeData(color: Colors.brown),
        actions: [
          IconButton(
            icon:  Icon(Icons.logout, color: Colors.brown),
            onPressed: logout,
          ),
        ],
      ),
      body: Column(
        children: [

           SizedBox(height: 20),

          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.brown.shade200,
            child:  Icon(
              Icons.person,
              size: 50,
              color: Colors.white,
            ),
          ),

           SizedBox(height: 10),

          Text(
            displayName,
            style:  TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.brown,
            ),
          ),

           SizedBox(height: 20),

          Padding(
            padding:  EdgeInsets.symmetric(horizontal: 15),
            child: TextField(
              controller: name,
              decoration:  InputDecoration(labelText: "Name"),
            ),
          ),

          Padding(
            padding:  EdgeInsets.symmetric(horizontal: 15),
            child: TextField(
              controller: age,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration:  InputDecoration(labelText: "Age"),
            ),
          ),

          Padding(
            padding:  EdgeInsets.symmetric(horizontal: 15),
            child: TextField(
              controller: num,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10), 
              ],
              decoration:  InputDecoration(labelText: "Phone Number"),
            ),
          ),
           Padding(
             padding: const EdgeInsets.symmetric(horizontal: 15),
             child: TextField(
              controller: add,
              decoration: InputDecoration(
                labelText: "address",
              ),
             ),
           ),

           SizedBox(height: 15),

          ElevatedButton(
            onPressed: editingIndex == null ? addData : updateData,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.brown,
              foregroundColor: Colors.white,
              elevation: 3,
            ),
            child: Text(
              editingIndex == null ? "Add" : "Update",
            ),
          ),
           SizedBox(height: 10),

          Expanded(
            child: ListView.builder(
              itemCount: box.length,
              itemBuilder: (context, index) {

                final data = box.getAt(index) as Map;

                return ListTile(
                  title: Text(
                    data["name"] ?? "",
                    style:  TextStyle(color: Colors.brown),
                  ),
                  subtitle: Text(
                    "Age: ${data["age"] ?? ""}  MobileNo: ${data["num"] ?? ""}"
                    "Address:${data["add"]??""}",
                    style:  TextStyle(color: Colors.brown),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon:  Icon(Icons.edit, color: Colors.brown),
                        onPressed: () => edit(index),
                      ),
                      IconButton(
                        icon:  Icon(Icons.delete, color: Colors.brown),
                        onPressed: () => delete(index),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      
        ],
      ),
    );
  }
}
