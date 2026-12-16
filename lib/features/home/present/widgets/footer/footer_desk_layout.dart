import 'package:material_ui/material_ui.dart';
import 'contacts_items.dart';
import 'footer_widget.dart';

class FooterDeskLayout extends StatelessWidget {
  const FooterDeskLayout({super.key});
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: .start,
      mainAxisAlignment: .spaceBetween,
      children: [
        FooterDesktopAboutSection(),
        Expanded(flex: 2, child: const FooterContactsItems()),
        Expanded(
          flex: 2,
          child: WorkTimeWidget(
          ),
        ),
      ],
    );
  }
}
