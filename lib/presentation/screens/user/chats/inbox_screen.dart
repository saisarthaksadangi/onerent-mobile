import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:unibooker_classify/core/utils/translate.dart';
import '../../../../core/extensions/workspace.dart';
import '../../../../core/utils/common_widgets.dart';
import '../../../../core/utils/theme/project_colors.dart';
import '../../../../domain/entities/get_message_model.dart';
import '../../../cubits/user/home/bottom_bar_cubit.dart';
import '../../../widgets/user/check_internet_connection.dart';
import 'conversation_screen.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});
  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  List<Conversations> list = [];
  RefreshController refreshController = RefreshController();
  num offset = 0;
  final DatabaseReference dbRef =
      FirebaseDatabase.instance.ref("chatList").child('$userId');
  static String getFormattedTime({
    required BuildContext context,
    required String? time,
  }) {
    if (time == null || time.isEmpty) {
      return 'Invalid time';
    }
    try {
      final microseconds = int.parse(time);
      final date = DateTime.fromMillisecondsSinceEpoch(microseconds);
      final formattedTime =
          TimeOfDay.fromDateTime(date).format(context).toLowerCase();
      final now = DateTime.now();
      final isToday = date.year == now.year &&
          date.month == now.month &&
          date.day == now.day;
      final DateFormat dateFormatter = DateFormat("d MMM");
      final formattedDate = dateFormatter.format(date);
      if (isToday) {
        return formattedTime;
      } else {
        return formattedDate;
      }
    } catch (e) {
      return 'Invalid time'.translate(context);
    }
  }

  @override
  void initState() {
    super.initState();
    dbRef.once().then((event) {
      if (!event.snapshot.exists) {
        database.child(userId.toString()).set({
          "userId": userId.toString(),
          "playerId": oneSignalPlayerId ?? "null",
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      // ignore: deprecated_member_use
      onPopInvoked: (v) async {
        if (context.read<IsHostModeCubit>().state != true) {
          context.read<BottomBarCubit>().changeTabIndex(0);
        } else {
          context.read<BottomBarCubit>().changeTabIndex(0);
        }
      },
      child: CustomConnectionNotifier(
        child: showerrorWhenloginwithOtherDevice == "token not match"
            ? Center(child: showTokenExpirePlease(context))
            : Scaffold(
                backgroundColor: notifires.getbgcolor,
                appBar: AppBar(
                  centerTitle: true,
                  backgroundColor: notifires.getbgcolor,
                  elevation: 0,
                  automaticallyImplyLeading: false,
                  title: Text(
                    "Inbox".translate(context),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: notifires.getwhiteblackColor,
                    ),
                  ),
                ),
                body: token.isEmpty
                    ? Center(child: notLoginWidget(context))
                    : loginModel!.data!.firebaseAuth == "0"
                        ? Center(child: notLoginWidget(context))
                        : StreamBuilder(
                            stream: dbRef.onValue,
                            builder: (context,
                                AsyncSnapshot<DatabaseEvent> snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return _buildShimmerLoader();
                              }
                              if (!snapshot.hasData ||
                                  snapshot.data!.snapshot.children.isEmpty) {
                                return _buildEmptyState();
                              }
                              List<DataSnapshot> items =
                                  snapshot.data!.snapshot.children.toList();
                              items.sort((a, b) => b
                                  .child('timestamp')
                                  .value
                                  .toString()
                                  .compareTo(
                                      a.child('timestamp').value.toString()));
                              return ListView.separated(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                itemCount: items.length,
                                separatorBuilder: (context, index) =>
                                    SizedBox(height: 8),
                                itemBuilder: (BuildContext context, int index) {
                                  DataSnapshot snapshot = items[index];
                                  var value = snapshot.value;
                                  if (value is! Map<dynamic, dynamic>) {
                                    return Container();
                                  }
                                  Map userData = value;
                                  userData['key'] = snapshot.key;

                                  String itemName =
                                      userData['itemName']?.toString() ??
                                          'Unknown';
                                  String lastMessage =
                                      userData['message']?.toString() ?? '';
                                  String fromName =
                                      userData['from']?.toString() ?? 'Unknown';
                                  String imageUrl =
                                      userData['image']?.toString() ?? '';
                                  String bookingStatus =
                                      userData['bookingStatus']?.toString() ??
                                          '';
                                  String timestampStr =
                                      userData['timestamp']?.toString() ?? '';
                                  String reciverId;
                                  if (userData["receiverId"].toString() ==
                                      userId.toString()) {
                                    reciverId = userData["senderId"].toString();
                                  } else {
                                    reciverId =
                                        userData["receiverId"].toString();
                                  }

                                  bool isUnread = userData['senderId'] !=
                                          userId.toString() &&
                                      !(userData['seen'] ?? false);

                                  return _buildChatItem(
                                    context: context,
                                    itemName: itemName,
                                    lastMessage: lastMessage,
                                    fromName: fromName,
                                    imageUrl: imageUrl,
                                    bookingStatus: bookingStatus,
                                    timestampStr: timestampStr,
                                    reciverId: reciverId,
                                    isUnread: isUnread,
                                    snapshot: snapshot,
                                    userData: userData,
                                  );
                                },
                              );
                            },
                          )),
      ),
    );
  }

  Widget _buildChatItem({
    required BuildContext context,
    required String itemName,
    required String lastMessage,
    required String fromName,
    required String imageUrl,
    required String bookingStatus,
    required String timestampStr,
    required String reciverId,
    required bool isUnread,
    required DataSnapshot snapshot,
    required Map userData,
  }) {
    return InkWell(
      onTap: () {
        if (isUnread) {
          dbRef.child(snapshot.key!).update({'seen': true});
        }
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ConversationScreen(
              bookingId: userData["bookingId"]?.toString() ?? '',
              bookingStatus: userData["bookingStatus"]?.toString() ?? '',
              from: fromName,
              title: itemName,
              image: imageUrl.isNotEmpty ? imageUrl : null,
              conversationId: userData["roomId"]?.toString() ?? '',
              senderId: userId.toString(),
              reciverId: reciverId,
              playerId: userData["playeridUser2"]?.toString() ?? '',
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
        decoration: BoxDecoration(
          color: notifires.getboxcolor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar
            CircleAvatar(
              radius: 24,
              backgroundColor:
                  notifires.getGrey3whiteColor.withValues(alpha: 0.1),
              backgroundImage:
                  imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
              child: imageUrl.isEmpty
                  ? Icon(Icons.person,
                      size: 22, color: notifires.getGrey3whiteColor)
                  : null,
            ),
            const SizedBox(width: 12),

            // Info Section
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name + Badge + Time
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          itemName,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: notifires.getwhiteblackColor,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        getFormattedTime(context: context, time: timestampStr),
                        style: TextStyle(
                          fontSize: 11,
                          color: notifires.getGrey3whiteColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Last Message
                  Text(
                    lastMessage.isNotEmpty ? lastMessage : "No message yet...",
                    style: TextStyle(
                      fontSize: 13,
                      color: isUnread
                          ? notifires.getwhiteblackColor
                          : notifires.getGrey3whiteColor,
                      fontWeight:
                          isUnread ? FontWeight.w600 : FontWeight.normal,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  const SizedBox(height: 6),

                  // From + Booking Status
                  Row(
                    children: [
                      Icon(Icons.person_outline,
                          size: 14, color: notifires.getGrey3whiteColor),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          "${"From".translate(context)}: $fromName",
                          style: TextStyle(
                            fontSize: 12,
                            color: notifires.getGrey3whiteColor,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (bookingStatus.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getStatusColor(bookingStatus)
                                .withValues(alpha: .15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            bookingStatus.toString().translate(context),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: _getStatusColor(bookingStatus),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // ✅ Unread Indicator
            if (isUnread)
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(left: 6, top: 4),
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case "Confirmed":
      case "Completed":
        return Colors.green;
      case "Pending":
        return Colors.orange;
      case "Declined":
      case "Cancelled":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildShimmerLoader() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Container(
          margin: EdgeInsets.only(bottom: 12),
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: notifires.getBoxColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: notifires.getbgcolor,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 16,
                      color: notifires.getbgcolor,
                    ),
                    SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      height: 14,
                      color: notifires.getbgcolor,
                    ),
                    SizedBox(height: 8),
                    Container(
                      width: 100,
                      height: 12,
                      color: notifires.getbgcolor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_outlined,
            size: 64,
            color: notifires.getGrey3whiteColor,
          ),
          SizedBox(height: 16),
          Text(
            "No messages yet",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: notifires.getwhiteblackColor,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "Your conversations will appear here",
            style: TextStyle(
              fontSize: 14,
              color: notifires.getGrey3whiteColor,
            ),
          ),
        ],
      ),
    );
  }
}
