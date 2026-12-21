
import 'package:flutter/material.dart';
import '../../utils/responsive.dart';
import 'package:hive/hive.dart';
import 'package:manage_web_app/screens/employee/employee_salary_screen.dart';
import '../../data/app_data.dart';


class EmployeeScreen extends StatefulWidget {
  const EmployeeScreen({super.key});

  @override
  State<EmployeeScreen> createState() => _EmployeeScreenState();
}

class _EmployeeScreenState extends State<EmployeeScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController salaryController = TextEditingController();

  String status = "Present";

  BoxDecoration card() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        )
      ],
    );
  }

  int totalEmployees() {
    return AppData.employees.length;
  }

  int presentEmployees() {
    return AppData.employees
        .where((e) => e["status"] == "Present")
        .length;
  }

  int absentEmployees() {
    return AppData.employees
        .where((e) => e["status"] == "Absent")
        .length;
  }

  void addEmployee() {
    if (nameController.text.isEmpty ||
        phoneController.text.isEmpty ||
        salaryController.text.isEmpty) {
      return;
    }

    setState(() {
      final employee = {
        "id": DateTime.now().millisecondsSinceEpoch.toString(),
        "name": nameController.text,
        "phone": phoneController.text,
        "dailySalary": double.parse(salaryController.text),
        "status": status,
        "salaryRecords": <Map<String, dynamic>>[],
      };

      AppData.employees.add(employee);

      AppData.saveEmployees();
      debugPrint(Hive.box('employees').values.toList().toString());
    });

    nameController.clear();
    phoneController.clear();
    salaryController.clear();

    Navigator.pop(context);
  }

  void showAddEmployeeDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (_) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Add Employee",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Employee Name",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Phone Number",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: salaryController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Daily Salary",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: status,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: "Status",
                ),
                items: const [
                  DropdownMenuItem(
                    value: "Present",
                    child: Text("Present"),
                  ),
                  DropdownMenuItem(
                    value: "Absent",
                    child: Text("Absent"),
                  ),
                ],
                onChanged: (v) {
                  status = v!;
                },
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E5B88),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: addEmployee,
                  child: const Text(
                    "Save Employee",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget summaryCard(
    IconData icon,
    Color iconColor,
    String title,
    String value,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: card(),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        backgroundColor: const Color(0xFF2E5B88),
        foregroundColor: Colors.white,
        title: const Text("Employee"),
        leading: const Icon(Icons.menu),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: showAddEmployeeDialog,
          ),
        ],
      ),

      floatingActionButtonLocation:
          FloatingActionButtonLocation.centerFloat,

      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E5B88),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: showAddEmployeeDialog,
            icon: const Icon(Icons.add),
            label: const Text("Add Employee"),
          ),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          Row(
            children: [

              summaryCard(
                Icons.people,
                Colors.deepPurple,
                "Total Employees",
                totalEmployees().toString(),
              ),

              const SizedBox(width: 10),

              summaryCard(
                Icons.check_circle,
                Colors.green,
                "Present Today",
                presentEmployees().toString(),
              ),

              const SizedBox(width: 10),

              summaryCard(
                Icons.cancel,
                Colors.red,
                "Absent Today",
                absentEmployees().toString(),
              ),
            ],
          ),

          const SizedBox(height: 20),

          const Text(
            "Employee List",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          ColumnsLayout(children: AppData.employees.map((emp) {

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: card(),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.deepPurple.shade100,
                    child: Text(
                      emp["name"][0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Text(
                          "Name : ${emp["name"]}",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          "Phone : ${emp["phone"]}",
                          style: const TextStyle(fontSize: 14),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          "Salary : ₹${emp["dailySalary"]}/Day",
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Row(
                          children: [

                            const Text(
                              "Status : ",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: emp["status"] == "Present"
                                    ? Colors.green.shade100
                                    : Colors.red.shade100,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                emp["status"],
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: emp["status"] == "Present"
                                      ? Colors.green.shade700
                                      : Colors.red.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  Column(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.note_alt_outlined,
                          color: Color(0xFF5B3FD8),
                          size: 28,
                        ),
                        onPressed: () {
                          Navigator.push(   
                            context,    
                            MaterialPageRoute(      
                              builder: (_) => EmployeeSalaryScreen(     
                                employee: emp,
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 8),

                      const Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ],
              ),
            );

          }).toList()),

          const SizedBox(height: 90),
        ],
      ),
    );
  }
}