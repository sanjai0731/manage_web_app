import 'package:flutter/material.dart';
import '../../data/app_data.dart';

class OwnCreditScreen extends StatefulWidget {
  const OwnCreditScreen({super.key});

  @override
  State<OwnCreditScreen> createState() =>
      _OwnCreditScreenState();
}

class _OwnCreditScreenState
    extends State<OwnCreditScreen> {
  List<Map<String, dynamic>> credits =
    AppData.ownCredits;

  void showAddCreditDialog() {
    final nameController =
        TextEditingController();

    final phoneController =
        TextEditingController();

    final totalAmountController =
        TextEditingController();

    final perDayController =
        TextEditingController();

    DateTime startDate = DateTime.now();

    DateTime endDate =
        DateTime.now()
            .add(const Duration(days: 99));

    showDialog(
      context: context,
      builder: (context) {

        return StatefulBuilder(
          builder: (
            context,
            setDialogState,
          ) {

            return AlertDialog(
              title:
                  const Text(
                "Add Own Credit",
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
                            "Name",
                      ),
                    ),

                    TextField(
                      controller:
                          phoneController,
                      decoration:
                          const InputDecoration(
                        labelText:
                            "Phone Number",
                      ),
                    ),

                    TextField(
                      controller:
                          totalAmountController,
                      keyboardType:
                          TextInputType.number,
                      decoration:
                          const InputDecoration(
                        labelText:
                            "Total Amount",
                      ),
                    ),

                    TextField(
                      controller:
                          perDayController,
                      keyboardType:
                          TextInputType.number,
                      decoration:
                          const InputDecoration(
                        labelText:
                            "Per Day Amount",
                      ),
                    ),

                    const SizedBox(
                        height: 10),

                    ListTile(
                      title: Text(
                        "Start Date\n${startDate.toString().split(" ")[0]}",
                      ),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.calendar_month,
                        ),
                        onPressed: () async {

                          DateTime? picked =
                              await showDatePicker(
                            context: context,
                            initialDate: startDate,
                            firstDate: DateTime(2024),
                            lastDate: DateTime(2035),
                          );

                          if (picked != null) {
                            setDialogState(() {
                              startDate = picked;

                              // Auto 100 Days
                              endDate = startDate.add(
                                const Duration(days: 99),
                              );
                            });
                          }
                        },
                      ),
                    ),

                    ListTile(
                      title: Text(
                        "End Date\n${endDate.toString().split(" ")[0]}",
                      ),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.calendar_month,
                        ),
                        onPressed: () async {

                          DateTime? picked =
                              await showDatePicker(
                            context: context,
                            initialDate: endDate,
                            firstDate: startDate,
                            lastDate: DateTime(2035),
                          );

                          if (picked != null) {
                            setDialogState(() {
                              endDate = picked;
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Duration: ${endDate.difference(startDate).inDays + 1} Days",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [

                TextButton(
                  onPressed: () {
                    Navigator.pop(
                        context);
                  },
                  child:
                      const Text(
                    "Cancel",
                  ),
                ),

                ElevatedButton(
                  onPressed: () {

                    List<
                        Map<String,
                            dynamic>> payments = [];

                    DateTime current =
                        startDate;

                    while (
                        !current.isAfter(
                            endDate)) {

                      payments.add({
                        "date":
                            current,
                        "paid":
                            false,
                      });

                      current =
                          current.add(
                        const Duration(
                          days: 1,
                        ),
                      );
                    }

                    setState(() {

                      credits.add({

                        "name":
                            nameController
                                .text,

                        "phone":
                            phoneController
                                .text,

                        "total":
                            double.tryParse(
                                  totalAmountController
                                      .text,
                                ) ??
                                0,

                        "perDay":
                            double.tryParse(
                                  perDayController
                                      .text,
                                ) ??
                                0,

                        "start":
                            startDate,

                        "end":
                            endDate,

                        "payments":
                            payments,
                      });
                      AppData.saveCredits();
                    });

                    Navigator.pop(
                        context);
                  },
                  child:
                      const Text(
                    "Save",
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Own Credit",
        ),
        backgroundColor:
            const Color(0xFF2E5B88),

        foregroundColor:
            Colors.white,
      ),


      body: Column(
        children: [

          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed:
                    showAddCreditDialog,

                icon: const Icon(
                  Icons.add,
                ),

                label: const Text(
                  "Add Own Credit",
                ),

                style:
                    ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color(0xFF2E5B88),


                  foregroundColor:
                      Colors.white,
                ),
              ),
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 16,
              ),

              itemCount: credits.length,

              itemBuilder:
                  (context, index) {

          final credit =
              credits[index];

          final paidDays =
              (credit["payments"]
                      as List)
                  .where(
                    (e) =>
                        e["paid"] ==
                        true,
                  )
                  .length;

          final totalDays =
              (credit["payments"]
                      as List)
                  .length;
          final perDay =
    (credit["perDay"] as num)
        .toDouble();

          final totalAmount =
              (credit["total"] as num)
                  .toDouble();

          final collectedAmount =
              paidDays * perDay;

          final balanceAmount =
              totalAmount - collectedAmount;

          return Container(
            margin: const EdgeInsets.only(
              bottom: 15,
            ),

            width: double.infinity,

            decoration: BoxDecoration(
              color: Colors.white,

              borderRadius:
                  BorderRadius.circular(16),

              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(
                    .05,
                  ),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Padding(
              padding:
                  const EdgeInsets
                      .all(16),

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                children: [

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [

                      Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [

                          Text(
                            credit["name"],
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          Text(
                            credit["phone"],
                          ),
                        ],
                      ),

                      Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.end,
                        children: [

                          Text(
                            "₹${credit["total"]}",
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight:
                                  FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),

                          const Text(
                            "Total Finance",
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [

                      Column(
                        children: [

                          const Text(
                            "Paid",
                            style: TextStyle(
                              color: Colors.grey,
                            ),
                          ),

                          Text(
                            "$paidDays/$totalDays",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),

                      Column(
                        children: [

                          const Text(
                            "Balance",
                            style: TextStyle(
                              color: Colors.grey,
                            ),
                          ),

                          Text(
                            "₹${balanceAmount.toStringAsFixed(0)}",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight:
                                  FontWeight.bold,
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [

                      Column(
                        children: [

                          const Text(
                            "Per Day",
                            style: TextStyle(
                              color: Colors.grey,
                            ),
                          ),

                          Text(
                            "₹${credit["perDay"]}",
                            style: const TextStyle(
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      Column(
                        children: [

                          const Text(
                            "Duration",
                            style: TextStyle(
                              color: Colors.grey,
                            ),
                          ),

                          Text(
                            "$totalDays Days",
                            style: const TextStyle(
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Text(
                    "${credit["start"].toString().split(" ")[0]} → ${credit["end"].toString().split(" ")[0]}",
                    style: TextStyle(
                      color: Colors.grey.shade700,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [

                      Column(
                        children: [

                          const Text(
                            "Collected",
                            style: TextStyle(
                              color: Colors.grey,
                            ),
                          ),

                          Text(
                            "₹${collectedAmount.toStringAsFixed(0)}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),

                      Column(
                        children: [

                          const Text(
                            "Remaining Days",
                            style: TextStyle(
                              color: Colors.grey,
                            ),
                          ),

                          Text(
                            "${totalDays - paidDays}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  const SizedBox(
                    height: 10,
                  ),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  PaymentScheduleScreen(
                                credit: credit,
                              ),
                            ),
                          ).then((_) {
                            setState(() {});
                          });
                        },

                        child: const Text(
                          "View Schedule",
                        ),
                      ),

                      const SizedBox(height: 8),

                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),

                        onPressed: () {

                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text(
                                "Delete Credit",
                              ),

                              content: const Text(
                                "Are you sure you want to delete this credit?",
                              ),

                              actions: [

                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context),

                                  child: const Text(
                                    "Cancel",
                                  ),
                                ),

                                ElevatedButton(
                                  onPressed: () {

                                    setState(() {

                                      credits.removeAt(index);

                                      AppData.saveCredits();

                                    });

                                    Navigator.pop(context);

                                  },

                                  child: const Text(
                                    "Delete",
                                  ),
                                ),

                              ],
                            ),
                          );
                        },

                        child: const Text(
                          "Delete",
                        ),
                      ),
                    ],
                  ),
                ],
              ),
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

class PaymentScheduleScreen
    extends StatefulWidget {

  final Map<String, dynamic>
      credit;

  const PaymentScheduleScreen({
    super.key,
    required this.credit,
  });

  @override
  State<
          PaymentScheduleScreen>
      createState() =>
          _PaymentScheduleScreenState();
}

class _PaymentScheduleScreenState
    extends State<
        PaymentScheduleScreen> {

  @override
  Widget build(BuildContext context) {

    final payments =
        widget.credit["payments"]
            as List;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Payment Schedule",
        ),
        backgroundColor:
            const Color(
                0xFF5B3FD8),
        foregroundColor:
            Colors.white,
      ),

      body: ListView.builder(
        itemCount:
            payments.length,

        itemBuilder:
            (context, index) {

          final payment =
              payments[index];

          return CheckboxListTile(
            title: Text(
              payment["date"]
                  .toString()
                  .split(" ")[0],
            ),

            subtitle: Text(
              "Paid",
            ),

            value:
                payment["paid"],

            onChanged: (v) {

              setState(() {

                payment["paid"] =
                    v;
                AppData.saveCredits();
              });
            },
          );
        },
      ),
    );
  }
}

