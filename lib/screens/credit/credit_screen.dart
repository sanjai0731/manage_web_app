
import 'package:flutter/material.dart';
import '../../utils/responsive.dart';
import 'package:manage_web_app/screens/credit/own_credit_screen.dart';
import '../../data/app_data.dart';
import 'credit_details_screen.dart';

class CreditScreen extends StatefulWidget {
  const CreditScreen({super.key});

  @override
  State<CreditScreen> createState() =>
      _CreditScreenState();
}

class _CreditScreenState
    extends State<CreditScreen> {

  Widget creditCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required List<Map<String, dynamic>> records,
  }) {
    double total = records.fold(
      0,
      (sum, item) =>
          sum +
          ((item["amount"] ??
                  item["total"] ??
                  0)
              as num)
              .toDouble(),
    );

    return InkWell(
      onTap: () {

        // Navigator.push(
        //   context,
        //   MaterialPageRoute(
        //     builder: (_) =>
        //         CreditDetailsScreen(
        //       title: title,
        //       records: records,
        //     ),
        //   ),
        // );
        if (title == "Own Credit") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const OwnCreditScreen(),
            ),
          ).then((_) {
            setState(() {});
          });
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  CreditDetailsScreen(
                title: title,
                records: records,
              ),
            ),
          ).then((_) {
            setState(() {});
          });
        }
      },

      child: Container(
        margin:
            const EdgeInsets.only(bottom: 16),

        padding:
            const EdgeInsets.all(20),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius:
              BorderRadius.circular(16),

          boxShadow: [
            BoxShadow(
              color:
                  Colors.black.withOpacity(.05),
              blurRadius: 10,
            )
          ],
        ),

        child: Row(
          children: [

            CircleAvatar(
              radius: 28,
              backgroundColor:
                  Colors.deepPurple.shade100,

              child: Icon(
                icon,
                color:
                    Colors.deepPurple,
              ),
            ),

            const SizedBox(width: 15),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  Text(
                    title,
                    style:
                        const TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    "₹$total",
                    style:
                        const TextStyle(
                      color:
                          Colors.green,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons
                  .arrow_forward_ios,
            ),
          ],
        ),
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
            const Text("Credit"),
        backgroundColor:
            const Color(0xFF2E5B88),
        foregroundColor:
            Colors.white,
      ),

      body: Padding(
        padding:
            const EdgeInsets.all(16),

        child: ColumnsLayout(
          minColumnWidth: 380,
          maxColumns: 2,
          children: [

            creditCard(
              context: context,
              title: "Own Credit",
              icon:
                  Icons.account_balance,
              records:
                  AppData.ownCredits,
            ),

            creditCard(
              context: context,
              title:
                  "People Credit",
              icon: Icons.people,
              records:
                  AppData.peopleCredits,
            ),
          ],
        ),
      ),
    );
  }
}