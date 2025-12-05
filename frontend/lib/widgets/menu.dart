import 'package:flutter/material.dart';
import 'package:flutter_dashboard/Responsive.dart';
import 'package:flutter_dashboard/model/menu_modal.dart';
import 'package:flutter_svg/svg.dart';

class Menu extends StatefulWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  final Function(int)? onItemSelected;
  final int selectedIndex;

  const Menu({
    super.key, 
    required this.scaffoldKey,
    this.onItemSelected,
    this.selectedIndex = 1,
  });

  @override
  _MenuState createState() => _MenuState();
}

class _MenuState extends State<Menu> {
  List<MenuModel> menu = [
    MenuModel(icon: 'assets/images/surview.png', title: ""),
    MenuModel(icon: 'assets/svg/home.svg', title: "Dashboard"),
    // MenuModel(icon: 'assets/svg/profile.svg', title: "Profile"), // COMMENTED OUT
    // MenuModel(icon: 'assets/svg/exercise.svg', title: "Hazard Log"), // COMMENTED OUT
    // MenuModel(icon: 'assets/svg/setting.svg', title: "Settings"), // COMMENTED OUT
    MenuModel(icon: 'assets/svg/history.svg', title: "History"),
    // MenuModel(icon: 'assets/svg/signout.svg', title: "Signout"), // COMMENTED OUT
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height,
      decoration: BoxDecoration(
          border: Border(
            right: BorderSide(
              color: const Color.fromARGB(255, 66, 66, 66),
              width: 1,
            ),
          ),
          color: const Color.fromARGB(255, 63, 63, 63)),
          // color: const Color(0xFF171821)), 
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: SingleChildScrollView(
            child: Column(
          children: [
            SizedBox(
              height: Responsive.isMobile(context) ? 40 : 80,
            ),
            for (var i = 0; i < menu.length; i++)
              // Logo (first item) is not clickable
              if (i == 0)
                Container(
                  width: MediaQuery.of(context).size.width,
                  margin: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                        child: menu[i].icon.endsWith('.png')
                            ? Image.asset(
                                menu[i].icon,
                                height: 40,
                                width: 140,
                              )
                              : SvgPicture.asset(
                                  menu[i].icon,
                                  height: 24,
                                  width: 24,
                                  color: Colors.grey, // Always grey for logo
                                ),
                      ),
                      Text(
                        menu[i].title,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                )
              // Other menu items are clickable
              else
                Container(
                  width: MediaQuery.of(context).size.width,
                  margin: const EdgeInsets.symmetric(vertical: 5),
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.all(
                      Radius.circular(6.0),
                    ),
                    color: widget.selectedIndex == i
                        ? Theme.of(context).primaryColor
                        : Colors.transparent,
                  ),
                  child: InkWell(
                    onTap: () {
                      if (widget.onItemSelected != null) {
                        widget.onItemSelected!(i);
                      }
                      widget.scaffoldKey.currentState!.closeDrawer();
                    },
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                          child: menu[i].icon.endsWith('.png')
                              ? Image.asset(
                                  menu[i].icon,
                                  height: 40,
                                  width: 140,
                                )
                              : SvgPicture.asset(
                                  menu[i].icon,
                                  height: 24,
                                  width: 24,
                                  color: widget.selectedIndex == i ? Colors.black : Colors.grey,
                                ),
                        ),
                        Text(
                          menu[i].title,
                          style: TextStyle(
                            fontSize: 16,
                            color: widget.selectedIndex == i ? Colors.black : Colors.grey,
                            fontWeight: widget.selectedIndex == i ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        )),
      ),
    );
  }
}