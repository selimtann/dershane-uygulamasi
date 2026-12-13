import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart';
import 'demo_api_client.dart';

class ApiService {
  static final http.Client _client =
      DemoConfig.usesSnapshot ? DemoApiClient() : http.Client();
  static final String baseUrl = DemoConfig.usesSnapshot
      ? 'https://demo.invalid/api'
      : DemoConfig.apiUrl.isNotEmpty
      ? DemoConfig.apiUrl.replaceFirst(RegExp(r'/+$'), '')
      : !kIsWeb && defaultTargetPlatform == TargetPlatform.android
          ? 'http://10.0.2.2:8000/api'
          : 'http://127.0.0.1:8000/api';
  static const Map<String, String> headers = {
      "Content-Type": "application/json; charset=UTF-8",
    };

  // =====================================================
  // 🔐 LOGIN
  // =====================================================
  static Future<Map<String, dynamic>?> loginOgrenci(
      String email, String password) async {
    final url = Uri.parse("$baseUrl/login/");

    try {
      final response = await _client.post(
        url,
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: jsonEncode({
          "email": email,
          "password": password, // backend 'password' bekliyor
        }),
      ).timeout(Duration(seconds: DemoConfig.enabled && !DemoConfig.usesSnapshot ? 90 : 10));

      if (response.statusCode == 200) {
        return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
      }
      return null;
    } catch (e) {
      print("LOGIN ERROR: $e");
      return null;
    }
  }

// =====================================================
// 📌 ÖĞRENCİ PROFİL ÇEKME
// =====================================================
static Future<Map<String, dynamic>?> getStudentProfile(String email) async {
  final url = Uri.parse(
    "$baseUrl/student/profile/?email=${Uri.encodeComponent(email)}",
  );

  try {
    final res = await _client.get(url);

    print("PROFILE STATUS: ${res.statusCode}");
    print("PROFILE BODY: ${res.body}");

    if (res.statusCode == 200) {
      final j = jsonDecode(res.body);
      if (j["status"] == "ok") {
        return j;
      }
    }
  } catch (e) {
    print("PROFILE ERROR: $e");
  }

  return null;
}




// ORTAK POST FONKSİYONU
static Future<dynamic> post(String path, Map<String, dynamic> body) async {
  final url = Uri.parse("$baseUrl$path");

  try {
    final res = await _client.post(
      url,
      headers: headers,
      body: jsonEncode(body),
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      print("POST ERROR: ${res.statusCode} -> ${res.body}");
      return null;
    }
  } catch (e) {
    print("POST EXCEPTION: $e");
    return null;
  }
}

  // =====================================================
  // 🔑 ŞİFRE DEĞİŞTİRME
  // =====================================================
static Future<bool> changeStudentPassword({
  required String email,
  required String oldPass,
  required String newPass,
}) async {
  final url = Uri.parse("$baseUrl/student/change-password/");

  try {
    final res = await _client.post(
      url,
      headers: {"Content-Type": "application/json; charset=UTF-8"},
      body: jsonEncode({
        "email": email,
        "old_password": oldPass,
        "new_password": newPass,
      }),
    );

    print("STUDENT CHANGE PASS HTTP ${res.statusCode}: ${res.body}");

    if (res.statusCode == 200) {
      final j = jsonDecode(res.body);
      return j["status"] == "ok";
    }
  } catch (e) {
    print("STUDENT CHANGE PASS ERROR: $e");
  }

  return false;
}



  // =====================================================
  // 📘 DERS PROGRAMI
  // =====================================================
  static Future<List<dynamic>> getDersProgrami(String email) async {
    final url = Uri.parse("$baseUrl/ders-programi/$email/");

    try {
      final res = await _client.get(url);

      print("DERS PROGRAMI RESPONSE: ${res.body}");

      if (res.statusCode == 200) {
        final j = jsonDecode(res.body);

        if (j["status"] == "ok") {
          return j["ders_programi"]; // backend KEY = "ders_programi"
        }
      }

      return [];
    } catch (e) {
      print("DERS PROGRAMI ERROR: $e");
      return [];
    }
  }



