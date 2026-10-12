import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import '../../../../../core/utils/common_widgets.dart';

import '../../../../core/utils/theme/project_colors.dart';
import '../../../../domain/entities/insert_data_account.dart';
import '../../../cubits/seller/my_account/add_bank_cubit.dart';
import '../../../widgets/user/custom_text_form_field.dart';
import '../../../widgets/user/project_bar.dart';

class AddBankAccountScreen extends StatefulWidget {
  const AddBankAccountScreen({super.key});

  @override
  State<AddBankAccountScreen> createState() => _AddBankAccountScreenState();
}

class _AddBankAccountScreenState extends State<AddBankAccountScreen> {
  bool shouldLoad = false;
  TextEditingController textEditingControllerBankName = TextEditingController();
  TextEditingController textEditingControllerBranchName =
      TextEditingController();
  TextEditingController textEditingControllerAcc = TextEditingController();
  TextEditingController textEditingControllerAccName = TextEditingController();
  TextEditingController textEditingControllerIBAN = TextEditingController();
  TextEditingController textEditingControllerSwift = TextEditingController();
  GlobalKey<FormState> globalKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    context.read<AddBankCubits>().getBankData(context);
  }

  @override
  void dispose() {
    textEditingControllerBankName.dispose();
    textEditingControllerBranchName.dispose();
    textEditingControllerAcc.dispose();
    textEditingControllerAccName.dispose();
    textEditingControllerIBAN.dispose();
    textEditingControllerSwift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    notifires = Provider.of<ColorNotifires>(context, listen: true);
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: CustomAppBars(
          title: "Add Bank Account",
          backgroundColor: getColorBasedOnActiveModuleId(),
          titleColor: whiteColor),
      body: BlocBuilder<AddBankCubits, AddBankState>(builder: (context, state) {
        if (state is AddBankLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is AddBankSuccess) {
          InsertDataAccount insertDataAccount = state.insertDataAccount;
          if (insertDataAccount.data != null) {
            textEditingControllerAccName.text =
                insertDataAccount.data!.data!.accountName!;
            textEditingControllerAcc.text =
                insertDataAccount.data!.data!.accountNumber!;
            textEditingControllerBankName.text =
                insertDataAccount.data!.data!.bankName!;
            textEditingControllerBranchName.text =
                insertDataAccount.data!.data!.branchName!;
            textEditingControllerIBAN.text =
                insertDataAccount.data!.data!.iban!;
            textEditingControllerSwift.text =
                insertDataAccount.data!.data!.swiftCode!;
          }
        }
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: globalKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFieldForBank(
                    inputAlignment: TextAlign.start,
                    txt: "Account Name".translate(context),
                    inputType: TextInputType.name,
                    validator: (value) {
                      if (value != null && value.isEmpty) {
                        return "Account Name".translate(context);
                      }
                      return null;
                    },
                    textEditingControllerCommon: textEditingControllerAccName,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  TextFieldForBank(
                    inputAlignment: TextAlign.start,
                    txt: "Account Number".translate(context),
                    inputType: TextInputType.name,
                    validator: (value) {
                      if (value != null && value.isEmpty) {
                        return "Account number is Empty".translate(context);
                      }
                      return null;
                    },
                    textEditingControllerCommon: textEditingControllerAcc,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  TextFieldForBank(
                    inputAlignment: TextAlign.start,
                    txt: "Bank Name".translate(context),
                    inputType: TextInputType.name,
                    validator: (value) {
                      if (value != null && value.isEmpty) {
                        return "Bank Name".translate(context);
                      }
                      return null;
                    },
                    textEditingControllerCommon: textEditingControllerBankName,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  TextFieldForBank(
                    inputAlignment: TextAlign.start,
                    txt: "Branch Name".translate(context),
                    inputType: TextInputType.name,
                    validator: (value) {
                      if (value != null && value.isEmpty) {
                        return "Branch Name is Empty".translate(context);
                      }
                      return null;
                    },
                    textEditingControllerCommon:
                        textEditingControllerBranchName,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  TextFieldForBank(
                    inputAlignment: TextAlign.start,
                    txt: "IBAN Name".translate(context),
                    inputType: TextInputType.name,
                    validator: (value) {
                      if (value != null && value.isEmpty) {
                        return "IBAN is Empt".translate(context);
                      }
                      return null;
                    },
                    textEditingControllerCommon: textEditingControllerIBAN,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  TextFieldForBank(
                    inputAlignment: TextAlign.start,
                    txt: "SWIFT/BIC Code".translate(context),
                    inputType: TextInputType.name,
                    validator: (value) {
                      if (value != null && value.isEmpty) {
                        return "SWIFT/BIC Code is Empty".translate(context);
                      }
                      return null;
                    },
                    textEditingControllerCommon: textEditingControllerSwift,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  CustomsButtons(
                      text: "Continue".translate(context),
                      backgroundColor: getColorBasedOnActiveModuleId(),
                      onPressed: () {
                        context
                            .read<AddBankCubits>()
                            .addBankData(context, map: {
                          "account_name": textEditingControllerAccName.text,
                          "bank_name": textEditingControllerBankName.text,
                          "branch_name": textEditingControllerBranchName.text,
                          "account_number": textEditingControllerAcc.text,
                          "iban": textEditingControllerIBAN.text,
                          "swift_code": textEditingControllerSwift.text,
                        });
                      }),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
