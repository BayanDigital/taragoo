
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/helper/date_converter.dart';
import 'package:ride_sharing_user_app/helper/price_converter.dart';
import 'package:ride_sharing_user_app/features/wallet/domain/models/transaction_model.dart';

class TransactionCard extends StatelessWidget {
  final Transaction transaction;

  const TransactionCard({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    final double debit = (transaction.debit ?? 0).toDouble();
    final double credit = (transaction.credit ?? 0).toDouble();

    final bool isDebit = debit > 0;
    final double amount = isDebit ? debit : credit;

    final String attribute = transaction.attribute ?? '';

    IconData transactionIcon;

    if (attribute.toLowerCase().contains('trip') ||
        attribute.contains('رحلة')) {
      transactionIcon = Icons.directions_car_outlined;
    } else if (attribute.toLowerCase().contains('share') ||
        attribute.contains('مشاركة')) {
      transactionIcon = Icons.people_outline;
    } else if (attribute.toLowerCase().contains('add') ||
        attribute.toLowerCase().contains('deposit') ||
        attribute.contains('شحن')) {
      transactionIcon = Icons.account_balance_wallet_outlined;
    } else {
      transactionIcon = Icons.receipt_long_outlined;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 14,
      ),
      child: Column(
        children: [
          Row(
            textDirection: TextDirection.ltr,
            children: [
              // Amount and date
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${isDebit ? '-' : '+'}${PriceConverter.convertPrice(amount)}',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      color: isDebit
                          ? const Color(0xFFFF3030)
                          : const Color(0xFF16D900),
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    DateConverter.isoStringToDateTimeString(
                      transaction.createdAt ?? '',
                    ),
                    style: const TextStyle(
                      color: Color(0xFF888888),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // Transaction details
              Expanded(
                child: Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            attribute.tr,
                            textAlign: TextAlign.right,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF4430B8),
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            attribute.contains('شحن')
                                ? 'محفظة إلكترونية'
                                : attribute.contains('رحلة')
                                ? 'إلى مركز الثقافة الدولي'
                                : attribute.contains('مشاركة')
                                ? 'إلى مركز الثقافة الدولي'
                                : '',
                            textAlign: TextAlign.right,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF888888),
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    Container(
                      height: 44,
                      width: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDE9FF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        transactionIcon,
                        color: const Color(0xFF4933C4),
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          const Divider(
            height: 1,
            thickness: 0.7,
            color: Color(0xFFD8D8D8),
          ),
        ],
      ),
    );
  }
}