  // =====================================================
  // 📊 GELİŞİM GETİRME
  // =====================================================
static Future<Map<String, dynamic>?> getStudentProgress(String email) async {
  final url = Uri.parse(
    "$baseUrl/gelisim/get_student_progress/?email=${Uri.encodeComponent(email)}",
  );

  try {
    final res = await _client.get(url);

    if (res.statusCode == 200) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    } else {
      print("GET PROGRESS HTTP ${res.statusCode}: ${res.body}");
    }
  } catch (e) {
    print("GET PROGRESS ERROR: $e");
  }

  return null;
}





  // =====================================================
  // ➕ GELİŞİM EKLEME
  // =====================================================
static Future<bool> addStudentProgress({
  required String email,
  required String konu,
  required String testAdi,
  required int soruSayisi,
  required int dogru,
  required int yanlis,
  required int bos,
}) async {
  final url = Uri.parse("$baseUrl/gelisim/add_student_progress/");

  try {
    final res = await _client.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": email,
        "konu": konu,
        "test_adi": testAdi,
        "soru_sayisi": soruSayisi,
        "dogru_sayisi": dogru,
        "yanlis_sayisi": yanlis,
        "bos_sayisi": bos,
      }),
    );

    print("ADD PROGRESS HTTP ${res.statusCode}: ${res.body}");

    if (res.statusCode == 200) {
      final j = jsonDecode(res.body);
      return j["status"] == "ok";
    }

    // backend 400 döndürürse (validasyon), patlamasın false dönsün
    return false;
  } catch (e) {
    print("ADD PROGRESS ERROR: $e");
    return false;
  }
}



  // =====================================================
  // ❌ GELİŞİM SİLME
  // =====================================================
static Future<bool> deleteStudentProgress(int id) async {
  final url = Uri.parse("$baseUrl/gelisim/delete_student_progress/");

  try {
    final res = await _client.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"id": id}),
    );

    print("DELETE PROGRESS HTTP ${res.statusCode}: ${res.body}");

    if (res.statusCode == 200) {
      final j = jsonDecode(res.body);
      return j["status"] == "ok";
    }
  } catch (e) {
    print("DELETE PROGRESS ERROR: $e");
  }

  return false;
}




// -------------------------
// TELEFON NUMARASI GÜNCELLEME
// -------------------------
static Future<bool> updatePhone({
  required String email,
  required String telefon,
}) async {
  final url = Uri.parse("$baseUrl/student/update-phone/");

  try {
    final res = await _client.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": email,
        "telefon": telefon,
      }),
    );

    print("STUDENT PHONE HTTP ${res.statusCode}: ${res.body}");

    if (res.statusCode == 200) {
      final j = jsonDecode(res.body);
      return j["status"] == "ok";
    }
  } catch (e) {
    print("STUDENT PHONE ERROR: $e");
  }

  return false;
}


static Future<Map<String, dynamic>?> getParentProfile(String email) async {
  final url = Uri.parse("$baseUrl/parent/profile/$email/");


  try {
    final res = await _client.get(url);

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
  } catch (e) {
    print("PARENT PROFILE ERROR: $e");
  }

  return null;
}
 // =========================
 // GENEL DUYURULARI GETİR
 // =========================
static Future<dynamic> getGeneralAnnouncements() async {
  final url = Uri.parse("$baseUrl/general-announcements/");
  try {
    final response = await _client.get(url);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
  } catch (e) {
    print("GENERAL ANNOUNCEMENTS ERROR: $e");
  }
  return null;
}

