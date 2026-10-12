import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unibooker_classify/app/routes.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import 'package:unibooker_classify/presentation/cubits/seller/my_account/payment_methods_cubit.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../domain/entities/payout_type_model.dart';
import '../../../widgets/user/custom_text_form_field.dart';
import '../../../widgets/user/form_validation.dart';
import '../../../widgets/user/project_bar.dart';
import '../../../widgets/user/user_miscellaneous_project_elements.dart';

class AddPaymentDetails extends StatefulWidget {
  final dynamic id;
  final dynamic addedit;
  final dynamic type;
  final PaymentDetails? paymentDetails;
  final List<PayoutMethod> existingPayoutMethods;
  const AddPaymentDetails(
      {super.key,
      required this.id,
      this.addedit,
      required this.type,
      required this.existingPayoutMethods,
      this.paymentDetails});

  @override
  State<AddPaymentDetails> createState() => _AddPaymentDetailsState();
}

class _AddPaymentDetailsState extends State<AddPaymentDetails> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    

    if (widget.type.toString().toLowerCase() == "bank account") {
      bankNameText.text = widget.paymentDetails?.bankName ?? "";
      accountNumberText.text = widget.paymentDetails?.accountNumber ?? "";
      accountNameText.text = widget.paymentDetails?.accountName ?? "";
      IBANText.text = widget.paymentDetails?.iban ?? "";
      swiftText.text = widget.paymentDetails?.swiftCode ?? "";
      branchNameText.text = widget.paymentDetails?.branchName ?? "";
    } else {
      emailText.text = widget.paymentDetails?.email ?? "";
      noteText.text = widget.paymentDetails?.note ?? "";
    }
  }

  TextEditingController emailText = TextEditingController();
  TextEditingController noteText = TextEditingController();
  TextEditingController bankNameText = TextEditingController();
  TextEditingController branchNameText = TextEditingController();
  TextEditingController accountNumberText = TextEditingController();
  TextEditingController accountNameText = TextEditingController();
  TextEditingController IBANText = TextEditingController();
  TextEditingController swiftText = TextEditingController();
  GlobalKey<FormState> globalKey = GlobalKey();

  @override
  void dispose() {
    emailText.dispose();
    noteText.dispose();
    bankNameText.dispose();
    branchNameText.dispose();
    accountNumberText.dispose();
    accountNameText.dispose();
    IBANText.dispose();
    swiftText.dispose();
    super.dispose();
  }

  Future<void> submitPaymentDetails() async {
    try {
      final int? parsedId = int.tryParse(widget.id.toString());
      if (parsedId == null) {
        showErrorToastMessage(
            "${"Invalid payment method ID".translate(context)}: ${widget.id}");
        return;
      }

      Map<String, dynamic> payoutMethodDetails = {
        "payout_method_id": parsedId,
        "is_active": 1,
      };

      if (widget.type.toLowerCase() == "bank account") {
        payoutMethodDetails.addAll({
          "account_name": accountNameText.text,
          "bank_name": bankNameText.text,
          "branch_name": branchNameText.text,
          "account_number": accountNumberText.text,
          "iban": IBANText.text,
          "swift_code": swiftText.text,
        });
      } else {
        payoutMethodDetails.addAll({
          "email": emailText.text,
          "note": noteText.text,
        });
      }

      final existingPayoutMethods = widget.existingPayoutMethods;

      List<Map<String, dynamic>> payoutMethodsList =
          existingPayoutMethods.map((method) {
        final int? parsedMethodId = int.tryParse(method.id.toString()) ?? 0;

        if (parsedMethodId == parsedId) {
          return payoutMethodDetails;
        }

        return {
          "payout_method_id": parsedMethodId,
          "is_active": method.details?.isActive ?? 0,
          if (method.payoutMethod?.toLowerCase() == "bank account") ...{
            "account_name": method.details?.accountName,
            "bank_name": method.details?.bankName,
            "branch_name": method.details?.branchName,
            "account_number": method.details?.accountNumber,
            "iban": method.details?.iban,
            "swift_code": method.details?.swiftCode,
          } else ...{
            "email": method.details?.email,
            "note": method.details?.note,
          }
        };
      }).toList();

      if (!existingPayoutMethods
          .any((method) => int.tryParse(method.id.toString()) == parsedId)) {
        payoutMethodsList.add(payoutMethodDetails);
      }

      var map = {
        "payout_methods": payoutMethodsList,
        "active_payout_method_id": parsedId,
      };

      context.read<PaymentMethodCubits>().addPaymentMethod(context, map: map);
    } catch (e) {
      closeLoading();
      showErrorToastMessage("An error occurred: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: CustomAppBars(
        title: '${widget.addedit} ${"Payment Details".translate(context)}',
        backgroundColor: getColorBasedOnActiveModuleId(),
        iconColor: getColorBasedOnActiveModuleId(),
        titleColor: whiteColor,
      ),
      body: BlocListener<PaymentMethodCubits, PaymentMethodState>(
        listener: (context, state) {
          if (state is AddPaymentMethodLoading) {
            Widgets.showLoader(context);
          } else if (state is AddPaymentMethodSuccess) {
            Widgets.hideLoder(context);
            context.read<PaymentMethodCubits>().getPaymentMethod(context);
            goBack();
          } else if (state is PaymentMethodFailure) {
            Widgets.hideLoder(context);
            showErrorToastMessage(state.error);
          }
        },
        child: Padding(
          padding: const EdgeInsets.only(top: 10, left: 20, right: 20),
          child: widget.type.toString().toLowerCase() == "bank account"
              ? Form(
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
                        textEditingControllerCommon: accountNameText,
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
                        textEditingControllerCommon: accountNumberText,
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
                        textEditingControllerCommon: bankNameText,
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
                        textEditingControllerCommon: branchNameText,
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
                            return "IBAN is Empty".translate(context);
                          }
                          return null;
                        },
                        textEditingControllerCommon: IBANText,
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
                        textEditingControllerCommon: swiftText,
                      ),
                      const SizedBox(
                        height: 16,
                      ),
                      CustomsButtons(
                          text: "Submit".translate(context),
                          backgroundColor: getColorBasedOnActiveModuleId(),
                          onPressed: () {
                            submitPaymentDetails();
                          })
                    ],
                  ),
                )
              : Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      const SizedBox(height: 5),
                      const SizedBox(height: 20),
                      widget.type == "upi"
                          ? TextFieldRefs(
                              validator: (value) {
                                return requiredUpi(value!, context);
                              },
                              inputAlignment: TextAlign.start,
                              txt: "UPI".translate(context),
                              textEditingControllerCommon: emailText,
                              inputType: TextInputType.multiline,
                              maxlines: null,
                              icons: Icon(
                                Icons.money,
                                color: getColorBasedOnActiveModuleId(),
                              ))
                          : TextFieldRefs(
                              validator: (value) {
                                return validateEmail(value!, context);
                              },
                              inputAlignment: TextAlign.start,
                              txt: 'Email'.translate(context),
                              textEditingControllerCommon: emailText,
                              inputType: TextInputType.multiline,
                              maxlines: null,
                              icons: Icon(
                                Icons.email,
                                color: getColorBasedOnActiveModuleId(),
                              )),
                      const SizedBox(height: 10),
                      TextFieldRefs(
                        validator: (value) {
                          return requiredValidate(value!, context);
                        },
                        maxlength: 1000,
                        inputAlignment: TextAlign.start,
                        minlines: 10,
                        txt: "Note..".translate(context),
                        textEditingControllerCommon: noteText,
                        inputType: TextInputType.multiline,
                        maxlines: null,
                        onChange: (value) {
                          if (value!.length > 5000) {
                            noteText.text = value.substring(0, 1000);
                            noteText.selection = TextSelection.fromPosition(
                              TextPosition(offset: noteText.text.length),
                            );
                          }
                          setState(() {});
                          return value;
                        },
                      ),
                      const SizedBox(height: 25),
                      CustomsButtons(
                          text: "Submit".translate(context),
                          backgroundColor: getColorBasedOnActiveModuleId(),
                          onPressed: () {
                            submitPaymentDetails();
                            // addbankAccountController.submitpaymentDetails(context,_formKey);
                          })
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
