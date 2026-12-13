import 'package:equatable/equatable.dart';

class RamadanDay extends Equatable {
  const RamadanDay({
    required this.day,
    required this.date,
    required this.suhoorEnds,
    required this.iftar,
  });

  final int day;
  final String date;
  final String suhoorEnds;
  final String iftar;

  @override
  List<Object?> get props => [day, date, suhoorEnds, iftar];
}

class RamadanTimetable extends Equatable {
  const RamadanTimetable({
    required this.hijriYear,
    required this.start,
    required this.end,
    required this.totalDays,
    required this.days,
  });

  final int hijriYear;
  final String start;
  final String end;
  final int totalDays;
  final List<RamadanDay> days;

  @override
  List<Object?> get props => [hijriYear, start, end, totalDays, days];
}