// =====================================================
// 🚫 DEVAMSIZLIK DUYURULARI
// =====================================================
static Future<List<dynamic>> getAttendanceAnnouncements(String email) async {
  final url = Uri.parse("$baseUrl/attendance-announcements/$email/");

  try {
    final res = await _client.get(url);

    print("ATTENDANCE RESPONSE: ${res.body}");

    if (res.statusCode == 200) {
      final j = jsonDecode(res.body);
      if (j["status"] == "ok") {
        return j["data"];
      }
    }

    return [];
  } catch (e) {
    print("ATTENDANCE ERROR: $e");
    return [];
  }
}
// =====================================================
// 💳 ÖDEME DUYURULARI
// =====================================================
static Future<List<dynamic>> getPaymentAnnouncements(String email) async {
  final url = Uri.parse("$baseUrl/payment-announcements/$email/");

  try {
    final res = await _client.get(url);

    print("PAYMENT RESPONSE: ${res.body}");

    if (res.statusCode == 200) {
      final j = jsonDecode(res.body);
      if (j["status"] == "ok") {
        return j["data"];
      }
    }

    return [];
  } catch (e) {
    print("PAYMENT ERROR: $e");
    return [];
  }
}
// =====================================================
// 👨‍👩‍👦 VELİ ŞİFRE DEĞİŞTİRME
// =====================================================
static Future<bool> changeParentPassword({
  required String email,
  required String oldPassword,
  required String newPassword,
}) async {
  final url = Uri.parse("$baseUrl/parent/change-password/");

  try {
    final res = await _client.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": email,
        "old_password": oldPassword,
        "new_password": newPassword,
      }),
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data["status"] == "ok";
    }
  } catch (e) {
    print("CHANGE PARENT PASSWORD ERROR: $e");
  }

  return false;
}



// ===================== ÖĞRETMEN PROFİL =====================
static Future<dynamic> getTeacherProfile(String email) async {
  final url = Uri.parse("$baseUrl/teacher/profile/$email/");
  final res = await _client.get(url);
  if (res.statusCode == 200) return jsonDecode(res.body);
  return null;
}

// ===================== ÖĞRETMEN TELEFON GÜNCELLE =====================
static Future<bool> updateTeacherPhone({
  required String email,
  required String phone,
}) async {
  final url = Uri.parse("$baseUrl/teacher/update-phone/");

  try {
    final res = await _client.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": email,
        "telefon": phone,
      }),
    );

    print("TEACHER PHONE HTTP ${res.statusCode}: ${res.body}");

    if (res.statusCode == 200) {
      final j = jsonDecode(res.body);
      return j["status"] == "ok";
    }
  } catch (e) {
    print("TEACHER PHONE ERROR: $e");
  }

  return false;
}

// ===================== ÖĞRETMEN ÖĞRENCİLER =====================
static Future<dynamic> getTeacherStudents(String email) async {
  final url = Uri.parse("$baseUrl/teacher/students/$email/");
  final res = await _client.get(url);
  if (res.statusCode == 200) return jsonDecode(res.body);
  return null;
}

// ===================== ÖĞRETMEN DERS PROGRAMI =====================
static Future<dynamic> getTeacherProgram(String email) async {
  final url = Uri.parse("$baseUrl/teacher/program/$email/");
  final res = await _client.get(url);
  if (res.statusCode == 200) return jsonDecode(res.body);
  return null;
}

// ===================== ÖĞRETMEN ŞİFRE DEĞİŞTİR =====================
static Future<bool> changeTeacherPassword({
  required String email,
  required String oldPassword,
  required String newPassword,
}) async {
  final url = Uri.parse("$baseUrl/teacher/change-password/");

  try {
    final res = await _client.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": email,
        "old_password": oldPassword,
        "new_password": newPassword,
      }),
    );

    if (res.statusCode == 200) {
      final j = jsonDecode(res.body);
      return j["status"] == "ok";
    }
  } catch (e) {
    print("CHANGE TEACHER PASSWORD ERROR: $e");
  }

  return false;
}



// ===================== STUDY PROGRAM =====================

