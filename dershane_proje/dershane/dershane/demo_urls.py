from django.http import JsonResponse
from django.urls import path
from django.views.decorators.http import require_safe

from ogrenci import views


@require_safe
def health_check(request):
    return JsonResponse({"status": "ok", "demo": True})


urlpatterns = [
    path("health/", health_check),
    path("api/login/", views.login_user),
    path("api/general-announcements/", views.get_general_announcements),
    path("api/student/profile/", views.get_student_profile),
    path("api/gelisim/get_student_progress/", views.get_student_progress),
    path("api/ders-programi/<str:email>/", views.get_ders_programi),
    path("api/parent/profile/<str:email>/", views.get_parent_profile),
    path("api/teacher/profile/<str:email>/", views.get_teacher_profile),
    path("api/teacher/students/<str:email>/", views.get_teacher_students),
    path("api/teacher/program/<str:email>/", views.get_teacher_program),
    path("api/teachers/", views.get_teachers),
    path("api/study-program/list/<str:student_email>/", views.get_study_programs),
    path("api/study-program/detail/<int:program_id>/", views.get_study_program_detail),
    path("api/notifications/", views.get_notifications),
    path("api/notifications/unread-count/", views.unread_notification_count),
]
