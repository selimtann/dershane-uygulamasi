from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import (

    # VIEWSETS
    VeliViewSet, OgrenciViewSet, OgretmenViewSet,
    DersViewSet,

    # LOGIN & ŞİFRE
    login_user,
    get_general_announcements,
    change_student_password,
    change_parent_password,
    change_teacher_password,

    # GELİŞİM
    get_student_progress,
    add_student_progress,
    delete_student_progress,

    # DERS PROGRAMI
    get_ders_programi,

    # ÇALIŞMA PROGRAMI
    create_study_program,
    email_study_program,
    get_study_programs,
    get_study_program_detail,
    add_task_to_program,
    toggle_program_task,
    delete_program_task,

    # PROFİL
    get_student_profile,
    update_student_phone,
    get_parent_profile,
    update_parent_phone,

    # ATTENDANCE
    add_attendance_record,

    # OVERVIEW
    student_overview,
    veli_child_overview,

    # ÖĞRETMEN
    get_teacher_students,
    get_teacher_program,
    teacher_create_student,
    get_teacher_profile,
    postpone_lesson,
    cancel_lesson,
    teacher_create_lesson,
    update_teacher_phone,
    # NOTIFICATION
    get_notifications,
    unread_notification_count,
    mark_notification_read,
    parent_payment_notify,
    get_teachers,
    create_homework,
    delete_study_program,
)

# ---------------------------------------------------------
# ROUTER
# ---------------------------------------------------------
router = DefaultRouter()
router.register(r'veliler', VeliViewSet)
router.register(r'ogrenciler', OgrenciViewSet)
router.register(r'ogretmenler', OgretmenViewSet)
router.register(r'dersler', DersViewSet)


# ---------------------------------------------------------
# URL PATTERNS
# ---------------------------------------------------------
urlpatterns = [
    path('', include(router.urls)),

    # -------------------------------------------------
    # AUTH
    # -------------------------------------------------
    path('login/', login_user),
    path('general-announcements/', get_general_announcements),

    # -------------------------------------------------
    # PASSWORD
    # -------------------------------------------------
    path('student/change-password/', change_student_password),
    path('parent/change-password/', change_parent_password),
    path('teacher/change-password/', change_teacher_password),

    # -------------------------------------------------
    # PROGRESS (asıl)
    # -------------------------------------------------
    path('progress/get/', get_student_progress),
    path('progress/add/', add_student_progress),
    path('progress/delete/', delete_student_progress),

    # -------------------------------------------------
    # PROGRESS (FRONTEND ALIAS)
    # -------------------------------------------------
    path('gelisim/get_student_progress/', get_student_progress),
    path('gelisim/add_student_progress/', add_student_progress),
    path('gelisim/delete_student_progress/', delete_student_progress),

    # -------------------------------------------------
    # LESSON PROGRAM (ASIL + ALIAS)
    # -------------------------------------------------
    path('lesson-program/<str:email>/', get_ders_programi),
    path('ders-programi/<str:email>/', get_ders_programi),  # 🔥 frontend uyumu
    path("study-program/delete/", delete_study_program),

    # -------------------------------------------------
    # STUDY PROGRAM (YENİ SİSTEM)
    # -------------------------------------------------
    path("study-program/create/", create_study_program),
    path("study-program/email/", email_study_program),
    path("study-program/list/<str:student_email>/", get_study_programs),
    path("study-program/detail/<int:program_id>/", get_study_program_detail),

    # -------------------------------------------------
    # STUDY PROGRAM TASKS
    # -------------------------------------------------
    path("study-program/task/add/", add_task_to_program),
    path("study-program/task/toggle/", toggle_program_task),
    path("study-program/task/delete/", delete_program_task),


    # -------------------------------------------------
    # PROFILE
    # -------------------------------------------------
    path('student/profile/', get_student_profile),
    path('student/update-phone/', update_student_phone),
    path('parent/profile/<str:email>/', get_parent_profile),
    path('parent/update-phone/', update_parent_phone),

    # -------------------------------------------------
    # ATTENDANCE
    # -------------------------------------------------
    path('attendance/add/', add_attendance_record),

    # -------------------------------------------------
    # OVERVIEW
    # -------------------------------------------------
    path('student/overview/', student_overview),
    path('parent/child/overview/<int:ogrenci_id>/', veli_child_overview),

    # -------------------------------------------------
    # TEACHER
    # -------------------------------------------------
    path('teacher/students/<str:email>/', get_teacher_students),
    path('teacher/program/<str:email>/', get_teacher_program),
    path('teacher/profile/<str:email>/', get_teacher_profile),
    path('teacher/create-student/', teacher_create_student),
    path("teachers/", get_teachers),
    path("teacher/create-lesson/", teacher_create_lesson),
    path('teacher/update-phone/', update_teacher_phone),

    # -------------------------------------------------
    # HOMEWORK
    # -------------------------------------------------
    path('homework/create/', create_homework),


    # -------------------------------------------------
    # LESSON ACTIONS
    # -------------------------------------------------
    path('teacher/postpone-lesson/', postpone_lesson),
    path('teacher/cancel-lesson/', cancel_lesson),

    # -------------------------------------------------
    # NOTIFICATIONS
    # -------------------------------------------------
    path('notifications/', get_notifications),
    path('notifications/unread-count/', unread_notification_count),
    path('notifications/read/', mark_notification_read),
    path("parent/payment-notify/", parent_payment_notify),

]