// PROGRAM LİSTESİ
static Future<List<dynamic>> getStudyPrograms(String studentEmail) async {
  final res = await _client.get(
    Uri.parse("$baseUrl/study-program/list/$studentEmail/"),
    headers: headers,
  );

  if (res.statusCode == 200) {
    return jsonDecode(res.body);
  }
  return [];
}

// PROGRAM DETAY + TASKLER
static Future<Map<String, dynamic>?> getStudyProgramDetail(int programId) async {
  final res = await _client.get(
    Uri.parse("$baseUrl/study-program/detail/$programId/"),
    headers: headers,
  );

  if (res.statusCode == 200) {
    return jsonDecode(res.body);
  }
  return null;
}

// PROGRAM OLUŞTUR
static Future<bool> createStudyProgram({
  required String teacherEmail,
  required String studentEmail,
  required String baslik,
  required String baslangic,
  required String bitis,
}) async {
  final res = await post("/study-program/create/", {
    "teacher_email": teacherEmail,
    "student_email": studentEmail,
    "baslik": baslik,
    "baslangic": baslangic,
    "bitis": bitis,
  });

  return res != null && res["status"] == "ok";
}

// TASK EKLE
static Future<bool> addTaskToStudyProgram({
  required int programId,
  required String konu,
  required String baslangic,
  required String bitis,
  required int sure,
  String taskTipi = "study",
}) async {
  final res = await post("/study-program/task/add/", {
    "program_id": programId,
    "konu": konu,
    "baslangic": baslangic,
    "bitis": bitis,
    "sure": sure,
    "task_tipi": taskTipi,
  });

  return res != null && res["status"] == "ok";
}

// TASK TOGGLE
static Future<bool> toggleStudyTask({
  required int taskId,
  required String studentEmail,
}) async {
  final res = await post("/study-program/task/toggle/", {
    "task_id": taskId,
    "student_email": studentEmail,
  });

  return res != null && res["status"] == "ok";
}

// TASK SİL
static Future<bool> deleteStudyTask(int taskId) async {
  final res = await post("/study-program/task/delete/", {
    "task_id": taskId,
  });

  return res != null && res["status"] == "ok";
}


// ===================== DERS İPTAL =====================
static Future<bool> cancelLesson({
  required String teacherEmail,
  required int dersId,
}) async {
  final res = await post("/teacher/cancel-lesson/", {
    "teacher_email": teacherEmail,
    "ders_id": dersId,
  });

  return res != null && res["status"] == "ok";
}

// ===================== YOKLAMA =====================
static Future<bool> addAttendance({
  required String teacherEmail,
  required int dersId,
  required bool present,
  String note = "",
}) async {
  final res = await post("/attendance/add/", {
    "teacher_email": teacherEmail,
    "ders_id": dersId,
    "present": present,
    "note": note,
  });

  // 🔴 BACKEND 400 DÖNÜYORSA BURAYA DÜŞER
  if (res == null) return false;

  if (res["status"] != "ok") {
    debugPrint("Yoklama hatası: ${res["message"]}");
    return false;
  }

  return true;
}

// ===================== ERTELE =====================
static Future<bool> postponeLesson({
  required String teacherEmail,
  required int dersId,
  required DateTime baslangic,
  required DateTime bitis,
}) async {
  final res = await post(
    "/teacher/postpone-lesson/",
    {
      "teacher_email": teacherEmail,
      "ders_id": dersId,
      "baslangic": DateFormat("yyyy-MM-dd HH:mm").format(baslangic),
      "bitis": DateFormat("yyyy-MM-dd HH:mm").format(bitis),
    },
  );

  return res != null && res["status"] == "ok";
}


// ===================== DERS OLUŞTUR =====================
static Future<bool> teacherCreateLesson({
  required String teacherEmail,
  required String studentEmail,
  required String dersAdi,
  required String derslik,          // 🔥 EKLENDİ
  required DateTime baslangic,
  required DateTime bitis,
}) async {
  final res = await post(
    "/teacher/create-lesson/",
    {
      "teacher_email": teacherEmail,
      "student_email": studentEmail,
      "ders_adi": dersAdi,
      "derslik": derslik,            // 🔥 EKLENDİ
      "baslangic": DateFormat("yyyy-MM-dd HH:mm").format(baslangic),
      "bitis": DateFormat("yyyy-MM-dd HH:mm").format(bitis),
    },
  );

  return res != null && res["status"] == "ok";
}





