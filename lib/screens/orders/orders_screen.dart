import 'package:flutter/material.dart';
import '../../data/app_data.dart';
import '../../utils/responsive.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() =>
      _OrdersScreenState();
}

class _OrdersScreenState
    extends State<OrdersScreen> {

  void showAddOrderDialog() {
    final nameController =
        TextEditingController();

    final phoneController =
        TextEditingController();

    final addressController =
        TextEditingController();

    final peopleController =
        TextEditingController();

    DateTime deliveryDate =
        DateTime.now();

    List<Map<String, dynamic>>
        orderItems = [];

    showDialog(
      context: context,
      builder: (context) {

        return StatefulBuilder(
          builder: (
            context,
            setDialogState,
          ) {

            double totalAmount =
                orderItems.fold(
              0,
              (sum, item) =>
                  sum +
                  item["total"],
            );

            return AlertDialog(
              title: const Text(
                "New Order",
              ),

              content:
                  SingleChildScrollView(
                child: SizedBox(
                  width: dialogWidth(context, 400),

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
                              "Customer Name",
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
                            addressController,
                        decoration:
                            const InputDecoration(
                          labelText:
                              "Address",
                        ),
                      ),

                      TextField(
                        controller:
                            peopleController,
                        keyboardType:
                            TextInputType.number,
                        decoration:
                            const InputDecoration(
                          labelText:
                              "People Count",
                        ),
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      ListTile(
                        title: Text(
                          deliveryDate
                              .toString()
                              .split(" ")[0],
                        ),
                        subtitle:
                            const Text(
                          "Delivery Date",
                        ),

                        trailing:
                            IconButton(
                          icon: const Icon(
                            Icons.calendar_month,
                          ),
                          onPressed:
                              () async {

                            final picked =
                                await showDatePicker(
                              context:
                                  context,
                              initialDate:
                                  deliveryDate,
                              firstDate:
                                  DateTime(
                                      2024),
                              lastDate:
                                  DateTime(
                                      2035),
                            );

                            if (picked !=
                                null) {

                              setDialogState(
                                  () {
                                deliveryDate =
                                    picked;
                              });
                            }
                          },
                        ),
                      ),

                      const Divider(),

                      SizedBox(
                        width:
                            double.infinity,
                        child:
                            ElevatedButton.icon(
                          onPressed: () {

                            final itemController =
                                TextEditingController();

                            final qtyController =
                                TextEditingController();

                            final priceController =
                                TextEditingController();

                            showDialog(
                              context:
                                  context,

                              builder:
                                  (_) {

                                return AlertDialog(
                                  title:
                                      const Text(
                                    "Add Menu Item",
                                  ),

                                  content:
                                      Column(
                                    mainAxisSize:
                                        MainAxisSize
                                            .min,

                                    children: [

                                      TextField(
                                        controller:
                                            itemController,

                                        decoration:
                                            const InputDecoration(
                                          labelText:
                                              "Item",
                                        ),
                                      ),

                                      TextField(
                                        controller:
                                            qtyController,
                                        keyboardType:
                                            TextInputType.number,

                                        decoration:
                                            const InputDecoration(
                                          labelText:
                                              "Qty",
                                        ),
                                      ),

                                      TextField(
                                        controller:
                                            priceController,

                                        keyboardType:
                                            TextInputType.number,

                                        decoration:
                                            const InputDecoration(
                                          labelText:
                                              "Price",
                                        ),
                                      ),
                                    ],
                                  ),

                                  actions: [

                                    ElevatedButton(
                                      onPressed:
                                          () {

                                        int qty =
                                            int.tryParse(
                                                  qtyController.text,
                                                ) ??
                                                0;

                                        double price =
                                            double.tryParse(
                                                  priceController.text,
                                                ) ??
                                                0;

                                        setDialogState(
                                            () {

                                          orderItems
                                              .add({
                                            "item":
                                                itemController.text,

                                            "qty":
                                                qty,

                                            "price":
                                                price,

                                            "total":
                                                qty *
                                                    price,
                                          });
                                        });

                                        Navigator.pop(
                                            context);
                                      },

                                      child:
                                          const Text(
                                        "Add",
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          },

                          icon: const Icon(
                              Icons.add),

                          label:
                              const Text(
                            "Menu +",
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 15,
                      ),

                      if (orderItems
                          .isNotEmpty)

                        DataTable(
                          columns: const [

                            DataColumn(
                              label: Text(
                                "Item",
                              ),
                            ),

                            DataColumn(
                              label:
                                  Text(
                                "Qty",
                              ),
                            ),

                            DataColumn(
                              label:
                                  Text(
                                "Price",
                              ),
                            ),
                          ],

                          rows: orderItems
                              .map(
                                (item) =>
                                    DataRow(
                                  cells: [

                                    DataCell(
                                      Text(
                                        item[
                                            "item"],
                                      ),
                                    ),

                                    DataCell(
                                      Text(
                                        item["qty"]
                                            .toString(),
                                      ),
                                    ),

                                    DataCell(
                                      Text(
                                        "₹${item["total"]}",
                                      ),
                                    ),
                                  ],
                                ),
                              )
                              .toList(),
                        ),

                      const SizedBox(
                        height: 10,
                      ),

                      Text(
                        "Total Amount : ₹$totalAmount",

                        style:
                            const TextStyle(
                          fontSize: 18,
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              actions: [

                TextButton(
                  onPressed: () =>
                      Navigator.pop(
                          context),
                  child:
                      const Text(
                    "Cancel",
                  ),
                ),

                ElevatedButton(
                  onPressed: () {

                    AppData.orders
                        .add({

                      "name":
                          nameController
                              .text,

                      "phone":
                          phoneController
                              .text,

                      "address":
                          addressController
                              .text,

                      "people":
                          peopleController
                              .text,

                      "date":
                          deliveryDate,

                      "items":
                          orderItems,

                      "total":
                          totalAmount,
                    });
                    AppData.saveOrders();

                    setState(() {});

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
      backgroundColor:
          const Color(0xFFF5F7FA),

      appBar: AppBar(
        title:
            const Text("Orders"),
        backgroundColor:
            const Color(0xFF2E5B88),
        foregroundColor:
            Colors.white,
      ),

      body: Padding(
        padding:
            const EdgeInsets.all(16),

        child: Column(
          children: [

            SizedBox(
              width:
                  double.infinity,

              child:
                  ElevatedButton.icon(
                onPressed:
                    showAddOrderDialog,

                icon:
                    const Icon(
                  Icons.add,
                ),

                label:
                    const Text(
                  "Add Order",
                ),
              ),
            ),

            const SizedBox(
                height: 15),

            Expanded(
              child: ListView(
                children: [
                  ColumnsLayout(
                    minColumnWidth: 480,
                    children: List.generate(AppData.orders.length, (index) {

                  final order =
                      AppData.orders[
                          index];

                  return Card(
                    margin: const EdgeInsets.only(
                      bottom: 15,
                    ),

                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(16),
                    ),

                    child: Padding(
                      padding: const EdgeInsets.all(20),

                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [

                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment
                                    .spaceBetween,

                            children: [

                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,

                                  children: [

                                    Text(
                                      order["name"],
                                      style:
                                          const TextStyle(
                                        fontSize: 20,
                                        fontWeight:
                                            FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(
                                      height: 4,
                                    ),

                                    Text(
                                      order["phone"],
                                      style:
                                          TextStyle(
                                        color: Colors
                                            .grey[700],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              Row(
                                children: [

                                  IconButton(
                                    onPressed: () {

                                      final nameController =
                                          TextEditingController(
                                        text: order["name"],
                                      );
                                      final phoneController =
                                          TextEditingController(
                                        text: order["phone"],
                                      );

                                      final addressController =
                                          TextEditingController(
                                        text: order["address"],
                                      );

                                      final peopleController =
                                          TextEditingController(
                                        text:
                                            order["people"].toString(),
                                      );

                                      showDialog(
                                        context: context,
                                        builder: (_) {

                                          return AlertDialog(
                                            title: const Text(
                                              "Edit Order",
                                            ),

                                            content: Column(
                                              mainAxisSize:
                                                  MainAxisSize.min,
                                              children: [

                                                TextField(
                                                  controller:
                                                      nameController,
                                                  decoration:
                                                      const InputDecoration(
                                                    labelText: "Name",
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
                                                      addressController,
                                                  decoration:
                                                      const InputDecoration(
                                                    labelText:
                                                        "Address",
                                                  ),
                                                ),

                                                TextField(
                                                  controller:
                                                      peopleController,
                                                  decoration:
                                                      const InputDecoration(
                                                    labelText:
                                                        "People Count",
                                                  ),
                                                ),
                                              ],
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

                                                  setState(() {

                                                    order["name"] =
                                                        nameController
                                                            .text;

                                                    order["phone"] =
                                                        phoneController
                                                            .text;

                                                    order["address"] =
                                                        addressController
                                                            .text;

                                                    order["people"] =
                                                        peopleController
                                                            .text;
                                                    AppData.saveOrders();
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

                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.blue,
                                    ),
                                  ),

                                  IconButton(
                                    onPressed: () {

                                      setState(() {

                                        AppData.orders
                                            .removeAt(
                                                index);
                                        AppData.saveOrders();

                                      });

                                    },
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 8,
                          ),

                          Text(
                            "₹${order["total"]}",
                            style:
                                const TextStyle(
                              fontSize: 38,
                              fontWeight:
                                  FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),

                          Text(
                            "Total Amount",
                            style:
                                TextStyle(
                              color:
                                  Colors.grey[600],
                            ),
                          ),

                          const SizedBox(
                            height: 16,
                          ),

                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [

                              Text(
                                "📅 ${order["date"].toString().split(" ")[0]}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),

                              Text(
                                "👥 ${order["people"]} People",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 10,
                          ),

                          Text(
                            "Address",
                            style:
                                TextStyle(
                              color:
                                  Colors.grey[600],
                            ),
                          ),

                          Text(
                            order["address"],
                            maxLines: 2,
                            overflow:
                                TextOverflow.ellipsis,
                          ),

                          const SizedBox(
                            height: 16,
                          ),

                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment
                                    .spaceBetween,

                            children: [

                              Text(
                                "${(order["items"] as List).length} Menu Items",
                                style:
                                    const TextStyle(
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),

                              TextButton.icon(
                                onPressed: () {

                                  showDialog(
                                  context: context,
                                  builder: (_) {
                                    return AlertDialog(
                                      title: const Text(
                                        "Menu Items",
                                      ),

                                      content: SizedBox(
                                        width: dialogWidth(context, 350),

                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,

                                          children: [

                                            Flexible(
                                              child: ListView(
                                                shrinkWrap: true,

                                                children:
                                                    (order["items"] as List)
                                                        .map<Widget>(
                                                  (item) {

                                                    return ListTile(
                                                      title: Text(
                                                        item["item"],
                                                      ),

                                                      subtitle: Text(
                                                        "Qty : ${item["qty"]}",
                                                      ),

                                                      trailing: Text(
                                                        "₹${item["total"]}",
                                                      ),
                                                    );
                                                  },
                                                ).toList(),
                                              ),
                                            ),

                                            const Divider(),

                                            Text(
                                              "Total : ₹${order["total"]}",
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.green,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                );
                                },
                                icon: const Icon(
                                  Icons.restaurant_menu,
                                ),
                                label: const Text(
                                  "View Menu",
                                ),
                              ),
                            ],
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
}