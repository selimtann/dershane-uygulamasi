from django.contrib import admin
from django.urls import path, include

urlpatterns = [
    path('admin/', admin.site.urls),
    path('api/', include('ogrenci.urls')),     # Uygulamanın ana API rotası
    path('api-auth/', include('rest_framework.urls')),  # REST login/logout
]
