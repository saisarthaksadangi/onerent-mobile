import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart' as flutter_html;

import '../../../../core/utils/theme/project_colors.dart';
import '../../../../domain/entities/rental_agreement_model.dart';


class RentalAgreeMent extends StatefulWidget {
  final RentalAgreementData rentalAgreementData;


  const RentalAgreeMent({super.key, required this.rentalAgreementData});

  @override
  State<RentalAgreeMent> createState() => _RentalAgreeMentState();
}

class _RentalAgreeMentState extends State<RentalAgreeMent> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.rentalAgreementData.rentalAgreementSubject), // You can display the subject as the title
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: flutter_html.Html(
              data: widget.rentalAgreementData.rentalAgreementBody, // Use the body of the agreement
              style: {
                "body": flutter_html.Style(
                  color: notifires.getwhiteblackColor,
                  fontSize: flutter_html.FontSize(16.0),
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}


void showRentalAgreementModal(BuildContext context, RentalAgreementData rentalAgreementData) {
  showModalBottomSheet(
    useRootNavigator: true,
    backgroundColor: notifires.getbgcolor,
    isScrollControlled: true,
    useSafeArea: true,
    context: context,
    builder: (BuildContext context) {
      return RentalAgreeMent(rentalAgreementData: rentalAgreementData);
    },
  );
}
