import 'package:flutter/material.dart';
import 'pages/auth/sign_in.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'api/demo_api_client.dart';

// ==================== VELİ SAYFALARI ====================
import 'pages/parent/veli_dashboard_page.dart';
import 'pages/parent/veli_students_page.dart';
import 'pages/parent/veli_profile_page.dart';
import 'pages/parent/veli_change_password_page.dart';
import 'pages/parent/veli_notifications_page.dart';
import 'pages/parent/veli_payment_page.dart';

// ==================== ÖĞRETMEN SAYFALARI ====================
import 'pages/teacher/teacher_dashboard_page.dart';
import 'pages/teacher/teacher_students_page.dart';
import 'pages/teacher/teacher_program_page.dart';
import 'pages/teacher/teacher_study_plan_page.dart';
import 'pages/teacher/teacher_profile_page.dart';
import 'pages/teacher/teacher_change_password_page.dart';
import 'pages/teacher/teacher_create_student_page.dart';
import 'pages/teacher/teacher_notifications_page.dart';

// ==================== ÖĞRENCİ SAYFALARI ====================
import 'pages/student/student_home.dart';
import 'pages/student/student_profile_page.dart';
import 'pages/student/student_change_password.dart';
import 'pages/student/student_study_page.dart';
import 'pages/student/student_notifications_page.dart';

// ==================== ORTAK ====================
import 'pages/shared/general_announcements_page.dart';

void main() {
  runApp(const DershaneApp());
}

class DershaneApp extends StatelessWidget {
  const DershaneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dershane App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      builder: DemoConfig.enabled
          ? (context, child) => SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    const Material(
                      color: Color(0xFFE9EEF9),
                      child: SizedBox(
                        width: double.infinity,
                        child: Padding(
                          padding: EdgeInsets.all(10),
                          child: Text(
                            'Demo · Örnek veriler · Değişiklikler kaydedilmez',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Color(0xFF173364), fontSize: 13),
                          ),
                        ),
                      ),
                    ),
                    Expanded(child: child!),
                  ],
                ),
              )
          : null,

      locale: const Locale('tr', 'TR'),

      supportedLocales: const [
        Locale('tr', 'TR'),
        Locale('en', 'US'),
      ],

      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      routes: {
        // ======================================================
        // VELİ ROUTE’LARI
        // ======================================================
        "/veli-dashboard": (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return VeliDashboardPage(
            veliEmail: args["email"],
            veliIsim: args["isim"],
          );
        },

        "/veli-students": (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return VeliStudentsPage(
            veliEmail: args["email"],
            veliIsim: args["isim"],
          );
        },

        "/parent-profile": (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return VeliProfilePage(veliEmail: args["email"]);
        },

        "/parent-change-password": (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return ParentChangePasswordPage(parentEmail: args["email"]);
        },

        "/parent-notifications": (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return ParentNotificationsPage(
            email: args["email"],
            role: "parent",
          );
        },

        "/parent-payment": (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return VeliPaymentPage(
            veliEmail: args["email"],
          );
        },

        // ======================================================
        // ÖĞRETMEN ROUTE’LARI
        // ======================================================
        "/teacher-dashboard": (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return TeacherDashboardPage(
            teacherEmail: args["email"],
            teacherName: args["isim"],
          );
        },

        "/teacher-students": (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return TeacherStudentsPage(email: args["email"]);
        },

        "/teacher-program": (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return TeacherProgramPage(email: args["email"]);
        },

        "/teacher-study-plan": (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return TeacherStudyPlanPage(email: args["email"]);
        },

        "/teacher-profile": (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return TeacherProfilePage(email: args["email"]);
        },

        "/teacher-change-password": (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return TeacherChangePasswordPage(email: args["email"]);
        },

        "/teacher-notifications": (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return TeacherNotificationsPage(
            email: args["email"],
          );
        },

        "/teacher-create-student": (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return TeacherCreateStudentPage(email: args["email"]);
        },

        // ======================================================
        // ÖĞRENCİ ROUTE’LARI
        // ======================================================
        "/student-dashboard": (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return StudentHomePage(
            studentEmail: args["email"],
            studentName: args["isim"],
          );
        },

        "/student-profile": (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return StudentProfilePage(email: args["email"]);
        },

        "/student-change-password": (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return StudentChangePasswordPage(email: args["email"]);
        },

        "/student-study": (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return StudentStudyPage(studentEmail: args["email"]);
        },

        "/student-notifications": (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return StudentNotificationsPage(
            email: args["email"],
            role: "student",
          );
        },

        "/general-announcements": (context) =>
            const GeneralAnnouncementsPage(),
      },

      home: const SignInPage(),
    );
  }
}
