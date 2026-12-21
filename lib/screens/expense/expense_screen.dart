import 'package:flutter/material.dart';
import '../../utils/responsive.dart';
import '../../data/app_data.dart';



class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});



  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}



class _ExpenseScreenState extends State<ExpenseScreen> {



  TextEditingController profitController = TextEditingController();
  TextEditingController amountController = TextEditingController();
  TextEditingController titleController = TextEditingController();


  String selectedCategory = "Select Category";



  List<String> categories = [
    "Market",
    "Grocery",
    "Fuel",
    "Salary",
    "Finance",
    "Owner",
    "Cylinder",
    "Others",
  ];



  DateTime selectedDate = DateTime.now();



  // ✅ FORMAT DATE KEY
  String getDateKey(DateTime d) {
    return d.toString().split(" ")[0];
  }



  // ✅ DATE PICKER
  Future pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime(2030),
    );



    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }



  // ✅ SAVE PROFIT PER DATE (ACCUMULATE)
  void saveProfit() {
    if (profitController.text.isEmpty) return;



    String key = getDateKey(selectedDate);
    double value = double.parse(profitController.text);



    setState(() {
      AppData.profitByDate[key] =
          (AppData.profitByDate[key] ?? 0) + value;
    });
    AppData.saveProfit();
    profitController.clear();
  }



  // ✅ ADD EXPENSE PER DATE
  void addExpense() {
    if (amountController.text.isEmpty ||
        selectedCategory == "Select Category") {
      return;
    }

    if (selectedCategory == "Others" &&
        titleController.text.trim().isEmpty) {
      return;
    }


    setState(() {
      AppData.expenses.insert(0, {
        "category": selectedCategory,
        "title":
            selectedCategory == "Others"
                ? titleController.text.trim()
                : "",
        "amount":
            double.parse(amountController.text),
        "date": selectedDate,
      });
      AppData.saveExpenses();



      amountController.clear();
      titleController.clear();
      selectedCategory = "Select Category";
      });
  }



  // ✅ FILTER EXPENSE BY DATE
  List<Map> getExpensesOfDate() {
    String key = getDateKey(selectedDate);



    return AppData.expenses.where((e) {
      return e["date"].toString().split(" ")[0] == key;
    }).toList();
  }



  double totalExpense() {
    return getExpensesOfDate().fold<double>(
      0,
      (s, e) => s + (e["amount"] as num).toDouble(),
    );
  }



  double netProfit() {
    String key = getDateKey(selectedDate);
    double profit = AppData.profitByDate[key] ?? 0;



    return profit - totalExpense();
  }

  void deleteExpense(Map item) {
    setState(() {
      AppData.expenses.remove(item);

      AppData.saveExpenses();
    });
  }



  // ✅ EDIT EXPENSE
  void editExpense(int index, Map item) {



    amountController.text = item["amount"].toString();
    titleController.text = item["title"] ?? "";
    selectedCategory = item["category"];



    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Expense"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [



            DropdownButtonFormField(
              value: selectedCategory,
              items: categories
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) {
                setState(() {
                  selectedCategory = v!;
                });
              },
            ),
            if (selectedCategory == "Others")
                TextField(
                  controller: titleController,
                  decoration:
                      const InputDecoration(
                    labelText: "Expense Title",
                  ),
                ),

            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                item["category"] = selectedCategory;
                item["title"] =
                    selectedCategory == "Others"
                        ? titleController.text
                        : "";

                item["amount"] =
                    double.parse(amountController.text);
                AppData.saveExpenses();
              });
              Navigator.pop(context);
            },
            child: const Text("Save"),
          )
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final expenseList = getExpensesOfDate();
    final dateKey = getDateKey(selectedDate);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Expense Management",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF2E5B88),
        centerTitle: true,
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF5F7FA),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ✅ DATE (TOP)
            InkWell(
              onTap: pickDate,
              child: inputBox(dateKey, Icons.calendar_today),
            ),
            const SizedBox(height: 12),
            // ✅ PROFIT
            Container(
              padding: const EdgeInsets.all(14),
              decoration: boxDecoration(),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: profitController,
                      keyboardType: TextInputType.number,
                      decoration: inputDecoration("Total sales"),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E5B88),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: saveProfit,
                    child: const Text("Save"),
                  )
                ],
              ),
            ),



            const SizedBox(height: 12),



            // ✅ EXPENSE FORM
            Container(
              padding: const EdgeInsets.all(14),
              decoration: boxDecoration(),
              child: Column(
                children: [



                  DropdownButtonFormField(
                    value: selectedCategory,
                    items: ["Select Category", ...categories]
                        .map((e)=>DropdownMenuItem(value:e,child:Text(e)))
                        .toList(),
                    onChanged:(v)=>setState(()=>selectedCategory=v!),
                    decoration: inputDecoration("Category"),
                  ),
                  if (selectedCategory == "Others")
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: TextField(
                        controller: titleController,
                        decoration: inputDecoration(
                          "Expense Title",
                        ),
                      ),
                    ),



                  const SizedBox(height: 10),



                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: inputDecoration("Expense"),
                  ),



                  const SizedBox(height: 10),



                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E5B88),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: addExpense,
                    child: const Text("Add Expense"),
                  ),
                ],
              ),
            ),



            const SizedBox(height: 10),



            // ✅ SUMMARY (PER DATE)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: boxDecoration(),
              child: Column(
                children: [
                  buildRow("Profit", AppData.profitByDate[dateKey] ?? 0),
                  buildRow("Expense", totalExpense()),
                  buildRow("Net", netProfit()),
                ],
              ),
            ),



            const SizedBox(height: 10),



            // ✅ LIST
            Expanded(
              child: ListView(
                children: [
                  ColumnsLayout(
                    children: List.generate(expenseList.length, (index) {



                  final item = expenseList[index];



                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue.shade50,
                        child: const Icon(
                          Icons.receipt_long,
                          color: Color(0xFF0F2A44),
                        ),
                      ),



                      title: Text(
                        item["category"] == "Others"
                            ? "Others - ${item["title"]}"
                            : item["category"],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),



                      subtitle: Text(dateKey),



                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "₹ ${item["amount"]}",
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: Colors.blue,
                            ),
                            onPressed: () => editExpense(index, item),
                          ),

                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text("Delete Expense"),
                                  content: const Text(
                                    "Are you sure you want to delete this expense?",
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text("Cancel"),
                                    ),
                                    ElevatedButton(
                                      onPressed: () {
                                        deleteExpense(item);
                                        Navigator.pop(context);
                                      },
                                      child: const Text("Delete"),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }



  BoxDecoration boxDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.15),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
  Widget inputBox(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: boxDecoration(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            text,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          Icon(
            icon,
            color:  Color(0xFF2E5B88),
          ),
        ],
      ),
    );
  }



  InputDecoration inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.grey.shade100,



      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 16,
      ),



      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),



      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),



      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFF0F2A44),
          width: 2,
        ),
      ),
    );
  }
  Widget buildRow(String title, double value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        Text(
          "₹ ${value.toStringAsFixed(0)}",
          style: TextStyle(
            color: title == "Profit"
                ? Colors.green
                : title == "Expense"
                    ? Colors.red
                    : Colors.blue,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    ),
  );
}
}
