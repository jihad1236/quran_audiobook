import 'package:equatable/equatable.dart';

class RamadanDay extends Equatable {
  const RamadanDay({
    required this.day,
    required this.date,
    required this.suhoorEnds,
    required this.iftar,
    this.hijriDate = '',
    this.third = '',
    this.fajr = '',
    this.sunrise = '',
    this.dhuhr = '',
    this.asr = '',
    this.isha = '',
  });

  final int day;
  final String date;
  final String suhoorEnds;
  final String iftar;
  final String hijriDate;

  /// Which third of the month this day falls in.
  final String third;
  final String fajr;
  final String sunrise;
  final String dhuhr;
  final String asr;
  final String isha;

  @override
  List<Object?> get props => [
    day,
    date,
    suhoorEnds,
    iftar,
    hijriDate,
    third,
    fajr,
    sunrise,
    dhuhr,
    asr,
    isha,
  ];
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
