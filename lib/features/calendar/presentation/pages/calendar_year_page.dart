import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../notifiers/calendar_notifier.dart';
import 'calendar_page.dart';

class CalendarYearPage extends StatelessWidget {
  const CalendarYearPage({super.key});

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<CalendarNotifier>();
    final int year = DateTime.now().year;
    final months = List.generate(12, (i) => DateTime(year, i + 1, 1));

    final Map<int, bool> hasEvents = {};
    for (var event in notifier.events) {
      if (event.date.year == year) {
        hasEvents[event.date.month] = true;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Vista Anual $year'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: GridView.builder(
          itemCount: 12,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 1.2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemBuilder: (context, index) {
            final month = months[index];
            final monthName =
                DateFormat.MMM('es_ES').format(month).toUpperCase();
            final monthHasEvent = hasEvents[month.month] ?? false;

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CalendarPage(initialFocusedDay: month),
                  ),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: monthHasEvent
                      ? Colors.indigo.shade100
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(1, 1)),
                  ],
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      monthName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo[900],
                      ),
                    ),
                    if (monthHasEvent)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Colors.indigo,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
