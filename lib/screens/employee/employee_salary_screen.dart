
import 'package:flutter/material.dart';
import '../../data/app_data.dart';
import '../../utils/responsive.dart';

class EmployeeSalaryScreen extends StatefulWidget {
  final Map<String, dynamic> employee;

  const EmployeeSalaryScreen({
    super.key,
    required this.employee,
  });

  @override
  State<EmployeeSalaryScreen> createState() =>
      _EmployeeSalaryScreenState();
}

class _EmployeeSalaryScreenState
    extends State<EmployeeSalaryScreen> {

  double totalSalary() {
    final records =
        widget.employee["salaryRecords"] as List<dynamic>;

    return records.fold<double>(
      0,
      (sum, item) =>
          sum + ((item["salary"] ?? 0) as num).toDouble(),
    );
  }

  double totalAdvance() {
    final records =
        widget.employee["salaryRecords"] as List<dynamic>;

    return records.fold<double>(
      0,
      (sum, item) =>
          sum + ((item["advance"] ?? 0) as num).toDouble(),
    );
  }

  int presentDays() {
    final records =
        widget.employee["salaryRecords"] as List<dynamic>;

    final Set<String> dates = {};

    for (var record in records) {
      if (record["present"] == true) {
        dates.add(
          record["date"].toString().split(" ")[0],
        );
      }
    }

    return dates.length;
  }

  double balance() {
    return totalSalary() - totalAdvance();
  }

  BoxDecoration card() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(.05),
          blurRadius: 10,
        )
      ],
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
        padding: const EdgeInsets.all(14),
        decoration: card(),
        child: Column(
          children: [
            Icon(icon, color: iconColor),
            const SizedBox(height: 6),
            Text(title),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showAddSalaryDialog() {

    final advanceController =
        TextEditingController();

    final salaryController =
        TextEditingController();

    final notesController =
        TextEditingController();

    bool present = true;

    DateTime selectedDate =
        DateTime.now();

    showDialog(
      context: context,
      builder: (context) {

        return StatefulBuilder(
          builder: (context, setDialogState) {

            return AlertDialog(
              title: const Text(
                "Add Salary Record",
              ),

              content: SizedBox(
                width: dialogWidth(context, 450),

                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize:
                        MainAxisSize.min,

                    children: [

                      TextField(
                        readOnly: true,
                        decoration:
                            InputDecoration(
                          labelText:
                              "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}",
                        ),
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      TextField(
                        controller:
                            advanceController,
                        keyboardType:
                            TextInputType.number,
                        decoration:
                            const InputDecoration(
                          labelText:
                              "Advance",
                        ),
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      TextField(
                        controller:
                            salaryController,
                        keyboardType:
                            TextInputType.number,
                        decoration:
                            const InputDecoration(
                          labelText:
                              "Salary",
                        ),
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      DropdownButtonFormField<
                          bool>(
                        value: present,
                        items: const [

                          DropdownMenuItem(
                            value: true,
                            child: Text(
                                "Present"),
                          ),

                          DropdownMenuItem(
                            value: false,
                            child: Text(
                                "Absent"),
                          ),
                        ],
                        onChanged: (v) {

                          setDialogState(() {
                            present = v!;
                          });
                        },
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      TextField(
                        controller:
                            notesController,
                        decoration:
                            const InputDecoration(
                          labelText:
                              "Notes",
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              actions: [

                TextButton(
                  onPressed: () {
                    Navigator.pop(
                        context);
                  },
                  child:
                      const Text("Cancel"),
                ),

                ElevatedButton(
                  onPressed: () {

                    (widget.employee[
                            "salaryRecords"]
                        as List)
                        .add({

                      "date":
                          selectedDate,

                      "advance":
                          double.tryParse(
                                  advanceController
                                      .text) ??
                              0,

                      "salary":
                          double.tryParse(
                                  salaryController
                                      .text) ??
                              0,

                      "present":
                          present,

                      "notes":
                          notesController
                              .text,
                    });
                    AppData.saveEmployees();
                    setState(() {});

                    Navigator.pop(
                        context);
                  },
                  child:
                      const Text("Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }
  void editSalaryRecord(
    int index,
    Map<String, dynamic> record,
  ) {
    final advanceController =
        TextEditingController(
      text: record["advance"].toString(),
    );

    final salaryController =
        TextEditingController(
      text: record["salary"].toString(),
    );

    final notesController =
        TextEditingController(
      text: record["notes"] ?? "",

    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            "Edit Salary Record",
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              TextField(
                controller: advanceController,
                decoration:
                    const InputDecoration(
                  labelText: "Advance",
                ),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: salaryController,
                decoration:
                    const InputDecoration(
                  labelText: "Salary",
                ),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: notesController,
                decoration:
                    const InputDecoration(
                  labelText: "Notes",
                ),
              ),
            ],
          ),

          actions: [

            ElevatedButton(
              onPressed: () {

                setState(() {

                  record["advance"] =
                      double.tryParse(
                            advanceController.text,
                          ) ??
                          0;

                  record["salary"] =
                      double.tryParse(
                            salaryController.text,
                          ) ??
                          0;

                  record["notes"] =
                      notesController.text;
                  AppData.saveEmployees();

                });

                Navigator.pop(context);
              },
              child: const Text(
                "Update",
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    final records =
        widget.employee["salaryRecords"]
            as List<dynamic>;

    return Scaffold(
      backgroundColor:
          const Color(0xFFF5F7FA),

      appBar: AppBar(
        title:
            const Text("Employee Details"),
        backgroundColor:
            const Color(0xFF5B3FD8),
        foregroundColor: Colors.white,
      ),

      body: ListView(
        padding:
            const EdgeInsets.all(16),

        children: [

          Text(
            widget.employee["name"],
            style: const TextStyle(
              fontSize: 20,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [

              summaryCard(
                Icons
                    .account_balance_wallet,
                Colors.orange,
                "Advance",
                "₹${totalAdvance()}",
              ),

              const SizedBox(width: 10),

              summaryCard(
                Icons.currency_rupee,
                Colors.green,
                "Salary",
                "₹${totalSalary()}",
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [

              summaryCard(
                Icons.check_circle,
                Colors.blue,
                "Present Days",
                presentDays()
                    .toString(),
              ),

              const SizedBox(width: 10),

              summaryCard(
                Icons.analytics,
                Colors.green,
                "Balance",
                "₹${balance()}",
              ),
            ],
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 55,
            child:
                ElevatedButton.icon(

              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(
                        0xFF5B3FD8),
                foregroundColor:
                    Colors.white,
              ),

              onPressed:
                  showAddSalaryDialog,

              icon: const Icon(
                  Icons.add),

              label: const Text(
                  "Add Salary Record"),
            ),
          ),

          const SizedBox(height: 25),
           
          Container(
            width: double.infinity,
            decoration: card(),
            child: Column(
              children: [

                Container(
                  color: Colors.deepPurple.shade50,
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 10,
                  ),
                  child: const Row(
                    children: [

                      Expanded(
                        child: Text(
                          "Date",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      Expanded(
                        child: Text(
                          "Advance",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      Expanded(
                        child: Text(
                          "Salary",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      Expanded(
                        child: Text(
                          "Present",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      Expanded(
                        child: Text(
                          "Notes",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      Expanded(
                        child: Text(
                          "Action",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                ...records.asMap().entries.map(
                  (entry) {

                    int index = entry.key;
                    var e = entry.value;

                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 12,
                      ),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Colors.black12,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [

                          Expanded(
                            child: Text(
                              e["date"]
                                  .toString()
                                  .split(" ")[0],
                              textAlign: TextAlign.center,
                            ),
                          ),

                          Expanded(
                            child: Text(
                              "₹${e["advance"]}",
                              textAlign: TextAlign.center,
                            ),
                          ),

                          Expanded(
                            child: Text(
                              "₹${e["salary"]}",
                              textAlign: TextAlign.center,
                            ),
                          ),

                          Expanded(
                            child: Icon(
                              e["present"]
                                  ? Icons.check_circle
                                  : Icons.cancel,
                              color: e["present"]
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),

                          Expanded(
                            child: Text(
                              e["notes"] ?? "",
                              textAlign: TextAlign.center,
                            ),
                          ),

                          Expanded(
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [

                                IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.blue,
                                  ),
                                  onPressed: () {
                                    editSalaryRecord(
                                      index,
                                      e,
                                    );
                                  },
                                ),

                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () {

                                    setState(() {
                                      records.removeAt(
                                        index,
                                      );
                                      AppData.saveEmployees();
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
