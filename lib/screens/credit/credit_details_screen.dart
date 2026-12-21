import 'package:flutter/material.dart';
import '../../data/app_data.dart';

class CreditDetailsScreen extends StatefulWidget {
  final String title;
  final List<Map<String, dynamic>> records;

  const CreditDetailsScreen({
    super.key,
    required this.title,
    required this.records,
  });

  @override
  State<CreditDetailsScreen>
      createState() =>
          _CreditDetailsScreenState();
}

class _CreditDetailsScreenState
    extends State<CreditDetailsScreen> {

  double totalAmount() {

    return widget.records.fold(
      0,
      (sum, item) =>
          sum +
          ((item["amount"] ?? 0)
                  as num)
              .toDouble(),
    );
  }

  void showCreditDialog(
      {Map<String, dynamic>? record}) {

    final nameController =
        TextEditingController(
      text: record?["name"] ?? "",
    );

    final phoneController =
        TextEditingController(
      text: record?["phone"] ?? "",
    );

    final amountController =
        TextEditingController(
      text:
          record?["amount"]?.toString() ??
              "",
    );

    final dateController =
        TextEditingController(
      text: record?["date"] ??
          DateTime.now()
              .toString()
              .split(" ")[0],
    );

    showDialog(
      context: context,
      builder: (_) =>
          AlertDialog(
        title: Text(
          record == null
              ? "Add Credit"
              : "Edit Credit",
        ),

        content:
            SingleChildScrollView(
          child: Column(
            mainAxisSize:
                MainAxisSize.min,

            children: [

              TextField(
                controller:
                    nameController,
                decoration:
                    const InputDecoration(
                  labelText:
                      "Person Name",
                ),
              ),

              TextField(
                controller:
                    phoneController,
                decoration:
                    const InputDecoration(
                  labelText:
                      "Mobile",
                ),
              ),

              TextField(
                controller:
                    amountController,
                keyboardType:
                    TextInputType.number,
                decoration:
                    const InputDecoration(
                  labelText:
                      "Amount",
                ),
              ),

              TextField(
                controller:
                    dateController,
                decoration:
                    const InputDecoration(
                  labelText:
                      "Date",
                ),
              ),
            ],
          ),
        ),

        actions: [

          TextButton(
            onPressed: () =>
                Navigator.pop(
                    context),
            child:
                const Text("Cancel"),
          ),

          ElevatedButton(
            onPressed: () {

              setState(() {

                if (record == null) {

                  widget.records.add({
                    "name":
                        nameController
                            .text,

                    "phone":
                        phoneController
                            .text,

                    "amount":
                        double.tryParse(
                              amountController
                                  .text,
                            ) ??
                            0,

                    "date":
                        dateController
                            .text, 
                  });
                } else {

                  record["name"] =
                      nameController
                          .text;

                  record["phone"] =
                      phoneController
                          .text;

                  record["amount"] =
                      double.tryParse(
                            amountController
                                .text,
                          ) ??
                          0;

                  record["date"] =
                      dateController
                          .text;
                }
                AppData.saveCredits();
              });

              Navigator.pop(
                  context);
            },
            child:
                const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor:
          const Color(0xFFF5F7FA),

      appBar: AppBar(
        title:
            Text(widget.title),
        backgroundColor:
            const Color(0xFF2E5B88),
        foregroundColor:
            Colors.white,
      ),

      body: ListView(
        padding:
            const EdgeInsets.all(16),

        children: [

          Card(
            child: ListTile(
              title:
                  const Text(
                "Total Amount",
              ),

              subtitle:
                  Text(
                "₹${totalAmount()}",
              ),
            ),
          ),

          const SizedBox(height: 15),

          ElevatedButton.icon(
            style:
                ElevatedButton.styleFrom(
              backgroundColor:
                  const Color(0xFF2E5B88),

              foregroundColor:
                  Colors.white,
            ),

            onPressed: () {
              showCreditDialog();
            },

            icon:
                const Icon(Icons.add),

            label:
                const Text(
              "Add Credit",
            ),
          ),

          const SizedBox(height: 20),

          ...widget.records
              .asMap()
              .entries
              .map((entry) {

            int index =
                entry.key;

            var record =
                entry.value;

            return Card(
              child: ListTile(

                title: Text(
                  record["name"],
                ),

                subtitle: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                  children: [

                    Text(
                      record["phone"],
                    ),

                    Text(
                      record["date"],
                    ),

                    Text(
                      "₹${record["amount"]}",
                    ),
                  ],
                ),

                trailing: Row(
                  mainAxisSize:
                      MainAxisSize.min,

                  children: [

                    IconButton(
                      icon:
                          const Icon(
                        Icons.edit,
                        color:
                            Colors.blue,
                      ),

                      onPressed: () {
                        showCreditDialog(
                          record:
                              record,
                        );
                      },
                    ),

                    IconButton(
                      icon:
                          const Icon(
                        Icons.delete,
                        color:
                            Colors.red,
                      ),

                      onPressed: () {

                        setState(() {

                          widget.records
                              .removeAt(
                            index,
                          );
                          AppData.saveCredits();
                        });
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}