static Future<bool> notifyParentPayment({
  required String parentEmail,
  required String studentEmail,
  String note = "",
}) async {
  final res = await post("/parent/payment-notify/", {
    "parent_email": parentEmail,
    "student_email": studentEmail,
    "note": note,
  });

  return res != null && res["status"] == "ok";
}



// ---------------------------------------------------------
// ÖĞRETMEN → ÖĞRENCİ + VELİ OLUŞTUR
// ---------------------------------------------------------
static Future<Map<String, dynamic>?> teacherCreateStudent(Map data) async {
  final url = Uri.parse("$baseUrl/teacher/create-student/");

  try {
    final res = await _client.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
  } catch (e) {
    print("CREATE STUDENT ERROR: $e");
  }

  return null;
}

// ---------------------------------------------------------
// BİLDİRİMLERİ GETİR
// ---------------------------------------------------------
static Future<List<dynamic>> getNotifications({
  required String email,
  required String role,
}) async {
  final url = Uri.parse(
    "$baseUrl/notifications/?email=$email&role=$role",
  );

  try {
    final res = await _client.get(url);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data["data"] ?? [];
    }
  } catch (e) {
    print("GET NOTIFICATIONS ERROR: $e");
  }

  return [];
}

// ---------------------------------------------------------
// OKUNMAMIŞ BİLDİRİM SAYISI GETİR
// ---------------------------------------------------------
static Future<int> getUnreadNotificationCount({
  required String email,
  required String role,
}) async {
  final url = Uri.parse(
    "$baseUrl/notifications/unread-count/?email=$email&role=$role",
  );

  try {
    final res = await _client.get(url);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data["count"] ?? 0;
    }
  } catch (e) {
    print("UNREAD COUNT ERROR: $e");
  }

  return 0;
}

// ---------------------------------------------------------
// BİLDİRİM OKUNDU OLARAK İŞARETLE
// ---------------------------------------------------------
static Future<bool> markNotificationRead({
  required int id,
  required String email,
  required String role,
}) async {
  final url = Uri.parse("$baseUrl/notifications/read/");

  final res = await _client.post(
    url,
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({
      "id": id,
      "email": email,
      "role": role,
    }),
  );

  return res.statusCode == 200;
}


static Future<List<dynamic>> getTeachers() async {
  final res = await _client.get(Uri.parse("$baseUrl/teachers/"));
  final body = jsonDecode(res.body);
  return body["data"] ?? [];
}


// =====================================================
// ➕ DERS PROGRAMI EKLE (ÖĞRETMEN)
// =====================================================
static Future<bool> createDersProgrami({
  required String studentEmail,
  required String dersAdi,
  required String gun,
  required String saat,
  required String ogretmen,
}) async {
  final res = await post("/ders-programi/create/", {
    "email": studentEmail,
    "ders_adi": dersAdi,
    "gun": gun,
    "saat": saat,
    "ogretmen": ogretmen,
  });

  return res != null && res["status"] == "ok";
}

// ===================== ÖDEV OLUŞTUR =====================
static Future<bool> createHomework({
  required String teacherEmail,
  required int lessonId,
  required String title,
  required String description,
  required DateTime assignedDate,
  required DateTime dueDate,
}) async {
  final res = await post(
    "/homework/create/",
    {
      "teacher_email": teacherEmail,
      "lesson_id": lessonId,
      "title": title,
      "description": description,
      "assigned_date": DateFormat("yyyy-MM-dd").format(assignedDate),
      "due_date": DateFormat("yyyy-MM-dd").format(dueDate),
    },
  );

  return res != null && res["status"] == "ok";
}





}
