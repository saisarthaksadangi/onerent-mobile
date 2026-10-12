import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unibooker_classify/core/utils/common_widgets.dart';

import 'package:flutter_html/flutter_html.dart' as flutter_html;
import 'package:unibooker_classify/presentation/cubits/common_use/staticPage/static_pages_cubit.dart';
import 'package:unibooker_classify/presentation/widgets/user/project_bar.dart';

import '../../../../core/utils/theme/project_colors.dart';

class StaticPageScreen extends StatefulWidget {
  final String data;
  final bool? hideAppbar;
  StaticPageScreen({super.key, required this.data, this.hideAppbar});
  @override
  State<StaticPageScreen> createState() => _StaticPageScreenState();
}

class _StaticPageScreenState extends State<StaticPageScreen> {
  String string = "";
  @override
  void initState() {
    super.initState();

    // context.read<StaticPagesCubit>().getStaticPages(data: widget.data.translate(context));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Ensure the Cubit function is called once
    context.read<StaticPagesCubit>().getStaticPages(
          data: widget.data /*.translate(context)*/,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: notifires.getbgcolor,
      appBar: widget.hideAppbar == true
          ? null
          : CustomAppBars(
              title: widget.data,
              backgroundColor: getColorBasedOnActiveModuleId(),
              titleColor: whiteColor),
      body: BlocBuilder<StaticPagesCubit, StaticPagesState>(
          builder: (context, state) {
        if (state is StaticPageLoadingState) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        } else if (state is StaticPageSuccessState) {
          string = state.staticModel.data!.staticPage!.content ??
              'Content not available';
        }
        return ListView(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: flutter_html.Html(
                data: string, // Render HTML content
                style: {
                  "body": flutter_html.Style(
                    color: notifires.getwhiteblackColor,
                    fontSize: flutter_html.FontSize(16.0),
                  ),
                },
              ),
            ),
          ],
        );
      }),
    );
  }
}
