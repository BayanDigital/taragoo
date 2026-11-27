
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ride_sharing_user_app/features/wallet/widget/transaction_card_widget.dart';
import 'package:ride_sharing_user_app/features/wallet/widget/wallet_money_amount_widget.dart';
import 'package:ride_sharing_user_app/util/dimensions.dart';
import 'package:ride_sharing_user_app/features/notification/widgets/notification_shimmer.dart';
import 'package:ride_sharing_user_app/features/wallet/controllers/wallet_controller.dart';
import 'package:ride_sharing_user_app/common_widgets/no_data_widget.dart';
import 'package:ride_sharing_user_app/common_widgets/paginated_list_widget.dart';

class WalletMoneyScreen extends StatefulWidget {
  const WalletMoneyScreen({super.key});

  @override
  State<WalletMoneyScreen> createState() => _WalletMoneyScreenState();
}

class _WalletMoneyScreenState extends State<WalletMoneyScreen> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<WalletController>(
      builder: (walletController) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),

            const WalletMoneyAmountWidget(walletMoney: true),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeDefault,
                vertical: 12,
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 5,
                    backgroundColor: Color(0xFF4530B8),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'المعاملات الأخيرة',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF4530B8),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 15),
                padding: const EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: walletController.transactionModel?.data != null
                    ? walletController.transactionModel!.data!.isNotEmpty
                    ? SingleChildScrollView(
                  controller: walletController.scrollController,
                  child: PaginatedListWidget(
                    scrollController:
                    walletController.scrollController,
                    totalSize:
                    walletController.transactionModel!.totalSize,
                    offset: walletController.transactionModel
                        ?.offset !=
                        null
                        ? int.parse(walletController
                        .transactionModel!.offset
                        .toString())
                        : null,
                    onPaginate: (int? offset) async {
                      await walletController
                          .getTransactionList(offset!);
                    },
                    itemView: ListView.builder(
                      itemCount: walletController
                          .transactionModel!.data!.length,
                      padding:
                      const EdgeInsets.symmetric(vertical: 10),
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        return TransactionCard(
                          transaction: walletController
                              .transactionModel!.data![index],
                        );
                      },
                    ),
                  ),
                )
                    : const Center(
                  child: NoDataWidget(
                    title: 'no_transaction_found',
                  ),
                )
                    : const NotificationShimmer(),
              ),
            ),

            const SizedBox(height: 15),

            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 15),
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'عرض جميع المعاملات',
                    style: TextStyle(
                      color: const Color(0xFF4530B8),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 15),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    color: Color(0xFF4530B8),
                    size: 25,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),
          ],
        );
      },
    );
  }
}
